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
charger), `types`, `couleur` (couleur de la catégorie, voir `DESIGN.md`), `couleur_encre` (la même, pour du texte : contraste ≥ 4,5:1 sur le papier), `couleur_sombre` (sa variante du mode sombre, ≥ 4,5:1 sur le papier sombre), `couleur_douce` (teinte claire, rare : le design est plat), `icone` (nom Material Symbols), `frequence`,
`facettes` (filtres proposés) et `tris`. La clé `couleurs` donne la base commune (fond, surface, encre, filet…), les couleurs des états de disponibilité NC, leur variante `sombre`, et l'adresse de la feuille de style commune `design` (voir `DESIGN.md`). Une facette désigne le champ qu'elle filtre (`champ`, chemin pointé,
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
| `page`, `api` | La fiche de l'élément sur son site (`https://<site>/f/<slug>/`) et son endpoint seul (`https://<site>/api/v1/elements/<slug>.json`). Ciné, streaming et jeux ; leur entrée dans `index.json` donne aussi les modèles `fiche` et `element`, où `<slug>` est l'id sans son préfixe, chaque suite de caractères hors `A-Za-z0-9._-` remplacée par `-` (`tv:tv-1396` → `tv-1396`). |
| `action`, `medias` | Le libellé du bouton vers `url`, et les vidéos (`{type: "youtube", id, titre, langue}`). |

Règle de version : au sein de `v1`, des champs peuvent **s'ajouter**, jamais disparaître ni changer de sens.
Un changement incompatible donnera `v2`, publié à côté de `v1`.

## Sources et conditions

Chaque catégorie de `v1/index.json` a une entrée `attribution` : `texte`, et parfois `logo` et `lien`.
Quand `obligatoire` vaut `true`, une application qui affiche ces données doit afficher cette mention.

- **TMDB** (streaming) : le logo et la phrase d'attribution sont exigés par les conditions de l'API TMDB.
  L'usage doit rester non commercial : pas de publicité ni de revenus, sinon il faut une licence TMDB.
  Les données ne peuvent pas être gardées en cache plus de 6 mois.
- **IGDB** (jeux) : la source doit être citée, avec un lien vers igdb.com.
- **Boutiques, cinémas et journaux** : leurs noms, images et textes appartiennent à leurs propriétaires.
  L'API sert les sites zimb et l'application Zimb. Elle n'est pas une base de données à réutiliser.
  Cela vaut aussi pour les versions légères de leurs images (`details.images`, bucket `images`).

## Synchronisation

L'application ne télécharge que ce qui a changé. Chaque catégorie indique son mode dans `index.json` ›
`categories[].synchronisation`.

### Mode « manifeste » (tv, play, cine : fichiers statiques)

Chaque projet publie dans `api/v1/` :

| Fichier | Contenu | Taille typique |
|---|---|---|
| `manifeste.json` | `revision` actuelle, `rattrapable_depuis`, liste `journal` des dernières révisions (`revision`, `maj`, nombre d'ajouts, de modifs et de suppressions, `octets`, `url`) | 0,3 à 5 Ko |
| `journal/<n>.json` | Passage de la révision `n-1` à `n` : `ajouts` et `modifs` (éléments complets), `suppressions` (id) | quelques Ko |
| `catalogue.json` | Le catalogue complet, avec son `revision` | 75 à 700 Ko |
| `empreintes.json` | `{id: empreinte}` de chaque élément, pour contrôler un cache local | 10 Ko |

Algorithme de l'application, pour une catégorie dont elle a la révision `r` en cache :

1. Lire `manifeste.json` (requête minuscule, à chaque ouverture ou en tâche de fond).
2. `r == revision` : rien à faire.
3. `r >= rattrapable_depuis` : télécharger les journaux `r+1` … `revision` (dans l'ordre), et pour chacun
   ajouter/remplacer les `ajouts` et `modifs` par `id`, retirer les `suppressions`.
4. Sinon (premier lancement, ou plus de 30 jours de retard) : télécharger `catalogue.json` et repartir de sa `revision`.

Les **nouveautés** d'une catégorie depuis la dernière visite sont exactement les `ajouts` appliqués.

Plus simple pour un affichage « quoi de neuf » : `nouveautes.json` (adresse dans `categories[].nouveautes`)
liste les arrivées des 7 derniers jours, au plus 10 par jour, avec leur date `ajoute_le` et une version courte
de l'élément (`id`, `type`, `titre`, `sous_titre`, `image`, `url`, `etiquettes`, `dispo_nc`, `date`, `note`).
Filtrer sur `ajoute_le > dernière visite` suffit. Pour news, `nouveautes` pointe vers `api_v1_changements`.

Une révision n'est créée que si un élément a réellement changé. Les champs listés dans `volatils`
(popularité, nombre de votes ou d'installations) ne déclenchent pas de révision à eux seuls : leur valeur est
rafraîchie la prochaine fois que l'élément change pour une autre raison. Les journaux sont gardés 30 jours
(400 révisions au plus). Le code commun est dans [`outils/manifeste.py`](outils/manifeste.py), copié dans chaque projet.

### Mode « curseur » (news : données vivantes Supabase)

`GET …/rpc/api_v1_changements?depuis=<date>&apres_id=<id>&lim=100&apikey=<clé publique>` renvoie
`{ version, projet, maj, elements[], curseur: {depuis, apres_id}, suite }` : les histoires nouvelles ou modifiées
après le curseur, dans la forme commune. Sans curseur : les dernières 48 heures. Tant que `suite` vaut `true`,
rappeler avec le `curseur` renvoyé. Pas de suppressions : l'application oublie les histoires dont
`details.derniere_vue` a plus de 7 jours.

## `details` par projet

- **tv** : `tmdb_id`, `titre_original`, `langue_originale`, `fond`, `date_sortie`, `votes_tmdb`, `popularite`, `genres`,
  `plateformes` (`nom`, `regions`, `logo`), `listes`, `date_ajout`, `ajout_sur`, `motif_ajout`, `date_avenir`, `recence`,
  `rang_incontournable`, `lien_tmdb`, `netflix` (`id`, `verifie_nc`, `disponible_nc`, `date_verification`).
  `recence` d'une série : `date` (première diffusion), `nb_saisons`, `saison` et `episode` du dernier épisode sorti
  et sa date `dernier_episode`, `saisons` (`numero`, `date` du premier épisode, `episodes` ; épisodes spéciaux exclus)
  et `prochain` (`date`, `saison`, `episode`, ou `null`). Sortie récente, comme sur tv.zimb.app : série lancée depuis
  moins d'un an, ou saison 2 et plus dont un épisode est sorti depuis moins de 60 jours.
- **play** : `paquet`, `phase`, `a_venir`, `preuves_test`, `editeur`, `genre`, `styles`, `installations(_n)`,
  `note_play`, `votes`, `prix`, `devise`, `achats_integres`, `age`, `maj_play`, `captures`, `banniere`,
  `description_complete`, `igdb`, `vu_le`, `dispo_nc_depuis`, `images` (`carre`, `paysage`).
- **cine** : `film`, `duree_min`, `age`, `genres`, `affiche`, `reserver` (`cc`, `or`), `bande_annonce`, `nb_seances`,
  `prochaines_seances` (`cinema`, `debut`, `version`, `options`), `images` (`portrait`). Toutes les séances : `seances.json`.

### `details.images` : images légères (play, cine)

Les boutiques et les cinémas publient des images lourdes (icône du Play Store 512 px ≈ 350 Ko, bannière ≈ 900 Ko,
affiche Cinécity ≈ 500 Ko). Les relevés en déposent une version WebP dans le bucket public `images` de la base
zimb (Supabase Storage) et l'élément les donne dans `details.images` :

| Clé | Format | play | cine |
|---|---|---|---|
| `carre` | 480 × 480 | icône (Android) ; première capture, sinon l'image du jeu, recadrée (PC) | — |
| `portrait` | 600 px de large | — | affiche |
| `paysage` | 1024 px de large | bannière (Android) | — |

- Chaque clé est facultative : quand elle manque, garder `image` et les images d'origine de `details`.
- Adresse : `https://tsjehdeifdpdzyzzdhup.supabase.co/storage/v1/object/public/images/<projet>/<slug>/<nom>.webp?v=<empreinte>`.
  `?v=` change seulement quand l'image change : l'adresse peut servir de clé de cache, sans retéléchargement.
- Une image n'est envoyée que si elle a changé, et retirée du bucket quand l'élément quitte le catalogue.
- Lecture par adresse seulement (pas de listage) ; écriture réservée aux relevés (clé secrète).
  Code commun : [`outils/zimb_images.py`](outils/zimb_images.py) ; bucket : [`supabase/migrations/20261129200000_images.sql`](supabase/migrations/20261129200000_images.sql).
- Hors bucket : les affiches TMDB (streaming) restent sur le CDN de TMDB, les captures restent aux sources.
- **news** : `categorie`, `premiere_vue`, `derniere_vue`, `maj`, `nb_sources`, `nb_articles`, `nb_versions`, `tags`,
  `sources` (`url`, `title`, `domain`, `at`), `evolutions` (les 10 dernières, la plus récente d'abord : `texte`, `le`).
  Dans `a_la_une` seulement : `rang`, `score`, `nb_sources_fenetre` et `nb_articles_fenetre` (médias et articles des
  `heures` dernières heures).
  - `a_la_une` (catégorie news de l'index) : « En ce moment », les histoires classées selon le nombre de médias
    différents qui en ont parlé ces 3 dernières heures, les plus récents comptant davantage
    (`{ version, projet, maj, heures, elements[] }`, éléments dans la forme commune, par rang).
  - `sujets_de_la_semaine` : `[{ tag, n_threads, n_days, last_seen, categories }]`, les sujets portés par au moins
    deux histoires sur 7 jours ; `tag` est une valeur de la facette `sujet` (`details.tags`).
