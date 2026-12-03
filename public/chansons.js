(function () {
  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      songsHeaderSub: "Curva Nord • Chansons & Paroles",
      menuNews: "Actualités",
      menuStats: "CA Stats",
      menuSongs: "Chansons",
      menuTifos: "Tifos",
      menuClub: "Club & Canaux",
      adminLink: "Admin",
      adminFooterLink: "Console d'administration",
      songsTitle: "BIBLIOTHÈQUE DES CHANSONS & PAROLES",
      songsSubtitle: "Chants historiques, hymnes de la Curva Nord et paroles classées par groupe ultras, créateur et date.",
      kpiSongs: "Chants archivés",
      kpiGroups: "Groupes / Créateurs",
      kpiSpan: "Période",
      songsSearchPh: "Rechercher un titre, des paroles, un album...",
      allGroups: "Tous les groupes / créateurs",
      allYears: "Toutes les dates",
      sortNewest: "Plus récents d'abord",
      sortOldest: "Plus anciens d'abord",
      sortByGroup: "Par groupe / créateur",
      loading: "Chargement…",
      noSongs: "Aucune chanson ne correspond à ces filtres.",
      readLyrics: "Lire les paroles",
      listenLink: "Écouter / YouTube ↗",
      copyLyrics: "Copier les paroles",
      copied: "Paroles copiées !",
      albumLabel: "Album / Contexte :",
      creatorLabel: "Créateur :",
      themeLabel: "Thème :",
      storyLabel: "Histoire du chant",
      lyricsHeading: "Paroles",
      resultsUnit: "chants",
      songsFooterNote: "Bibliothèque culturelle des chants du Club Africain — classée par groupe ultras, créateur et date."
    },
    ar: {
      skipToContent: "الانتقال إلى المحتوى",
      songsHeaderSub: "الكورفا نورد • الأغاني والكلمات",
      menuNews: "الأخبار",
      menuStats: "إحصائيات النادي",
      menuSongs: "الأغاني",
      menuTifos: "التيفوهات",
      menuClub: "النادي والقنوات",
      adminLink: "الإدارة",
      adminFooterLink: "لوحة التحكم والإدارة",
      songsTitle: "مكتبة أغاني النادي الإفريقي وكلماتها",
      songsSubtitle: "الأهازيج التاريخية وأغاني الكورفا نورد مصنفة حسب مجموعات الألتراس والمبدعين والتاريخ.",
      kpiSongs: "أغنية مؤرشفة",
      kpiGroups: "المجموعات / المبدعون",
      kpiSpan: "الفترة الزمنية",
      songsSearchPh: "ابحث عن عنوان، كلمات، ألبوم...",
      allGroups: "كل المجموعات / المبدعين",
      allYears: "كل التواريخ",
      sortNewest: "الأحدث أولاً",
      sortOldest: "الأقدم أولاً",
      sortByGroup: "حسب المجموعة / المبدع",
      loading: "جاري التحميل…",
      noSongs: "لا توجد أغاني مطابقة لبحثك.",
      readLyrics: "قراءة الكلمات",
      listenLink: "استماع / يوتيوب ↗",
      copyLyrics: "نسخ الكلمات",
      copied: "تم نسخ الكلمات!",
      albumLabel: "الألبوم / السياق:",
      creatorLabel: "المبدع:",
      themeLabel: "الموضوع:",
      storyLabel: "قصة الأغنية",
      lyricsHeading: "كلمات الأغنية",
      resultsUnit: "أغنية",
      songsFooterNote: "المكتبة الثقافية لأغاني النادي الإفريقي — مصنفة حسب المجموعة والتاريخ."
    }
  };

  const state = {
    uiLang: localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr",
    songs: [],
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

  function songYear(s) {
    if (s.year) return String(s.year);
    if (s.date && /^\d{4}/.test(s.date)) return s.date.slice(0, 4);
    return "";
  }

  function isArabicText(txt) {
    return /[\u0600-\u06FF]/.test(String(txt || ""));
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
    const grpSel = document.getElementById("songs-group");
    const yrSel = document.getElementById("songs-year");
    while (grpSel.options.length > 1) grpSel.remove(1);
    while (yrSel.options.length > 1) yrSel.remove(1);

    const groups = [...new Set(state.songs.map((s) => s.group).filter(Boolean))].sort();
    const years = [...new Set(state.songs.map(songYear).filter(Boolean))].sort().reverse();

    groups.forEach((g) => grpSel.add(new Option(g, g)));
    years.forEach((y) => yrSel.add(new Option(y, y)));

    document.getElementById("kpi-songs-count").textContent = String(state.songs.length);
    document.getElementById("kpi-songs-groups").textContent = String(groups.length);
    document.getElementById("kpi-songs-span").textContent = years.length
      ? (years.length > 1 ? `${years[years.length - 1]}–${years[0]}` : years[0])
      : "—";
  }

  function renderChips() {
    const activeGroup = document.getElementById("songs-group").value;
    const groups = [...new Set(state.songs.map((s) => s.group).filter(Boolean))].sort();
    const wrap = document.getElementById("songs-group-chips");
    wrap.innerHTML = [
      `<button type="button" class="culture-chip ${!activeGroup ? "active" : ""}" data-group-chip="">${esc(t("allGroups"))}</button>`,
      ...groups.map((g) => `<button type="button" class="culture-chip ${activeGroup === g ? "active" : ""}" data-group-chip="${esc(g)}">${esc(g)}</button>`)
    ].join("");
  }

  function render() {
    const q = document.getElementById("songs-search").value.trim().toLowerCase();
    const grp = document.getElementById("songs-group").value;
    const yr = document.getElementById("songs-year").value;
    const sortBy = document.getElementById("songs-sort").value;

    let filtered = state.songs.filter((s) => {
      if (grp && s.group !== grp) return false;
      if (yr && songYear(s) !== yr) return false;
      if (q) {
        const hay = [s.title, s.titleAr, s.group, s.creator, s.album, s.theme, s.lyrics, s.story].join(" ").toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    filtered = [...filtered].sort((a, b) => {
      if (sortBy === "date_asc") return String(a.date || songYear(a)).localeCompare(String(b.date || songYear(b)));
      if (sortBy === "group") return String(a.group || "").localeCompare(String(b.group || "")) || String(b.date || "").localeCompare(String(a.date || ""));
      return String(b.date || songYear(b)).localeCompare(String(a.date || songYear(a)));
    });

    document.getElementById("songs-count-label").textContent = `${filtered.length} ${t("resultsUnit")}`;

    const grid = document.getElementById("songs-grid");
    if (!filtered.length) {
      grid.innerHTML = `<div class="empty-card"><p>${esc(t("noSongs"))}</p></div>`;
      return;
    }

    grid.innerHTML = filtered
      .map((s) => {
        const displayTitle = state.uiLang === "ar" && s.titleAr ? s.titleAr : s.title;
        const secondaryTitle = state.uiLang === "ar" ? s.title : s.titleAr;
        const snippet = String(s.lyrics || "").split("\n").filter(Boolean).slice(0, 3).join("\n");
        const lyrDir = isArabicText(snippet) ? "rtl" : "ltr";
        return `
          <article class="culture-card song-card">
            <div class="culture-card-head">
              <span class="ultras-badge">${esc(s.groupCode || s.group || "CA")}</span>
              <span class="culture-date">${esc(s.date || songYear(s) || "—")}</span>
            </div>
            <div class="culture-group-label">${esc(s.group || s.creator || "")}</div>
            <h3 class="culture-title">${esc(displayTitle)}</h3>
            ${secondaryTitle && secondaryTitle !== displayTitle ? `<div class="culture-subtitle">${esc(secondaryTitle)}</div>` : ""}
            ${s.album ? `<div class="culture-meta-line"><strong>${esc(t("albumLabel"))}</strong> ${esc(s.album)}</div>` : ""}
            ${s.theme ? `<div class="culture-meta-line"><strong>${esc(t("themeLabel"))}</strong> ${esc(s.theme)}</div>` : ""}
            ${snippet ? `<pre class="lyrics-preview" dir="${lyrDir}">${esc(snippet)}</pre>` : ""}
            ${s.story ? `<p class="culture-excerpt">${esc(s.story)}</p>` : ""}
            <div class="culture-card-actions">
              <button type="button" class="btn-fcb btn-fcb-red" data-open-song="${esc(s.id)}">${esc(t("readLyrics"))}</button>
              ${s.audioUrl ? `<a href="${esc(s.audioUrl)}" target="_blank" rel="noopener" class="btn-fcb btn-fcb-outline-dark">${esc(t("listenLink"))}</a>` : ""}
            </div>
          </article>
        `;
      })
      .join("");
  }

  function openSongModal(songId) {
    const s = state.songs.find((x) => x.id === songId);
    if (!s) return;
    const displayTitle = state.uiLang === "ar" && s.titleAr ? s.titleAr : s.title;
    const lyrDir = isArabicText(s.lyrics) ? "rtl" : "ltr";

    document.getElementById("lyrics-modal-body").innerHTML = `
      <div class="culture-modal-badges">
        <span class="ultras-badge">${esc(s.groupCode || "CA")}</span>
        <span class="culture-group-label">${esc(s.group || "")}</span>
        <span class="culture-date">${esc(s.date || songYear(s) || "")}</span>
      </div>
      <h2 id="lyrics-modal-title" style="margin:6px 0 4px;">${esc(displayTitle)}</h2>
      ${s.titleAr && s.title !== s.titleAr ? `<div class="culture-subtitle" style="margin-bottom:10px;">${esc(state.uiLang === "ar" ? s.title : s.titleAr)}</div>` : ""}
      <div class="detail-meta" style="margin-bottom:14px;">
        ${s.creator ? `<strong>${esc(t("creatorLabel"))}</strong> ${esc(s.creator)} · ` : ""}
        ${s.album ? `<strong>${esc(t("albumLabel"))}</strong> ${esc(s.album)}` : ""}
      </div>
      ${s.story ? `<div class="culture-story-box"><strong>${esc(t("storyLabel"))}</strong><p>${esc(s.story)}</p></div>` : ""}
      <div class="lyrics-full-header">
        <strong>${esc(t("lyricsHeading"))}</strong>
        <button type="button" class="btn-link-muted" id="btn-copy-lyrics">${esc(t("copyLyrics"))}</button>
      </div>
      <pre class="lyrics-full-box" dir="${lyrDir}">${esc(s.lyrics || "—")}</pre>
      ${s.audioUrl ? `<div style="margin-top:14px;"><a href="${esc(s.audioUrl)}" target="_blank" rel="noopener" class="btn-fcb btn-fcb-red">${esc(t("listenLink"))}</a></div>` : ""}
    `;
    document.getElementById("lyrics-modal").classList.remove("hidden");

    const copyBtn = document.getElementById("btn-copy-lyrics");
    if (copyBtn) {
      copyBtn.addEventListener("click", () => {
        if (navigator.clipboard && s.lyrics) {
          navigator.clipboard.writeText(s.lyrics).then(() => {
            copyBtn.textContent = t("copied");
            setTimeout(() => { copyBtn.textContent = t("copyLyrics"); }, 2000);
          }).catch(() => {});
        }
      });
    }
  }

  function hydrate(data) {
    state.songs = Array.isArray(data?.songs) ? data.songs : [];
    state.notice = data?.notice || "";
    state.loaded = true;
    const noticeEl = document.getElementById("songs-notice");
    if (state.notice) {
      noticeEl.textContent = state.notice;
      noticeEl.classList.remove("hidden");
    }
    fillFilters();
    renderChips();
    render();
  }

  async function loadSongs() {
    if (window.location.protocol !== "file:") {
      try {
        const res = await fetch("/api/public/songs");
        if (res.ok) { hydrate(await res.json()); return; }
      } catch {}
      try {
        const res2 = await fetch("data/songs.json");
        if (res2.ok) { hydrate(await res2.json()); return; }
      } catch {}
    }
    if (window.__CA_SONGS_DATA__) {
      hydrate(window.__CA_SONGS_DATA__);
    } else {
      hydrate({ songs: [] });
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

  document.getElementById("songs-group-chips").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-group-chip]");
    if (!btn) return;
    document.getElementById("songs-group").value = btn.getAttribute("data-group-chip");
    renderChips();
    render();
  });

  ["songs-search", "songs-group", "songs-year", "songs-sort"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "songs-search" ? "input" : "change", () => {
      if (id === "songs-group") renderChips();
      render();
    });
  });

  document.getElementById("songs-grid").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-open-song]");
    if (btn) openSongModal(btn.getAttribute("data-open-song"));
  });

  document.getElementById("lyrics-modal-close").addEventListener("click", () => {
    document.getElementById("lyrics-modal").classList.add("hidden");
  });
  document.getElementById("lyrics-modal").addEventListener("click", (e) => {
    if (e.target.id === "lyrics-modal") document.getElementById("lyrics-modal").classList.add("hidden");
  });
  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      document.getElementById("lyrics-modal").classList.add("hidden");
      if (!drawer.classList.contains("hidden")) closeDrawer();
    }
  });

  applyLanguage();
  loadSongs();
})();
