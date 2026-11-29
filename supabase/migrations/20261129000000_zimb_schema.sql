-- Base commune zimb (projet Supabase « zimb ») : étape 0 de la migration.
--
-- Principe : Supabase est la source des données ; les fichiers publics (catalogue, manifeste, journal,
-- nouveautés, fiches) sont régénérés à chaque relevé à partir de la base et publiés sur GitHub Pages.
--
-- Le schéma « zimb » n'est pas exposé par l'API REST : on n'y accède que par les fonctions public.zimb_*.
--   - écriture (relevés GitHub, clé secrète) : zimb_publier, zimb_export, zimb_etat_lire, zimb_etat_ecrire
--   - lecture publique (clé publique)        : zimb_recherche, zimb_element

create extension if not exists unaccent with schema extensions;
create extension if not exists pg_trgm with schema extensions;

create schema if not exists zimb;
revoke all on schema zimb from public, anon, authenticated;

-- unaccent() n'est pas « immutable » : enveloppe pour l'utiliser dans les index et la recherche
create or replace function zimb.sans_accents(t text) returns text
language sql immutable parallel safe set search_path = '' as $$
  select lower(extensions.unaccent('extensions.unaccent'::regdictionary, coalesce(t, '')))
$$;

-- Un élément de n'importe quel site, au format commun v1 (api.zimb.app/v1/element.schema.json)
create table zimb.elements (
  id          text primary key,                    -- « tv:movie-123 », « play:steam:42 », « cine:karma »
  projet      text not null check (projet in ('tv', 'play', 'cine', 'news')),
  type        text not null check (type in ('film', 'serie', 'jeu', 'histoire')),
  titre       text not null,
  sous_titre  text,
  description text,
  image       text,
  url         text,
  page        text,
  api         text,
  action      text,
  etiquettes  text[] not null default '{}',
  dispo_nc    boolean,
  date        text,                                -- telle que publiée (date ou date et heure ISO)
  note        numeric(4, 1),
  medias      jsonb not null default '[]',
  details     jsonb not null default '{}',
  -- suivi
  rang        integer not null default 0,          -- ordre d'affichage dans le catalogue du projet
  score       numeric,                             -- pour garder les plus intéressantes des nouveautés
  empreinte   text not null,                       -- calculée par le relevé, sans les champs volatils
  revision    bigint not null,                     -- révision du dernier changement
  nouveaute   timestamptz,                         -- date d'arrivée donnée par le relevé (« _nouveaute »)
  ajoute_le   timestamptz not null default now(),  -- arrivée (nouveautes.json)
  maj         timestamptz not null default now(),  -- dernier changement
  vu_le       timestamptz not null default now(),  -- dernier relevé où l'élément était présent
  supprime_le timestamptz,                         -- retiré du catalogue (gardé 30 jours pour le journal)
  recherche   tsvector
);
create index elements_projet on zimb.elements (projet, rang) where supprime_le is null;
create index elements_ajoute on zimb.elements (projet, ajoute_le desc) where supprime_le is null;
create index elements_recherche on zimb.elements using gin (recherche);
create index elements_titre_trgm on zimb.elements using gin (zimb.sans_accents(titre) extensions.gin_trgm_ops);

-- Révisions et journal : exactement ce que contiennent manifeste.json et journal/<n>.json
create table zimb.revisions (
  projet       text not null,
  revision     bigint not null,
  maj          timestamptz not null default now(),
  ajouts       jsonb not null default '[]',        -- éléments complets
  modifs       jsonb not null default '[]',        -- éléments complets
  suppressions text[] not null default '{}',       -- id
  primary key (projet, revision)
);

-- État interne des relevés (ce qui était dans etat_*.json, caches des vidéos, début des promos…)
create table zimb.etat (
  projet text not null,
  cle    text not null,
  valeur jsonb not null,
  maj    timestamptz not null default now(),
  primary key (projet, cle)
);

alter table zimb.elements enable row level security;
alter table zimb.revisions enable row level security;
alter table zimb.etat enable row level security;
-- aucune règle : personne ne lit ni n'écrit ces tables directement, seulement par les fonctions ci-dessous

