(function () {
  const CA_TEAM_ID = 1899;

  const I18N = {
    fr: {
      skipToContent: "Aller au contenu",
      statsUtilityTag: "MATCHCENTER • CLASSEMENTS, ARCHIVES & PRÉDICTIONS",
      utilityTickets: "Billetterie",
      menuNews: "Actualités",
      menuStats: "Matchs",
      menuCulture: "Tifos & Chansons",
      menuHistory: "Historique",
      menuTv: "CA TV",
      menuClub: "Club & Canaux",
      adminLink: "Admin",
      adminFooterLink: "Console d'administration",
      statsHeaderSub: "Matchs • Matchcenter & Archives",
      archiveTitle: "MATCHS & ARCHIVES",
      archiveSubtitle: "Classements en direct, calendrier & prédictions, statistiques collectives, compositions et notes des joueurs.",
      loadingArchives: "Chargement des archives…",
      archivesUpdatedAt: "Mis à jour :",
      kpiMatches: "Matchs archivés",
      kpiRank: "Rang Ligue 1",
      kpiPoints: "Points (L1)",
      kpiForm: "Forme récente",
      upcomingTitle: "Prochains matchs & Prédictions IA",
      showAllUpcoming: "Voir tout le calendrier",
      showLessUpcoming: "Réduire",
      liveNow: "EN DIRECT",
      tabMatches: "Matchs & Archives",
      tabStandings: "Classements",
      tabSquad: "Effectif & Leaders",
      searchOpponentPh: "Rechercher un adversaire ou une équipe...",
      allCompetitions: "Toutes les compétitions",
      allSeasons: "Toutes les saisons",
      allOutcomes: "Tous les résultats",
      outcomeWin: "Victoires",
      outcomeDraw: "Nuls",
      outcomeLoss: "Défaites",
      badgeWin: "Victoire",
      badgeDraw: "Nul",
      badgeLoss: "Défaite",
      loading: "Chargement…",
      loadError: "Impossible de charger les archives pour le moment.",
      noMatches: "Aucun match ne correspond à ces filtres.",
      showDetails: "Voir la fiche détaillée",
      hideDetails: "Masquer la fiche",
      matchSheet: "Fiche détaillée du match",
      venueUnknown: "Stade non renseigné",
      scorerLabel: "Buteurs :",
      scorerUnknown: "Aucun / non renseigné",
      htLabel: "MT",
      collectiveStats: "Statistiques collectives",
      indicatorCol: "Indicateur",
      matchEvents: "Événements du match",
      noEvents: "Aucun événement détaillé disponible",
      lineupsTitle: "Compositions & Formations",
      startersLabel: "Titulaires",
      subsLabel: "Remplaçants",
      playerRatingsTitle: "Notes & Performances des joueurs",
      playerCol: "Joueur",
      posCol: "Poste",
      minCol: "Min",
      gaCol: "B / PD",
      shotsCol: "Tirs",
      passCol: "Passes",
      ratingCol: "Note",
      unavailable: "Indisponible",
      ratingsUnavailable: "Notes individuelles indisponibles pour ce match.",
      defaultRatingsNote: "Les statistiques individuelles détaillées ne sont pas disponibles.",
      sourcesLabel: "Sources :",
      sourceUnspecified: "Non précisée",
      sourceWord: "Source",
      predTitle: "Probabilités IA (Bzzoiro)",
      predHome: "Dom.",
      predDraw: "Nul",
      predAway: "Ext.",
      predLikelyScore: "Score probable :",
      predXg: "xG attendus :",
      h2hLabel: "Confrontations :",
      postponedBadge: "Reporté",
      standingsL1Title: "Classement — Tunisian Ligue Professionnelle 1",
      standingsCafTitle: "Classement — CAF Champions League",
      standingsUnavailable: "Classement indisponible.",
      colPos: "#",
      colTeam: "Équipe",
      colPlayed: "J",
      colWon: "V",
      colDrawn: "N",
      colLost: "D",
      colGoals: "BP:BC",
      colGd: "Diff",
      colXgd: "xGD",
      colPts: "Pts",
      colForm: "Forme",
      formOverallTitle: "Bilan 10 derniers matchs",
      formHomeTitle: "À domicile",
      formAwayTitle: "À l'extérieur",
      avgPossession: "Possession moy.",
      avgXg: "xG / match",
      avgShots: "Tirs / match",
      avgPassAcc: "Précision passes",
      ptsPerMatch: "Pts / match",
      leadersCaScorers: "Meilleurs buteurs CA (L1)",
      leadersCaAssists: "Meilleurs passeurs CA (L1)",
      leadersCaCards: "Cartons jaunes CA (L1)",
      leadersL1Scorers: "Top Buteurs — Ligue 1",
      noLeadersData: "Aucune donnée disponible.",
      matchesShort: "M",
      staffTitle: "Staff Technique",
      squadTitle: "Effectif Club Africain",
      squadSearchPh: "Filtrer un joueur...",
      allPositions: "Tous les postes",
      posG: "Gardiens",
      posD: "Défenseurs",
      posM: "Milieux",
      posF: "Attaquants",
      availOk: "Disponible",
      availInjured: "Blessé",
      appsLabel: "Matchs (365j)",
      statsFooterNote: "Matchs — Archive indépendante et non officielle alimentée par Bzzoiro Sports Data (API v2) et nos archives vérifiées."
    },
    ar: {
      skipToContent: "الانتقال إلى المحتوى",
      statsUtilityTag: "مركز المباريات • الترتيب، الأرشيف والتوقعات",
      utilityTickets: "التذاكر",
      menuNews: "الأخبار",
      menuStats: "المباريات",
      menuCulture: "التيفوهات والأغاني",
      menuHistory: "التاريخ",
      menuTv: "تلفزة النادي",
      menuClub: "النادي والقنوات",
      adminLink: "الإدارة",
      adminFooterLink: "لوحة التحكم والإدارة",
      statsHeaderSub: "المباريات • مركز المباريات والأرشيف",
      archiveTitle: "المباريات والأرشيف",
      archiveSubtitle: "الترتيب المباشر، الرزنامة والتوقعات، الإحصائيات الجماعية، التشكيلات وتقييمات اللاعبين.",
      loadingArchives: "جاري تحميل الأرشيف…",
      archivesUpdatedAt: "آخر تحديث:",
      kpiMatches: "المباريات المؤرشفة",
      kpiRank: "الترتيب (الرابطة 1)",
      kpiPoints: "النقاط",
      kpiForm: "السلسلة الأخيرة",
      upcomingTitle: "المباريات القادمة وتوقعات الذكاء الاصطناعي",
      showAllUpcoming: "عرض كامل الرزنامة",
      showLessUpcoming: "عرض أقل",
      liveNow: "مباشر الآن",
      tabMatches: "المباريات والأرشيف",
      tabStandings: "الترتيب",
      tabSquad: "الرصيد البشري والهدافون",
      searchOpponentPh: "ابحث عن منافس أو فريق...",
      allCompetitions: "كل المسابقات",
      allSeasons: "كل المواسم",
      allOutcomes: "كل النتائج",
      outcomeWin: "انتصارات",
      outcomeDraw: "تعادلات",
      outcomeLoss: "هزائم",
      badgeWin: "فوز",
      badgeDraw: "تعادل",
      badgeLoss: "هزيمة",
      loading: "جاري التحميل…",
      loadError: "تعذر تحميل الأرشيف حالياً.",
      noMatches: "لا توجد مباريات مطابقة لمعايير البحث.",
      showDetails: "عرض البطاقة المفصلة",
      hideDetails: "إخفاء التفاصيل",
      matchSheet: "البطاقة المفصلة للمباراة",
      venueUnknown: "الملعب غير محدد",
      scorerLabel: "الأهداف:",
      scorerUnknown: "غير متوفر",
      htLabel: "الشوط 1",
      collectiveStats: "الإحصائيات الجماعية",
      indicatorCol: "المؤشر",
      matchEvents: "أحداث المباراة",
      noEvents: "لا توجد أحداث مفصلة",
      lineupsTitle: "التشكيلة والرسم التكتيكي",
      startersLabel: "الأساسيون",
      subsLabel: "البدلاء",
      playerRatingsTitle: "تقييمات وأداء اللاعبين",
      playerCol: "اللاعب",
      posCol: "المركز",
      minCol: "دق",
      gaCol: "أ / ت",
      shotsCol: "تسديد",
      passCol: "تمريرات",
      ratingCol: "التقييم",
      unavailable: "غير متوفر",
      ratingsUnavailable: "التقييمات الفردية غير متوفرة لهذه المباراة.",
      defaultRatingsNote: "الإحصائيات الفردية المفصلة غير متوفرة.",
      sourcesLabel: "المصادر:",
      sourceUnspecified: "غير محددة",
      sourceWord: "مصدر",
      predTitle: "توقعات الذكاء الاصطناعي",
      predHome: "المضيف",
      predDraw: "تعادل",
      predAway: "الضيف",
      predLikelyScore: "النتيجة الأقرب:",
      predXg: "الأهداف المتوقعة:",
      h2hLabel: "المواجهات المباشرة:",
      postponedBadge: "مؤجلة",
      standingsL1Title: "ترتيب الرابطة المحترفة الأولى",
      standingsCafTitle: "ترتيب دوري أبطال إفريقيا",
      standingsUnavailable: "الترتيب غير متوفر حالياً.",
      colPos: "#",
      colTeam: "الفريق",
      colPlayed: "ل",
      colWon: "ف",
      colDrawn: "ت",
      colLost: "ه",
      colGoals: "له:عليه",
      colGd: "فارق",
      colXgd: "xGD",
      colPts: "نقاط",
      colForm: "الشكل",
      formOverallTitle: "حصيلة آخر 10 مباريات",
      formHomeTitle: "في الميدان",
      formAwayTitle: "خارج الميدان",
      avgPossession: "معدل الاستحواذ",
      avgXg: "xG / مباراة",
      avgShots: "تسديدات / مباراة",
      avgPassAcc: "دقة التمرير",
      ptsPerMatch: "نقاط / مباراة",
      leadersCaScorers: "هدافو النادي الإفريقي (الرابطة 1)",
      leadersCaAssists: "أفضل الممررين (الرابطة 1)",
      leadersCaCards: "البطاقات الصفراء (الرابطة 1)",
      leadersL1Scorers: "هدافو الرابطة المحترفة الأولى",
      noLeadersData: "لا توجد معطيات متوفرة.",
      matchesShort: "م",
      staffTitle: "الإطار الفني",
      squadTitle: "الرصيد البشري للنادي الإفريقي",
      squadSearchPh: "ابحث عن لاعب...",
      allPositions: "كل المراكز",
      posG: "حراس المرمى",
      posD: "المدافعون",
      posM: "وسط الميدان",
      posF: "المهاجمون",
      availOk: "جاهز",
      availInjured: "مصاب",
      appsLabel: "مشاركات (365ي)",
      statsFooterNote: "المباريات — أرشيف مستقل وغير رسمي مدعوم ببيانات Bzzoiro Sports Data."
    }
  };

  const state = {
    uiLang: localStorage.getItem("ca_ui_lang") === "ar" ? "ar" : "fr",
    activeTab: "matches",
    activeCafGroup: null,
    showAllUpcoming: false,
    data: null,
    notice: "",
    matches: [],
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

  function seasonOf(date) {
    if (!date) return "—";
    const d = new Date(date + "T00:00:00");
    if (Number.isNaN(d.getTime())) return "—";
    const y = d.getFullYear();
    return d.getMonth() >= 6 ? `${y}/${y + 1}` : `${y - 1}/${y}`;
  }

  function formatDateTime(iso) {
    if (!iso) return "—";
    try {
      return new Date(iso).toLocaleString(state.uiLang === "ar" ? "ar-TN" : "fr-TN", {
        day: "2-digit",
        month: "short",
        year: "numeric",
        hour: "2-digit",
        minute: "2-digit"
      });
    } catch {
      return iso;
    }
  }

  function parseScorePair(scoreStr) {
    if (!scoreStr) return null;
    const m = String(scoreStr).match(/(\d+)\s*[–-]\s*(\d+)/);
    if (!m) return null;
    return [Number(m[1]), Number(m[2])];
  }

  function getCaOutcome(m) {
    const pair = parseScorePair(m.score);
    if (!pair) return "";
    const home = (m.home_team || "").toLowerCase();
    const away = (m.away_team || "").toLowerCase();
    const isCaHome = m.is_ca_home === true || home.includes("club africain");
    const isCaAway = m.is_ca_home === false || away.includes("club africain");
    if (!isCaHome && !isCaAway) return "";
    const caGoals = isCaHome ? pair[0] : pair[1];
    const oppGoals = isCaHome ? pair[1] : pair[0];
    if (caGoals > oppGoals) return "W";
    if (caGoals < oppGoals) return "L";
    return "D";
  }

  function renderFormPills(formStr) {
    if (!formStr) return "—";
    return String(formStr)
      .split("")
      .map((ch) => {
        const cls = ch === "W" ? "fp-w" : ch === "D" ? "fp-d" : ch === "L" ? "fp-l" : "";
        const label = state.uiLang === "fr"
          ? (ch === "W" ? "V" : ch === "D" ? "N" : ch === "L" ? "D" : ch)
          : ch;
        return `<span class="form-pill ${cls}" title="${esc(ch)}">${esc(label)}</span>`;
      })
      .join("");
  }

  function parseNum(v) {
    if (typeof v === "number") return v;
    const s = String(v || "").replace("%", "").replace(",", ".").trim();
    const match = s.match(/^(-?\d+(?:\.\d+)?)/);
    return match ? Number(match[1]) : null;
  }

  function ratingClass(ratingVal) {
    const n = parseNum(ratingVal);
    if (n === null) return "rat-na";
    if (n >= 7.5) return "rat-high";
    if (n >= 6.5) return "rat-mid";
    return "rat-low";
  }

  function isCaTeamName(name, teamId) {
    if (Number(teamId) === CA_TEAM_ID) return true;
    return String(name || "").toLowerCase().includes("club africain");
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

    window.dispatchEvent(new CustomEvent("ca:langchange", { detail: { lang: state.uiLang } }));

    if (state.loaded) {
      renderAll();
    }
  }

  function renderHeroKpis() {
    const data = state.data || {};
    document.getElementById("kpi-matches").textContent = String(state.matches.length);

    const l1Rows = data.standings?.ligue1?.standings || [];
    const caRow = l1Rows.find((r) => isCaTeamName(r.team_name, r.team_id));
    if (caRow) {
      document.getElementById("kpi-rank").textContent = state.uiLang === "fr" ? `${caRow.position}e` : `#${caRow.position}`;
      document.getElementById("kpi-points").textContent = String(caRow.pts ?? "—");
    } else {
      document.getElementById("kpi-rank").textContent = "—";
      document.getElementById("kpi-points").textContent = "—";
    }

    const formStr = data.form?.overall?.form || caRow?.form || "";
    const formEl = document.getElementById("kpi-form-pills");
    formEl.innerHTML = formStr ? renderFormPills(formStr.slice(-5)) : "—";

    const updEl = document.getElementById("stats-updated");
    if (data.generatedAt) {
      updEl.textContent = `${t("archivesUpdatedAt")} ${formatDateTime(data.generatedAt)}`;
    } else {
      updEl.textContent = t("tabMatches");
    }
  }

  function renderLiveBanner() {
    const el = document.getElementById("live-match-banner");
    const live = Array.isArray(state.data?.live) ? state.data.live : [];
    if (!live.length) {
      el.classList.add("hidden");
      el.innerHTML = "";
      return;
    }
    el.classList.remove("hidden");
    el.innerHTML = live
      .map((ev) => `
        <div class="live-match-card">
          <span class="live-dot-badge"><span class="live-pulse"></span>${esc(t("liveNow"))} ${ev.current_minute ? `• ${esc(ev.current_minute)}'` : ""}</span>
          <div class="live-match-teams">
            <strong>${esc(ev.home_team)}</strong>
            <span class="live-match-score">${esc(ev.home_score ?? 0)} – ${esc(ev.away_score ?? 0)}</span>
            <strong>${esc(ev.away_team)}</strong>
          </div>
          <span class="live-match-comp">${esc(ev.league_name || "")}</span>
        </div>
      `)
      .join("");
  }

  function renderUpcoming() {
    const sec = document.getElementById("upcoming-section");
    const grid = document.getElementById("upcoming-grid");
    const toggleBtn = document.getElementById("btn-toggle-upcoming");
    const list = Array.isArray(state.data?.upcoming) ? state.data.upcoming : [];

    if (!list.length) {
      sec.classList.add("hidden");
      return;
    }
    sec.classList.remove("hidden");

    if (list.length > 3) {
      toggleBtn.classList.remove("hidden");
      toggleBtn.textContent = state.showAllUpcoming ? t("showLessUpcoming") : `${t("showAllUpcoming")} (${list.length})`;
    } else {
      toggleBtn.classList.add("hidden");
    }

    const visible = state.showAllUpcoming ? list : list.slice(0, 3);
    grid.innerHTML = visible
      .map((u) => {
        const mr = u.prediction?.markets?.match_result;
        const xg = u.prediction?.markets?.expected_goals;
        const likely = u.prediction?.markets?.score?.most_likely;
        const h2h = u.head_to_head;

        const predHtml = mr ? `
          <div class="pred-box">
            <div class="pred-head">
              <span>${esc(t("predTitle"))}</span>
              ${likely ? `<span class="pred-likely">${esc(t("predLikelyScore"))} <strong>${esc(likely)}</strong></span>` : ""}
            </div>
            <div class="pred-bar" role="img" aria-label="${esc(t("predTitle"))}">
              <div class="pred-seg pred-h" style="width:${Number(mr.prob_home || 0)}%"></div>
              <div class="pred-seg pred-d" style="width:${Number(mr.prob_draw || 0)}%"></div>
              <div class="pred-seg pred-a" style="width:${Number(mr.prob_away || 0)}%"></div>
            </div>
            <div class="pred-legend">
              <span>${esc(t("predHome"))} <strong>${esc(mr.prob_home)}%</strong></span>
              <span>${esc(t("predDraw"))} <strong>${esc(mr.prob_draw)}%</strong></span>
              <span>${esc(t("predAway"))} <strong>${esc(mr.prob_away)}%</strong></span>
            </div>
            ${xg && xg.home != null ? `<div class="pred-xg">${esc(t("predXg"))} ${esc(xg.home)} – ${esc(xg.away)}</div>` : ""}
          </div>
        ` : "";

        const h2hHtml = h2h && h2h.total_matches ? `
          <div class="upcoming-h2h">
            ${esc(t("h2hLabel"))} ${esc(h2h.total_matches)}M (${esc(h2h.home_wins)}V · ${esc(h2h.draws)}N · ${esc(h2h.away_wins)}D)
          </div>
        ` : "";

        return `
          <article class="upcoming-card">
            <div class="upcoming-top">
              <span class="upcoming-comp">${esc(u.competition)}</span>
              ${u.status === "postponed" ? `<span class="badge-postponed">${esc(t("postponedBadge"))}</span>` : `<span class="upcoming-date">${esc(formatDateTime(u.event_date))}</span>`}
            </div>
            <div class="upcoming-teams">
              <span class="${isCaTeamName(u.home_team) ? "is-ca-team" : ""}">${esc(u.home_team)}</span>
              <span class="vs-sep">vs</span>
              <span class="${isCaTeamName(u.away_team) ? "is-ca-team" : ""}">${esc(u.away_team)}</span>
            </div>
            <div class="upcoming-meta">
              ${u.round_label ? `<span>${esc(u.round_label)}</span>` : ""}
              ${u.venue ? `<span>📍 ${esc(u.venue)}</span>` : ""}
            </div>
            ${predHtml}
            ${h2hHtml}
          </article>
        `;
      })
      .join("");
  }

  function renderMatchDetails(m, idx) {
    const statRows = Object.entries(m.stats || {})
      .map(([k, v]) => {
        const v0 = v?.[0] ?? "—";
        const v1 = v?.[1] ?? "—";
        const n0 = parseNum(v0);
        const n1 = parseNum(v1);
        let barHtml = "";
        if (n0 !== null && n1 !== null && (n0 + n1) > 0) {
          const pct0 = Math.round((n0 / (n0 + n1)) * 100);
          barHtml = `<div class="stat-compare-bar"><span style="width:${pct0}%"></span></div>`;
        }
        return `
          <tr>
            <td>
              <div class="stat-label-txt">${esc(k)}</div>
              ${barHtml}
            </td>
            <td><strong>${esc(v0)}</strong></td>
            <td><strong>${esc(v1)}</strong></td>
          </tr>
        `;
      })
      .join("");

    const events = (m.events || []).map((x) => `<li>${esc(x)}</li>`).join("");
    const links = (m.sources || [])
      .map((u, j) => `<a href="${esc(u)}" target="_blank" rel="noopener">${esc(t("sourceWord"))} ${j + 1}</a>`)
      .join(" · ");

    let lineupsHtml = "";
    if (m.lineups && (m.lineups.home || m.lineups.away)) {
      const sideCards = ["home", "away"]
        .filter((side) => m.lineups[side])
        .map((side) => {
          const s = m.lineups[side];
          const starters = (s.starters || [])
            .map((p) => `<span class="lu-chip"><strong>#${esc(p.jersey_number ?? "–")}</strong> ${esc(p.name)}${p.captain ? ' <em class="cap-badge">C</em>' : ""}</span>`)
            .join("");
          const subs = (s.substitutes || [])
            .map((p) => `<span class="lu-chip lu-sub">#${esc(p.jersey_number ?? "–")} ${esc(p.name)}</span>`)
            .join("");
          return `
            <div class="lineup-box">
              <div class="lineup-head">
                <strong>${esc(s.team)}</strong>
                ${s.formation ? `<span class="formation-pill">${esc(s.formation)}</span>` : ""}
              </div>
              <div class="lineup-sublabel">${esc(t("startersLabel"))}</div>
              <div class="lineup-chips">${starters || "—"}</div>
              ${subs ? `<div class="lineup-sublabel">${esc(t("subsLabel"))}</div><div class="lineup-chips">${subs}</div>` : ""}
            </div>
          `;
        })
        .join("");

      lineupsHtml = `
        <h3>${esc(t("lineupsTitle"))}</h3>
        <div class="detail-grid">${sideCards}</div>
      `;
    }

    const teams = [...new Set((m.player_stats || []).map((p) => p.team))];
    const playerTables = teams
      .map((team) => {
        const rows = (m.player_stats || [])
          .filter((p) => p.team === team)
          .sort((a, b) => {
            const ra = Number(String(a.rating || "0").replace(",", "."));
            const rb = Number(String(b.rating || "0").replace(",", "."));
            if (rb !== ra) return rb - ra;
            const sa = a.is_starter ? 1 : 0;
            const sb = b.is_starter ? 1 : 0;
            if (sb !== sa) return sb - sa;
            return (b.minutes_played || 0) - (a.minutes_played || 0);
          })
          .map((p) => {
            const hasRich = p.minutes_played !== undefined;
            const ga = hasRich ? `${p.goals || 0} / ${p.assists || 0}` : "—";
            const shots = hasRich ? `${p.shots_on_target || 0}/${p.shots || 0}` : "—";
            const passes = hasRich ? `${p.accurate_pass || 0}/${p.total_pass || 0}` : "—";
            const ratText = p.rating ? `${esc(p.rating)}` : esc(t("unavailable"));
            return `
              <tr>
                <td>
                  ${p.jersey_number ? `<span class="jersey-num">#${esc(p.jersey_number)}</span>` : ""}
                  <strong>${esc(p.name)}</strong>
                  ${p.captain ? '<span class="cap-badge">C</span>' : ""}
                </td>
                <td>${esc(p.position || "—")}</td>
                <td>${hasRich ? `${esc(p.minutes_played)}'` : "—"}</td>
                <td>${esc(ga)}</td>
                <td>${esc(shots)}</td>
                <td>${esc(passes)}</td>
                <td><span class="rating-pill ${ratingClass(p.rating)}">${ratText}</span></td>
              </tr>
            `;
          })
          .join("");

        return `
          <section class="player-table-wrap">
            <h4>${esc(team)}</h4>
            <table class="stats-table player-ratings">
              <thead>
                <tr>
                  <th>${esc(t("playerCol"))}</th>
                  <th>${esc(t("posCol"))}</th>
                  <th>${esc(t("minCol"))}</th>
                  <th>${esc(t("gaCol"))}</th>
                  <th>${esc(t("shotsCol"))}</th>
                  <th>${esc(t("passCol"))}</th>
                  <th>${esc(t("ratingCol"))}</th>
                </tr>
              </thead>
              <tbody>${rows || `<tr><td colspan="7">${esc(t("unavailable"))}</td></tr>`}</tbody>
            </table>
          </section>
        `;
      })
      .join("");

    return `
      <div class="match-detail-panel" id="detail-${idx}" hidden>
        <strong>${esc(t("matchSheet"))}</strong>
        <div class="detail-meta">
          ${esc(m.venue || t("venueUnknown"))} · ${esc(t("scorerLabel"))} ${esc(m.scorer || t("scorerUnknown"))}
        </div>
        <div class="detail-grid">
          <section>
            <h3>${esc(t("collectiveStats"))}</h3>
            <table class="stats-table team-stats">
              <thead>
                <tr>
                  <th>${esc(t("indicatorCol"))}</th>
                  <th>${esc(m.home_team || "Home")}</th>
                  <th>${esc(m.away_team || "Away")}</th>
                </tr>
              </thead>
              <tbody>${statRows || `<tr><td colspan="3">${esc(t("unavailable"))}</td></tr>`}</tbody>
            </table>
          </section>
          <section>
            <h3>${esc(t("matchEvents"))}</h3>
            <ol class="events-list">${events || `<li>${esc(t("noEvents"))}</li>`}</ol>
          </section>
        </div>
        ${lineupsHtml}
        <h3>${esc(t("playerRatingsTitle"))}</h3>
        <div class="player-tables-stack">${playerTables || `<p>${esc(t("ratingsUnavailable"))}</p>`}</div>
        <div class="detail-sources">${esc(m.player_stats_note || t("defaultRatingsNote"))}</div>
        <div class="detail-sources">
          <strong>${esc(t("sourcesLabel"))}</strong> ${esc(m.source_label || t("sourceUnspecified"))}
          ${m.source_note ? `<br>${esc(m.source_note)}` : ""}
          ${links ? `<br>${links}` : ""}
        </div>
      </div>
    `;
  }

  function renderMatches() {
    const q = document.getElementById("stats-search").value.trim().toLowerCase();
    const comp = document.getElementById("stats-competition").value;
    const season = document.getElementById("stats-season").value;
    const outcome = document.getElementById("stats-outcome").value;

    const filtered = state.matches
      .map((m, i) => ({ ...m, _i: i, _outcome: getCaOutcome(m) }))
      .filter((m) => {
        const hay = [m.opponent, m.home_team, m.away_team, m.competition, m.round_label].join(" ").toLowerCase();
        if (q && !hay.includes(q)) return false;
        if (comp && m.competition !== comp) return false;
        if (season && seasonOf(m.date) !== season) return false;
        if (outcome && m._outcome !== outcome) return false;
        return true;
      });

    const listEl = document.getElementById("matches-list");
    if (!filtered.length) {
      listEl.innerHTML = `<div class="empty-card"><p>${esc(t("noMatches"))}</p></div>`;
      return;
    }

    listEl.innerHTML = filtered
      .map((m) => {
        const outBadge = m._outcome === "W"
          ? `<span class="outcome-pill outcome-w">${esc(t("badgeWin"))}</span>`
          : m._outcome === "D"
            ? `<span class="outcome-pill outcome-d">${esc(t("badgeDraw"))}</span>`
            : m._outcome === "L"
              ? `<span class="outcome-pill outcome-l">${esc(t("badgeLoss"))}</span>`
              : "";

        const xgText = Array.isArray(m.xg) && m.xg.length === 2 ? `<div class="match-subscore">xG ${esc(m.xg[0])} – ${esc(m.xg[1])}</div>` : "";
        const htText = m.score_ht ? `<div class="match-subscore">${esc(t("htLabel"))} ${esc(m.score_ht)}</div>` : "";

        return `
          <article class="match-archive-card">
            <div class="match-date">
              <div>${esc(m.date || "—")}</div>
              ${m.round_label ? `<small class="match-round">${esc(m.round_label)}</small>` : ""}
            </div>
            <div class="match-details-col">
              <div class="match-teams">
                <span class="${isCaTeamName(m.home_team) ? "is-ca-team" : ""}">${esc(m.home_team || "Club Africain")}</span>
                <span class="dash-sep">—</span>
                <span class="${isCaTeamName(m.away_team) ? "is-ca-team" : ""}">${esc(m.away_team || m.opponent || "—")}</span>
              </div>
              <div class="match-comp">${esc(m.competition || "")}${m.venue ? ` · ${esc(m.venue)}` : ""}</div>
              <div class="match-badges-row">
                ${outBadge}
                <span class="match-status-pill">${esc(m.status_label || "")}</span>
              </div>
              <div>
                <button class="detail-toggle-btn" type="button" data-match="${m._i}" aria-expanded="false">
                  ${esc(t("showDetails"))}
                </button>
              </div>
            </div>
            <div class="match-score-wrap">
              <div class="match-score-box">${esc(m.score || "—")}</div>
              ${htText}
              ${xgText}
            </div>
            ${renderMatchDetails(m, m._i)}
          </article>
        `;
      })
      .join("");
  }

  function renderStandingsTable(rows, caption) {
    if (!rows || !rows.length) return `<p class="muted-text">${esc(t("standingsUnavailable"))}</p>`;
    return `
      <div class="table-scroll">
        <table class="stats-table standings-table" aria-label="${esc(caption)}">
          <thead>
            <tr>
              <th>${esc(t("colPos"))}</th>
              <th>${esc(t("colTeam"))}</th>
              <th>${esc(t("colPlayed"))}</th>
              <th>${esc(t("colWon"))}</th>
              <th>${esc(t("colDrawn"))}</th>
              <th>${esc(t("colLost"))}</th>
              <th>${esc(t("colGoals"))}</th>
              <th>${esc(t("colGd"))}</th>
              <th>${esc(t("colXgd"))}</th>
              <th>${esc(t("colPts"))}</th>
              <th>${esc(t("colForm"))}</th>
            </tr>
          </thead>
          <tbody>
            ${rows.map((r) => {
              const isCa = isCaTeamName(r.team_name, r.team_id);
              const zoneCls = r.zone?.type === "relegation" ? "zone-rel" : r.zone?.type === "playoff" || r.zone?.type === "champions_league" ? "zone-top" : "";
              const xgdVal = r.xgd !== null && r.xgd !== undefined ? (r.xgd > 0 ? `+${r.xgd}` : `${r.xgd}`) : "—";
              const gdVal = r.gd > 0 ? `+${r.gd}` : `${r.gd}`;
              return `
                <tr class="${isCa ? "row-club-africain" : ""}">
                  <td><span class="pos-cell ${zoneCls}">${esc(r.position)}</span></td>
                  <td class="team-cell"><strong>${esc(r.team_name)}</strong></td>
                  <td>${esc(r.played)}</td>
                  <td>${esc(r.won)}</td>
                  <td>${esc(r.drawn)}</td>
                  <td>${esc(r.lost)}</td>
                  <td>${esc(r.gf)}:${esc(r.ga)}</td>
                  <td>${esc(gdVal)}</td>
                  <td>${esc(xgdVal)}</td>
                  <td><strong>${esc(r.pts)}</strong></td>
                  <td class="form-cell">${renderFormPills(r.form)}</td>
                </tr>
              `;
            }).join("")}
          </tbody>
        </table>
      </div>
    `;
  }

  function renderStandings() {
    const container = document.getElementById("standings-container");
    const st = state.data?.standings || {};
    const l1 = st.ligue1;
    const caf = st.cafCl;

    let html = "";
    if (l1 && Array.isArray(l1.standings)) {
      html += `
        <section class="panel-card">
          <div class="panel-card-head">
            <h2>${esc(t("standingsL1Title"))}</h2>
            <span class="season-chip">${esc(l1.season?.name || "2026/27")}</span>
          </div>
          ${renderStandingsTable(l1.standings, t("standingsL1Title"))}
        </section>
      `;
    }

    if (caf && caf.groups) {
      const groupNames = Object.keys(caf.groups);
      if (!state.activeCafGroup || !caf.groups[state.activeCafGroup]) {
        state.activeCafGroup = caf.ca_group || groupNames[0] || null;
      }
      const tabs = groupNames
        .map((g) => `<button type="button" class="group-pill-btn ${g === state.activeCafGroup ? "active" : ""}" data-caf-group="${esc(g)}">${esc(g)}${g === caf.ca_group ? " ★" : ""}</button>`)
        .join("");

      html += `
        <section class="panel-card">
          <div class="panel-card-head">
            <h2>${esc(t("standingsCafTitle"))}</h2>
            <span class="season-chip">${esc(caf.season?.name || "2026/27")}</span>
          </div>
          <div class="group-pills-row">${tabs}</div>
          ${renderStandingsTable(caf.groups[state.activeCafGroup] || [], state.activeCafGroup || "")}
        </section>
      `;
    }

    container.innerHTML = html || `<div class="empty-card">${esc(t("standingsUnavailable"))}</div>`;
  }

  function renderLeaderCard(title, rows) {
    const items = (rows || []).slice(0, 8);
    return `
      <section class="panel-card">
        <h3>${esc(title)}</h3>
        ${items.length ? `
          <ol class="leader-list">
            ${items.map((p) => `
              <li class="${isCaTeamName(p.team_name, p.team_id) ? "is-ca-leader" : ""}">
                <span class="leader-rank">${esc(p.rank)}</span>
                <div class="leader-info">
                  <strong>${esc(p.player_name)}</strong>
                  <small>${esc(p.team_name || "Club Africain")} · ${esc(p.matches)}${esc(t("matchesShort"))}</small>
                </div>
                <span class="leader-val">${esc(p.value)}</span>
              </li>
            `).join("")}
          </ol>
        ` : `<p class="muted-text">${esc(t("noLeadersData"))}</p>`}
      </section>
    `;
  }

  function renderFormAndLeaders() {
    const form = state.data?.form;
    const formEl = document.getElementById("form-summary-container");
    if (form && form.overall) {
      const ov = form.overall;
      const hm = form.home || {};
      const aw = form.away || {};
      const st = ov.stats || {};
      const poss = st.ball_possession?.average != null ? `${Math.round(st.ball_possession.average)} %` : "—";
      const xg = st.expected_goals?.average != null ? Number(st.expected_goals.average).toFixed(2) : "—";
      const shots = st.total_shots?.average != null ? Number(st.total_shots.average).toFixed(1) : "—";
      const passAcc = st.pass_accuracy_pct?.average != null ? `${Math.round(st.pass_accuracy_pct.average)} %` : "—";

      formEl.innerHTML = `
        <div class="form-stat-card">
          <span>${esc(t("formOverallTitle"))}</span>
          <strong>${esc(ov.won)}V · ${esc(ov.drawn)}N · ${esc(ov.lost)}D</strong>
          <small>${esc(ov.goals_for)}:${esc(ov.goals_against)} · ${esc(ov.points_per_match)} ${esc(t("ptsPerMatch"))}</small>
          <div class="form-pills-row">${renderFormPills(ov.form)}</div>
        </div>
        <div class="form-stat-card">
          <span>${esc(t("formHomeTitle"))} / ${esc(t("formAwayTitle"))}</span>
          <strong>${esc(hm.won ?? 0)}V ${esc(hm.drawn ?? 0)}N ${esc(hm.lost ?? 0)}D</strong>
          <small>${esc(t("formAwayTitle"))}: ${esc(aw.won ?? 0)}V ${esc(aw.drawn ?? 0)}N ${esc(aw.lost ?? 0)}D</small>
        </div>
        <div class="form-stat-card">
          <span>${esc(t("avgPossession"))} / ${esc(t("avgPassAcc"))}</span>
          <strong>${esc(poss)}</strong>
          <small>${esc(t("avgPassAcc"))}: ${esc(passAcc)}</small>
        </div>
        <div class="form-stat-card">
          <span>${esc(t("avgXg"))} / ${esc(t("avgShots"))}</span>
          <strong>${esc(xg)} xG</strong>
          <small>${esc(t("avgShots"))}: ${esc(shots)}</small>
        </div>
      `;
    } else {
      formEl.innerHTML = "";
    }

    const ld = state.data?.leaders || {};
    document.getElementById("leaders-container").innerHTML = [
      renderLeaderCard(t("leadersCaScorers"), ld.ca_scorers),
      renderLeaderCard(t("leadersCaAssists"), ld.ca_assists),
      renderLeaderCard(t("leadersCaCards"), ld.ca_yellowcards),
      renderLeaderCard(t("leadersL1Scorers"), ld.ligue1_scorers)
    ].join("");
  }

  function renderTechnicalStaff() {
    const block = document.getElementById("staff-block");
    const grid = document.getElementById("staff-grid");
    if (!block || !grid) return;

    const staff = Array.isArray(state.data?.technical_staff) ? state.data.technical_staff : [];
    const q = document.getElementById("squad-search").value.trim().toLowerCase();
    const pos = document.getElementById("squad-pos").value;

    if (!staff.length || pos) {
      block.classList.add("hidden");
      grid.innerHTML = "";
      return;
    }

    const filtered = staff.filter((s) => {
      if (!q) return true;
      const hay = `${s.name} ${s.nameAr || ""} ${s.roleFr || ""} ${s.roleAr || ""}`.toLowerCase();
      return hay.includes(q);
    });

    if (!filtered.length) {
      block.classList.add("hidden");
      grid.innerHTML = "";
      return;
    }

    block.classList.remove("hidden");
    const isAr = state.uiLang === "ar";
    const getInitials = (name) => {
      const parts = String(name || "").trim().split(/\s+/).filter(Boolean);
      if (!parts.length) return "CA";
      if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
      return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
    };
    const renderAvatar = (photoUrl, name, cls = "") => `
      <div class="person-avatar person-avatar-sm ${cls}">
        <span class="person-avatar-fallback" aria-hidden="true">${esc(getInitials(name))}</span>
        ${photoUrl ? `<img class="person-avatar-img" src="${esc(photoUrl)}" alt="${esc(name)}" loading="lazy" onerror="this.remove();" />` : ""}
      </div>
    `;

    grid.innerHTML = filtered
      .map((s) => {
        const displayName = isAr ? (s.nameAr || s.name) : s.name;
        const displayRole = isAr ? (s.roleAr || s.roleFr) : s.roleFr;
        return `
          <article class="staff-card ${s.category === "head" ? "is-head-coach" : ""}">
            <div class="person-profile-row">
              ${renderAvatar(s.photoUrl || "", displayName, s.category === "head" ? "is-legend" : "")}
              <div class="person-profile-info">
                <span class="staff-role-badge">${esc(displayRole)}</span>
                <strong class="staff-name">${esc(displayName)}</strong>
                <div class="staff-nat">${esc(s.nationality || "Tunisie")}</div>
              </div>
            </div>
          </article>
        `;
      })
      .join("");
  }

  function renderSquad() {
    renderTechnicalStaff();
    const q = document.getElementById("squad-search").value.trim().toLowerCase();
    const pos = document.getElementById("squad-pos").value;
    const squad = Array.isArray(state.data?.squad) ? state.data.squad : [];

    const posOrder = { G: 1, D: 2, M: 3, F: 4 };
    const filtered = squad
      .filter((p) => {
        if (pos && p.position !== pos) return false;
        if (q && !`${p.name} ${p.nationality}`.toLowerCase().includes(q)) return false;
        return true;
      })
      .sort((a, b) => (posOrder[a.position] || 9) - (posOrder[b.position] || 9) || Number(a.jersey_number || 99) - Number(b.jersey_number || 99));

    const grid = document.getElementById("squad-grid");
    if (!filtered.length) {
      grid.innerHTML = `<div class="empty-card">${esc(t("noLeadersData"))}</div>`;
      return;
    }

    grid.innerHTML = filtered
      .map((p) => {
        const injured = p.availability && p.availability !== "available";
        const photoUrl = p.id ? `https://sports.bzzoiro.com/img/player/${p.id}/` : "";
        const parts = String(p.name || "").trim().split(/\s+/).filter(Boolean);
        const initials = parts.length > 1 ? (parts[0][0] + parts[parts.length - 1][0]).toUpperCase() : (parts[0] || "CA").slice(0, 2).toUpperCase();
        return `
          <article class="squad-card">
            <div class="squad-card-top">
              <span class="squad-jersey">#${esc(p.jersey_number ?? "–")}</span>
              <span class="pos-badge pos-${esc(p.position || "M")}">${esc(p.position || "—")}</span>
            </div>
            <div class="person-profile-row">
              <div class="person-avatar person-avatar-sm">
                <span class="person-avatar-fallback" aria-hidden="true">${esc(initials)}</span>
                ${photoUrl ? `<img class="person-avatar-img" src="${esc(photoUrl)}" alt="${esc(p.name)}" loading="lazy" onerror="this.remove();" />` : ""}
              </div>
              <div class="person-profile-info">
                <strong class="squad-name">${esc(p.name)}</strong>
                <div class="squad-meta">${esc(p.nationality || "—")}${p.date_of_birth ? ` · ${esc(p.date_of_birth)}` : ""}</div>
              </div>
            </div>
            <div class="squad-card-foot">
              <span class="avail-pill ${injured ? "avail-inj" : "avail-ok"}">
                ${injured ? esc(p.injury_type || t("availInjured")) : esc(t("availOk"))}
              </span>
              <span class="muted-text">${esc(p.apps_365d ?? 0)} ${esc(t("matchesShort"))}</span>
            </div>
          </article>
        `;
      })
      .join("");
  }

  function renderAll() {
    renderHeroKpis();
    renderLiveBanner();
    renderUpcoming();
    renderMatches();
    renderStandings();
    renderFormAndLeaders();
    renderSquad();
  }

  function fillFilters() {
    const compSel = document.getElementById("stats-competition");
    const seasonSel = document.getElementById("stats-season");

    while (compSel.options.length > 1) compSel.remove(1);
    while (seasonSel.options.length > 1) seasonSel.remove(1);

    const comps = [...new Set(state.matches.map((m) => m.competition).filter(Boolean))].sort();
    const seasons = [...new Set(state.matches.map((m) => seasonOf(m.date)))].filter((s) => s !== "—").sort().reverse();

    comps.forEach((v) => compSel.add(new Option(v, v)));
    seasons.forEach((v) => seasonSel.add(new Option(v, v)));
  }

  function hydrate(data) {
    state.data = data || {};
    state.notice = data.notice || "";
    state.matches = data.matches || [];
    state.loaded = true;

    const noticeEl = document.getElementById("stats-notice");
    if (state.notice) {
      noticeEl.textContent = state.notice;
      noticeEl.classList.remove("hidden");
    }

    fillFilters();
    renderAll();
  }

  function syncPublicAdminVisibility() {
    const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
    if (!isLocalServer) {
      document.querySelectorAll('a[href="/admin"]').forEach((el) => el.classList.add("hidden"));
    }
  }

  async function loadMatches() {
    if (window.location.protocol !== "file:") {
      const isLocalServer = /^(localhost|127\.0\.0\.1)$/i.test(window.location.hostname);
      if (isLocalServer) {
        try {
          const res = await fetch("/api/public/matches");
          if (res.ok) {
            hydrate(await res.json());
            return;
          }
        } catch {
          // fallback below
        }
      }
      try {
        const res2 = await fetch("data/matches.json", { cache: "no-store" });
        if (res2.ok) {
          hydrate(await res2.json());
          return;
        }
      } catch {
        // fallback below
      }
    }

    if (window.__CA_MATCHES_DATA__) {
      hydrate(window.__CA_MATCHES_DATA__);
    } else {
      document.getElementById("matches-list").innerHTML = `<div class="empty-card"><p>${esc(t("loadError"))}</p></div>`;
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
    if (e.key === "Escape" && !drawer.classList.contains("hidden")) {
      closeDrawer();
    }
  });

  document.getElementById("btn-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("btn-lang-ar").addEventListener("click", () => setLanguage("ar"));
  document.getElementById("mob-lang-fr").addEventListener("click", () => setLanguage("fr"));
  document.getElementById("mob-lang-ar").addEventListener("click", () => setLanguage("ar"));

  function setActiveTab(tabName) {
    if (!["matches", "standings", "squad"].includes(tabName)) return;
    state.activeTab = tabName;
    document.querySelectorAll(".stats-tab-btn").forEach((b) => {
      const active = b.dataset.tab === tabName;
      b.classList.toggle("active", active);
      b.setAttribute("aria-selected", String(active));
    });
    document.querySelectorAll(".stats-tab-panel").forEach((p) => {
      p.classList.toggle("active", p.id === `panel-${tabName}`);
    });
  }

  document.querySelectorAll(".stats-tab-btn").forEach((btn) => {
    btn.addEventListener("click", () => {
      setActiveTab(btn.dataset.tab);
    });
  });

  if (window.location.hash) {
    setActiveTab(window.location.hash.replace("#", "").toLowerCase());
  }

  document.getElementById("btn-toggle-upcoming").addEventListener("click", () => {
    state.showAllUpcoming = !state.showAllUpcoming;
    renderUpcoming();
  });

  ["stats-search", "stats-competition", "stats-season", "stats-outcome"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "stats-search" ? "input" : "change", renderMatches);
  });

  ["squad-search", "squad-pos"].forEach((id) => {
    document.getElementById(id).addEventListener(id === "squad-search" ? "input" : "change", renderSquad);
  });

  document.getElementById("standings-container").addEventListener("click", (e) => {
    const btn = e.target.closest("[data-caf-group]");
    if (!btn) return;
    state.activeCafGroup = btn.dataset.cafGroup;
    renderStandings();
  });

  document.getElementById("matches-list").addEventListener("click", (e) => {
    const btn = e.target.closest(".detail-toggle-btn");
    if (!btn) return;
    const panel = document.getElementById("detail-" + btn.dataset.match);
    if (!panel) return;
    const open = panel.hidden;
    panel.hidden = !open;
    btn.setAttribute("aria-expanded", String(open));
    btn.textContent = open ? t("hideDetails") : t("showDetails");
  });

  syncPublicAdminVisibility();
  applyLanguage();
  loadMatches();
})();
