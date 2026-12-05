# Club Africain News — Portail Football, Matchs, Historique & Curva Nord (FR / عربي)

Portail web complet et bilingue (**Français / Arabe**, LTR/RTL) dédié au **Club Africain** : agrégateur d'actualités football 100 % sources gratuites avec lecteur intégré, centre de matchs & statistiques (**Matchs** via FlashSport, ESPN & Bzzoiro Sports Data API v2), page **Historique** (1920–2026, palmarès, joueurs et entraîneurs), bibliothèque fusionnée **Tifos & Chansons**, console d'administration locale (`/admin`) et déploiement statique autonome (PWA) sur **GitHub Pages**.

> 📘 **Documentation technique complète** : consultez [docs/DOCUMENTATION.md](docs/DOCUMENTATION.md) pour le guide détaillé de l'architecture, des API, des scripts PowerShell et de la sécurité.

---

## Fonctionnalités principales

- **Portail Actualités (`index.html` / `/`)** :
  - Collecte gratuite toutes les 30 minutes via flux RSS/Atom (`YouTube @ClubAfricainOfficielle`, `Mosaïque FM` FR/AR, `Kawarji`, `Diwan FM`, `Google News RSS` FR/AR) orchestrée par `scripts/collect.ps1` (avec extraction du texte complet sur les flux directs et cache de résilience).
  - **Carrousel « À la Une »** pour les actualités récentes et épinglées (défilement automatique, navigation clavier/tactile, points de pagination).
  - **Lecture intégrée dans le site** pour l'ensemble des articles via modale dédiée (avec bouton vers la source originale) et filtrage par rubriques (`CAF CL`, `Ligue 1 & Coupes`, `Effectif & Infirmerie`, `Mercato`).
  - Bandeau **Officiel & Vidéos — CA TV** et grille **Canaux Officiels & Statistiques** (`official-band.js`) affichés en bas de chaque page publique.
- **Matchs — Matchs & Archives (`stats.html` / `/stats`)** :
  - Collecte quotidienne automatisée tous les soirs à **19h00 `Africa/Tunis`** via `.github/workflows/daily-matches.yml` et `scripts/sync_matches_daily.ps1` (détection des nouveaux matchs terminés, récupération des statistiques collectives, événements, compositions et notes des joueurs via FlashSport, ESPN, Bzzoiro API v2 et recoupement SofaScore/Flashscore, classement dans la bonne compétition et date sans doublons).
  - Match en direct, prochains matchs avec probabilités IA (`1 / X / 2`, `xG`), archives détaillées, classements **Ligue 1** & **CAF Champions League**, forme sur 10 matchs, leaders, staff technique et effectif avec **photos de profil rondes**.
- **Tifos & Chansons (`tifos-chansons.html` / `/tifos-chansons`)** :
  - Rubrique fusionnée regroupant les **Tifos & Histoires** (1995–2026, photos vérifiées dans `public/assets/tifos/`) et les **Chansons & Paroles** (1998–2026), avec onglets (`Tout`, `Tifos & Histoires`, `Chansons & Paroles`), filtres unifiés par groupe ultras (`AW95`, `LC03`, `NV07`, `DC07`, `CN`), date et recherche, et redirection automatique depuis `/chansons` et `/tifos`.
- **Historique (`historique.html` / `/historique`)** :
  - Mémoire du Club Africain depuis le **4 octobre 1920** à Bab Jedid : identité et records, **palmarès officiel** (40 trophées majeurs), chronologie des grandes époques (1920–2026) et annuaire filtrable des **joueurs** (légendes historiques + effectif actuel) et **entraîneurs / staff** avec **photos de profil rondes**.
- **Console Rédaction (`admin.html` / `/admin`)** :
  - Authentification locale par jeton (`sessions.json`), collecte RSS et synchronisation stats à la demande, modération, rédaction manuelle, gestion du Flash Info, flux, barèmes et CRUD des **Chansons** et **Tifos**.

---

## Lancement rapide en local (Windows)

