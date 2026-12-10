(function () {
  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      cultureHeaderSub: "Curva Nord • Tifos & Chansons",
      menuNews: "Actualités",
      menuStats: "Matchs",
      menuCulture: "Tifos & Chansons",
      menuHistory: "Historique",
      menuClub: "Club & Canaux",
      adminLink: "Admin",
      adminFooterLink: "Console d'administration",
      cultureTitle: "TIFOS & CHANSONS — CURVA NORD",
      cultureSubtitle: "Dakhlas monumentales, chants historiques, paroles et récits classés par groupe ultras, créateur et date.",
      kpiTifos: "Tifos archivés",
      kpiSongs: "Chants archivés",
      kpiGroups: "Groupes / Créateurs",
      kpiSpan: "Période",
      tabAllCulture: "Tout (Tifos & Chansons)",
      tabTifos: "Tifos & Histoires",
      tabSongs: "Chansons & Paroles",
      cultureSearchPh: "Rechercher un tifo, une chanson, des paroles, un derby...",
      allGroups: "Tous les groupes / créateurs",
      allYears: "Toutes les dates",
      sortNewest: "Plus récents d'abord",
      sortOldest: "Plus anciens d'abord",
      sortByGroup: "Par groupe / créateur",
      loading: "Chargement…",
      noResults: "Aucun élément ne correspond à ces filtres.",
      readStory: "Lire l'histoire du tifo",
      matchLabel: "Match / Contexte :",
      stadiumLabel: "Stade :",
      creatorLabel: "Réalisation :",
      storyHeading: "Histoire & Signification",
      sourceLink: "Voir source / média ↗",
      archiveBannerNote: "Visuel d'archive Curva Nord",
      readLyrics: "Lire les paroles",
      readWatch: "Paroles & Vidéo",
      videoHeading: "Vidéo / Écoute",
      songSourceLink: "Voir la source ↗",
      videoSearchHint: "Ce chant pointe vers une recherche YouTube — utilisez le bouton « Voir la source ↗ » ci-dessous pour l'ouvrir.",
      externalMediaHint: "Lecteur intégré indisponible pour ce lien — utilisez le bouton « Voir la source ↗ » ci-dessous.",
      copyLyrics: "Copier les paroles",
      copied: "Paroles copiées !",
      albumLabel: "Album / Contexte :",
      songCreatorLabel: "Créateur :",
      themeLabel: "Thème :",
      storyLabel: "Histoire du chant",
      lyricsHeading: "Paroles",
      tifosUnit: "tifos",
      songsUnit: "chants",
      resultsUnit: "éléments",
      cultureFooterNote: "Archives culturelles du Club Africain — tifos, chants historiques et paroles classés par groupe ultras, créateur et date."
    },
    ar: {
      skipToContent: "الانتقال إلى المحتوى",
      cultureHeaderSub: "الكورفا نورد • التيفوهات والأغاني",
      menuNews: "الأخبار",
      menuStats: "المباريات",
      menuCulture: "التيفوهات والأغاني",
      menuHistory: "التاريخ",
      menuClub: "النادي والقنوات",
      adminLink: "الإدارة",
      adminFooterLink: "لوحة التحكم والإدارة",
      cultureTitle: "التيفوهات والأغاني — الكورفا نورد",
      cultureSubtitle: "الدخلات التاريخية واللوحات الفنية والأهازيج مصنفة حسب مجموعات الألتراس والمبدعين والتاريخ.",
      kpiTifos: "تيفو مؤرشف",
      kpiSongs: "أغنية مؤرشفة",
      kpiGroups: "المجموعات / المبدعون",
      kpiSpan: "الفترة الزمنية",
      tabAllCulture: "الكل (التيفوهات والأغاني)",
      tabTifos: "التيفوهات والقصص",
      tabSongs: "الأغاني والكلمات",
      cultureSearchPh: "ابحث عن تيفو، أغنية، كلمات، ديربي، ملعب...",
      allGroups: "كل المجموعات / المبدعين",
      allYears: "كل التواريخ",
      sortNewest: "الأحدث أولاً",
      sortOldest: "الأقدم أولاً",
      sortByGroup: "حسب المجموعة / المبدع",
      loading: "جاري التحميل…",
      noResults: "لا توجد عناصر مطابقة لبحثك.",
      readStory: "قراءة قصة التيفو",
      matchLabel: "المباراة / السياق:",
      stadiumLabel: "الملعب:",
      creatorLabel: "الإنجاز:",
      storyHeading: "القصة والدلالة",
      sourceLink: "المصدر / الميديا ↗",
      archiveBannerNote: "بطاقة أرشيف الكورفا نورد",
      readLyrics: "قراءة الكلمات",
      readWatch: "الكلمات والفيديو",
      videoHeading: "الفيديو / الاستماع",
      songSourceLink: "فتح المصدر ↗",
      videoSearchHint: "هذا الرابط يوجه إلى بحث يوتيوب — اضغط على « فتح المصدر ↗ » بالأسفل لفتحه.",
      externalMediaHint: "المشغل المدمج غير متاح لهذا الرابط — استخدم زر « فتح المصدر ↗ » بالأسفل.",
      copyLyrics: "نسخ الكلمات",
      copied: "تم نسخ الكلمات!",
      albumLabel: "الألبوم / السياق:",
      songCreatorLabel: "المبدع:",
      themeLabel: "الموضوع:",
      storyLabel: "قصة الأغنية",
      lyricsHeading: "كلمات الأغنية",
      tifosUnit: "تيفو",
      songsUnit: "أغنية",
      resultsUnit: "عنصر",
      cultureFooterNote: "الأرشيف الثقافي للنادي الإفريقي — التيفوهات والأغاني مصنفة حسب المجموعة والتاريخ."
    }
  };

  function detectInitialTab() {
    const params = new URLSearchParams(window.location.search);
    const qTab = (params.get("tab") || "").toLowerCase();
    const hTab = (window.location.hash || "").replace("#", "").toLowerCase();
    const candidate = qTab || hTab;
    if (candidate === "tifos") return "tifos";
    if (candidate === "songs" || candidate === "chansons") return "songs";
    return "all";
  }

  const state = {
    uiLang: localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr",
    activeTab: detectInitialTab(),
    tifos: [],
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

  function itemYear(item) {
    if (item && item.year) return String(item.year);
    if (item && item.date && /^\d{4}/.test(item.date)) return item.date.slice(0, 4);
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

    window.dispatchEvent(new CustomEvent("ca:langchange", { detail: { lang: state.uiLang } }));

    if (state.loaded) {
      renderChips();
      render();
    }
  }

  function setActiveTab(tab) {
    if (!["all", "tifos", "songs"].includes(tab)) tab = "all";
    state.activeTab = tab;
    document.querySelectorAll("[data-culture-tab]").forEach((btn) => {
      const isActive = btn.getAttribute("data-culture-tab") === tab;
      btn.classList.toggle("active", isActive);
      btn.setAttribute("aria-selected", String(isActive));
    });
    if (state.loaded) {
      render();
    }
  }

  function fillFilters() {
    const grpSel = document.getElementById("culture-group");
    const yrSel = document.getElementById("culture-year");
    const prevGrp = grpSel.value;
    const prevYr = yrSel.value;
    while (grpSel.options.length > 1) grpSel.remove(1);
    while (yrSel.options.length > 1) yrSel.remove(1);

    const allItems = [...state.tifos, ...state.songs];
    const groups = [...new Set(allItems.map((it) => it.group).filter(Boolean))].sort();
    const years = [...new Set(allItems.map(itemYear).filter(Boolean))].sort().reverse();

    groups.forEach((g) => grpSel.add(new Option(g, g)));
    years.forEach((y) => yrSel.add(new Option(y, y)));
    grpSel.value = groups.includes(prevGrp) ? prevGrp : "";
    yrSel.value = years.includes(prevYr) ? prevYr : "";

    document.getElementById("kpi-tifos-count").textContent = String(state.tifos.length);
    document.getElementById("kpi-songs-count").textContent = String(state.songs.length);
    document.getElementById("kpi-culture-groups").textContent = String(groups.length);
    document.getElementById("kpi-culture-span").textContent = years.length
      ? (years.length > 1 ? `${years[years.length - 1]}–${years[0]}` : years[0])
      : "—";
  }

  function renderChips() {
    const activeGroup = document.getElementById("culture-group").value;
    const allItems = [...state.tifos, ...state.songs];
    const groups = [...new Set(allItems.map((it) => it.group).filter(Boolean))].sort();
    document.getElementById("culture-group-chips").innerHTML = [
      `<button type="button" class="culture-chip ${!activeGroup ? "active" : ""}" data-group-chip="">${esc(t("allGroups"))}</button>`,
      ...groups.map((g) => `<button type="button" class="culture-chip ${activeGroup === g ? "active" : ""}" data-group-chip="${esc(g)}">${esc(g)}</button>`)
    ].join("");
  }

  function sortItems(list, sortBy) {
    return [...list].sort((a, b) => {
      if (sortBy === "date_asc") return String(a.date || itemYear(a)).localeCompare(String(b.date || itemYear(b)));
      if (sortBy === "group") return String(a.group || "").localeCompare(String(b.group || "")) || String(b.date || "").localeCompare(String(a.date || ""));
      return String(b.date || itemYear(b)).localeCompare(String(a.date || itemYear(a)));
    });
  }

  function renderTifoVisual(tf, displayTitle) {
    const badge = esc(tf.groupCode || "CA");
    const yr = esc(tf.date || itemYear(tf) || "");
    const imgSrc = String(tf.imageUrl || "").trim();
    if (!imgSrc) return "";
    return `
      <div class="tifo-visual">
        <img src="${esc(imgSrc)}" alt="${esc(displayTitle)}" loading="lazy" onerror="window.__caDropBrokenTifo && window.__caDropBrokenTifo(this)" />
        <div class="tifo-visual-overlay">
          <span class="ultras-badge">${badge}</span>
          <span class="tifo-year-pill">${yr}</span>
        </div>
      </div>
    `;
  }

  window.__caDropBrokenTifo = function (imgEl) {
    const card = imgEl && imgEl.closest ? imgEl.closest(".tifo-card") : null;
    const tifoId = card ? card.getAttribute("data-tifo-id") : "";
    if (card) card.remove();
    if (tifoId) {
      state.tifos = state.tifos.filter((tf) => tf.id !== tifoId);
      const countEl = document.getElementById("tifos-section-count");
      const kpiEl = document.getElementById("kpi-tifos-count");
      const remainingCards = document.querySelectorAll("#tifos-grid .tifo-card").length;
      if (countEl) countEl.textContent = `${remainingCards} ${t("tifosUnit")}`;
      if (kpiEl) kpiEl.textContent = String(state.tifos.length);
      const tifosSec = document.getElementById("tifos-section");
      if (remainingCards === 0 && tifosSec) tifosSec.classList.add("hidden");
    }
  };

  function renderTifoCards(tifos) {
    return tifos
      .filter((tf) => tf && String(tf.imageUrl || "").trim().length > 0)
      .map((tf) => {
        const displayTitle = state.uiLang === "ar" && tf.titleAr ? tf.titleAr : tf.title;
        const secondaryTitle = state.uiLang === "ar" ? tf.title : tf.titleAr;
        return `
          <article class="culture-card tifo-card" data-tifo-id="${esc(tf.id)}">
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

  function renderSongCards(songs) {
    return songs
      .map((s) => {
        const displayTitle = state.uiLang === "ar" && s.titleAr ? s.titleAr : s.title;
        const secondaryTitle = state.uiLang === "ar" ? s.title : s.titleAr;
        const snippet = String(s.lyrics || "").split("\n").filter(Boolean).slice(0, 3).join("\n");
        const lyrDir = isArabicText(snippet) ? "rtl" : "ltr";
        return `
          <article class="culture-card song-card">
            <div class="culture-card-head">
              <span class="ultras-badge">${esc(s.groupCode || s.group || "CA")}</span>
              <span class="culture-date">${esc(s.date || itemYear(s) || "—")}</span>
            </div>
            <div class="culture-group-label">${esc(s.group || s.creator || "")}</div>
            <h3 class="culture-title">${esc(displayTitle)}</h3>
            ${secondaryTitle && secondaryTitle !== displayTitle ? `<div class="culture-subtitle">${esc(secondaryTitle)}</div>` : ""}
            ${s.album ? `<div class="culture-meta-line"><strong>${esc(t("albumLabel"))}</strong> ${esc(s.album)}</div>` : ""}
            ${s.theme ? `<div class="culture-meta-line"><strong>${esc(t("themeLabel"))}</strong> ${esc(s.theme)}</div>` : ""}
            ${snippet ? `<pre class="lyrics-preview" dir="${lyrDir}">${esc(snippet)}</pre>` : ""}
            ${s.story ? `<p class="culture-excerpt">${esc(s.story)}</p>` : ""}
            <div class="culture-card-actions">
              <button type="button" class="btn-fcb btn-fcb-red" data-open-song="${esc(s.id)}">${esc(s.audioUrl ? t("readWatch") : t("readLyrics"))}</button>
            </div>
          </article>
        `;
      })
      .join("");
  }

  function render() {
    const q = document.getElementById("culture-search").value.trim().toLowerCase();
    const grp = document.getElementById("culture-group").value;
    const yr = document.getElementById("culture-year").value;
    const sortBy = document.getElementById("culture-sort").value;

    const showTifos = state.activeTab === "all" || state.activeTab === "tifos";
    const showSongs = state.activeTab === "all" || state.activeTab === "songs";

    let filteredTifos = showTifos
      ? state.tifos.filter((tf) => {
          if (grp && tf.group !== grp) return false;
          if (yr && itemYear(tf) !== yr) return false;
          if (q) {
            const hay = [tf.title, tf.titleAr, tf.group, tf.creator, tf.match, tf.competition, tf.stadium, tf.bannerText, tf.story].join(" ").toLowerCase();
            if (!hay.includes(q)) return false;
          }
          return true;
        })
      : [];

    let filteredSongs = showSongs
      ? state.songs.filter((s) => {
          if (grp && s.group !== grp) return false;
          if (yr && itemYear(s) !== yr) return false;
          if (q) {
            const hay = [s.title, s.titleAr, s.group, s.creator, s.album, s.theme, s.lyrics, s.story].join(" ").toLowerCase();
            if (!hay.includes(q)) return false;
          }
          return true;
        })
      : [];

    filteredTifos = sortItems(filteredTifos, sortBy);
    filteredSongs = sortItems(filteredSongs, sortBy);

    const totalVisible = filteredTifos.length + filteredSongs.length;
    document.getElementById("culture-count-label").textContent = `${totalVisible} ${t("resultsUnit")}`;

    const emptyEl = document.getElementById("culture-empty");
    const tifosSec = document.getElementById("tifos-section");
    const songsSec = document.getElementById("songs-section");
    const tifosGrid = document.getElementById("tifos-grid");
    const songsGrid = document.getElementById("songs-grid");

    if (!totalVisible) {
      emptyEl.classList.remove("hidden");
      tifosSec.classList.add("hidden");
      songsSec.classList.add("hidden");
      return;
    }

    emptyEl.classList.add("hidden");

    if (showTifos && filteredTifos.length) {
      tifosSec.classList.remove("hidden");
      document.getElementById("tifos-section-count").textContent = `${filteredTifos.length} ${t("tifosUnit")}`;
      tifosGrid.innerHTML = renderTifoCards(filteredTifos);
    } else {
      tifosSec.classList.add("hidden");
    }

    if (showSongs && filteredSongs.length) {
      songsSec.classList.remove("hidden");
      document.getElementById("songs-section-count").textContent = `${filteredSongs.length} ${t("songsUnit")}`;
      songsGrid.innerHTML = renderSongCards(filteredSongs);
    } else {
      songsSec.classList.add("hidden");
    }
  }

  function openTifoModal(tifoId) {
    const tf = state.tifos.find((x) => x.id === tifoId);
    if (!tf) return;
    const displayTitle = state.uiLang === "ar" && tf.titleAr ? tf.titleAr : tf.title;

    document.getElementById("tifo-modal-body").innerHTML = `
      <div class="culture-modal-badges">
        <span class="ultras-badge">${esc(tf.groupCode || "CA")}</span>
        <span class="culture-group-label">${esc(tf.group || "")}</span>
        <span class="culture-date">${esc(tf.date || itemYear(tf) || "")}</span>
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

  function safeHttpUrl(rawUrl) {
    try {
      const parsed = new URL(String(rawUrl || "").trim());
      return parsed.protocol === "https:" || parsed.protocol === "http:" ? parsed.href : "";
    } catch {
      return "";
    }
  }

  function extractYoutubeId(rawUrl) {
    try {
      const u = new URL(String(rawUrl || "").trim());
      const host = u.hostname.replace(/^www\./, "").toLowerCase();
      let id = "";
      if (host === "youtu.be") {
        id = u.pathname.replace(/^\/+/, "").split("/")[0];
      } else if (host === "youtube.com" || host === "m.youtube.com" || host === "youtube-nocookie.com") {
        if (u.pathname === "/watch") {
          id = u.searchParams.get("v") || "";
        } else {
          const m = u.pathname.match(/^\/(?:embed|shorts|live)\/([^/?#]+)/);
          if (m) id = m[1];
        }
      }
      return /^[a-zA-Z0-9_-]{6,20}$/.test(id) ? id : "";
    } catch {
      return "";
    }
  }

  function renderSongMedia(song, displayTitle) {
    const safeUrl = safeHttpUrl(song.audioUrl);
    if (!safeUrl) return "";

    const ytId = extractYoutubeId(safeUrl);
    if (ytId) {
      return `
        <div class="modal-media-section">
          <div class="modal-media-label">${esc(t("videoHeading"))}</div>
          <div class="modal-video-box">
            <iframe
              src="https://www.youtube.com/embed/${esc(ytId)}?rel=0"
              title="${esc(displayTitle)}"
              loading="lazy"
              allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
              allowfullscreen
              referrerpolicy="strict-origin-when-cross-origin"
            ></iframe>
          </div>
        </div>
      `;
    }

    const cleanPath = safeUrl.split(/[?#]/)[0].toLowerCase();
    if (/\.(mp4|webm|m4v)$/.test(cleanPath)) {
      return `
        <div class="modal-media-section">
          <div class="modal-media-label">${esc(t("videoHeading"))}</div>
          <div class="modal-video-box">
            <video controls preload="metadata" src="${esc(safeUrl)}"></video>
          </div>
        </div>
      `;
    }

    if (/\.(mp3|wav|m4a|aac|ogg)$/.test(cleanPath)) {
      return `
        <div class="modal-media-section">
          <div class="modal-media-label">${esc(t("videoHeading"))}</div>
          <audio controls preload="metadata" class="modal-audio-player" src="${esc(safeUrl)}"></audio>
        </div>
      `;
    }

    const isYtSearch = /youtube\.com\/results/i.test(safeUrl);
    return `
      <div class="modal-media-section">
        <div class="modal-media-label">${esc(t("videoHeading"))}</div>
        <div class="modal-source-hint">${esc(t(isYtSearch ? "videoSearchHint" : "externalMediaHint"))}</div>
      </div>
    `;
  }

  function closeLyricsModal() {
    document.getElementById("lyrics-modal").classList.add("hidden");
    document.getElementById("lyrics-modal-body").innerHTML = "";
  }

  function openSongModal(songId) {
    const s = state.songs.find((x) => x.id === songId);
    if (!s) return;
    const displayTitle = state.uiLang === "ar" && s.titleAr ? s.titleAr : s.title;
    const lyrDir = isArabicText(s.lyrics) ? "rtl" : "ltr";
    const safeSourceUrl = safeHttpUrl(s.audioUrl);

    document.getElementById("lyrics-modal-body").innerHTML = `
      <div class="culture-modal-badges">
        <span class="ultras-badge">${esc(s.groupCode || "CA")}</span>
        <span class="culture-group-label">${esc(s.group || "")}</span>
        <span class="culture-date">${esc(s.date || itemYear(s) || "")}</span>
      </div>
      <h2 id="lyrics-modal-title" style="margin:6px 0 4px;">${esc(displayTitle)}</h2>
      ${s.titleAr && s.title !== s.titleAr ? `<div class="culture-subtitle" style="margin-bottom:10px;">${esc(state.uiLang === "ar" ? s.title : s.titleAr)}</div>` : ""}
      <div class="detail-meta" style="margin-bottom:14px;">
        ${s.creator ? `<strong>${esc(t("songCreatorLabel"))}</strong> ${esc(s.creator)} · ` : ""}
        ${s.album ? `<strong>${esc(t("albumLabel"))}</strong> ${esc(s.album)}` : ""}
      </div>
      ${s.story ? `<div class="culture-story-box"><strong>${esc(t("storyLabel"))}</strong><p>${esc(s.story)}</p></div>` : ""}
      ${renderSongMedia(s, displayTitle)}
      <div class="lyrics-full-header">
        <strong>${esc(t("lyricsHeading"))}</strong>
        <button type="button" class="btn-link-muted" id="btn-copy-lyrics">${esc(t("copyLyrics"))}</button>
      </div>
      <pre class="lyrics-full-box" dir="${lyrDir}">${esc(s.lyrics || "—")}</pre>
      ${safeSourceUrl ? `<div class="modal-source-actions"><a href="${esc(safeSourceUrl)}" target="_blank" rel="noopener" class="btn-fcb btn-fcb-red">${esc(t("songSourceLink"))}</a></div>` : ""}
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

  async function fetchKind(apiPath, jsonPath, fallbackGlobal, key) {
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
    return fallbackGlobal || { [key]: [] };
  }

  async function loadAll() {
    const [tifosData, songsData] = await Promise.all([
      fetchKind("/api/public/tifos", "data/tifos.json", window.__CA_TIFOS_DATA__, "tifos"),
      fetchKind("/api/public/songs", "data/songs.json", window.__CA_SONGS_DATA__, "songs")
    ]);

    const rawTifos = Array.isArray(tifosData?.tifos) ? tifosData.tifos : [];
    state.tifos = rawTifos.filter((tf) => tf && String(tf.imageUrl || "").trim().length > 0);
    state.songs = Array.isArray(songsData?.songs) ? songsData.songs : [];
    state.notice = tifosData?.notice || songsData?.notice || "";
    state.loaded = true;

    const noticeEl = document.getElementById("culture-notice");
    if (state.notice) {
      noticeEl.textContent = state.notice;
      noticeEl.classList.remove("hidden");
    }

    fillFilters();
    renderChips();
    setActiveTab(state.activeTab);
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

  document.getElementById("btn-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("btn-lang-ar").addEventListener("click", () => setLanguage("ar"));
  document.getElementById("mob-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("mob-lang-ar").addEventListener("click", () => setLanguage("ar"));

  document.querySelectorAll("[data-culture-tab]").forEach((btn) => {
    btn.addEventListener("click", () => {
      setActiveTab(btn.getAttribute("data-culture-tab"));
    });
  });

  document.getElementById("culture-group-chips").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-group-chip]");
    if (!btn) return;
    document.getElementById("culture-group").value = btn.getAttribute("data-group-chip");
    renderChips();
    render();
  });

  ["culture-search", "culture-group", "culture-year", "culture-sort"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "culture-search" ? "input" : "change", () => {
      if (id === "culture-group") renderChips();
      render();
    });
  });

  document.getElementById("tifos-grid").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-open-tifo]");
    if (btn) openTifoModal(btn.getAttribute("data-open-tifo"));
  });

  document.getElementById("songs-grid").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-open-song]");
    if (btn) openSongModal(btn.getAttribute("data-open-song"));
  });

  document.getElementById("tifo-modal-close").addEventListener("click", () => {
    document.getElementById("tifo-modal").classList.add("hidden");
  });
  document.getElementById("tifo-modal").addEventListener("click", (e) => {
    if (e.target.id === "tifo-modal") document.getElementById("tifo-modal").classList.add("hidden");
  });

  document.getElementById("lyrics-modal-close").addEventListener("click", closeLyricsModal);
  document.getElementById("lyrics-modal").addEventListener("click", (e) => {
    if (e.target.id === "lyrics-modal") closeLyricsModal();
  });

  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      document.getElementById("tifo-modal").classList.add("hidden");
      closeLyricsModal();
      if (!drawer.classList.contains("hidden")) closeDrawer();
    }
  });

  syncPublicAdminVisibility();
  applyLanguage();
  setActiveTab(state.activeTab);
  loadAll();
})();