-- Élément au format du contrat v1
create or replace function zimb.en_json(e zimb.elements) returns jsonb
language sql stable set search_path = '' as $$
  -- les champs vides restent présents, à null, comme dans les fichiers publiés jusqu'ici
  select jsonb_build_object(
    'id', e.id, 'type', e.type, 'titre', e.titre, 'sous_titre', e.sous_titre, 'description', e.description,
    'image', e.image, 'url', e.url, 'page', e.page, 'api', e.api, 'action', e.action,
    'etiquettes', to_jsonb(e.etiquettes), 'dispo_nc', e.dispo_nc, 'date', e.date, 'note', e.note,
    'medias', e.medias, 'details', e.details)
$$;

-- Publication d'un relevé : reçoit le catalogue complet d'un projet, calcule ajouts, modifs et
-- suppressions, crée une révision s'il y a du changement. Même logique que manifeste.py :
--   - « _empreinte » (obligatoire) : empreinte sans les champs volatils, calculée par le relevé ;
--   - « _score » : classement des nouveautés ; « _nouveaute » : date d'arrivée connue (ou null) ;
--   - un id en double garde sa première occurrence ;
--   - un élément connu dont la date d'arrivée change (nouvelle saison…) redevient une nouveauté.
create or replace function public.zimb_publier(p_projet text, p_elements jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  v_rev   bigint;
  v_prem  boolean;
  v_aj    jsonb;
  v_mo    jsonb;
  v_su    text[];
  v_now   timestamptz := now();
  v_lim   timestamptz := now() - interval '7 days';
begin
  if p_projet not in ('tv', 'play', 'cine', 'news') then
    raise exception 'projet inconnu : %', p_projet;
  end if;
  perform pg_advisory_xact_lock(hashtext('zimb_publier:' || p_projet));  -- un relevé à la fois par projet

  drop table if exists pg_temp._in;  -- deux appels dans la même transaction
  create temp table _in on commit drop as
  select distinct on (x.e->>'id')
         x.e->>'id' as id, x.n::int as rang,
         x.e - '_empreinte' - '_score' - '_nouveaute' as el,
         x.e->>'_empreinte' as emp,
         nullif(x.e->>'_score', '')::numeric as score,
         case when nullif(x.e->>'_nouveaute', '') is null then null
              when length(x.e->>'_nouveaute') = 10 then ((x.e->>'_nouveaute') || 'T00:00:00+11:00')::timestamptz
              else (x.e->>'_nouveaute')::timestamptz end as nouv
  from jsonb_array_elements(p_elements) with ordinality as x(e, n)
  where x.e->>'id' is not null and x.e->>'_empreinte' is not null
  order by x.e->>'id', x.n;

  select coalesce(max(revision), 0) into v_rev from zimb.revisions where projet = p_projet;
  v_prem := v_rev = 0;

  select coalesce(jsonb_agg(i.el order by i.rang), '[]') into v_aj
  from _in i left join zimb.elements e on e.id = i.id and e.supprime_le is null
  where e.id is null;
  select coalesce(jsonb_agg(i.el order by i.rang), '[]') into v_mo
  from _in i join zimb.elements e on e.id = i.id and e.supprime_le is null
  where e.empreinte <> i.emp;
  select coalesce(array_agg(e.id order by e.rang), '{}') into v_su
  from zimb.elements e
  where e.projet = p_projet and e.supprime_le is null and not exists (select 1 from _in i where i.id = e.id);

  if jsonb_array_length(v_aj) + jsonb_array_length(v_mo) + cardinality(v_su) > 0 or v_prem then
    v_rev := v_rev + 1;
    insert into zimb.revisions (projet, revision, maj, ajouts, modifs, suppressions)
    values (p_projet, v_rev, v_now,
            case when v_prem then '[]' else v_aj end, case when v_prem then '[]' else v_mo end,
            case when v_prem then '{}' else v_su end);
  end if;

  -- nouveaux ou revenus, et modifiés : tous les champs ; les autres : seulement « vu_le » et le rang
  insert into zimb.elements as e (id, projet, type, titre, sous_titre, description, image, url, page, api, action,
                                  etiquettes, dispo_nc, date, note, medias, details, rang, score, empreinte, revision,
                                  nouveaute, ajoute_le, maj, vu_le, supprime_le, recherche)
  select i.id, p_projet, i.el->>'type', i.el->>'titre', i.el->>'sous_titre', i.el->>'description', i.el->>'image',
         i.el->>'url', i.el->>'page', i.el->>'api', i.el->>'action',
         coalesce(array(select jsonb_array_elements_text(coalesce(nullif(i.el->'etiquettes', 'null'::jsonb), '[]')))::text[], '{}'),
         (i.el->>'dispo_nc')::boolean, i.el->>'date', (i.el->>'note')::numeric,
         coalesce(i.el->'medias', '[]'), coalesce(i.el->'details', '{}'), i.rang, i.score, i.emp, v_rev, i.nouv,
         -- arrivée : la date connue si elle est récente ; au tout premier relevé, seulement les récentes
         case when i.nouv between v_lim and v_now + interval '1 day' then i.nouv
              when v_prem then coalesce(i.nouv, v_now - interval '30 days')
              else v_now end,
         v_now, v_now, null,
         setweight(to_tsvector('french', zimb.sans_accents(i.el->>'titre')), 'A')
         || setweight(to_tsvector('french', zimb.sans_accents(concat_ws(' ', i.el->>'sous_titre',
                      (select string_agg(t, ' ') from jsonb_array_elements_text(coalesce(nullif(i.el->'etiquettes', 'null'::jsonb), '[]')) t)))), 'B')
         || setweight(to_tsvector('french', zimb.sans_accents(left(i.el->>'description', 2000))), 'C')
  from _in i
  on conflict (id) do update set
    projet = excluded.projet, type = excluded.type, titre = excluded.titre, sous_titre = excluded.sous_titre,
    description = excluded.description, image = excluded.image, url = excluded.url, page = excluded.page,
    api = excluded.api, action = excluded.action, etiquettes = excluded.etiquettes, dispo_nc = excluded.dispo_nc,
    date = excluded.date, note = excluded.note, medias = excluded.medias, details = excluded.details,
    score = excluded.score, empreinte = excluded.empreinte, revision = excluded.revision, maj = excluded.maj,
    recherche = excluded.recherche, supprime_le = null, rang = excluded.rang, vu_le = excluded.vu_le,
    nouveaute = excluded.nouveaute,
    ajoute_le = case
      when e.supprime_le is not null then excluded.ajoute_le                       -- revenu : nouvelle arrivée
      when excluded.nouveaute between v_lim and v_now + interval '1 day'
           and excluded.nouveaute is distinct from e.nouveaute then excluded.nouveaute  -- nouvelle saison…
      else e.ajoute_le end
  where e.empreinte <> excluded.empreinte or e.supprime_le is not null;

  update zimb.elements e set vu_le = v_now, rang = i.rang, score = i.score
  from _in i where e.id = i.id and e.vu_le <> v_now;

  update zimb.elements set supprime_le = v_now, revision = v_rev
  where projet = p_projet and id = any(v_su);

  -- ménage : journal 30 jours (et 400 révisions au plus), éléments retirés depuis 30 jours
  delete from zimb.revisions r where r.projet = p_projet and r.revision > 1 and r.revision < v_rev
    and (r.maj < v_now - interval '30 days' or r.revision <= v_rev - 400);
  delete from zimb.elements where projet = p_projet and supprime_le < v_now - interval '30 days';

  return jsonb_build_object('revision', v_rev, 'ajouts', jsonb_array_length(v_aj), 'modifs', jsonb_array_length(v_mo),
                            'suppressions', cardinality(v_su), 'premiere', v_prem);
end $$;

-- Tout ce qu'il faut pour écrire les fichiers publics d'un projet
create or replace function public.zimb_export(p_projet text, p_jours int default 7, p_par_jour int default 10)
returns jsonb language sql stable security definer set search_path = '' as $$
  with recents as (
    select e.id, row_number() over (partition by (e.ajoute_le at time zone 'Pacific/Noumea')::date
                                    order by e.score desc nulls last, e.ajoute_le desc) as n
    from zimb.elements e
    where e.projet = p_projet and e.supprime_le is null and e.ajoute_le >= now() - make_interval(days => p_jours)
  )
  select jsonb_build_object(
    'revision', (select coalesce(max(revision), 0) from zimb.revisions where projet = p_projet),
    'maj', (select max(maj) from zimb.revisions where projet = p_projet),
    'elements', (select coalesce(jsonb_agg(zimb.en_json(e) order by e.rang), '[]')
                 from zimb.elements e where e.projet = p_projet and e.supprime_le is null),
    'empreintes', (select coalesce(jsonb_object_agg(e.id, e.empreinte), '{}')
                   from zimb.elements e where e.projet = p_projet and e.supprime_le is null),
    'nouveautes', (select coalesce(jsonb_agg(jsonb_build_object(
                      'ajoute_le', to_char(e.ajoute_le at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"+00:00"'),
                      'element', zimb.en_json(e) - 'description' - 'details' - 'medias' - 'api' - 'action')
                    order by e.ajoute_le desc), '[]')
                   from recents r join zimb.elements e on e.id = r.id where r.n <= p_par_jour),
    'journal', (select coalesce(jsonb_agg(jsonb_build_object(
                   'revision', v.revision, 'precedente', v.revision - 1,
                   'maj', to_char(v.maj at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"+00:00"'),
                   'ajouts', v.ajouts, 'modifs', v.modifs, 'suppressions', to_jsonb(v.suppressions))
                 order by v.revision desc), '[]')
                from zimb.revisions v where v.projet = p_projet and v.revision > 1)
  )
$$;

create or replace function public.zimb_etat_lire(p_projet text, p_cle text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select valeur from zimb.etat where projet = p_projet and cle = p_cle
$$;

create or replace function public.zimb_etat_ecrire(p_projet text, p_cle text, p_valeur jsonb)
returns void language sql security definer set search_path = '' as $$
  insert into zimb.etat (projet, cle, valeur, maj) values (p_projet, p_cle, p_valeur, now())
  on conflict (projet, cle) do update set valeur = excluded.valeur, maj = excluded.maj
  where zimb.etat.valeur is distinct from excluded.valeur
$$;

-- Lecture publique : recherche commune aux quatre sites, et un élément seul
create or replace function public.zimb_recherche(q text, projets text[] default null, lim int default 30)
returns setof jsonb language sql stable security definer set search_path = '' as $$
  with requete as (
    select websearch_to_tsquery('french', zimb.sans_accents(q)) as tsq, zimb.sans_accents(q) as brut
  )
  select zimb.en_json(e) - 'details' - 'medias' || jsonb_build_object('projet', e.projet)
  from zimb.elements e, requete r
  where e.supprime_le is null
    and (projets is null or e.projet = any(projets))
    and length(r.brut) >= 2
    and (e.recherche @@ r.tsq or zimb.sans_accents(e.titre) like '%' || r.brut || '%'
         or extensions.word_similarity(r.brut, zimb.sans_accents(e.titre)) > 0.45)  -- fautes de frappe
  order by (zimb.sans_accents(e.titre) like r.brut || '%') desc,
           ts_rank(e.recherche, r.tsq) + extensions.word_similarity(r.brut, zimb.sans_accents(e.titre)) desc,
           e.ajoute_le desc
  limit least(greatest(coalesce(lim, 30), 1), 100)
$$;

create or replace function public.zimb_element(p_id text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select zimb.en_json(e) || jsonb_build_object('projet', e.projet) from zimb.elements e
  where e.id = p_id and e.supprime_le is null
$$;

-- Droits : écriture et export réservés à la clé secrète (service_role), lecture à tous
revoke all on function public.zimb_publier(text, jsonb) from public, anon, authenticated;
revoke all on function public.zimb_export(text, int, int) from public, anon, authenticated;
revoke all on function public.zimb_etat_lire(text, text) from public, anon, authenticated;
revoke all on function public.zimb_etat_ecrire(text, text, jsonb) from public, anon, authenticated;
grant execute on function public.zimb_publier(text, jsonb) to service_role;
grant execute on function public.zimb_export(text, int, int) to service_role;
grant execute on function public.zimb_etat_lire(text, text) to service_role;
grant execute on function public.zimb_etat_ecrire(text, text, jsonb) to service_role;
revoke all on function public.zimb_recherche(text, text[], int) from public;
revoke all on function public.zimb_element(text) from public;
grant execute on function public.zimb_recherche(text, text[], int) to anon, authenticated, service_role;
grant execute on function public.zimb_element(text) to anon, authenticated, service_role;
