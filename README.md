# Club Africain News — Portail Football, Matchcenter & Curva Nord (FR / عربي)

Portail web complet et bilingue (**Français / Arabe**, LTR/RTL) dédié au **Club Africain** : agrégateur d'actualités football 100 % sources gratuites, centre statistique automatisé (**CA Stats** via Bzzoiro Sports Data API v2), bibliothèques culturelles (**Chansons & Paroles** et **Tifos & Histoires**), console d'administration locale (`/admin`) et déploiement statique autonome (PWA) sur **GitHub Pages**.

> 📘 **Documentation technique complète** : consultez [docs/DOCUMENTATION.md](docs/DOCUMENTATION.md) pour le guide détaillé de l'architecture, des API, des scripts PowerShell, de la sécurité et du déploiement.

---

## Fonctionnalités principales

- **Portail Actualités (`index.html` / `/`)** :
  - Collecte gratuite via flux RSS/Atom (`YouTube @ClubAfricainOfficielle`, `Mosaïque FM` FR/AR, `Kawarji`, `Diwan FM`, `Google News RSS` FR/AR) orchestrée par `scripts/collect.ps1`.
  - Barème de fiabilité pondéré (`/100`), corroboration multi-sources et filtrage par rubriques (`CAF CL`, `Ligue 1 & Coupes`, `Effectif & Infirmerie`, `Mercato`, `Officiel & Vidéos`).
  - Bandeaux **Flash Info**, **Prochain Match** et section vidéo **CA TV**.
- **CA Stats — Matchcenter & Archives (`stats.html` / `/stats`)** :
  - Synchronisation automatisée avec **Bzzoiro Sports Data API v2** via `scripts/collect_stats.ps1`.
  - Match en direct, prochains matchs avec probabilités IA (`1 / X / 2`, `xG`), archives des matchs (statistiques collectives avec barres comparatives, événements, compositions, notes individuelles des joueurs), classements **Ligue 1** & **CAF Champions League**, forme sur 10 matchs, leaders, staff technique et effectif.
- **Bibliothèque des Chansons & Paroles (`chansons.html` / `/chansons`)** :
  - Répertoire des chants et albums de la Curva Nord (1998–2026), filtrable par groupe ultras / créateur (`AW95`, `LC03`, `NV07`, `DC07`, `CN`), par date/année et par recherche plein texte, avec lecteur de paroles et copie rapide.
- **Bibliothèque des Tifos & Histoires (`tifos.html` / `/tifos`)** :
  - Archives historiques des tifos et *dakhlas* (1995–2026) avec photos vérifiées (`public/assets/tifos/`), messages de banderoles, stades, contextes et récits, filtrables par groupe ultras et par date.
- **Console Rédaction (`admin.html` / `/admin`)** :
  - Authentification locale par jeton (`sessions.json`), lancement à la demande de la collecte RSS et de la synchronisation Bzzoiro, modération, rédaction manuelle, gestion des bandeaux, flux, barèmes et CRUD complet des **Chansons** et **Tifos**.

---

## Lancement rapide en local (Windows)

1. *(Optionnel pour CA Stats)* Copiez `config/secrets.example.json` vers `config/secrets.json` (ignoré par Git) et renseignez votre clé Bzzoiro :
   ```json
   {
     "bzzoiroApiKey": "VOTRE_CLE_API_BZZOIRO"
   }
   ```
2. Double-cliquez sur **`start.bat`** ou lancez en PowerShell :
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\collect.ps1
   powershell -ExecutionPolicy Bypass -File scripts\collect_stats.ps1
   powershell -ExecutionPolicy Bypass -File scripts\server.ps1 -Port 8088
   ```
3. Accédez aux interfaces :
   - Portail public : `http://localhost:8088/`
   - CA Stats : `http://localhost:8088/stats`
   - Chansons : `http://localhost:8088/chansons`
   - Tifos : `http://localhost:8088/tifos`
   - Console Rédaction : `http://localhost:8088/admin` *(mot de passe par défaut : `ca1920`, modifiable dans Paramètres)*

---

## Architecture rapide

```text
club-africain-news/
├── config/
│   ├── site.json              # Titres, bandeaux, modération, hash mot de passe admin
│   ├── sources.json           # Sources, pondération F/R/C/D/B et flux RSS/Atom
│   └── secrets.example.json   # Modèle de secrets locaux (copier vers secrets.json, gitignored)
├── data/                      # Sources de vérité JSON + bundles JS générés
├── docs/
│   └── DOCUMENTATION.md       # Documentation technique et fonctionnelle détaillée
├── public/                    # Site statique autonome (PWA) publié sur GitHub Pages
│   ├── assets/tifos/          # Photos locales vérifiées des tifos
│   ├── data/                  # Copies JSON + JS (window.__CA_*_DATA__) pour mode statique / file://
│   ├── index.html, app.js
│   ├── stats.html, stats.js
│   ├── chansons.html, chansons.js
│   ├── tifos.html, tifos.js
│   ├── admin.html, admin.js, admin.css
│   └── styles.css
├── scripts/
│   ├── collect.ps1            # Collecteur RSS / YouTube Atom + scoring
│   ├── collect_stats.ps1      # Collecteur Bzzoiro Sports Data API v2
│   ├── cms_helper.ps1         # Fusion CMS, génération JSON/JS et helpers
│   └── server.ps1             # Serveur HTTP local + API publique & admin
├── .github/workflows/deploy.yml
└── start.bat
```

---

## Déploiement GitHub Pages

Le dossier `public/` est 100 % autonome (données embarquées en `.json` et `.js`) et déployé automatiquement par `.github/workflows/deploy.yml` sur GitHub Pages :
1. Sur GitHub : **Settings → Pages → Build and deployment → Source** → **GitHub Actions**.
2. Ajoutez le secret `BZZOIRO_API_KEY` dans **Settings → Secrets and variables → Actions** si vous synchronisez les statistiques en CI.
3. Déclenchez un déploiement via un `push` sur `main` ou depuis l'onglet **Actions → Run workflow**.
