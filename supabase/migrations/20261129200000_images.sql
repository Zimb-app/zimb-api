-- Images légères (WebP) des relevés play et cine : bucket public « images ».
--
-- Les boutiques et les cinémas publient des images lourdes (icônes PNG de 350 Ko, bannières de 900 Ko, affiches
-- de 500 Ko). Les relevés en déposent une version WebP redimensionnée dans le bucket (outils/zimb_images.py) et
-- l'élément reçoit « details.images » : {"carre": url, "portrait": url, "paysage": url}.
-- Migration purement additive : aucune table ni fonction existante n'est modifiée.
--
-- Bucket : lecture publique par adresse (/storage/v1/object/public/images/<projet>/<slug>/<nom>.webp), sans
-- listage. Aucune règle sur storage.objects : avec la clé publique, personne ne liste, n'écrit ni ne supprime ;
-- les relevés écrivent avec la clé secrète (service_role), qui passe outre les règles.
-- Ces images appartiennent aux boutiques et aux cinémas : elles ne servent que les sites zimb et l'application.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('images', 'images', true, 1048576, array['image/webp'])  -- 1 Mo au plus (une bannière fait ≈ 80 Ko)
on conflict (id) do nothing;

-- Fichiers d'un projet dans le bucket ({chemin: octets}) : ce que la purge compare au catalogue
create or replace function public.zimb_images_liste(p_prefixe text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_object_agg(o.name, coalesce((o.metadata->>'size')::bigint, 0)), '{}')
  from storage.objects o
  where o.bucket_id = 'images' and left(o.name, length(p_prefixe)) = p_prefixe
$$;

revoke all on function public.zimb_images_liste(text) from public, anon, authenticated;
grant execute on function public.zimb_images_liste(text) to service_role;
