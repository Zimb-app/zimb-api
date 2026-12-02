---
name: Zimb
description: Ce qui est nouveau et vraiment disponible en Nouvelle-Calédonie (streaming, jeux, ciné, actus)
colors:
  papier: "#FFFCF0"
  encre: "#100F0F"
  gris: "#6F6E69"
  filet: "#E6E4D9"
  fond-vignette: "#F2F0E5"
  papier-sombre: "#100F0F"
  encre-sombre: "#E6E4D9"
  gris-sombre: "#9F9D96"
  filet-sombre: "#343331"
  fond-vignette-sombre: "#1C1B1A"
  lagon-logo: "#20B2AA"
  streaming: "#5E409D"
  streaming-sombre: "#8B7EC8"
  jeux: "#A02F6F"
  jeux-sombre: "#CE5D97"
  cine: "#BC5215"
  cine-sombre: "#DA702C"
  actus: "#205EA6"
  actus-sombre: "#4385BE"
  dispo: "#536907"
  dispo-sombre: "#879A39"
  absent: "#AF3029"
  absent-sombre: "#E8705F"
  a-verifier: "#8E6B01"
  a-verifier-sombre: "#D0A215"
typography:
  logo:
    fontFamily: "Inter, sans-serif"
    fontWeight: 800
    letterSpacing: "-0.04em"
    lineHeight: 1
  display:
    fontFamily: "EB Garamond, Garamond, Georgia, serif"
    fontSize: "clamp(2.25rem, 1.4rem + 4vw, 4.5rem)"
    fontWeight: 400
    lineHeight: 0.95
    letterSpacing: "-0.02em"
  headline:
    fontFamily: "EB Garamond, Garamond, Georgia, serif"
    fontSize: "1.6rem"
    fontWeight: 400
    lineHeight: 1.05
    letterSpacing: "-0.01em"
  title:
    fontFamily: "EB Garamond, Garamond, Georgia, serif"
    fontSize: "1.125rem"
    fontWeight: 500
    lineHeight: 1.15
  body:
    fontFamily: "EB Garamond, Garamond, Georgia, serif"
    fontSize: "1.0625rem"
    fontWeight: 400
    lineHeight: 1.4
  meta:
    fontFamily: "EB Garamond, Garamond, Georgia, serif"
    fontSize: "0.9rem"
    fontWeight: 400
    lineHeight: 1.3
  label:
    fontFamily: "EB Garamond, Garamond, Georgia, serif"
    fontSize: "0.75rem"
    fontWeight: 500
    lineHeight: 1.2
    letterSpacing: "0.08em"
  chiffres:
    fontFamily: "ui-monospace, SFMono-Regular, Menlo, Consolas, monospace"
    fontSize: "0.85rem"
    fontWeight: 400
    lineHeight: 1.2
    fontFeature: "tnum"
rounded:
  aucun: "0px"
  icone-jeu: "22%"
spacing:
  filet: "1px"
  trait: "2px"
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "18px"
  xl: "28px"
  gouttiere: "16px"
  mesure: "980px"
  large: "1180px"
components:
  bouton:
    backgroundColor: "transparent"
    textColor: "{colors.encre}"
    typography: "{typography.label}"
    rounded: "{rounded.aucun}"
    padding: "10px 14px"
    height: "44px"
  bouton-survol:
    backgroundColor: "{colors.encre}"
    textColor: "{colors.papier}"
  onglet:
    backgroundColor: "transparent"
    textColor: "{colors.gris}"
    typography: "{typography.label}"
    height: "44px"
  onglet-actif:
    textColor: "{colors.encre}"
  puce-dispo:
    textColor: "{colors.dispo}"
    typography: "{typography.label}"
  puce-absent:
    textColor: "{colors.absent}"
    typography: "{typography.label}"
  puce-a-verifier:
    textColor: "{colors.a-verifier}"
    typography: "{typography.label}"
  vignette:
    backgroundColor: "{colors.fond-vignette}"
    rounded: "{rounded.aucun}"
    size: "52px"
  icone-jeu:
    backgroundColor: "{colors.fond-vignette}"
    rounded: "{rounded.icone-jeu}"
---

# Design System: Zimb

## Overview

**Creative North Star : « Le programme de la semaine »**

Zimb se lit comme le programme qu'on parcourt chaque matin : une page de papier, des rubriques en capitales, des filets d'encre qui ferment chaque rubrique, des chiffres alignés, et rien d'autre que ce qui est arrivé. La personne vient d'un coup d'œil, plusieurs fois par jour, souvent au téléphone et parfois en plein soleil : la page doit dire en trois secondes ce qui est nouveau depuis la dernière visite, puis se laisser refermer. Le système est plat, dense sans être tassé, et laisse les images des œuvres (affiches, icônes, photos) être la seule matière colorée en grand.

