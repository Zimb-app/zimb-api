-- Relais pg_cron : lance les workflows planifiés des dépôts Zimb-app à la place du planificateur de GitHub.
--
-- Depuis le passage à l'organisation Zimb-app (29/11/2026), GitHub ne crée aucun lancement « schedule »
-- dans les dépôts de l'organisation : workflows actifs, réglages normaux, et la désactivation suivie d'une
-- réactivation n'y a rien changé. pg_cron lance donc chaque workflow par l'API GitHub (workflow_dispatch),
-- aux horaires de son fichier (UTC, comme GitHub : cron.timezone = GMT).
--
-- Jeton : jeton GitHub fin, propriétaire Zimb-app, droit « Actions » en lecture et écriture, rangé par
-- l'utilisateur dans Vault sous le nom github_dispatch_zimb. Il n'apparaît dans aucun fichier. Sans ce
-- secret, la fonction ne lance rien et le signale. À renouveler avant son expiration.
--
-- Différence avec un vrai lancement planifié : github.event_name vaut « workflow_dispatch ».
--   * zimb-cine/releve.yml : FORCER=1, le site est republié même si le programme n'a pas changé.
--   * zimb-tv/quotidien.yml : sans entrée, PAGES vaut 3 comme en planning.
--   * les autres workflows ne regardent pas l'événement.
--
-- Si le planning de GitHub se remet à marcher, les deux lanceraient chaque relevé : retirer alors les
-- tâches (select cron.unschedule('<nom>');). Les groupes de concurrence évitent deux relevés en parallèle.
--
-- Contrôle : select jobname, status, return_message, start_time from cron.job_run_details
--              join cron.job using (jobid) order by start_time desc limit 10;
--            select status_code, error_msg, created from net._http_response order by created desc limit 10;
--            (204 = lancement accepté par GitHub ; les réponses sont gardées 6 h)
-- Rejouable sans effet de bord (cron.schedule met à jour une tâche du même nom).

create extension if not exists pg_cron with schema pg_catalog;
create extension if not exists pg_net with schema extensions;

-- Lance un workflow d'un dépôt Zimb-app. Exécutée par les tâches pg_cron (rôle postgres) ;
-- ni la clé publique ni un compte connecté ne peuvent l'appeler.
create or replace function zimb.lancer_workflow(depot text, fichier text, branche text default 'main')
returns bigint
language plpgsql
set search_path = ''
as $$
declare
  jeton text;
begin
  select decrypted_secret into jeton
  from vault.decrypted_secrets
  where name = 'github_dispatch_zimb';

  if jeton is null then
    raise warning 'zimb.lancer_workflow : secret github_dispatch_zimb absent de Vault, %/% non lancé', depot, fichier;
    return null;
  end if;

  return net.http_post(
    url := format('https://api.github.com/repos/Zimb-app/%s/actions/workflows/%s/dispatches', depot, fichier),
    body := jsonb_build_object('ref', branche),
    headers := jsonb_build_object(
      'Authorization', 'Bearer ' || jeton,
      'Accept', 'application/vnd.github+json',
      'X-GitHub-Api-Version', '2022-11-28',
      'User-Agent', 'zimb-pg-cron',
      'Content-Type', 'application/json'
    ),
    timeout_milliseconds := 10000
  );
end;
$$;

revoke all on function zimb.lancer_workflow(text, text, text) from public, anon, authenticated;

-- news : worker toutes les 15 min. GDELT publie vers :02, :17, :32 et :47 ; on lance 4 min après.
-- (Le fichier worker-cron.yml dit */5 parce que GitHub décalait ses lancements ; ici l'heure est exacte.)
select cron.schedule('zimb-news-worker',   '6,21,36,51 * * * *', $$select zimb.lancer_workflow('zimb-news', 'worker-cron.yml')$$);

-- cine : séances toutes les 2 h
select cron.schedule('zimb-cine-releve',   '23 */2 * * *',       $$select zimb.lancer_workflow('zimb-cine', 'releve.yml')$$);

-- play : offres toutes les 6 h, relevé quotidien à 19:41 (même groupe de concurrence, un seul à la fois)
select cron.schedule('zimb-play-offres',   '17 */6 * * *',       $$select zimb.lancer_workflow('zimb-play', 'offres.yml')$$);
select cron.schedule('zimb-play-quotidien','41 19 * * *',        $$select zimb.lancer_workflow('zimb-play', 'quotidien.yml')$$);

-- tv : relevé quotidien à 19:17
select cron.schedule('zimb-tv-quotidien',  '17 19 * * *',        $$select zimb.lancer_workflow('zimb-tv', 'quotidien.yml')$$);

-- sauvegardes : pg_dump quotidien à 16:07
select cron.schedule('zimb-sauvegarde',    '7 16 * * *',         $$select zimb.lancer_workflow('zimb-sauvegardes', 'sauvegarde.yml')$$);
