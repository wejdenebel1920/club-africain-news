# Documentation Technique & Fonctionnelle — Club Africain News

Ce document décrit l'architecture complète, les flux de données, les scripts PowerShell, les endpoints HTTP, la structure des données et les procédures d'exploitation du portail **Club Africain News**.

---

## 1. Vue d'ensemble & Principe de fonctionnement

Le projet repose sur une architecture **hybride statique + serveur local PowerShell** sans dépendance externe (aucun Node.js, Python ou base de données requis) :

1. **En local (`http://localhost:8088`)** : `scripts/server.ps1` sert les fichiers statiques de `public/` et expose une API JSON (`/api/public/*` et `/api/admin/*`) pilotant la collecte RSS, la synchronisation Bzzoiro et la Console Rédaction (`/admin`).
2. **En hébergement statique (GitHub Pages / Cloudflare Pages / Netlify)** : seul le dossier `public/` est publié. Chaque page tente d'abord `/api/public/*` (actif en local), se rabat sur `fetch("data/*.json")` (actif sur GitHub Pages), puis sur la variable globale `window.__CA_*_DATA__` chargée via `<script src="data/*.js">` (actif même en ouverture directe `file://`).
3. **Bilinguisme intégral (FR / عربي)** : toutes les pages publiques et la console admin gèrent dynamiquement `lang="fr" / dir="ltr"` et `lang="ar" / dir="rtl"` avec mémorisation dans `localStorage` (`ca_ui_lang`).

---

## 2. Arborescence détaillée

| Chemin | Rôle |
| --- | --- |
| `config/site.json` | Configuration éditoriale : titres FR/AR, Flash Info, bannière Prochain Match, seuils d'auto-modération, hash SHA-256 du mot de passe admin |
| `config/sources.json` | Liste des flux (`feeds`), référentiel des sources (`sources`) et poids du barème (`scoringFormula`) |
| `config/secrets.example.json` | Modèle pour `config/secrets.json` (gitignoré) contenant `bzzoiroApiKey` |
| `data/news.json` / `news.js` | Articles collectés et scorés par `scripts/collect.ps1` |
| `data/cms.json` | Articles rédactionnels manuels (`manualArticles`), surcharges (`overrides`) et suppressions (`deletedIds`) |
| `data/matches.json` / `matches.js` | Base Matchcenter : live, forme, classements, leaders, effectif, calendrier à venir/prédictions et archives des matchs |
| `data/songs.json` / `songs.js` | Bibliothèque des chansons et paroles du Club Africain |
| `data/tifos.json` / `tifos.js` | Bibliothèque des tifos et histoires de la Curva Nord |
| `data/sessions.json` | Jetons de session admin actifs (gitignoré) |
| `public/assets/tifos/` | Photos locales des tifos vérifiées et hébergées dans le dépôt |
| `public/data/` | Copies synchronisées (`news.*`, `matches.*`, `songs.*`, `tifos.*`) pour le site statique |
| `scripts/collect.ps1` | Collecteur RSS/Atom + filtrage Football Club Africain + scoring + corroboration |
| `scripts/collect_stats.ps1` | Connecteur Bzzoiro Sports Data API v2 pour alimenter `data/matches.json` |
| `scripts/cms_helper.ps1` | Fonctions partagées : lecture/écriture UTF-8 sans BOM, fusion CMS, génération des bundles `.json`/`.js`, `Build-PublicPayload`, `Build-AdminPayload` |
| `scripts/server.ps1` | Serveur `HttpListener` (port par défaut `8088`), routage des pages et API REST |
| `start.bat` | Script de démarrage rapide Windows (collecte RSS + collecte stats + ouverture navigateur + serveur) |

---

## 3. Agrégation des Actualités (`scripts/collect.ps1`)

### 3.1 Sources & Flux gratuits (`config/sources.json`)
- **YouTube Atom** : chaîne officielle `@ClubAfricainOfficielle` (`filterRequired: false`).
- **RSS directs** : Mosaïque FM (FR & AR), Kawarji (FR), Diwan FM (AR) (`filterRequired: true`).
- **Google News RSS** : requêtes FR et AR ciblant le Club Africain (`filterRequired: true`), avec résolution automatique du média d'origine (`La Presse`, `Le Quotidien`, `Foot24`, `Tunisie Numérique`, `beIN Sports`, `CAFOnline`, `Winwin/Kooora`, etc.).

### 3.2 Filtrage Football & Scoring
- **`Is-ClubAfricainFootball`** : conserve les articles mentionnant le Club Africain (`club africain`, `clubistes`, `bab jedid`, `النادي الإفريقي`, etc.) tout en excluant les autres sections omnisports (basket, handball, volley, natation) et les articles génériques hors sujet.
- **Formule de score de base** :
  $$\text{baseScore} = 0{,}30\,F + 0{,}25\,R + 0{,}20\,C + 0{,}15\,D + 0{,}10\,B$$
