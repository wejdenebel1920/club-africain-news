(function () {
  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      historyHeaderSub: "Mémoire & Patrimoine • Depuis 1920",
      menuNews: "Actualités",
      menuStats: "Matchs",
      menuCulture: "Tifos & Chansons",
      menuHistory: "Historique",
      menuClub: "Club & Canaux",
      adminLink: "Admin",
      adminFooterLink: "Console d'administration",
      historyTitle: "HISTORIQUE DU CLUB AFRICAIN",
      historySubtitle: "Depuis le 4 octobre 1920 à Bab Jedid — Histoire, palmarès complet, joueurs légendaires & actuels, et entraîneurs du club.",
      kpiFounded: "Fondation",
      kpiTrophies: "Trophées majeurs",
      kpiPlayers: "Joueurs recensés",
      kpiCoaches: "Entraîneurs & Staff",
      tabOverview: "Histoire & Palmarès",
      tabPlayers: "Joueurs",
      tabCoaches: "Entraîneurs",
      honoursTitle: "Palmarès officiel",
      timelineTitle: "Grandes époques du club (1920 – 2026)",
      idFounded: "Fondation",
      idPresident: "Premier président",
      idQuarter: "Berceau",
      idColors: "Couleurs",
      idMostCapped: "Record d'apparitions",
      idTopScorer: "Meilleur buteur",
      catNational: "National",
      catInternational: "International & Régional",
      trophiesUnit: "trophées",
      playersSearchPh: "Rechercher un joueur, un poste, un titre...",
      coachesSearchPh: "Rechercher un entraîneur, une nationalité, un titre...",
      allEras: "Toutes les époques",
      eraCurrent: "2020–Présent (dont effectif actuel)",
      eraCurrentCoaches: "2020–Présent (dont staff actuel)",
      allPositions: "Tous les postes",
      posG: "Gardiens",
      posD: "Défenseurs",
      posM: "Milieux",
      posF: "Attaquants",
      chipAll: "Tous",
      chipLegends: "Légendes historiques",
      chipCurrentSquad: "Effectif actuel",
      chipChampions: "Champions & Titrés",
      chipCurrentStaff: "Staff actuel",
      badgeLegend: "Légende",
      badgeCurrent: "Actuel",
      badgeChampion: "Titré",
      playersUnit: "joueurs",
      coachesUnit: "entraîneurs & membres du staff",
      noPlayers: "Aucun joueur ne correspond à ces filtres.",
      noCoaches: "Aucun entraîneur ne correspond à ces filtres.",
      honoursLabel: "Palmarès / Rôle :",
      historyFooterNote: "Mémoire du Club Africain — fondation à Bab Jedid, palmarès, joueurs historiques & actuels et entraîneurs."
    },
    ar: {
      skipToContent: "الانتقال إلى المحتوى",
      historyHeaderSub: "الذاكرة والتاريخ • منذ 1920",
      menuNews: "الأخبار",
      menuStats: "المباريات",
      menuCulture: "التيفوهات والأغاني",
      menuHistory: "التاريخ",
      menuClub: "النادي والقنوات",
      adminLink: "الإدارة",
      adminFooterLink: "لوحة التحكم والإدارة",
      historyTitle: "تاريخ النادي الإفريقي",
      historySubtitle: "منذ 4 أكتوبر 1920 في باب جديد — المسيرة التاريخية، سجل الألقاب الكامل، أبرز اللاعبين والمدربين.",
      kpiFounded: "التأسيس",
      kpiTrophies: "الألقاب الكبرى",
      kpiPlayers: "اللاعبون المؤرشفون",
      kpiCoaches: "المدربون والإطار الفني",
      tabOverview: "التاريخ والألقاب",
      tabPlayers: "اللاعبون",
      tabCoaches: "المدربون",
      honoursTitle: "سجل الألقاب الرسمي",
      timelineTitle: "أبرز المحطات التاريخية (1920 – 2026)",
      idFounded: "تاريخ التأسيس",
      idPresident: "أول رئيس",
      idQuarter: "المعقل التاريخي",
      idColors: "الألوان",
      idMostCapped: "الأكثر مشاركة",
      idTopScorer: "الهداف التاريخي",
      catNational: "محلياً",
      catInternational: "قارياً وإقليمياً",
      trophiesUnit: "لقباً",
      playersSearchPh: "ابحث عن لاعب، مركز، لقب...",
      coachesSearchPh: "ابحث عن مدرب، جنسية، لقب...",
      allEras: "كل الحقب",
      eraCurrent: "2020–الحاضر (بما في ذلك الرصيد الحالي)",
      eraCurrentCoaches: "2020–الحاضر (بما في ذلك الإطار الحالي)",
      allPositions: "كل المراكز",
      posG: "حراس المرمى",
      posD: "المدافعون",
      posM: "وسط الميدان",
      posF: "المهاجمون",
      chipAll: "الكل",
      chipLegends: "الأساطير التاريخيون",
      chipCurrentSquad: "الرصيد الحالي",
      chipChampions: "المتوجون بالألقاب",
      chipCurrentStaff: "الإطار الفني الحالي",
      badgeLegend: "أسطورة",
      badgeCurrent: "حالي",
      badgeChampion: "متوج",
      playersUnit: "لاعب",
      coachesUnit: "مدرباً وعضواً بالإطار الفني",
      noPlayers: "لا يوجد لاعبون مطابقون لمعايير البحث.",
      noCoaches: "لا يوجد مدربون مطابقون لمعايير البحث.",
      honoursLabel: "الألقاب / الصفة:",
      historyFooterNote: "ذاكرة النادي الإفريقي — التأسيس في باب جديد، الألقاب، اللاعبون والمدربون عبر التاريخ."
    }
  };

  const POS_LABELS = {
    fr: { G: "Gardien", D: "Défenseur", M: "Milieu", F: "Attaquant" },
    ar: { G: "حارس مرمى", D: "مدافع", M: "وسط ميدان", F: "مهاجم" }
  };

  const state = {
    uiLang: localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr",
    activeTab: "overview",
    playerChip: "all",
    coachChip: "all",
    history: null,
    players: [],
    coaches: [],
    loaded: false
  };

  function t(key) {
    return (I18N[state.uiLang] && I18N[state.uiLang][key]) || key;
  }

  function esc(val) {
    return String(val ?? "").replace(/[&<>"']/g, (c) => ({
      "&": "&amp;",
      "<": "&lt;",
      ">": "&gt;",
      '"': "&quot;",
      "'": "&#39;"
    }[c]));
  }

  function normalizeName(name) {
    return String(name || "")
      .normalize("NFD")
      .replace(/[\u0300-\u036f]/g, "")
      .toLowerCase()
      .replace(/\s+/g, " ")
      .trim();
  }

  function getInitials(name) {
    const parts = String(name || "")
      .replace(/\(.*?\)/g, "")
      .trim()
      .split(/\s+/)
      .filter(Boolean);
    if (!parts.length) return "CA";
    if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  function renderAvatar(photoUrl, name, extraCls = "") {
    const initials = getInitials(name);
    return `
      <div class="person-avatar ${extraCls}">
        <span class="person-avatar-fallback" aria-hidden="true">${esc(initials)}</span>
        ${photoUrl ? `<img class="person-avatar-img" src="${esc(photoUrl)}" alt="${esc(name)}" loading="lazy" onerror="this.remove();" />` : ""}
      </div>
    `;
  }

  function buildCollectedData(histData, matchesData) {
    const basePlayers = Array.isArray(histData?.players) ? histData.players : [];
    const baseCoaches = Array.isArray(histData?.coaches) ? histData.coaches : [];
    const squad = Array.isArray(matchesData?.squad) ? matchesData.squad : [];
    const staff = Array.isArray(matchesData?.technical_staff)
      ? matchesData.technical_staff
      : (Array.isArray(matchesData?.staff) ? matchesData.staff : []);

    // Merge current squad players into collected players without duplicating legends already listed
    const playerMap = new Map();
    basePlayers.forEach((p) => {
      playerMap.set(normalizeName(p.name), { ...p, isCurrent: /présent|actuel/i.test(String(p.era || "")) });
    });

    squad.forEach((sp) => {
      const key = normalizeName(sp.name);
      if (!key) return;
      const bzzPhoto = sp.id ? `https://sports.bzzoiro.com/img/player/${sp.id}/` : "";
      if (playerMap.has(key)) {
        const existing = playerMap.get(key);
        existing.isCurrent = true;
        if (!existing.nationality && sp.nationality) existing.nationality = sp.nationality;
        if (!existing.photoUrl && bzzPhoto) existing.photoUrl = bzzPhoto;
        return;
      }
      const apps = sp.apps_365d ? `${sp.apps_365d} matchs (365j)` : "Effectif 2026/2027";
      playerMap.set(key, {
        id: `sq_${sp.id || key}`,
        name: sp.name,
        nameAr: sp.nameAr || "",
        era: "2026–Présent",
        decade: "2020s",
        position: sp.position || "",
        nationality: sp.nationality || "Tunisie",
        photoUrl: bzzPhoto,
        legend: false,
        isCurrent: true,
        record: apps,
        honours: "Effectif actuel du Club Africain",
        bioFr: sp.availability && sp.availability !== "available"
          ? "Joueur de l'effectif actuel (actuellement blessé)."
          : "Joueur de l'effectif professionnel actuel du Club Africain.",
        bioAr: "لاعب ضمن الرصيد البشري الحالي للنادي الإفريقي."
      });
    });

    // Merge current technical staff into coaches without duplicating head coaches already listed
    const coachMap = new Map();
    baseCoaches.forEach((c) => {
      coachMap.set(normalizeName(c.name), { ...c, isCurrent: /présent|actuel/i.test(String(c.periods || "")) });
    });

    staff.forEach((st) => {
      const key = normalizeName(st.name);
      if (!key) return;
      if (coachMap.has(key)) {
        const existing = coachMap.get(key);
        existing.isCurrent = true;
        if (!existing.photoUrl && st.photoUrl) existing.photoUrl = st.photoUrl;
        return;
      }
      coachMap.set(key, {
        id: `st_${key}`,
        name: st.name,
        nameAr: st.nameAr || "",
        periods: "2026–Présent",
        decade: "2020s",
        nationality: st.nationality || "Tunisie",
        photoUrl: st.photoUrl || "",
        champion: false,
        isCurrent: true,
        honours: st.roleFr || "Staff technique actuel",
        honoursAr: st.roleAr || "",
        bioFr: `Membre du staff technique actuel (${st.roleFr || "Staff"}).`,
        bioAr: `عضو الإطار الفني الحالي (${st.roleAr || st.roleFr || ""}).`
      });
    });

    state.history = histData || {};
    state.players = Array.from(playerMap.values());
    state.coaches = Array.from(coachMap.values());
  }

  function renderKpis() {
    const honours = Array.isArray(state.history?.honours) ? state.history.honours : [];
    const totalTrophies = honours.reduce((acc, h) => acc + Number(h.count || 0), 0);
    document.getElementById("kpi-hist-trophies").textContent = totalTrophies ? String(totalTrophies) : "—";
    document.getElementById("kpi-hist-players").textContent = String(state.players.length);
    document.getElementById("kpi-hist-coaches").textContent = String(state.coaches.length);
  }

  function renderOverview() {
    const id = state.history?.identity || {};
    const isAr = state.uiLang === "ar";

    const idCards = [
      { label: t("idFounded"), value: isAr ? (id.foundedLabelAr || id.founded) : (id.foundedLabelFr || id.founded) },
      { label: t("idPresident"), value: id.firstPresident || "Mohamed Soudani" },
      { label: t("idQuarter"), value: isAr ? id.quarterAr : id.quarterFr },
      { label: t("idColors"), value: isAr ? id.colorsAr : id.colorsFr },
      { label: t("idMostCapped"), value: isAr ? id.mostCappedAr : id.mostCappedFr },
      { label: t("idTopScorer"), value: isAr ? id.topScorerAr : id.topScorerFr }
    ];

    document.getElementById("history-identity-grid").innerHTML = idCards
      .map((c) => `
        <div class="history-id-card">
          <span class="history-id-label">${esc(c.label)}</span>
          <strong class="history-id-val">${esc(c.value || "—")}</strong>
        </div>
      `)
      .join("");

    const honours = Array.isArray(state.history?.honours) ? state.history.honours : [];
    const totalTrophies = honours.reduce((acc, h) => acc + Number(h.count || 0), 0);
    document.getElementById("honours-total-label").textContent = `${totalTrophies} ${t("trophiesUnit")}`;

    document.getElementById("history-honours-grid").innerHTML = honours
      .map((h) => {
        const title = isAr ? (h.titleAr || h.titleFr) : h.titleFr;
        const catLabel = h.category === "international" ? t("catInternational") : t("catNational");
        return `
          <article class="history-honour-card ${h.category === "international" ? "is-intl" : ""}">
            <div class="history-honour-top">
              <span class="history-honour-count">${esc(h.count)}</span>
              <span class="badge ${h.category === "international" ? "badge-official" : "badge-topic"}">${esc(catLabel)}</span>
            </div>
            <h3>${esc(title)}</h3>
            <p class="history-honour-years">${esc(h.years)}</p>
          </article>
        `;
      })
      .join("");

    const timeline = Array.isArray(state.history?.timeline) ? state.history.timeline : [];
    document.getElementById("history-timeline").innerHTML = timeline
      .map((item) => `
        <article class="history-timeline-item">
          <div class="history-timeline-period">${esc(item.period)}</div>
          <div class="history-timeline-body">
            <h3>${esc(isAr ? (item.titleAr || item.titleFr) : item.titleFr)}</h3>
            <p>${esc(isAr ? (item.textAr || item.textFr) : item.textFr)}</p>
          </div>
        </article>
      `)
      .join("");
  }

  function renderPlayerChips() {
    const chips = [
      { id: "all", label: t("chipAll") },
      { id: "legend", label: t("chipLegends") },
      { id: "current", label: t("chipCurrentSquad") },
      { id: "G", label: t("posG") },
      { id: "D", label: t("posD") },
      { id: "M", label: t("posM") },
      { id: "F", label: t("posF") }
    ];
    document.getElementById("players-filter-chips").innerHTML = chips
      .map((c) => `<button type="button" class="culture-chip ${state.playerChip === c.id ? "active" : ""}" data-player-chip="${esc(c.id)}">${esc(c.label)}</button>`)
      .join("");
  }

  function renderPlayers() {
    const isAr = state.uiLang === "ar";
    const q = document.getElementById("players-search").value.trim().toLowerCase();
    const dec = document.getElementById("players-decade").value;
    const pos = document.getElementById("players-pos").value;

    const filtered = state.players.filter((p) => {
      if (state.playerChip === "legend" && !p.legend) return false;
      if (state.playerChip === "current" && !p.isCurrent) return false;
      if (["G", "D", "M", "F"].includes(state.playerChip) && p.position !== state.playerChip) return false;
      if (dec && p.decade !== dec) return false;
      if (pos && p.position !== pos) return false;
      if (q) {
        const hay = [p.name, p.nameAr, p.era, p.nationality, p.honours, p.record, p.bioFr, p.bioAr].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    document.getElementById("players-count-label").textContent = `${filtered.length} ${t("playersUnit")}`;
    const grid = document.getElementById("players-grid");
    if (!filtered.length) {
      grid.innerHTML = `<div class="empty-card" style="grid-column: 1 / -1;"><p>${esc(t("noPlayers"))}</p></div>`;
      return;
    }

    grid.innerHTML = filtered
      .map((p) => {
        const displayName = isAr && p.nameAr ? p.nameAr : p.name;
        const secondaryName = isAr ? p.name : p.nameAr;
        const posLabel = (POS_LABELS[state.uiLang] && POS_LABELS[state.uiLang][p.position]) || p.position || "—";
        const bio = isAr ? (p.bioAr || p.bioFr) : p.bioFr;
        return `
          <article class="history-person-card ${p.legend ? "is-legend" : ""}">
            <div class="history-person-head">
              <div class="history-badges">
                ${p.position ? `<span class="pos-badge pos-${esc(p.position)}">${esc(posLabel)}</span>` : ""}
                ${p.legend ? `<span class="badge badge-featured">${esc(t("badgeLegend"))}</span>` : ""}
                ${p.isCurrent ? `<span class="badge badge-verified">${esc(t("badgeCurrent"))}</span>` : ""}
              </div>
              <span class="culture-date">${esc(p.era || "—")}</span>
            </div>
            <div class="person-profile-row">
              ${renderAvatar(p.photoUrl, displayName, p.legend ? "is-legend" : "")}
              <div class="person-profile-info">
                <h3 class="history-person-name">${esc(displayName)}</h3>
                ${secondaryName && secondaryName !== displayName ? `<div class="culture-subtitle">${esc(secondaryName)}</div>` : ""}
                <div class="history-person-meta">
                  ${p.nationality ? `<span>${esc(p.nationality)}</span>` : ""}
                  ${p.record ? `<span>• ${esc(p.record)}</span>` : ""}
                </div>
              </div>
            </div>
            ${p.honours ? `<div class="history-person-honours"><strong>${esc(t("honoursLabel"))}</strong> ${esc(p.honours)}</div>` : ""}
            ${bio ? `<p class="history-person-bio">${esc(bio)}</p>` : ""}
          </article>
        `;
      })
      .join("");
  }

  function renderCoachChips() {
    const chips = [
      { id: "all", label: t("chipAll") },
      { id: "champion", label: t("chipChampions") },
      { id: "current", label: t("chipCurrentStaff") }
    ];
    document.getElementById("coaches-filter-chips").innerHTML = chips
      .map((c) => `<button type="button" class="culture-chip ${state.coachChip === c.id ? "active" : ""}" data-coach-chip="${esc(c.id)}">${esc(c.label)}</button>`)
      .join("");
  }

  function renderCoaches() {
    const isAr = state.uiLang === "ar";
    const q = document.getElementById("coaches-search").value.trim().toLowerCase();
    const dec = document.getElementById("coaches-decade").value;

    const filtered = state.coaches.filter((c) => {
      if (state.coachChip === "champion" && !c.champion) return false;
      if (state.coachChip === "current" && !c.isCurrent) return false;
      if (dec && c.decade !== dec) return false;
      if (q) {
        const hay = [c.name, c.nameAr, c.periods, c.nationality, c.honours, c.honoursAr, c.bioFr, c.bioAr].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    document.getElementById("coaches-count-label").textContent = `${filtered.length} ${t("coachesUnit")}`;
    const grid = document.getElementById("coaches-grid");
    if (!filtered.length) {
      grid.innerHTML = `<div class="empty-card" style="grid-column: 1 / -1;"><p>${esc(t("noCoaches"))}</p></div>`;
      return;
    }

    grid.innerHTML = filtered
      .map((c) => {
        const displayName = isAr && c.nameAr ? c.nameAr : c.name;
        const secondaryName = isAr ? c.name : c.nameAr;
        const honours = isAr && c.honoursAr ? c.honoursAr : c.honours;
        const bio = isAr ? (c.bioAr || c.bioFr) : c.bioFr;
        return `
          <article class="history-person-card ${c.champion ? "is-legend" : ""}">
            <div class="history-person-head">
              <div class="history-badges">
                ${c.champion ? `<span class="badge badge-featured">${esc(t("badgeChampion"))}</span>` : ""}
                ${c.isCurrent ? `<span class="badge badge-verified">${esc(t("badgeCurrent"))}</span>` : ""}
              </div>
              <span class="culture-date">${esc(c.periods || "—")}</span>
            </div>
            <div class="person-profile-row">
              ${renderAvatar(c.photoUrl, displayName, c.champion ? "is-legend" : "")}
              <div class="person-profile-info">
                <h3 class="history-person-name">${esc(displayName)}</h3>
                ${secondaryName && secondaryName !== displayName ? `<div class="culture-subtitle">${esc(secondaryName)}</div>` : ""}
                <div class="history-person-meta">
                  ${c.nationality ? `<span>${esc(c.nationality)}</span>` : ""}
                </div>
              </div>
            </div>
            ${honours ? `<div class="history-person-honours"><strong>${esc(t("honoursLabel"))}</strong> ${esc(honours)}</div>` : ""}
            ${bio ? `<p class="history-person-bio">${esc(bio)}</p>` : ""}
          </article>
        `;
      })
      .join("");
  }

  function renderAll() {
    renderKpis();
    renderOverview();
    renderPlayerChips();
    renderPlayers();
    renderCoachChips();
    renderCoaches();
  }

  function setActiveTab(tab) {
    if (!["overview", "players", "coaches"].includes(tab)) tab = "overview";
    state.activeTab = tab;
    document.querySelectorAll("[data-history-tab]").forEach((b) => {
      const active = b.getAttribute("data-history-tab") === tab;
      b.classList.toggle("active", active);
      b.setAttribute("aria-selected", String(active));
    });
    document.querySelectorAll(".stats-tab-panel").forEach((p) => {
      p.classList.toggle("active", p.id === `panel-${tab}`);
    });
  }

  function setLanguage(lang) {
    state.uiLang = lang === "ar" ? "ar" : "fr";
    localStorage.setItem("ca_ui_lang", state.uiLang);
    applyLanguage();
  }

  function applyLanguage() {
    document.documentElement.lang = state.uiLang;
    document.documentElement.dir = state.uiLang === "ar" ? "rtl" : "ltr";

    ["btn-lang-fr", "mob-lang-fr"].forEach((id) => {
      const el = document.getElementById(id);
      if (el) el.classList.toggle("active", state.uiLang === "fr");
    });
    ["btn-lang-ar", "mob-lang-ar"].forEach((id) => {
      const el = document.getElementById(id);
      if (el) el.classList.toggle("active", state.uiLang === "ar");
    });

    document.querySelectorAll("[data-i18n]").forEach((el) => {
      const k = el.getAttribute("data-i18n");
      if (I18N[state.uiLang][k]) el.textContent = I18N[state.uiLang][k];
    });
    document.querySelectorAll("[data-i18n-placeholder]").forEach((el) => {
      const k = el.getAttribute("data-i18n-placeholder");
      if (I18N[state.uiLang][k]) el.setAttribute("placeholder", I18N[state.uiLang][k]);
    });

    window.dispatchEvent(new CustomEvent("ca:langchange", { detail: { lang: state.uiLang } }));

    if (state.loaded) {
      renderAll();
    }
  }

  async function fetchJsonWithFallback(apiPath, jsonPath, fallbackGlobal) {
    if (window.location.protocol !== "file:") {
      try {
        const res = await fetch(apiPath);
        if (res.ok) return await res.json();
      } catch {}
      try {
        const res2 = await fetch(jsonPath);
        if (res2.ok) return await res2.json();
      } catch {}
    }
    return fallbackGlobal || {};
  }

  async function loadHistory() {
    const [histData, matchesData] = await Promise.all([
      fetchJsonWithFallback("/api/public/history", "data/history.json", window.__CA_HISTORY_DATA__),
      fetchJsonWithFallback("/api/public/matches", "data/matches.json", window.__CA_MATCHES_DATA__)
    ]);
    buildCollectedData(histData, matchesData);
    state.loaded = true;
    renderAll();
  }

  function syncPublicAdminVisibility() {
    const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
    if (!isLocalServer) {
      document.querySelectorAll('a[href="/admin"]').forEach((el) => el.classList.add("hidden"));
    }
  }

  // Mobile Drawer
  const drawer = document.getElementById("mobile-drawer");
  const menuBtn = document.getElementById("btn-mobile-menu");
  const closeBtn = document.getElementById("btn-drawer-close");
  function openDrawer() { drawer.classList.remove("hidden"); menuBtn.setAttribute("aria-expanded", "true"); closeBtn.focus(); }
  function closeDrawer() { drawer.classList.add("hidden"); menuBtn.setAttribute("aria-expanded", "false"); menuBtn.focus(); }
  menuBtn.addEventListener("click", openDrawer);
  closeBtn.addEventListener("click", closeDrawer);
  document.getElementById("drawer-backdrop").addEventListener("click", closeDrawer);
  document.querySelectorAll(".drawer-anchor").forEach((link) => {
    link.addEventListener("click", closeDrawer);
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape" && !drawer.classList.contains("hidden")) closeDrawer();
  });

  document.getElementById("btn-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("btn-lang-ar").addEventListener("click", () => setLanguage("ar"));
  document.getElementById("mob-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("mob-lang-ar").addEventListener("click", () => setLanguage("ar"));

  document.querySelectorAll("[data-history-tab]").forEach((btn) => {
    btn.addEventListener("click", () => setActiveTab(btn.getAttribute("data-history-tab")));
  });

  if (window.location.hash) {
    const h = window.location.hash.replace("#", "").toLowerCase();
    if (["overview", "players", "coaches"].includes(h)) setActiveTab(h);
  }

  document.getElementById("players-filter-chips").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-player-chip]");
    if (!btn) return;
    state.playerChip = btn.getAttribute("data-player-chip");
    renderPlayerChips();
    renderPlayers();
  });

  ["players-search", "players-decade", "players-pos"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "players-search" ? "input" : "change", renderPlayers);
  });

  document.getElementById("coaches-filter-chips").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-coach-chip]");
    if (!btn) return;
    state.coachChip = btn.getAttribute("data-coach-chip");
    renderCoachChips();
    renderCoaches();
  });

  ["coaches-search", "coaches-decade"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "coaches-search" ? "input" : "change", renderCoaches);
  });

  syncPublicAdminVisibility();
  applyLanguage();
  loadHistory();
})();
