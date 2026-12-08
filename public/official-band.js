(function () {
  const I18N = {
    fr: {
      videosTitle: "OFFICIEL & VIDÉOS — CA TV",
      videosDesc: "Communications officielles, conférences de presse, entraînements et temps forts du Club Africain.",
      videosAllCta: "Chaîne YouTube ↗",
      officialHubTitle: "CANAUX OFFICIELS & STATISTIQUES",
      officialHubDesc: "Accès direct aux plateformes officielles du Club Africain et aux données en direct.",
      officialBadge: "Officiel"
    },
    ar: {
      videosTitle: "رسمي وفيديوهات — تلفزة النادي",
      videosDesc: "البلاغات الرسمية، الندوات الصحفية، الحصص التدريبية وأبرز لحظات النادي الإفريقي.",
      videosAllCta: "قناة يوتيوب ↗",
      officialHubTitle: "القنوات الرسمية والإحصائيات",
      officialHubDesc: "روابط مباشرة للصفحات الرسمية للنادي ومنصات الإحصائيات.",
      officialBadge: "رسمي"
    }
  };

  let currentLang = localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr";
  let currentData = window.__CA_NEWS_DATA__ || { articles: [], officialLinks: [] };
  let fetched = false;

  function esc(str) {
    return String(str ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;");
  }

  function pickOfficialItems(articles) {
    const list = Array.isArray(articles) ? articles : [];
    const seen = new Set();
    const picked = [];

    const pushUnique = (item) => {
      if (!item || !item.url || seen.has(item.id || item.url)) return;
      seen.add(item.id || item.url);
      picked.push(item);
    };

    list.filter((a) => a.isVideo && a.thumbnail).forEach(pushUnique);
    if (picked.length < 4) {
      list.filter((a) => a.topic === "official").forEach(pushUnique);
    }
    if (picked.length < 4) {
      list.filter((a) => a.verification === "official").forEach(pushUnique);
    }
    return picked.slice(0, 4);
  }

  function applyBandI18n(lang) {
    const dict = I18N[lang] || I18N.fr;
    const tvSec = document.getElementById("tv-section");
    const chSec = document.getElementById("official-channels");
    [tvSec, chSec].forEach((sec) => {
      if (!sec) return;
      sec.querySelectorAll("[data-i18n]").forEach((el) => {
        const k = el.getAttribute("data-i18n");
        if (dict[k]) el.textContent = dict[k];
      });
    });
  }

  function renderBand(lang, externalData) {
    if (lang) currentLang = lang === "ar" ? "ar" : "fr";
    if (externalData) currentData = externalData;

    applyBandI18n(currentLang);
    const dict = I18N[currentLang] || I18N.fr;

    const videosEl = document.getElementById("videos-list");
    if (videosEl) {
      const items = pickOfficialItems(currentData.articles);
      const canOpenModal = typeof window.openArticleReader === "function";
      videosEl.innerHTML = items.length
        ? items
            .map((v) => {
              const thumb = v.thumbnail || "assets/bg-tifo.jpg";
              const src = currentLang === "ar" ? (v.sourceNameAr || v.sourceName) : v.sourceName;
              const badgeHtml = v.isVideo
                ? `<span class="tv-play-badge" aria-hidden="true">▶</span>`
                : `<span class="tv-official-pill">${esc(dict.officialBadge)}</span>`;
              const inner = `
                  <div class="tv-thumb-wrap">
                    <img src="${esc(thumb)}" alt="${esc(v.title)}" loading="lazy" />
                    ${badgeHtml}
                  </div>
                  <div class="tv-card-body">
                    <div class="tv-card-title">${esc(v.title)}</div>
                    ${src ? `<div class="tv-card-meta">${esc(src)}</div>` : ""}
                  </div>
              `;
              if (canOpenModal && v.id) {
                return `<button type="button" class="tv-card tv-card-btn" data-open-article-id="${escapeAttr(v.id)}" dir="${v.lang === "ar" ? "rtl" : "ltr"}">${inner}</button>`;
              }
              return `<a class="tv-card" href="${escapeAttr(v.url)}" target="_blank" rel="noopener" dir="${v.lang === "ar" ? "rtl" : "ltr"}">${inner}</a>`;
            })
            .join("")
        : `<p class="band-sub">—</p>`;

      if (canOpenModal && !videosEl.dataset.boundModal) {
        videosEl.dataset.boundModal = "1";
        videosEl.addEventListener("click", (e) => {
          const btn = e.target.closest(".tv-card-btn[data-open-article-id]");
          if (btn && typeof window.openArticleReader === "function") {
            window.openArticleReader(btn.getAttribute("data-open-article-id"));
          }
        });
      }
    }

    const linksEl = document.getElementById("official-links-list");
    if (linksEl) {
      const links = Array.isArray(currentData.officialLinks) ? currentData.officialLinks : [];
      linksEl.innerHTML = links
        .map((s) => {
          const label = currentLang === "ar" ? (s.nameAr || s.name) : s.name;
          return `
            <a class="channel-tile" href="${escapeAttr(s.url)}" target="_blank" rel="noopener">
              <span>${esc(label)}</span>
              <span aria-hidden="true">↗</span>
            </a>
          `;
        })
        .join("");
    }
  }

  function escapeAttr(val) {
    return esc(val);
  }

  async function tryFetchNews() {
    if (fetched || window.location.protocol === "file:") return;
    fetched = true;
    const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
    if (isLocalServer) {
      try {
        const res = await fetch("/api/public/news");
        if (res.ok) {
          currentData = await res.json();
          renderBand(currentLang);
          return;
        }
      } catch {
        // fallback below
      }
    }
    try {
      const res2 = await fetch("data/news.json", { cache: "no-store" });
      if (res2.ok) {
        currentData = await res2.json();
        renderBand(currentLang);
      }
    } catch {
      // Fallback already loaded via data/news.js
    }
  }

  window.renderOfficialBand = renderBand;

  window.addEventListener("ca:langchange", (e) => {
    const lang = e.detail && e.detail.lang;
    renderBand(lang || (localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr"));
  });

  // Auto-init on pages that don't load app.js (e.g. stats.html, tifos-chansons.html)
  if (!document.getElementById("articles-list")) {
    renderBand(currentLang);
    tryFetchNews();
  }
})();