- **Ajustements dynamiques** :
  - **Corroboration** (`+4` par source distincte partageant au moins 2 mots-clés dans une fenêtre de 72h, plafonné à `+12`).
  - **Fraîcheur** (`+4` à `<= 6h`, `0` à `<= 24h`, `-4` à `<= 48h`, `-8` à `<= 96h`, `-12` au-delà).
  - **Pénalité rumeur** (`-12` si mots spéculatifs détectés sans corroboration sur une source non officielle).
- **Statut de vérification** : `official`, `verified`, `press` ou `rumor`.
- Conservation des **120** articles les plus récents/pertinents, fusionnés avec `data/cms.json` et exportés vers `public/data/news.json` et `public/data/news.js` via `Sync-PublicJsBundle`.

---

## 4. CA Stats — Matchcenter & API Bzzoiro v2 (`scripts/collect_stats.ps1`)

### 4.1 Authentification & Résolution de clé
`collect_stats.ps1` envoie l'en-tête `Authorization: Token <API_KEY>` vers `https://sports.bzzoiro.com/api/v2/` et résout la clé dans cet ordre :
1. Paramètre CLI `-ApiKey`
2. Variable d'environnement `BZZOIRO_API_KEY` (utilisée en CI GitHub Actions)
3. Fichier local `config/secrets.json` (`bzzoiroApiKey`)

Si aucune clé n'est configurée, le script s'arrête proprement (`exit 0`) avec un avertissement afin de ne pas bloquer le démarrage local ni la CI.

### 4.2 Données collectées (Club Africain `team_id = 1899`)
- **Ligues** : `/api/v2/leagues/` — résolution des compétitions (`47` → *Ligue 1 tunisienne*, `29` → *Ligue des champions de la CAF*, `48` → *Coupe de Tunisie*).
- **En direct** : `/api/v2/events/live/?team_id=1899`.
- **Forme (10 derniers matchs)** : `/api/v2/teams/1899/form/?last=10` (bilan global, domicile, extérieur, moyennes de possession, xG, tirs, passes).
- **Classements** : `/api/v2/leagues/47/standings/` (Ligue 1) et `/api/v2/leagues/29/standings/` (CAF CL avec détection automatique du groupe du Club Africain).
- **Leaders & Effectif** : `/api/v2/leagues/47/top/{scorers,assists,yellowcards}/` et `/api/v2/teams/1899/squad/`.
- **Calendrier & Archives** : `/api/v2/events/?team_id=1899&date_from=2025-07-01&limit=100` :
  - Matchs à venir (`notstarted` et reports récents) : prédictions IA via `/events/{id}/prediction/` et nom du stade via `/venues/{id}/`.
  - Matchs terminés / en cours : vérification des modules disponibles via `/events/{id}/availability/`, puis récupération des statistiques collectives (`/stats/`), incidents (`/incidents/`), compositions (`/lineups/`) et performances individuelles (`/player-stats/`).
- **Cache incrémental & Préservation des archives manuelles** :
  - Les matchs déjà archivés avec `bzzoiro_synced = true` et score inchangé ne sont pas re-téléchargés (sauf avec `-ForceRefresh`).
  - Les fiches enrichies manuellement possédant leurs propres sources sont conservées et complétées.
- **Sortie compacte** : écriture compressée dans `data/matches.json`, puis synchronisation vers `data/matches.js`, `public/data/matches.json` et `public/data/matches.js` via `Sync-MatchesBundle`.

---

## 5. Bibliothèques Culturelles : Chansons & Tifos

Les deux rubriques sont accessibles directement depuis le bandeau de navigation principal (`<div class="container header-inner">`) sur toutes les pages du site ainsi que dans le tiroir mobile et le pied de page.

### 5.1 Chansons & Paroles (`chansons.html`, `chansons.js`, `data/songs.json`)
- Couverture actuelle : **1998–2026** (15 chants et albums).
- Champs par entrée : `id`, `title`, `titleAr`, `group`, `groupCode`, `creator`, `album`, `date`, `year`, `lang`, `theme`, `lyrics`, `story`, `audioUrl`.
- Fonctions UI : puces de filtre rapide par groupe ultras (`AW95`, `LC03`, `NV07`, `DC07`, `CN`), filtre par année, recherche plein texte, tri chronologique ou par groupe, modale complète avec détection RTL/LTR des paroles et bouton de copie.

