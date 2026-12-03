(function () {
  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      tifosHeaderSub: "Curva Nord • Tifos & Histoires",
      menuNews: "Actualités",
      menuStats: "CA Stats",
      menuSongs: "Chansons",
      menuTifos: "Tifos",
      menuClub: "Club & Canaux",
      adminLink: "Admin",
      adminFooterLink: "Console d'administration",
      tifosTitle: "BIBLIOTHÈQUE DES TIFOS & HISTOIRES",
      tifosSubtitle: "Dakhlas monumentales, voiles, chorégraphies et récits historiques classés par groupe ultras, créateur et date.",
      kpiTifos: "Tifos archivés",
      kpiGroups: "Groupes / Créateurs",
      kpiSpan: "Période",
      tifosSearchPh: "Rechercher un tifo, un derby, un stade, une histoire...",
      allGroups: "Tous les groupes / créateurs",
      allYears: "Toutes les dates",
      sortNewest: "Plus récents d'abord",
      sortOldest: "Plus anciens d'abord",
      sortByGroup: "Par groupe / créateur",
      loading: "Chargement…",
      noTifos: "Aucun tifo ne correspond à ces filtres.",
      readStory: "Lire l'histoire du tifo",
      matchLabel: "Match / Contexte :",
      stadiumLabel: "Stade :",
      bannerLabel: "Banderole / Message :",
      creatorLabel: "Réalisation :",
      storyHeading: "Histoire & Signification",
      sourceLink: "Voir source / média ↗",
      archiveBannerNote: "Visuel d'archive Curva Nord",
      resultsUnit: "tifos",
      tifosFooterNote: "Archives visuelles et histoires des tifos du Club Africain — classées par groupe ultras, créateur et date."
    },
    ar: {
      skipToContent: "الانتقال إلى المحتوى",
      tifosHeaderSub: "الكورفا نورد • التيفوهات والقصص",
      menuNews: "الأخبار",
      menuStats: "إحصائيات النادي",
      menuSongs: "الأغاني",
      menuTifos: "التيفوهات",
      menuClub: "النادي والقنوات",
      adminLink: "الإدارة",
      adminFooterLink: "لوحة التحكم والإدارة",
      tifosTitle: "مكتبة تيفوهات النادي الإفريقي وقصصها",
      tifosSubtitle: "الدخلات التاريخية واللوحات الفنية مصنفة حسب مجموعات الألتراس والمبدعين والتاريخ.",
      kpiTifos: "تيفو مؤرشف",
      kpiGroups: "المجموعات / المبدعون",
      kpiSpan: "الفترة الزمنية",
      tifosSearchPh: "ابحث عن تيفو، ديربي، ملعب، قصة...",
      allGroups: "كل المجموعات / المبدعين",
      allYears: "كل التواريخ",
      sortNewest: "الأحدث أولاً",
      sortOldest: "الأقدم أولاً",
      sortByGroup: "حسب المجموعة / المبدع",
      loading: "جاري التحميل…",
      noTifos: "لا توجد تيفوهات مطابقة لبحثك.",
      readStory: "قراءة قصة التيفو",
      matchLabel: "المباراة / السياق:",
      stadiumLabel: "الملعب:",
      bannerLabel: "الرسالة / اللافتة:",
      creatorLabel: "الإنجاز:",
      storyHeading: "القصة والدلالة",
      sourceLink: "المصدر / الميديا ↗",
      archiveBannerNote: "بطاقة أرشيف الكورفا نورد",
      resultsUnit: "تيفو",
      tifosFooterNote: "الأرشيف البصري وقصص تيفوهات النادي الإفريقي — مصنفة حسب المجموعة والتاريخ."
    }
  };

  const state = {
    uiLang: localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr",
    tifos: [],
    notice: "",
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

  function tifoYear(tf) {
    if (tf.year) return String(tf.year);
    if (tf.date && /^\d{4}/.test(tf.date)) return tf.date.slice(0, 4);
    return "";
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

    if (state.loaded) {
      renderChips();
      render();
    }
  }

  function fillFilters() {
    const grpSel = document.getElementById("tifos-group");
    const yrSel = document.getElementById("tifos-year");
    while (grpSel.options.length > 1) grpSel.remove(1);
    while (yrSel.options.length > 1) yrSel.remove(1);

    const groups = [...new Set(state.tifos.map((tf) => tf.group).filter(Boolean))].sort();
    const years = [...new Set(state.tifos.map(tifoYear).filter(Boolean))].sort().reverse();

    groups.forEach((g) => grpSel.add(new Option(g, g)));
    years.forEach((y) => yrSel.add(new Option(y, y)));

    document.getElementById("kpi-tifos-count").textContent = String(state.tifos.length);
    document.getElementById("kpi-tifos-groups").textContent = String(groups.length);
    document.getElementById("kpi-tifos-span").textContent = years.length
      ? (years.length > 1 ? `${years[years.length - 1]}–${years[0]}` : years[0])
      : "—";
  }

  function renderChips() {
    const activeGroup = document.getElementById("tifos-group").value;
    const groups = [...new Set(state.tifos.map((tf) => tf.group).filter(Boolean))].sort();
    document.getElementById("tifos-group-chips").innerHTML = [
      `<button type="button" class="culture-chip ${!activeGroup ? "active" : ""}" data-group-chip="">${esc(t("allGroups"))}</button>`,
      ...groups.map((g) => `<button type="button" class="culture-chip ${activeGroup === g ? "active" : ""}" data-group-chip="${esc(g)}">${esc(g)}</button>`)
    ].join("");
  }

  function renderTifoVisual(tf, displayTitle) {
    const badge = esc(tf.groupCode || "CA");
    const yr = esc(tf.date || tifoYear(tf) || "");
    if (tf.imageUrl) {
      return `
        <div class="tifo-visual">
          <img src="${esc(tf.imageUrl)}" alt="${esc(displayTitle)}" loading="lazy" onerror="this.closest('.tifo-visual').classList.add('is-fallback');this.remove();" />
          <div class="tifo-visual-overlay">
            <span class="ultras-badge">${badge}</span>
            <span class="tifo-year-pill">${yr}</span>
          </div>
        </div>
      `;
    }
    return `
      <div class="tifo-visual tifo-archive-art">
        <div class="tifo-archive-center">
          <span class="tifo-archive-crest">${badge}</span>
          <span class="tifo-archive-slogan">${esc(tf.bannerText || displayTitle)}</span>
          <small>${esc(t("archiveBannerNote"))}</small>
        </div>
        <div class="tifo-visual-overlay">
          <span class="ultras-badge">${badge}</span>
          <span class="tifo-year-pill">${yr}</span>
        </div>
      </div>
    `;
  }

  function render() {
    const q = document.getElementById("tifos-search").value.trim().toLowerCase();
    const grp = document.getElementById("tifos-group").value;
    const yr = document.getElementById("tifos-year").value;
    const sortBy = document.getElementById("tifos-sort").value;

    let filtered = state.tifos.filter((tf) => {
      if (grp && tf.group !== grp) return false;
      if (yr && tifoYear(tf) !== yr) return false;
      if (q) {
        const hay = [tf.title, tf.titleAr, tf.group, tf.creator, tf.match, tf.competition, tf.stadium, tf.bannerText, tf.story].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    filtered = [...filtered].sort((a, b) => {
      if (sortBy === "date_asc") return String(a.date || tifoYear(a)).localeCompare(String(b.date || tifoYear(b)));
      if (sortBy === "group") return String(a.group || "").localeCompare(String(b.group || "")) || String(b.date || "").localeCompare(String(a.date || ""));
      return String(b.date || tifoYear(b)).localeCompare(String(a.date || tifoYear(a)));
    });

    document.getElementById("tifos-count-label").textContent = `${filtered.length} ${t("resultsUnit")}`;

    const grid = document.getElementById("tifos-grid");
    if (!filtered.length) {
      grid.innerHTML = `<div class="empty-card"><p>${esc(t("noTifos"))}</p></div>`;
      return;
    }

    grid.innerHTML = filtered
      .map((tf) => {
        const displayTitle = state.uiLang === "ar" && tf.titleAr ? tf.titleAr : tf.title;
        const secondaryTitle = state.uiLang === "ar" ? tf.title : tf.titleAr;
        return `
          <article class="culture-card tifo-card">
            ${renderTifoVisual(tf, displayTitle)}
            <div class="tifo-card-body">
              <div class="culture-group-label">${esc(tf.group || tf.creator || "")}</div>
              <h3 class="culture-title">${esc(displayTitle)}</h3>
              ${secondaryTitle && secondaryTitle !== displayTitle ? `<div class="culture-subtitle">${esc(secondaryTitle)}</div>` : ""}
              ${tf.bannerText ? `<div class="tifo-banner-quote">« ${esc(tf.bannerText)} »</div>` : ""}
              ${tf.match ? `<div class="culture-meta-line"><strong>${esc(t("matchLabel"))}</strong> ${esc(tf.match)}</div>` : ""}
              ${tf.stadium ? `<div class="culture-meta-line"><strong>${esc(t("stadiumLabel"))}</strong> ${esc(tf.stadium)}</div>` : ""}
              ${tf.story ? `<p class="culture-excerpt">${esc(tf.story)}</p>` : ""}
              <div class="culture-card-actions">
                <button type="button" class="btn-fcb btn-fcb-red" data-open-tifo="${esc(tf.id)}">${esc(t("readStory"))}</button>
                ${tf.sourceUrl ? `<a href="${esc(tf.sourceUrl)}" target="_blank" rel="noopener" class="btn-fcb btn-fcb-outline-dark">${esc(t("sourceLink"))}</a>` : ""}
              </div>
            </div>
          </article>
        `;
      })
      .join("");
  }

  function openTifoModal(tifoId) {
    const tf = state.tifos.find((x) => x.id === tifoId);
    if (!tf) return;
    const displayTitle = state.uiLang === "ar" && tf.titleAr ? tf.titleAr : tf.title;

    document.getElementById("tifo-modal-body").innerHTML = `
      <div class="culture-modal-badges">
        <span class="ultras-badge">${esc(tf.groupCode || "CA")}</span>
        <span class="culture-group-label">${esc(tf.group || "")}</span>
        <span class="culture-date">${esc(tf.date || tifoYear(tf) || "")}</span>
      </div>
      <h2 id="tifo-modal-title" style="margin:6px 0 4px;">${esc(displayTitle)}</h2>
      ${tf.titleAr && tf.title !== tf.titleAr ? `<div class="culture-subtitle" style="margin-bottom:10px;">${esc(state.uiLang === "ar" ? tf.title : tf.titleAr)}</div>` : ""}
      ${tf.imageUrl ? `<img src="${esc(tf.imageUrl)}" alt="${esc(displayTitle)}" class="modal-thumb" onerror="this.remove()" />` : ""}
      ${tf.bannerText ? `<div class="tifo-banner-quote" style="margin:8px 0 12px;">« ${esc(tf.bannerText)} »</div>` : ""}
      <div class="detail-meta" style="margin-bottom:12px;">
        ${tf.creator ? `<div><strong>${esc(t("creatorLabel"))}</strong> ${esc(tf.creator)}</div>` : ""}
        ${tf.match ? `<div><strong>${esc(t("matchLabel"))}</strong> ${esc(tf.match)}</div>` : ""}
        ${tf.stadium ? `<div><strong>${esc(t("stadiumLabel"))}</strong> ${esc(tf.stadium)}</div>` : ""}
      </div>
      <div class="culture-story-box">
        <strong>${esc(t("storyHeading"))}</strong>
        <p>${esc(tf.story || "—")}</p>
      </div>
      ${tf.sourceUrl ? `<div style="margin-top:14px;"><a href="${esc(tf.sourceUrl)}" target="_blank" rel="noopener" class="btn-fcb btn-fcb-red">${esc(t("sourceLink"))}</a></div>` : ""}
    `;
    document.getElementById("tifo-modal").classList.remove("hidden");
  }

  function hydrate(data) {
    state.tifos = Array.isArray(data?.tifos) ? data.tifos : [];
    state.notice = data?.notice || "";
    state.loaded = true;
    const noticeEl = document.getElementById("tifos-notice");
    if (state.notice) {
      noticeEl.textContent = state.notice;
      noticeEl.classList.remove("hidden");
    }
    fillFilters();
    renderChips();
    render();
  }

  async function loadTifos() {
    if (window.location.protocol !== "file:") {
      try {
        const res = await fetch("/api/public/tifos");
        if (res.ok) { hydrate(await res.json()); return; }
      } catch {}
      try {
        const res2 = await fetch("data/tifos.json");
        if (res2.ok) { hydrate(await res2.json()); return; }
      } catch {}
    }
    if (window.__CA_TIFOS_DATA__) {
      hydrate(window.__CA_TIFOS_DATA__);
    } else {
      hydrate({ tifos: [] });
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

  document.getElementById("btn-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("btn-lang-ar").addEventListener("click", () => setLanguage("ar"));
  document.getElementById("mob-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("mob-lang-ar").addEventListener("click", () => setLanguage("ar"));

  document.getElementById("tifos-group-chips").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-group-chip]");
    if (!btn) return;
    document.getElementById("tifos-group").value = btn.getAttribute("data-group-chip");
    renderChips();
    render();
  });

  ["tifos-search", "tifos-group", "tifos-year", "tifos-sort"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "tifos-search" ? "input" : "change", () => {
      if (id === "tifos-group") renderChips();
      render();
    });
  });

  document.getElementById("tifos-grid").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-open-tifo]");
    if (btn) openTifoModal(btn.getAttribute("data-open-tifo"));
  });

  document.getElementById("tifo-modal-close").addEventListener("click", () => {
    document.getElementById("tifo-modal").classList.add("hidden");
  });
  document.getElementById("tifo-modal").addEventListener("click", (e) => {
    if (e.target.id === "tifo-modal") document.getElementById("tifo-modal").classList.add("hidden");
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      document.getElementById("tifo-modal").classList.add("hidden");
      if (!drawer.classList.contains("hidden")) closeDrawer();
    }
  });

  applyLanguage();
  loadTifos();
})();
