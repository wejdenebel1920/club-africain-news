(function () {
  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      menuNews: "Actualités",
      menuStats: "Matchs",
      menuCulture: "Tifos & Chansons",
      menuHistory: "Historique",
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
      officialHubTitle: "CANAUX OFFICIELS & STATISTIQUES",
      officialHubDesc: "Accès direct aux plateformes officielles du Club Africain et aux données en direct.",
      footerNote: "Club Africain News — Portail d'actualités football et archives statistiques (FR / عربي).",
      featuredBadge: "À la Une",
      videoBadge: "Vidéo",
      videosLabel: "Vidéos de l'article",
      photosLabel: "Galerie photos",
      readArticle: "Lire l'article",
      openSource: "Lire sur la source ↗",
      loadingArticle: "Chargement du texte complet…",
      sourceOnlyHint: "Extrait fourni par le flux externe. Retrouvez l'intégralité de l'article sur la source originale :",
      prevSlide: "Actualité précédente",
      nextSlide: "Actualité suivante",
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
      menuStats: "المباريات",
      menuCulture: "التيفوهات والأغاني",
      menuHistory: "التاريخ",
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
      officialHubTitle: "القنوات الرسمية والإحصائيات",
      officialHubDesc: "روابط مباشرة للصفحات الرسمية للنادي ومنصات الإحصائيات.",
      footerNote: "أخبار النادي الإفريقي — بوابة أخبار كرة القدم والأرشيف الإحصائي (عربي / FR).",
      featuredBadge: "خبر رئيسي",
      videoBadge: "فيديو",
      videosLabel: "فيديو المقال",
      photosLabel: "صور المقال",
      readArticle: "قراءة المقال",
      openSource: "قراءة من المصدر ↗",
      loadingArticle: "جاري تحميل النص الكامل للمقال…",
      sourceOnlyHint: "ملخص من المصدر الخارجي. يمكنك قراءة المقال كاملاً عبر الرابط الأصلي:",
      prevSlide: "الخبر السابق",
      nextSlide: "الخبر التالي",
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
    carouselIndex: 0,
    carouselCount: 0,
    carouselTimer: null,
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

    document.getElementById("last-updated-label").textContent = state.data.generatedAt
      ? `${t("updatedAt")} ${formatDate(state.data.generatedAt)}`
      : "";
  }

  function renderArticleTitleAction(article) {
    return `<button type="button" class="open-reader-btn" data-id="${escapeHtml(article.id)}">${escapeHtml(article.title)}</button>`;
  }

  function stopCarouselAuto() {
    if (state.carouselTimer) {
      clearInterval(state.carouselTimer);
      state.carouselTimer = null;
    }
  }

  function startCarouselAuto() {
    stopCarouselAuto();
    if (state.carouselCount <= 1) return;
    state.carouselTimer = setInterval(() => {
      const modal = document.getElementById("article-modal");
      if (modal && !modal.classList.contains("hidden")) return;
      goToCarouselSlide(state.carouselIndex + 1);
    }, 5500);
  }

  function goToCarouselSlide(idx) {
    if (!state.carouselCount) return;
    state.carouselIndex = ((idx % state.carouselCount) + state.carouselCount) % state.carouselCount;
    const track = document.getElementById("featured-carousel-track");
    if (track) {
      track.style.transform = `translateX(-${state.carouselIndex * 100}%)`;
    }
    const counter = document.getElementById("carousel-counter");
    if (counter) {
      counter.textContent = `${state.carouselIndex + 1} / ${state.carouselCount}`;
    }
    document.querySelectorAll("#featured-grid .carousel-dot").forEach((dot, i) => {
      const active = i === state.carouselIndex;
      dot.classList.toggle("active", active);
      dot.setAttribute("aria-selected", String(active));
    });
  }

  function renderFeatured() {
    stopCarouselAuto();
    const sec = document.getElementById("featured-section");
    const grid = document.getElementById("featured-grid");
    const articles = state.data.articles || [];

    const showFeatured = state.topic === "all" && !state.query.trim() && state.articleLang === "all";
    if (!showFeatured || !articles.length) {
      sec.classList.add("hidden");
      state.carouselCount = 0;
      return;
    }

    const sorted = [...articles].sort((a, b) => {
      if (Boolean(b.featured) !== Boolean(a.featured)) return b.featured ? 1 : -1;
      return new Date(b.publishedAt) - new Date(a.publishedAt);
    });
    const top = sorted.slice(0, 6);

    if (!top.length) {
      sec.classList.add("hidden");
      state.carouselCount = 0;
      return;
    }

    sec.classList.remove("hidden");
    state.carouselCount = top.length;
    if (state.carouselIndex >= top.length) state.carouselIndex = 0;

    const slidesHtml = top
      .map((a) => {
        const src = state.uiLang === "ar" ? (a.sourceNameAr || a.sourceName) : a.sourceName;
        const verif = I18N[state.uiLang].verif[a.verification] || a.verification;
        const topic = I18N[state.uiLang].topics[a.topic] || a.topic;
        const cover = a.thumbnail || "assets/bg-tifo.jpg";
        return `
          <div class="hero-carousel-slide">
            <article class="hero-lead-card hero-carousel-card" dir="${a.lang === "ar" ? "rtl" : "ltr"}">
              <img class="hero-lead-img" src="${escapeHtml(cover)}" alt="" onerror="this.onerror=null;this.src='assets/bg-tifo.jpg';" />
              <div class="hero-lead-overlay">
                <div class="article-meta">
                  <span class="badge badge-featured">${escapeHtml(t("featuredBadge"))}</span>
                  <span class="badge badge-${escapeHtml(a.verification)}">${escapeHtml(verif)}</span>
                  <span class="badge badge-topic">${escapeHtml(topic)}</span>
                  <span class="badge badge-lang">${escapeHtml((a.lang || "").toUpperCase())}</span>
                </div>
                <h2>${renderArticleTitleAction(a)}</h2>
                ${a.summary ? `<p class="hero-lead-summary">${escapeHtml(a.summary)}</p>` : ""}
                <div class="hero-carousel-foot">
                  <div class="hero-lead-meta">
                    <span>${escapeHtml(src)}</span>
                    <span>• ${escapeHtml(formatDate(a.publishedAt))}</span>
                  </div>
                  <div class="hero-carousel-actions">
                    <button type="button" class="btn-fcb btn-fcb-red open-reader-btn" data-id="${escapeHtml(a.id)}">${escapeHtml(t("readArticle"))} →</button>
                    ${a.url ? `<a class="btn-fcb btn-fcb-outline-light" href="${escapeHtml(a.url)}" target="_blank" rel="noopener">${escapeHtml(t("openSource"))}</a>` : ""}
                  </div>
                </div>
              </div>
            </article>
          </div>
        `;
      })
      .join("");

    const dotsHtml = top
      .map((a, idx) => `<button type="button" class="carousel-dot ${idx === state.carouselIndex ? "active" : ""}" data-slide-to="${idx}" aria-label="${escapeHtml(a.title)}" aria-selected="${idx === state.carouselIndex}"></button>`)
      .join("");

    grid.innerHTML = `
      <div class="hero-carousel" role="region" aria-roledescription="carousel" aria-label="${escapeHtml(t("featuredTitle"))}">
        <div class="hero-carousel-viewport" dir="ltr">
          <div id="featured-carousel-track" class="hero-carousel-track" style="transform: translateX(-${state.carouselIndex * 100}%);">
            ${slidesHtml}
          </div>
          ${top.length > 1 ? `
            <button type="button" class="carousel-nav-btn prev" id="carousel-prev" aria-label="${escapeHtml(t("prevSlide"))}">‹</button>
            <button type="button" class="carousel-nav-btn next" id="carousel-next" aria-label="${escapeHtml(t("nextSlide"))}">›</button>
          ` : ""}
        </div>
        ${top.length > 1 ? `
          <div class="carousel-controls-bar">
            <div class="carousel-dots" role="tablist">${dotsHtml}</div>
            <span id="carousel-counter" class="carousel-counter">${state.carouselIndex + 1} / ${top.length}</span>
          </div>
        ` : ""}
      </div>
    `;

    const carouselEl = grid.querySelector(".hero-carousel");
    if (carouselEl && top.length > 1) {
      const prevBtn = document.getElementById("carousel-prev");
      const nextBtn = document.getElementById("carousel-next");
      if (prevBtn) prevBtn.addEventListener("click", () => { goToCarouselSlide(state.carouselIndex - 1); startCarouselAuto(); });
      if (nextBtn) nextBtn.addEventListener("click", () => { goToCarouselSlide(state.carouselIndex + 1); startCarouselAuto(); });
      carouselEl.querySelectorAll(".carousel-dot").forEach((dot) => {
        dot.addEventListener("click", () => {
          goToCarouselSlide(Number(dot.getAttribute("data-slide-to") || 0));
          startCarouselAuto();
        });
      });

      let touchStartX = null;
      const viewport = carouselEl.querySelector(".hero-carousel-viewport");
      viewport.addEventListener("touchstart", (e) => { touchStartX = e.changedTouches[0].clientX; }, { passive: true });
      viewport.addEventListener("touchend", (e) => {
        if (touchStartX === null) return;
        const dx = e.changedTouches[0].clientX - touchStartX;
        touchStartX = null;
        if (Math.abs(dx) > 40) {
          goToCarouselSlide(state.carouselIndex + (dx < 0 ? 1 : -1));
          startCarouselAuto();
        }
      }, { passive: true });

      carouselEl.addEventListener("mouseenter", stopCarouselAuto);
      carouselEl.addEventListener("mouseleave", startCarouselAuto);
      startCarouselAuto();
    }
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
          ? `<div class="card-media"><img src="${escapeHtml(a.thumbnail)}" alt="${escapeHtml(a.title)}" loading="lazy" onerror="const m=this.closest('.card-media');if(m)m.remove();" />${(a.isVideo || (Array.isArray(a.videos) && a.videos.length)) ? `<span class="card-video-badge">▶ ${escapeHtml(t("videoBadge"))}</span>` : ""}</div>`
          : "";

        const actionBtn = `<button type="button" class="read-more-link open-reader-btn" data-id="${escapeHtml(a.id)}">${escapeHtml(t("readArticle"))} →</button>`;

        return `
          <article class="fcb-news-card ${a.featured ? "is-featured" : ""}" dir="${a.lang === "ar" ? "rtl" : "ltr"}">
            ${mediaHtml}
            <div class="card-content">
              <div class="article-meta">
                ${a.featured ? `<span class="badge badge-featured">${escapeHtml(t("featuredBadge"))}</span>` : ""}
                <span class="badge badge-${escapeHtml(a.verification)}">${escapeHtml(verifLabel)}</span>
                <span class="badge badge-topic">${escapeHtml(topicLabel)}</span>
                ${(!a.thumbnail && (a.isVideo || (Array.isArray(a.videos) && a.videos.length))) ? `<span class="badge badge-featured">▶ ${escapeHtml(t("videoBadge"))}</span>` : ""}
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

  function buildArticleVideosList(article) {
    const raw = Array.isArray(article.videos)
      ? [...article.videos]
      : (article.videos && typeof article.videos === "object" ? [article.videos] : []);
    if (article.isVideo && !raw.length && article.url) {
      const m = String(article.url).match(/(?:youtube\.com\/(?:watch\?(?:[^#]*&)?v=|shorts\/|embed\/)|youtu\.be\/)([A-Za-z0-9_-]{11})/i);
      if (m) {
        raw.push({
          type: "youtube",
          url: article.url,
          embedUrl: `https://www.youtube.com/embed/${m[1]}`
        });
      }
    }
    return raw.filter((v) => v && /^https:\/\//i.test(String(v.embedUrl || v.url || "")));
  }

  function renderModalVideosHtml(article) {
    const videos = buildArticleVideosList(article);
    if (!videos.length) return "";
    const items = videos
      .map((v) => {
        const src = String(v.embedUrl || v.url || "");
        if (v.type === "video") {
          return `<div class="modal-video-box"><video controls preload="metadata" playsinline src="${escapeHtml(src)}"></video></div>`;
        }
        return `<div class="modal-video-box"><iframe src="${escapeHtml(src)}" title="${escapeHtml(article.title)}" loading="lazy" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture" allowfullscreen referrerpolicy="strict-origin-when-cross-origin"></iframe></div>`;
      })
      .join("");
    return `<div class="modal-media-section"><div class="modal-media-label">▶ ${escapeHtml(t("videosLabel"))}</div>${items}</div>`;
  }

  function renderModalGalleryHtml(article) {
    const imgs = Array.isArray(article.images)
      ? article.images
      : (typeof article.images === "string" && article.images ? [article.images] : []);
    const extra = imgs.filter((u) => u && /^https?:\/\//i.test(u) && u !== article.thumbnail);
    if (!extra.length) return "";
    const grid = extra
      .slice(0, 8)
      .map((u) => `<a class="modal-gallery-item" href="${escapeHtml(u)}" target="_blank" rel="noopener"><img src="${escapeHtml(u)}" alt="${escapeHtml(article.title)}" loading="lazy" onerror="const p=this.closest('.modal-gallery-item');if(p)p.remove();" /></a>`)
      .join("");
    return `<div class="modal-media-section"><div class="modal-media-label">${escapeHtml(t("photosLabel"))}</div><div class="modal-gallery-grid">${grid}</div></div>`;
  }

  function renderModalBodyHtml(bodyText) {
    const blocks = String(bodyText || "")
      .split(/\n{2,}/)
      .map((p) => p.trim())
      .filter(Boolean);
    if (!blocks.length) return "";
    return `<div class="modal-body-text">${blocks.map((p) => `<p>${escapeHtml(p)}</p>`).join("")}</div>`;
  }

  async function openReaderModal(articleId) {
    const article = (state.data.articles || []).find((a) => a.id === articleId);
    if (!article) return;

    const verifLabel = I18N[state.uiLang].verif[article.verification] || article.verification;
    const topicLabel = I18N[state.uiLang].topics[article.topic] || article.topic;
    const srcName = state.uiLang === "ar" ? (article.sourceNameAr || article.sourceName) : article.sourceName;
    const hasBody = Boolean(article.body && article.body.trim().length > 0);
    const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
    const videosHtml = renderModalVideosHtml(article);
    const galleryHtml = renderModalGalleryHtml(article);

    document.getElementById("modal-content").innerHTML = `
      <div dir="${article.lang === "ar" ? "rtl" : "ltr"}">
        <div class="article-meta">
          ${article.featured ? `<span class="badge badge-featured">${escapeHtml(t("featuredBadge"))}</span>` : ""}
          <span class="badge badge-${escapeHtml(article.verification)}">${escapeHtml(verifLabel)}</span>
          <span class="badge badge-topic">${escapeHtml(topicLabel)}</span>
        </div>
        <h2 id="modal-title" style="margin: 10px 0 6px;">${escapeHtml(article.title)}</h2>
        <div style="font-size: 0.84rem; color: var(--muted); margin-bottom: 10px;">
          <strong>${escapeHtml(srcName)}</strong> • ${escapeHtml(formatDate(article.publishedAt))}
        </div>
        <div id="modal-video-slot">${videosHtml}</div>
        <div id="modal-thumb-slot">
          ${(!videosHtml && article.thumbnail) ? `<img class="modal-thumb" src="${escapeHtml(article.thumbnail)}" alt="${escapeHtml(article.title)}" onerror="this.remove();" />` : ""}
        </div>
        ${article.summary ? `<p style="font-weight: 600; color: var(--ink);">${escapeHtml(article.summary)}</p>` : ""}
        <div id="modal-body-slot">
          ${hasBody
            ? renderModalBodyHtml(article.body)
            : (isLocalServer && article.url
                ? `<div class="modal-loading-note">${escapeHtml(t("loadingArticle"))}</div>`
                : (!videosHtml ? `<div class="modal-source-hint">${escapeHtml(t("sourceOnlyHint"))}</div>` : ""))}
        </div>
        <div id="modal-gallery-slot">${galleryHtml}</div>
        ${article.url ? `<div id="modal-source-actions" class="modal-source-actions"><a class="btn-fcb btn-fcb-red" href="${escapeHtml(article.url)}" target="_blank" rel="noopener">${escapeHtml(t("openSource"))}</a></div>` : ""}
      </div>
    `;
    document.getElementById("article-modal").classList.remove("hidden");

    if (!hasBody && isLocalServer && article.url) {
      try {
        const res = await fetch(`/api/public/article-content?id=${encodeURIComponent(article.id)}&url=${encodeURIComponent(article.url)}`);
        if (res.ok) {
          const payload = await res.json();
          const bodySlot = document.getElementById("modal-body-slot");
          const thumbSlot = document.getElementById("modal-thumb-slot");
          const videoSlot = document.getElementById("modal-video-slot");
          const gallerySlot = document.getElementById("modal-gallery-slot");
          const actionsSlot = document.getElementById("modal-source-actions");
          if (payload.url && !/^https?:\/\/news\.google\.com\//i.test(payload.url)) {
            article.url = payload.url;
            if (actionsSlot) {
              actionsSlot.innerHTML = `<a class="btn-fcb btn-fcb-red" href="${escapeHtml(payload.url)}" target="_blank" rel="noopener">${escapeHtml(t("openSource"))}</a>`;
            }
          }
          if (Array.isArray(payload.videos) && payload.videos.length) {
            article.videos = payload.videos;
            if (videoSlot) videoSlot.innerHTML = renderModalVideosHtml(article);
          }
          if (payload.thumbnail && !article.thumbnail) {
            article.thumbnail = payload.thumbnail;
            if (thumbSlot && !(videoSlot && videoSlot.innerHTML.trim())) {
              thumbSlot.innerHTML = `<img class="modal-thumb" src="${escapeHtml(payload.thumbnail)}" alt="${escapeHtml(article.title)}" onerror="this.remove();" />`;
            }
          }
          if (Array.isArray(payload.images) && payload.images.length) {
            article.images = payload.images;
            if (gallerySlot) gallerySlot.innerHTML = renderModalGalleryHtml(article);
          }
          if (payload.body && payload.body.trim().length > 0 && bodySlot) {
            article.body = payload.body;
            bodySlot.innerHTML = renderModalBodyHtml(payload.body);
          } else if (bodySlot && !(videoSlot && videoSlot.innerHTML.trim())) {
            bodySlot.innerHTML = `<div class="modal-source-hint">${escapeHtml(t("sourceOnlyHint"))}</div>`;
          } else if (bodySlot) {
            bodySlot.innerHTML = "";
          }
        }
      } catch {
        const bodySlot = document.getElementById("modal-body-slot");
        if (bodySlot) {
          bodySlot.innerHTML = `<div class="modal-source-hint">${escapeHtml(t("sourceOnlyHint"))}</div>`;
        }
      }
    }
  }

  window.openArticleReader = openReaderModal;

  function renderAll() {
    renderSiteChrome();
    renderFeatured();
    renderFeed();
    if (window.renderOfficialBand) {
      window.renderOfficialBand(state.uiLang, state.data);
    }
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