Une identité commune, personnalisée par type de contenu. Le papier, l'encre, la serif, les filets et la grammaire des rubriques sont les mêmes partout (hub, sites, fiches, application). Chaque catégorie y ajoute sa couleur et un seul geste qui lui est propre : l'affiche teintée du streaming, la grille d'icônes des jeux, la grille horaire du ciné, la une des actus (voir Components). Un geste propre à une catégorie ne migre jamais vers une autre.

Rejeté : le gabarit générique de catalogue (tuiles pastel, cartes arrondies à ombre, puces en pilule, police d'interface neutre), qui rendait l'application interchangeable avec n'importe quel agrégateur.

**Key Characteristics:**
- Papier Flexoki et encre presque noire, mode sombre qui inverse les deux, en suivant le système.
- EB Garamond, hébergée par zimb, pour tout le texte ; mono pour les chiffres seulement.
- Rubriques en capitales espacées, fermées par un filet d'encre de 2 px.
- Angles droits partout ; aucune ombre ; la profondeur vient des filets.
- Une couleur par catégorie, en petite surface : un trait, un surtitre, un chiffre.
- Le logo « zimb. » minuscule, à point lagon, est le seul élément en Inter.

## Colors

Une palette « papier et encre » (Flexoki), où la couleur est rare et toujours porteuse de sens : la catégorie, ou l'état de disponibilité en Nouvelle-Calédonie.

### Primary
- **Encre** (`encre`, sombre `encre-sombre`) : texte, titres, filets de rubrique, boutons. C'est la couleur d'action : un bouton est un cadre d'encre qui s'inverse au survol ou à l'appui.

### Secondary
Les couleurs de catégorie. Chacune a une paire claire et sombre, toutes deux à 4,5:1 au moins sur leur papier, pour pouvoir écrire du texte avec.
- **Violet programme** (`streaming` / `streaming-sombre`) : Streaming.
- **Magenta arcade** (`jeux` / `jeux-sombre`) : Jeux.
- **Orange projecteur** (`cine` / `cine-sombre`) : Ciné.
- **Bleu dépêche** (`actus` / `actus-sombre`) : Actus.

Ces valeurs remplacent les couleurs de `v1/index.json` (`categories[].couleur`), des tons vifs qui ne passaient pas le contraste en texte sur le papier. L'index doit porter les deux valeurs (claire et sombre) pour que le hub, les fiches et l'application lisent la même source.

### Tertiary
Les états de disponibilité en Nouvelle-Calédonie, réservés à cet usage :
- **Vert dispo** (`dispo` / `dispo-sombre`) : disponible en NC.
- **Rouge absent** (`absent` / `absent-sombre`) : absent en NC, parti d'une plateforme.
- **Ocre à vérifier** (`a-verifier` / `a-verifier-sombre`) : disponibilité non confirmée.

### Neutral
- **Papier** (`papier` / `papier-sombre`) : fond de toutes les pages et écrans, sans exception.
- **Gris note** (`gris` / `gris-sombre`) : métadonnées, surtitres, compteurs, texte secondaire (4,97:1 et 7,05:1).
- **Filet** (`filet` / `filet-sombre`) : séparateur entre deux éléments d'une liste. Jamais pour du texte.
- **Fond de vignette** (`fond-vignette` / `fond-vignette-sombre`) : place d'une image absente ou en chargement.
- **Lagon** (`lagon-logo`) : le point du logo, et rien d'autre.

### Named Rules
**La règle de la couleur qui signifie.** Une couleur vive dit une catégorie ou un état NC ; elle ne décore jamais. Pas de fond coloré pleine largeur, pas de dégradé, pas d'accent ajouté « pour l'équilibre ».

**La règle du vert réservé.** Le vert, le rouge et l'ocre ne servent qu'aux états NC. Aucune catégorie ne les porte.

**La règle de l'opacité interdite.** On n'éclaircit jamais un texte par opacité (« déjà vu », séance passée) : on passe au gris note, qui garde son contraste.

## Typography

**Display Font:** EB Garamond (repli Garamond, Georgia, serif)
**Body Font:** EB Garamond
**Label/Mono Font:** pile mono du système (`ui-monospace`, SFMono, Menlo, Consolas ; `monospace` sur Android) pour les chiffres

**Character:** une Garamond de livre, posée et lisible, qui donne à une liste de nouveautés le ton d'un programme imprimé ; le mono, sec et aligné, fait des compteurs et des horaires des données plutôt que du texte.

EB Garamond est servie par zimb (graisses 400, 500 et italique 400, sous-ensemble latin, `font-display: swap`), jamais par Google Fonts. L'application embarque les mêmes fichiers.

### Hierarchy
- **Display** (400, de 2,25 à 4,5 rem, interligne 0,95, capitales) : le nom de la page, une fois par page.
- **Headline** (400, 1,6 rem, capitales) : le titre d'une rubrique (« STREAMING », « CE SOIR AU CINÉ »).
- **Title** (500, 1,125 rem, interligne 1,15) : le titre d'une œuvre dans une liste ou une carte.
- **Body** (400, 1,0625 rem, interligne 1,4) : texte courant, résumés ; 65 à 72 caractères par ligne au plus.
- **Meta** (400 italique, 0,9 rem, gris note) : plateforme, cinéma, genre, date.
- **Label** (500, 0,75 rem, capitales, interlettrage 0,08 em) : surtitres, onglets, filtres, boutons, puces NC.
- **Chiffres** (mono, 0,85 rem, chiffres tabulaires) : compteurs, horaires, notes, numéros de sources.

### Named Rules
**La règle de la casse unique.** Onglets, filtres et boutons sont en capitales espacées (Label) sur tous les sites et à toutes les tailles d'écran.

**La règle des chiffres en mono.** Tout nombre qu'on compare (compteur, horaire, note) est en mono tabulaire ; un nombre dans une phrase reste en serif.

**La règle du plancher.** Au téléphone, aucun texte sous 12 px (12 sp dans l'application), et le corps de texte jamais sous 16 px.

## Layout

Une colonne de papier centrée. Les listes et la lecture ont une largeur de mesure (`mesure`, 980 px) ; les grilles d'affiches et d'icônes vont jusqu'à `large` (1180 px). Gouttières latérales `max(16px, env(safe-area-inset-*))`.

Rythme vertical en multiples de 4 px : 8 px entre une rubrique et sa liste, 10 à 12 px dans un élément de liste, 18 px au-dessus d'une rubrique, 28 px entre deux blocs de page. Un titre a toujours plus d'espace au-dessus qu'en dessous.

Une page commence par ce qui est nouveau. Au téléphone, le premier élément de contenu apparaît dans le premier écran : ni en-tête, ni filtres, ni barre collante ne prennent plus du quart de la hauteur (environ 210 px sur 844 px). Les filtres se replient derrière un bouton au téléphone. Seuls les onglets peuvent rester collés en haut.

Grilles : les listes passent de deux colonnes à une sous 640 px ; les affiches font 2:3, de 3 à 6 par ligne selon la largeur.

## Elevation & Depth

Aucune ombre. La profondeur vient des filets et de l'ordre de lecture. Un panneau qui s'ouvre (filtres, menu) se pose sur le papier avec un filet d'encre de 1 px, sans voile ni flou. Dans l'application, les surfaces Material gardent la couleur papier (élévation tonale désactivée) et se séparent par des filets.

### Named Rules
**La règle du papier plat.** Si quelque chose doit se détacher, on trace un filet ; on ne le soulève pas.

## Shapes

Angles droits partout : cartes, champs, boutons, vignettes, affiches, panneaux. La seule exception est l'icône d'un jeu, dont l'arrondi (`icone-jeu`, 22 %) est celui de son propre visuel. Trois traits structurent tout : le filet d'encre de 2 px qui ferme une rubrique, le filet d'encre de 1 px sous un surtitre, et le filet clair de 1 px entre deux éléments d'une liste. Le « trait » de catégorie est un rectangle de 18 × 3 px posé avant le titre de rubrique.

## Components

### Buttons
- **Shape :** cadre d'encre de 1 px, angles droits (0 px), hauteur 44 px au moins.
- **Primaire :** texte Label en encre sur papier ; au survol ou à l'appui, fond encre et texte papier.
- **Lien d'action :** Label souligné d'un filet clair, qui passe à l'encre au survol (« Tout voir », « Voir les 12 autres »).
- **Focus :** contour pointillé d'encre de 1 px, décalé de 2 px, sur tout élément actif.

### Chips
- **Puce NC :** un seul libellé par état, en Label couleur d'état, sans fond ni cadre : « DISPO NC », « ABSENT NC », « À VÉRIFIER ». Précédée d'un carré plein de 6 px de la même couleur quand elle est seule sur sa ligne.
- **Filtre :** Label, souligné d'un filet de 2 px d'encre quand il est actif ; le nombre d'éléments suit en mono gris.

### Cards / Containers
- **Élément de liste :** vignette 52 × 52 px (affiche : 52 × 78 px) à gauche, puis Title, Meta, et une ligne Label (puce NC, plateforme). Filet clair au-dessus de chaque élément. Pas de cadre, pas de fond.
- **Déjà vu :** même élément, titre et vignette inchangés, Meta et Label en gris note ; séparé des nouveautés par un filet clair pointillé et le Label « DÉJÀ VU CETTE SEMAINE ».

### Inputs / Fields
- **Recherche :** champ sans fond, souligné d'un filet d'encre de 1 px, texte Body, indication en gris note italique. Focus : le filet passe à 2 px.
- **Sélecteur :** même soulignement, Label en capitales, flèche en mono.

### Navigation
- **Sites :** un bandeau de surtitre commun (« NOUVELLE-CALÉDONIE » à gauche, liens vers le hub et les quatre catégories à droite), filet d'encre de 1 px dessous. Le site courant est en encre, les autres en gris.
- **Application :** barre de navigation Material en bas (Accueil, Rechercher, Favoris, Plus), sur papier, filet d'encre de 1 px au-dessus, indicateur actif remplacé par le libellé en encre et un trait de 2 px.
- **Barre d'état :** fine ligne fixe en bas des sites (synchronisation, nombre de titres), 32 px au plus au téléphone, filet d'encre de 2 px au-dessus.

### Rubrique (composant signature commun)
Le motif répété sur toutes les surfaces : trait de catégorie (18 × 3 px), titre en Headline capitales, compteur de nouveautés en mono gris (« 12 nouveaux »), lien d'action à droite, liste, puis filet d'encre de 2 px qui ferme la rubrique.

### Personnalités par type de contenu
- **Streaming : l'affiche teintée.** Les affiches sont recouvertes d'un voile de la couleur de leur plateforme en mode produit (opacité 35 %), qui s'efface au survol ou dans la fiche.
- **Jeux : la grille d'icônes.** Les jeux s'affichent en icônes carrées arrondies (22 %) en grille dense ; la phase (sortie, accès anticipé, mise à jour) est un Label magenta.
- **Ciné : la grille horaire.** Les séances s'alignent en colonnes de mono, une colonne par cinéma ; la prochaine séance est en encre, les passées en gris note.
- **Actus : la une.** L'histoire du moment a un titre en Headline casse normale, le reste en Title ; les sources sont des renvois mono [1] (cible tactile de 24 px au moins) ; une évolution se signale par un filet bleu de 2 px à gauche et un texte en italique. L'habillage « journal » (gothique, papier vieilli) reste une option qu'on active, jamais le défaut, et suit le mode sombre.

### Logo
« zimb. » en minuscules, Inter 800, interlettrage −4 %, point en lagon. Il ne se recompose jamais dans une autre police, ne passe jamais en capitales et ne porte aucune couleur de catégorie.

## Do's and Don'ts

### Do:
- **Do** commencer chaque page et l'accueil de l'application par ce qui est nouveau depuis la dernière visite, dans le premier écran du téléphone.
- **Do** fermer chaque rubrique par un filet d'encre de 2 px et ouvrir son titre par le trait de catégorie de 18 × 3 px.
- **Do** lire les couleurs de catégorie, claires et sombres, dans `v1/index.json`, et nulle part en dur.
- **Do** garder 44 × 44 px au moins pour tout élément tactile au téléphone (48 dp dans l'application), renvois de sources compris.
- **Do** suivre le mode sombre du système sur tous les sites, fiches et habillages.
- **Do** citer la source de chaque donnée (TMDB, IGDB, presse) au pied de chaque catalogue et fiche.

### Don't:
- **Don't** arrondir un angle, sauf l'icône d'un jeu.
- **Don't** poser une ombre, un flou, un dégradé ou un fond coloré pleine largeur.
- **Don't** utiliser Inter, une police d'interface ou Google Fonts ailleurs que pour le logo.
- **Don't** éclaircir un texte par opacité ; passer au gris note.
- **Don't** donner à une catégorie le vert, le rouge ou l'ocre des états NC.
- **Don't** reprendre le geste d'une catégorie (affiche teintée, grille horaire, une, grille d'icônes) dans une autre.
- **Don't** laisser une barre collante, des filtres ou un en-tête occuper plus du quart de l'écran du téléphone.