1. *(Optionnel pour Bzzoiro API v2)* Copiez `config/secrets.example.json` vers `config/secrets.json` (ignoré par Git) et renseignez votre clé Bzzoiro :
   ```json
   {
     "bzzoiroApiKey": "VOTRE_CLE_API_BZZOIRO"
   }
   ```
2. Double-cliquez sur **`start.bat`** ou lancez en PowerShell :
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\collect.ps1
   powershell -ExecutionPolicy Bypass -File scripts\sync_matches_daily.ps1
   powershell -ExecutionPolicy Bypass -File scripts\server.ps1 -Port 8088
   ```
3. Accédez aux interfaces :
   - Portail Actualités : `http://localhost:8088/`
   - Matchs : `http://localhost:8088/stats`
   - Tifos & Chansons : `http://localhost:8088/tifos-chansons` *(redirections `/chansons`, `/tifos`)*
   - Historique : `http://localhost:8088/historique`
   - Console Rédaction : `http://localhost:8088/admin` *(mot de passe par défaut : `ca1920`, modifiable dans Paramètres)*

---

## Architecture rapide

```text
club-africain-news/
├── config/
│   ├── site.json              # Titres, bandeaux, modération, hash mot de passe admin
│   ├── sources.json           # Sources, pondération F/R/C/D/B et flux RSS/Atom
│   ├── staff.json             # Staff technique actuel
│   └── secrets.example.json   # Modèle de secrets locaux (copier vers secrets.json, gitignored)
├── data/                      # Sources de vérité JSON + bundles JS générés (news, matches, history, songs, tifos)
├── docs/
│   └── DOCUMENTATION.md       # Documentation technique et fonctionnelle détaillée
├── public/                    # Site statique autonome (PWA) publié sur GitHub Pages
│   ├── assets/tifos/          # Photos locales vérifiées des tifos
│   ├── data/                  # Copies JSON + JS (window.__CA_*_DATA__) pour mode statique / file://
│   ├── index.html, app.js
│   ├── stats.html, stats.js
│   ├── tifos-chansons.html, tifos-chansons.js
│   ├── historique.html, historique.js
│   ├── chansons.html, tifos.html   # Redirections vers tifos-chansons.html
│   ├── official-band.js       # Bandeau Officiel & Vidéos + Canaux Officiels partagé
│   ├── admin.html, admin.js, admin.css
│   └── styles.css
├── scripts/
│   ├── collect.ps1            # Collecteur RSS / YouTube Atom + extraction texte & scoring
│   ├── collect_stats.ps1      # Collecteur Bzzoiro Sports Data API v2
│   ├── sync_matches_daily.ps1 # Tâche quotidienne matchs terminés (FlashSport, ESPN, Bzzoiro) sans doublons
│   ├── cms_helper.ps1         # Fusion CMS, génération JSON/JS et helpers
│   └── server.ps1             # Serveur HTTP local + API publique & admin
├── .github/workflows/
│   ├── deploy.yml             # Collecte actualités (30 min) + déploiement GitHub Pages
│   └── daily-matches.yml      # Tâche quotidienne matchs & stats à 19h00 (Africa/Tunis) + déploiement
└── start.bat
```

---

## Déploiement & Automatisation GitHub Actions

Le dossier `public/` est 100 % autonome (données embarquées en `.json` et `.js`) et déployé automatiquement sur GitHub Pages par deux workflows :
- **`.github/workflows/deploy.yml`** : collecte des actualités toutes les 30 minutes et à chaque `push` sur `main`, puis publication sur GitHub Pages.
- **`.github/workflows/daily-matches.yml`** : tâche quotidienne à **19h00 `Africa/Tunis`** (`0 18 * * *` UTC) qui détecte les nouveaux matchs terminés, récupère stats et notes sans doublons et redéploie GitHub Pages.

Configuration sur GitHub :
1. **Settings → Pages → Build and deployment → Source** → **GitHub Actions**.
2. *(Optionnel)* Ajoutez le secret `BZZOIRO_API_KEY` dans **Settings → Secrets and variables → Actions** pour enrichir également les classements/calendriers via Bzzoiro API v2.
3. Déclenchez un déploiement via un `push` sur `main` ou manuellement depuis **Actions → Run workflow**.
