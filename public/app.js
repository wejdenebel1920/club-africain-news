(function () {
  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      menuNews: "Actualités",
      menuStats: "CA Stats",
      menuSongs: "Chansons",
      menuTifos: "Tifos",
      menuTv: "CA TV",
      menuClub: "Club & Canaux",
      utilityTickets: "Billetterie",
      breakingLabel: "FLASH INFO",
      adminLink: "Admin",
      adminFooterLink: "Console d'administration",
      topicAll: "Tout Football",
      topicCaf: "Ligue des Champions CAF",
      topicLigue1: "Ligue 1 & Coupes",
      topicSquad: "Effectif & Infirmerie",
      topicMercato: "Mercato",
      topicOfficial: "Officiel & Vidéos",
      matchcenterStatsCta: "Matchcenter & Stats",
      ticketCta: "Billetterie ↗",
      featuredTitle: "À LA UNE",
      latestNewsTitle: "ACTUALITÉS FOOTBALL",
      searchPlaceholder: "Rechercher un joueur, un match, une actu...",
      langAll: "FR + AR",
      langFrOnly: "Français uniquement",
      langArOnly: "العربية فقط",
      sortFeatured: "Pertinence & À la Une",
      sortDate: "Plus récents d'abord",
      loadMore: "Voir plus d'actualités",
      videosTitle: "CA TV — VIDÉOS OFFICIELLES",
      videosDesc: "Conférences de presse, entraînements et temps forts du Club Africain.",
      videosAllCta: "Chaîne YouTube ↗",
      officialHubTitle: "CANAUX OFFICIELS & STATISTIQUES",
      officialHubDesc: "Accès direct aux plateformes officielles du Club Africain et aux données en direct.",
      footerNote: "Club Africain News — Portail d'actualités football et archives statistiques (FR / عربي).",
      featuredBadge: "À la Une",
      readArticle: "Lire l'article",
      openSource: "Lire sur la source ↗",
      updatedAt: "Mis à jour :",
      articlesUnit: "articles",
      noResults: "Aucune actualité ne correspond à votre recherche.",
      verif: {
        official: "Officiel",
        verified: "Vérifié",
        press: "Presse",
        rumor: "À confirmer"
      },
      topics: {
        caf: "CAF CL",
        ligue1: "Ligue 1 / Coupes",
        squad: "Effectif",
        mercato: "Mercato",
        official: "Officiel"
      }
    },
    ar: {
      skipToContent: "الانتقال إلى المحتوى",
      menuNews: "الأخبار",
      menuStats: "إحصائيات النادي",
      menuSongs: "الأغاني",
      menuTifos: "التيفوهات",
      menuTv: "تلفزة النادي",
      menuClub: "النادي والقنوات",
      utilityTickets: "التذاكر",
      breakingLabel: "خبر عاجل",
      adminLink: "الإدارة",
      adminFooterLink: "لوحة التحكم والإدارة",
      topicAll: "كل كرة القدم",
      topicCaf: "دوري أبطال إفريقيا",
      topicLigue1: "البطولة والكأس",
      topicSquad: "الرصيد البشري والإصابات",
      topicMercato: "الميركاتو",
      topicOfficial: "رسمي وفيديوهات",
      matchcenterStatsCta: "مركز المباريات والإحصائيات",
      ticketCta: "بوابة التذاكر ↗",
      featuredTitle: "أبرز الأخبار",
      latestNewsTitle: "أخبار كرة القدم",
      searchPlaceholder: "ابحث عن لاعب، مباراة، خبر...",
      langAll: "عربي + فرنسي",
      langFrOnly: "الفرنسية فقط",
      langArOnly: "العربية فقط",
      sortFeatured: "الأهم والأبرز",
      sortDate: "الأحدث أولاً",
      loadMore: "عرض المزيد من الأخبار",
      videosTitle: "تلفزة النادي — الفيديوهات الرسمية",
      videosDesc: "الندوات الصحفية، الحصص التدريبية وأبرز لحظات النادي الإفريقي.",
      videosAllCta: "قناة يوتيوب ↗",
      officialHubTitle: "القنوات الرسمية والإحصائيات",
      officialHubDesc: "روابط مباشرة للصفحات الرسمية للنادي ومنصات الإحصائيات.",
      footerNote: "أخبار النادي الإفريقي — بوابة أخبار كرة القدم والأرشيف الإحصائي (عربي / FR).",
      featuredBadge: "خبر رئيسي",
      readArticle: "قراءة المقال",
      openSource: "قراءة من المصدر ↗",
      updatedAt: "آخر تحديث:",
      articlesUnit: "خبر",
      noResults: "لا توجد أخبار مطابقة لبحثك.",
      verif: {
        official: "رسمي",
        verified: "موثوق",
        press: "صحافة",
        rumor: "قيد التأكيد"
      },
      topics: {
        caf: "أبطال إفريقيا",
        ligue1: "البطولة والكأس",
        squad: "الفريق",
        mercato: "ميركاتو",
        official: "رسمي"
      }
    }
  };

  const PAGE_SIZE = 18;

  const state = {
    uiLang: localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr",
    topic: "all",
    articleLang: "all",
    sortBy: "featured",
    query: "",
    limit: PAGE_SIZE,
    data: window.__CA_NEWS_DATA__ || { articles: [], officialLinks: [], site: {}, generatedAt: "" }
  };

  function t(key) {
    return I18N[state.uiLang][key] || key;
  }

  function escapeHtml(str) {
    return String(str || "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function formatDate(iso) {
    if (!iso) return "—";
    try {
      const d = new Date(iso);
      return d.toLocaleString(state.uiLang === "ar" ? "ar-TN" : "fr-TN", {
        day: "2-digit",
        month: "short",
        hour: "2-digit",
        minute: "2-digit",
        hour12: false
      });
    } catch {
      return iso;
    }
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
      const key = el.getAttribute("data-i18n");
      if (I18N[state.uiLang][key]) {
        el.textContent = I18N[state.uiLang][key];
      }
    });

    document.querySelectorAll("[data-i18n-placeholder]").forEach((el) => {
      const key = el.getAttribute("data-i18n-placeholder");
      if (I18N[state.uiLang][key]) {
        el.setAttribute("placeholder", I18N[state.uiLang][key]);
      }
    });

    renderAll();
  }

  function renderSiteChrome() {
    const site = state.data.site || {};
    const isAr = state.uiLang === "ar";

    const title = isAr ? (site.siteTitleAr || "أخبار النادي الإفريقي") : (site.siteTitleFr || "CLUB AFRICAIN");
    const subtitle = isAr
      ? (site.siteSubtitleAr || "بوابة أخبار كرة القدم لجماهير النادي الإفريقي")
      : (site.siteSubtitleFr || "Actualités Football • Portail Clubiste");

    document.getElementById("site-title").textContent = title;
    document.getElementById("site-subtitle").textContent = subtitle;

    const breakingBar = document.getElementById("breaking-bar");
    const spacer = document.getElementById("utility-spacer");
    if (breakingBar) {
      const breakingText = isAr ? (site.breakingAr || site.breakingFr) : (site.breakingFr || site.breakingAr);
      if (site.breakingEnabled && breakingText) {
        breakingBar.classList.remove("hidden");
        if (spacer) spacer.classList.add("hidden");
        const textEl = document.getElementById("breaking-text");
        if (textEl) {
          if (site.breakingUrl) {
            textEl.innerHTML = `<a href="${escapeHtml(site.breakingUrl)}" target="_blank" rel="noopener">${escapeHtml(breakingText)}</a>`;
          } else {
            textEl.textContent = breakingText;
          }
        }
      } else {
        breakingBar.classList.add("hidden");
        if (spacer) spacer.classList.remove("hidden");
      }
    }

    const mb = site.matchBanner || {};
    const bannerEl = document.getElementById("match-banner");
    if (mb.enabled !== false && (mb.titleFr || mb.titleAr)) {
      bannerEl.classList.remove("hidden");
      document.getElementById("match-badge").textContent = isAr ? (mb.badgeAr || mb.badgeFr || "") : (mb.badgeFr || mb.badgeAr || "");
      document.getElementById("match-title").textContent = isAr ? (mb.titleAr || mb.titleFr || "") : (mb.titleFr || mb.titleAr || "");
      document.getElementById("match-meta").textContent = isAr ? (mb.metaAr || mb.metaFr || "") : (mb.metaFr || mb.metaAr || "");
      const ticketBtn = document.getElementById("match-ticket-btn");
      if (mb.ticketUrl) {
        ticketBtn.href = mb.ticketUrl;
        ticketBtn.classList.remove("hidden");
        const utilTicket = document.getElementById("utility-ticket-link");
        if (utilTicket) utilTicket.href = mb.ticketUrl;
      } else {
        ticketBtn.classList.add("hidden");
      }
    } else {
      bannerEl.classList.add("hidden");
    }

    document.getElementById("last-updated-label").textContent = state.data.generatedAt
      ? `${t("updatedAt")} ${formatDate(state.data.generatedAt)}`
      : "";
  }

  function renderArticleTitleAction(article) {
    if (article.body && article.body.trim().length > 0) {
      return `<button type="button" class="open-reader-btn" data-id="${escapeHtml(article.id)}">${escapeHtml(article.title)}</button>`;
    }
    if (article.url) {
      return `<a href="${escapeHtml(article.url)}" target="_blank" rel="noopener">${escapeHtml(article.title)}</a>`;
    }
    return `<span>${escapeHtml(article.title)}</span>`;
  }

  function renderFeatured() {
    const sec = document.getElementById("featured-section");
    const grid = document.getElementById("featured-grid");
    const articles = state.data.articles || [];

    const showFeatured = state.topic === "all" && !state.query.trim() && state.articleLang === "all";
    if (!showFeatured || !articles.length) {
      sec.classList.add("hidden");
      return;
    }

    const pinned = articles.filter((a) => a.featured);
    const pool = pinned.length ? pinned : articles.filter((a) => a.verification === "official" || a.verification === "verified");
    const top = (pool.length >= 3 ? pool : articles).slice(0, 3);

    if (!top.length) {
      sec.classList.add("hidden");
      return;
    }

    sec.classList.remove("hidden");
    const hero = top[0];
    const side = top.slice(1, 3);
    const heroSrc = state.uiLang === "ar" ? (hero.sourceNameAr || hero.sourceName) : hero.sourceName;
    const heroVerif = I18N[state.uiLang].verif[hero.verification] || hero.verification;
    const heroCover = hero.thumbnail || "assets/bg-tifo.jpg";

    const sideHtml = side
      .map((a) => {
        const verif = I18N[state.uiLang].verif[a.verification] || a.verification;
        const topic = I18N[state.uiLang].topics[a.topic] || a.topic;
        const src = state.uiLang === "ar" ? (a.sourceNameAr || a.sourceName) : a.sourceName;
        return `
          <article class="hero-sub-card" dir="${a.lang === "ar" ? "rtl" : "ltr"}">
            <div>
              <div class="article-meta">
                ${a.featured ? `<span class="badge badge-featured">${escapeHtml(t("featuredBadge"))}</span>` : ""}
                <span class="badge badge-${escapeHtml(a.verification)}">${escapeHtml(verif)}</span>
                <span class="badge badge-topic">${escapeHtml(topic)}</span>
              </div>
              <h3>${renderArticleTitleAction(a)}</h3>
            </div>
            <div class="card-footer">
              <span class="source-chip">${escapeHtml(src)}</span>
              <span>${escapeHtml(formatDate(a.publishedAt))}</span>
            </div>
          </article>
        `;
      })
      .join("");

    grid.innerHTML = `
      <article class="hero-lead-card" dir="${hero.lang === "ar" ? "rtl" : "ltr"}">
        <img class="hero-lead-img" src="${escapeHtml(heroCover)}" alt="" />
        <div class="hero-lead-overlay">
          <div class="article-meta">
            <span class="badge badge-featured">${escapeHtml(t("featuredBadge"))}</span>
            <span class="badge badge-${escapeHtml(hero.verification)}">${escapeHtml(heroVerif)}</span>
            <span class="badge badge-lang">${escapeHtml((hero.lang || "").toUpperCase())}</span>
          </div>
          <h2>${renderArticleTitleAction(hero)}</h2>
          ${hero.summary ? `<p class="hero-lead-summary">${escapeHtml(hero.summary)}</p>` : ""}
          <div class="hero-lead-meta">
            <span>${escapeHtml(heroSrc)}</span>
            <span>• ${escapeHtml(formatDate(hero.publishedAt))}</span>
          </div>
        </div>
      </article>
      <div class="hero-side-stack">${sideHtml}</div>
    `;
  }

  function renderFeed() {
    const listEl = document.getElementById("articles-list");
    const q = state.query.trim().toLowerCase();

    let items = (state.data.articles || []).filter((a) => {
      if (state.topic !== "all" && a.topic !== state.topic) return false;
      if (state.articleLang !== "all" && a.lang !== state.articleLang) return false;
      if (q) {
        const hay = `${a.title} ${a.summary} ${a.body || ""} ${a.sourceName} ${a.sourceNameAr}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      return true;
    });

    items.sort((a, b) => {
      if (state.sortBy === "date") {
        return new Date(b.publishedAt) - new Date(a.publishedAt);
      }
      if (Boolean(b.featured) !== Boolean(a.featured)) return b.featured ? 1 : -1;
      const dateDiff = new Date(b.publishedAt) - new Date(a.publishedAt);
      if (Math.abs(dateDiff) > 3600 * 1000 * 12) return dateDiff;
      return (b.score || 0) - (a.score || 0);
    });

    document.getElementById("results-count").textContent = `${items.length} ${t("articlesUnit")}`;

    if (!items.length) {
      listEl.innerHTML = `<div class="empty-card" style="grid-column: 1 / -1;"><p>${escapeHtml(t("noResults"))}</p></div>`;
      document.getElementById("load-more-wrap").classList.add("hidden");
      return;
    }

    const visible = items.slice(0, state.limit);
    const loadMoreWrap = document.getElementById("load-more-wrap");
    if (items.length > visible.length) {
      loadMoreWrap.classList.remove("hidden");
    } else {
      loadMoreWrap.classList.add("hidden");
    }

    listEl.innerHTML = visible
      .map((a) => {
        const verifLabel = I18N[state.uiLang].verif[a.verification] || a.verification;
        const topicLabel = I18N[state.uiLang].topics[a.topic] || a.topic;
        const srcName = state.uiLang === "ar" ? (a.sourceNameAr || a.sourceName) : a.sourceName;

        const mediaHtml = a.thumbnail
          ? `<div class="card-media"><img src="${escapeHtml(a.thumbnail)}" alt="${escapeHtml(a.title)}" loading="lazy" /></div>`
          : "";

        const actionBtn = a.body && a.body.trim().length > 0
          ? `<button type="button" class="read-more-link open-reader-btn" data-id="${escapeHtml(a.id)}">${escapeHtml(t("readArticle"))} →</button>`
          : (a.url ? `<a class="read-more-link" href="${escapeHtml(a.url)}" target="_blank" rel="noopener">${escapeHtml(t("openSource"))}</a>` : "");

        return `
          <article class="fcb-news-card ${a.featured ? "is-featured" : ""}" dir="${a.lang === "ar" ? "rtl" : "ltr"}">
            ${mediaHtml}
            <div class="card-content">
              <div class="article-meta">
                ${a.featured ? `<span class="badge badge-featured">${escapeHtml(t("featuredBadge"))}</span>` : ""}
                <span class="badge badge-${escapeHtml(a.verification)}">${escapeHtml(verifLabel)}</span>
                <span class="badge badge-topic">${escapeHtml(topicLabel)}</span>
                <span class="badge badge-lang">${escapeHtml((a.lang || "").toUpperCase())}</span>
              </div>
              <h3>${renderArticleTitleAction(a)}</h3>
              ${a.summary ? `<p class="card-summary">${escapeHtml(a.summary)}</p>` : ""}
              <div class="card-footer">
                <div>
                  <span class="source-chip">${escapeHtml(srcName)}</span>
                  <span>• ${escapeHtml(formatDate(a.publishedAt))}</span>
                </div>
                ${actionBtn}
              </div>
            </div>
          </article>
        `;
      })
      .join("");
  }

  function renderShowcaseBands() {
    const videos = (state.data.articles || []).filter((a) => a.isVideo && a.thumbnail).slice(0, 4);
    const videosEl = document.getElementById("videos-list");
    videosEl.innerHTML = videos.length
      ? videos
          .map((v) => `
            <a class="tv-card" href="${escapeHtml(v.url)}" target="_blank" rel="noopener" dir="${v.lang === "ar" ? "rtl" : "ltr"}">
              <div class="tv-thumb-wrap">
                <img src="${escapeHtml(v.thumbnail)}" alt="${escapeHtml(v.title)}" loading="lazy" />
                <span class="tv-play-badge" aria-hidden="true">▶</span>
              </div>
              <div class="tv-card-title">${escapeHtml(v.title)}</div>
            </a>
          `)
          .join("")
      : `<p class="band-sub">—</p>`;

    const links = state.data.officialLinks || [];
    document.getElementById("official-links-list").innerHTML = links
      .map((s) => {
        const label = state.uiLang === "ar" ? (s.nameAr || s.name) : s.name;
        return `
          <a class="channel-tile" href="${escapeHtml(s.url)}" target="_blank" rel="noopener">
            <span>${escapeHtml(label)}</span>
            <span aria-hidden="true">↗</span>
          </a>
        `;
      })
      .join("");
  }

  function openReaderModal(articleId) {
    const article = (state.data.articles || []).find((a) => a.id === articleId);
    if (!article) return;

    const verifLabel = I18N[state.uiLang].verif[article.verification] || article.verification;
    const topicLabel = I18N[state.uiLang].topics[article.topic] || article.topic;
    const srcName = state.uiLang === "ar" ? (article.sourceNameAr || article.sourceName) : article.sourceName;

    document.getElementById("modal-content").innerHTML = `
      <div dir="${article.lang === "ar" ? "rtl" : "ltr"}">
        <div class="article-meta">
          <span class="badge badge-${escapeHtml(article.verification)}">${escapeHtml(verifLabel)}</span>
          <span class="badge badge-topic">${escapeHtml(topicLabel)}</span>
        </div>
        <h2 id="modal-title" style="margin: 10px 0 6px;">${escapeHtml(article.title)}</h2>
        <div style="font-size: 0.84rem; color: var(--muted); margin-bottom: 10px;">
          <strong>${escapeHtml(srcName)}</strong> • ${escapeHtml(formatDate(article.publishedAt))}
        </div>
        ${article.thumbnail ? `<img class="modal-thumb" src="${escapeHtml(article.thumbnail)}" alt="${escapeHtml(article.title)}" />` : ""}
        ${article.summary ? `<p style="font-weight: 600; color: var(--ink);">${escapeHtml(article.summary)}</p>` : ""}
        ${article.body ? `<div class="modal-body-text">${escapeHtml(article.body)}</div>` : ""}
        ${article.url ? `<a class="btn-fcb btn-fcb-red" style="margin-top:8px;" href="${escapeHtml(article.url)}" target="_blank" rel="noopener">${escapeHtml(t("openSource"))}</a>` : ""}
      </div>
    `;
    document.getElementById("article-modal").classList.remove("hidden");
  }

  function renderAll() {
    renderSiteChrome();
    renderFeatured();
    renderFeed();
    renderShowcaseBands();
  }

  function syncPublicAdminVisibility() {
    const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
    if (!isLocalServer) {
      document.querySelectorAll('a[href="/admin"]').forEach((el) => el.classList.add("hidden"));
    }
  }

  async function tryLoadFromApi() {
    if (window.location.protocol === "file:") return;
    const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
    if (isLocalServer) {
      try {
        const res = await fetch("/api/public/news");
        if (res.ok) {
          state.data = await res.json();
          renderAll();
          return;
        }
      } catch {
        // fallback below
      }
    }
    try {
      const res2 = await fetch("data/news.json", { cache: "no-store" });
      if (res2.ok) {
        state.data = await res2.json();
        renderAll();
      }
    } catch {
      // Fallback already loaded via data/news.js
    }
  }

  // Mobile Drawer Controls
  const drawer = document.getElementById("mobile-drawer");
  const menuBtn = document.getElementById("btn-mobile-menu");
  const closeBtn = document.getElementById("btn-drawer-close");

  function openDrawer() {
    drawer.classList.remove("hidden");
    menuBtn.setAttribute("aria-expanded", "true");
    closeBtn.focus();
  }

  function closeDrawer() {
    drawer.classList.add("hidden");
    menuBtn.setAttribute("aria-expanded", "false");
    menuBtn.focus();
  }

  menuBtn.addEventListener("click", openDrawer);
  closeBtn.addEventListener("click", closeDrawer);
  document.getElementById("drawer-backdrop").addEventListener("click", closeDrawer);
  document.querySelectorAll(".drawer-anchor").forEach((link) => {
    link.addEventListener("click", closeDrawer);
  });

  document.addEventListener("keydown", (e) => {
    if (e.key === "Escape") {
      if (!drawer.classList.contains("hidden")) closeDrawer();
      const modal = document.getElementById("article-modal");
      if (!modal.classList.contains("hidden")) modal.classList.add("hidden");
    }
  });

  // Language buttons (desktop + mobile)
  document.getElementById("btn-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("btn-lang-ar").addEventListener("click", () => setLanguage("ar"));
  document.getElementById("mob-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("mob-lang-ar").addEventListener("click", () => setLanguage("ar"));

  document.querySelectorAll("#topic-nav .topic-tab").forEach((pill) => {
    pill.addEventListener("click", () => {
      state.topic = pill.getAttribute("data-topic");
      state.limit = PAGE_SIZE;
      document.querySelectorAll("#topic-nav .topic-tab").forEach((p) => p.classList.toggle("active", p === pill));
      renderFeatured();
      renderFeed();
    });
  });

  document.getElementById("search-input").addEventListener("input", (e) => {
    state.query = e.target.value;
    state.limit = PAGE_SIZE;
    renderFeatured();
    renderFeed();
  });
  document.getElementById("article-lang-filter").addEventListener("change", (e) => {
    state.articleLang = e.target.value;
    state.limit = PAGE_SIZE;
    renderFeatured();
    renderFeed();
  });
  document.getElementById("sort-filter").addEventListener("change", (e) => {
    state.sortBy = e.target.value;
    renderFeed();
  });
  document.getElementById("btn-load-more").addEventListener("click", () => {
    state.limit += PAGE_SIZE;
    renderFeed();
  });

  document.addEventListener("click", (e) => {
    const btn = e.target.closest(".open-reader-btn");
    if (btn) {
      openReaderModal(btn.getAttribute("data-id"));
    }
  });

  document.getElementById("modal-close").addEventListener("click", () => {
    document.getElementById("article-modal").classList.add("hidden");
  });
  document.getElementById("article-modal").addEventListener("click", (e) => {
    if (e.target.id === "article-modal") {
      document.getElementById("article-modal").classList.add("hidden");
    }
  });

  syncPublicAdminVisibility();
  applyLanguage();
  tryLoadFromApi();
})();
