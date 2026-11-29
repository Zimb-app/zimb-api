# api.zimb.app : l'index commun des projets zimb

Point d'entrée unique pour l'application Zimb et pour quiconque veut lire les données :

**https://api.zimb.app/v1/index.json**

| Catégorie | Projet | Index du projet | Catalogue |
|---|---|---|---|
| Streaming | tv.zimb.app | [`/api/v1/index.json`](https://tv.zimb.app/api/v1/index.json) | [`catalogue.json`](https://tv.zimb.app/api/v1/catalogue.json) |
| Jeux | play.zimb.app | [`/api/v1/index.json`](https://play.zimb.app/api/v1/index.json) | [`catalogue.json`](https://play.zimb.app/api/v1/catalogue.json) |
| Ciné | cine.zimb.app | [`/api/v1/index.json`](https://cine.zimb.app/api/v1/index.json) | [`catalogue.json`](https://cine.zimb.app/api/v1/catalogue.json), [`seances.json`](https://cine.zimb.app/api/v1/seances.json) |
| Actus | news.zimb.app | [`/api/v1/index.json`](https://news.zimb.app/api/v1/index.json) | fonction Supabase `api_v1_catalogue` (données vivantes) |

Tout est servi en JSON, en UTF-8, avec `Access-Control-Allow-Origin: *`.

## `v1/index.json`

Liste des **catégories**. Pour chacune : `id`, `nom`, `accroche`, `site`, `index`, `catalogue` (URL complète, prête à
charger), `types`, `couleur` (accent : dégradés et décor), `couleur_encre` (textes et boutons pleins, contraste ≥ 4,5:1 sur blanc), `couleur_douce` (fonds de puces et d'icônes), `icone` (nom Material Symbols), `frequence`,
`facettes` (filtres proposés) et `tris`. La clé `couleurs` donne la base commune (fond, surface, encre…) et les couleurs du badge de disponibilité NC. Une facette désigne le champ qu'elle filtre (`champ`, chemin pointé,
`[]` pour parcourir une liste) et, si besoin, les libellés de ses valeurs (`valeurs`).

L'application n'a donc rien de câblé par catégorie : ajouter une catégorie, c'est ajouter une entrée ici.

## Le contrat commun : `catalogue.json`

Schéma : [`v1/element.schema.json`](v1/element.schema.json).

```json
{ "version": 1, "projet": "play", "maj": "2026-11-29T01:40+00:00",
  "elements": [ {
    "id": "play:com.exemple", "type": "jeu",
    "titre": "…", "sous_titre": "Éditeur · Genre", "description": "…",
    "image": "https://…", "url": "https://…",
    "etiquettes": ["Accès anticipé", "Roguelite"],
    "dispo_nc": true, "date": "2026-11-09", "note": 6.8,
    "details": { … propre au projet … }
  } ] }
```

| Champ | Sens |
|---|---|
| `id` | Stable, préfixé par le projet (`tv:`, `play:`, `cine:`, `news:`). Sert de clé pour les favoris. |
| `type` | `film`, `serie`, `jeu`, `histoire` (libellés dans `index.json` › `types`). |
| `titre`, `sous_titre`, `description` | Texte brut, prêt à afficher. |
| `image` | Affiche, icône ou vignette ; `null` possible (l'application affiche alors l'initiale sur la couleur de la catégorie). |
| `url` | Où agir : plateforme, Play Store, réservation, article source. |
| `etiquettes` | Libellés courts, du plus important au moins important. |
| `dispo_nc` | `true` vérifié disponible en NC, `false` vérifié absent, `null` non vérifié ou sans objet. |
| `date` | Date de référence pour trier (ajout, sortie, prochaine séance, dernière mise à jour). |
| `note` | Sur 10, ou `null`. |
| `details` | Champs propres au projet (voir l'`index.json` de chaque projet). |

Règle de version : au sein de `v1`, des champs peuvent **s'ajouter**, jamais disparaître ni changer de sens.
Un changement incompatible donnera `v2`, publié à côté de `v1`.

## `details` par projet

- **tv** : `tmdb_id`, `titre_original`, `langue_originale`, `fond`, `date_sortie`, `votes_tmdb`, `popularite`, `genres`,
  `plateformes` (`nom`, `regions`, `logo`), `listes`, `date_ajout`, `ajout_sur`, `motif_ajout`, `date_avenir`, `recence`,
  `rang_incontournable`, `lien_tmdb`, `netflix` (`id`, `verifie_nc`, `disponible_nc`, `date_verification`).
- **play** : `paquet`, `phase`, `a_venir`, `preuves_test`, `editeur`, `genre`, `styles`, `installations(_n)`,
  `note_play`, `votes`, `prix`, `devise`, `achats_integres`, `age`, `maj_play`, `captures`, `banniere`,
  `description_complete`, `igdb`, `vu_le`, `dispo_nc_depuis`.
- **cine** : `film`, `duree_min`, `age`, `genres`, `affiche`, `reserver` (`cc`, `or`), `bande_annonce`, `nb_seances`,
  `prochaines_seances` (`cinema`, `debut`, `version`, `options`). Toutes les séances : `seances.json`.
- **news** : `categorie`, `premiere_vue`, `derniere_vue`, `maj`, `nb_sources`, `nb_articles`, `nb_versions`, `tags`,
  `sources` (`url`, `title`, `domain`, `at`).