### 5.2 Tifos & Histoires (`tifos.html`, `tifos.js`, `data/tifos.json`)
- Couverture actuelle : **1995–2026** (18 fiches dont 15 photos vérifiées stockées dans `public/assets/tifos/`).
- Champs par entrée : `id`, `title`, `titleAr`, `group`, `groupCode`, `creator`, `date`, `year`, `match`, `competition`, `stadium`, `bannerText`, `story`, `imageUrl`, `sourceUrl`.
- Fonctions UI : puces par groupe ultras, filtre par année, recherche multi-champs, affichage `4/3` sur carte, modale plein format (`object-fit: contain`) et carte d'archive stylisée Curva Nord lorsqu'aucune photo spécifique n'est définie (ou en cas d'erreur de chargement).

---

## 6. API HTTP du Serveur Local (`scripts/server.ps1`)

### 6.1 Routes publiques (`GET`)
| Route | Description |
| --- | --- |
| `/` | Page d'accueil Actualités (`public/index.html`) |
| `/stats` | Matchcenter CA Stats (`public/stats.html`) |
| `/chansons` | Bibliothèque des Chansons & Paroles (`public/chansons.html`) |
| `/tifos` | Bibliothèque des Tifos & Histoires (`public/tifos.html`) |
| `/admin` | Console Rédaction (`public/admin.html`) |
| `/api/public/news` (ou `/api/news`) | Payload public fusionné des actualités publiées + config site |
| `/api/public/matches` | Contenu de `data/matches.json` |
| `/api/public/songs` | Contenu de `data/songs.json` |
| `/api/public/tifos` | Contenu de `data/tifos.json` |

### 6.2 Authentification & Routes Admin (`/api/admin/*`)
Toutes les routes `/api/admin/*` (hors `login`, `logout`, `me`) exigent l'en-tête `X-Admin-Token: <token>` ou `Authorization: Bearer <token>` validé contre `data/sessions.json`.

| Méthode & Route | Action |
| --- | --- |
| `POST /api/admin/login` | Vérifie le mot de passe (SHA-256 contre `site.json`) et émet un jeton |
| `POST /api/admin/logout` | Révoque le jeton actif |
| `GET /api/admin/me` | Vérifie la validité du jeton |
| `GET /api/admin/state` | Renvoie `Build-AdminPayload` (KPIs, `statsSync`, flux, sources, articles, chansons, tifos, config site) |
| `POST /api/admin/collect` | Exécute `scripts/collect.ps1` et renvoie l'état mis à jour + `collectLog` |
| `POST /api/admin/collect-stats` | Exécute `scripts/collect_stats.ps1` et renvoie l'état mis à jour + `collectStatsLog` |
| `POST /api/admin/articles` | Crée un article rédactionnel manuel dans `data/cms.json` |
| `POST /api/admin/articles/bulk` | Actions groupées (`hide_rumors`, `publish_verified`, `publish_all`, `unfeature_all`) |
| `PUT / DELETE /api/admin/articles/{id}` | Modifie (statut, Une, texte) ou supprime un article |
| `POST / PUT / DELETE /api/admin/songs[/{id}]` | Ajoute, modifie ou supprime une chanson et synchronise `public/data/songs.*` |
| `POST / PUT / DELETE /api/admin/tifos[/{id}]` | Ajoute, modifie ou supprime un tifo et synchronise `public/data/tifos.*` |
| `PUT /api/admin/site` | Met à jour les bandeaux, titres, seuils de modération et mot de passe admin |
| `PUT /api/admin/sources/{id}` | Met à jour les critères `F/R/C/D/B` d'une source et recalcule son `baseScore` |
| `POST / PUT / DELETE /api/admin/feeds[/{id}]` | Gère les flux RSS/Atom dans `config/sources.json` |

---

## 7. Sécurité & Déploiement

- **Secrets exclus de Git** (`.gitignore`) : `data/sessions.json`, `config/secrets.json`, `.env`.
- **Échappement XSS** : toutes les chaînes injectées dans le DOM côté client passent par `esc()` / `escapeHtml()`.
- **Workflow GitHub Actions (`.github/workflows/deploy.yml`)** :
  - Exécute les collecteurs en PowerShell (`pwsh`) sur `ubuntu-latest`, commit les mises à jour de données avec `[skip ci]` et publie `./public` sur GitHub Pages (`actions/upload-pages-artifact@v3` + `actions/deploy-pages@v4`).
  - *Note sur le push du workflow* : un jeton OAuth GitHub sans le scope `workflow` ne peut pas pousser de modifications dans `.github/workflows/`. Toute modification du fichier `.github/workflows/deploy.yml` doit être poussée avec un jeton disposant du scope `workflow` ou éditée directement via l'interface web GitHub.
