/* ==========================================================================
   Phishly — Main Application Controller
   Handles routing, auth, dashboard, detector, legal hub, learning, history, profile
   ========================================================================== */

(function () {
  "use strict";

  const STORAGE_KEYS = {
    USERS: "phishly_users_v1",
    SESSION: "phishly_session_v1",
    GUEST_PROGRESS: "phishly_guest_progress_v1"
  };

  const VALID_VIEWS = [
    "home",
    "auth",
    "dashboard",
    "detection",
    "legal",
    "learning",
    "history",
    "profile"
  ];

  // State
  let currentView = "home";
  let detectorMode = "url";
  let quizState = {
    index: 0,
    score: 0,
    answered: false,
    finished: false
  };

  // =========================================================================
  // Storage & User Progress Helpers
  // =========================================================================
  function readJson(key, fallback) {
    try {
      const raw = localStorage.getItem(key);
      return raw ? JSON.parse(raw) : fallback;
    } catch {
      return fallback;
    }
  }

  function writeJson(key, value) {
    localStorage.setItem(key, JSON.stringify(value));
  }

  function getUsers() {
    return readJson(STORAGE_KEYS.USERS, []);
  }

  function saveUsers(users) {
    writeJson(STORAGE_KEYS.USERS, users);
  }

  function getSessionEmail() {
    return localStorage.getItem(STORAGE_KEYS.SESSION);
  }

  function getCurrentUser() {
    const email = getSessionEmail();
    if (!email) return null;
    return getUsers().find((u) => u.email.toLowerCase() === email.toLowerCase()) || null;
  }

  function createEmptyProgress() {
    return {
      completedModules: [],
      readLegalGuides: [],
      bestQuizScore: 0,
      quizAttempts: 0,
      history: []
    };
  }

  function getProgress() {
    const user = getCurrentUser();
    if (user) {
      if (!user.progress) user.progress = createEmptyProgress();
      return user.progress;
    }
    return readJson(STORAGE_KEYS.GUEST_PROGRESS, createEmptyProgress());
  }

  function saveProgress(progress) {
    const user = getCurrentUser();
    if (user) {
      const users = getUsers();
      const idx = users.findIndex((u) => u.email.toLowerCase() === user.email.toLowerCase());
      if (idx !== -1) {
        users[idx].progress = progress;
        saveUsers(users);
      }
    } else {
      writeJson(STORAGE_KEYS.GUEST_PROGRESS, progress);
    }
  }

  function addActivity({ type, title, status, badgeClass, detail }) {
    const progress = getProgress();
    progress.history.unshift({
      id: "act_" + Date.now() + "_" + Math.random().toString(36).slice(2, 7),
      type,
      title,
      status,
      badgeClass: badgeClass || "badge-blue",
      detail: detail || "",
      date: new Date().toISOString()
    });
    // Keep last 100 entries
    if (progress.history.length > 100) {
      progress.history = progress.history.slice(0, 100);
    }
    saveProgress(progress);
  }

  function computeMetrics(progress) {
    const totalModules = PHISHLY_DATA.learningModules.length;
    const totalLegal = PHISHLY_DATA.legalCards.length;
    const modulesDone = progress.completedModules.length;
    const legalDone = progress.readLegalGuides.length;
    const scans = progress.history.filter((h) => h.type === "scan");
    const highRiskScans = scans.filter((h) => h.badgeClass === "badge-danger").length;
    const totalActivities = progress.history.length;

    const modulePct = totalModules ? (modulesDone / totalModules) * 100 : 0;
    const legalPct = totalLegal ? (legalDone / totalLegal) * 100 : 0;
    const quizPct = progress.bestQuizScore || 0;
    const scanBonus = Math.min(100, scans.length * 25);

    // Weighted awareness score (0 - 100)
    const awarenessScore = Math.round(
      modulePct * 0.35 + legalPct * 0.25 + quizPct * 0.3 + scanBonus * 0.1
    );

    let levelLabel = "Starter";
    let levelDesc = "Complete scans, lessons, and the awareness quiz to grow your score.";
    if (awarenessScore >= 85) {
      levelLabel = "Cyber Guardian";
      levelDesc = "Outstanding awareness! You have strong habits across detection and legal safety.";
    } else if (awarenessScore >= 60) {
      levelLabel = "Security Aware";
      levelDesc = "Great progress! Finish any remaining modules or legal guides to reach mastery.";
    } else if (awarenessScore >= 25) {
      levelLabel = "Building Habits";
      levelDesc = "You're on the right track. Try the awareness quiz to boost your score faster.";
    }

    return {
      totalActivities,
      scansCount: scans.length,
      highRiskScans,
      modulesDone,
      totalModules,
      legalDone,
      totalLegal,
      modulePct: Math.round(modulePct),
      legalPct: Math.round(legalPct),
      quizPct: Math.round(quizPct),
      awarenessScore,
      levelLabel,
      levelDesc
    };
  }

  // =========================================================================
  // UI Utilities
  // =========================================================================
  function escapeHtml(str) {
    return String(str)
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#039;");
  }

  function formatDate(iso) {
    try {
      const d = new Date(iso);
      return d.toLocaleDateString(undefined, {
        month: "short",
        day: "numeric",
        year: "numeric"
      }) + " · " + d.toLocaleTimeString(undefined, {
        hour: "2-digit",
        minute: "2-digit"
      });
    } catch {
      return "Just now";
    }
  }

  function getInitials(name) {
    if (!name) return "U";
    const parts = name.trim().split(/\s+/);
    return (parts[0][0] + (parts[1] ? parts[1][0] : "")).toUpperCase();
  }

  function showToast(message, type = "info") {
    const container = document.getElementById("toastContainer");
    const toast = document.createElement("div");
    toast.className = `toast ${type}`;
    toast.textContent = message;
    container.appendChild(toast);
    setTimeout(() => {
      toast.style.opacity = "0";
      toast.style.transition = "opacity 0.25s ease";
      setTimeout(() => toast.remove(), 260);
    }, 3200);
  }

  function setFieldError(inputEl, errorEl, msg) {
    if (msg) {
      inputEl.classList.add("invalid");
      errorEl.textContent = msg;
      errorEl.classList.add("visible");
    } else {
      inputEl.classList.remove("invalid");
      errorEl.textContent = "";
      errorEl.classList.remove("visible");
    }
  }

  function showFormAlert(el, msg, type = "error") {
    if (!msg) {
      el.className = "form-alert";
      el.textContent = "";
      return;
    }
    el.className = `form-alert ${type}`;
    el.textContent = msg;
  }

  function isValidEmail(email) {
    return /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email.trim());
  }

  // =========================================================================
  // Navigation & Routing
  // =========================================================================
  function updateAuthUI() {
    const user = getCurrentUser();
    const navLogoutBtn = document.getElementById("navLogoutBtn");
    const navSignInBtn = document.getElementById("navSignInBtn");
    const navGetStartedBtn = document.getElementById("navGetStartedBtn");
    const navUserPill = document.getElementById("navUserPill");
    const navUserAvatar = document.getElementById("navUserAvatar");
    const navUserName = document.getElementById("navUserName");

    const mobileAuthGuest = document.getElementById("mobileAuthGuest");
    const mobileAuthUser = document.getElementById("mobileAuthUser");
    const mobileUserName = document.getElementById("mobileUserName");

    if (user) {
      navLogoutBtn.classList.remove("hidden");
      navSignInBtn.classList.add("hidden");
      navGetStartedBtn.classList.add("hidden");
      navUserPill.classList.remove("hidden");
      navUserAvatar.textContent = getInitials(user.name);
      navUserName.textContent = user.name.split(" ")[0];

      mobileAuthGuest.classList.add("hidden");
      mobileAuthUser.classList.remove("hidden");
      mobileUserName.textContent = user.name;
    } else {
      navLogoutBtn.classList.add("hidden");
      navSignInBtn.classList.remove("hidden");
      navGetStartedBtn.classList.remove("hidden");
      navUserPill.classList.add("hidden");

      mobileAuthGuest.classList.remove("hidden");
      mobileAuthUser.classList.add("hidden");
    }
  }

  function closeMobileDrawer() {
    const drawer = document.getElementById("mobileDrawer");
    const toggle = document.getElementById("menuToggle");
    const iconOpen = document.getElementById("menuIconOpen");
    const iconClose = document.getElementById("menuIconClose");
    drawer.classList.remove("open");
    drawer.setAttribute("aria-hidden", "true");
    toggle.setAttribute("aria-expanded", "false");
    iconOpen.classList.remove("hidden");
    iconClose.classList.add("hidden");
  }

  function navigate(route, opts = {}) {
    let target = route;
    let authTab = opts.authTab || null;

    if (target === "register") {
      target = "auth";
      authTab = "register";
    } else if (target === "login") {
      target = "auth";
      authTab = "login";
    }

    if (!VALID_VIEWS.includes(target)) {
      target = "home";
    }

    currentView = target;

    // Show target view
    document.querySelectorAll(".view").forEach((v) => v.classList.remove("active"));
    const activeView = document.getElementById(`view-${target}`);
    if (activeView) activeView.classList.add("active");

    // Highlight active nav links
    document.querySelectorAll("[data-route].nav-link").forEach((link) => {
      link.classList.toggle("active", link.dataset.route === target);
    });

    if (target === "auth") {
      switchAuthTab(authTab || "login");
    } else if (target === "dashboard") {
      renderDashboard();
    } else if (target === "legal") {
      renderLegal();
    } else if (target === "learning") {
      renderLearning();
      renderQuiz();
    } else if (target === "history") {
      renderHistory();
    } else if (target === "profile") {
      renderProfile();
    }

    if (!opts.skipHash) {
      const hashValue = authTab === "register" ? "#register" : `#${target}`;
      if (window.location.hash !== hashValue) {
        window.history.pushState(null, "", hashValue);
      }
    }

    closeMobileDrawer();
    window.scrollTo({ top: 0, behavior: "smooth" });
  }

  function handleHashRoute() {
    const raw = (window.location.hash || "#home").replace(/^#/, "").trim().toLowerCase();
    navigate(raw || "home", { skipHash: true });
  }

  // =========================================================================
  // Auth (Login & Registration)
  // =========================================================================
  function switchAuthTab(tab) {
    const tabLogin = document.getElementById("tabLogin");
    const tabRegister = document.getElementById("tabRegister");
    const loginForm = document.getElementById("loginForm");
    const registerForm = document.getElementById("registerForm");
    const authAlert = document.getElementById("authGlobalAlert");
    const sideTitle = document.getElementById("authSideTitle");
    const sideSubtitle = document.getElementById("authSideSubtitle");

    showFormAlert(authAlert, "");

    if (tab === "register") {
      tabLogin.classList.remove("active");
      tabLogin.setAttribute("aria-selected", "false");
      tabRegister.classList.add("active");
      tabRegister.setAttribute("aria-selected", "true");
      loginForm.classList.add("hidden");
      registerForm.classList.remove("hidden");
      sideTitle.textContent = "Create Your Free Phishly Account";
      sideSubtitle.textContent = "Join to save your phishing scan history, track learning milestones, and strengthen your online safety.";
    } else {
      tabRegister.classList.remove("active");
      tabRegister.setAttribute("aria-selected", "false");
      tabLogin.classList.add("active");
      tabLogin.setAttribute("aria-selected", "true");
      registerForm.classList.add("hidden");
      loginForm.classList.remove("hidden");
      sideTitle.textContent = "Welcome Back to Safe Browsing";
      sideSubtitle.textContent = "Sign in to check your phishing awareness score, review past scans, and continue learning your legal rights online.";
    }
  }

  function updatePasswordStrength(value) {
    const bars = [
      document.getElementById("strBar1"),
      document.getElementById("strBar2"),
      document.getElementById("strBar3")
    ];
    const hint = document.getElementById("regPasswordHint");
    bars.forEach((b) => (b.className = "strength-bar"));

    if (!value) {
      hint.textContent = "Use 6+ characters with letters and numbers for stronger security.";
      return;
    }

    let strength = 0;
    if (value.length >= 6) strength++;
    if (/[A-Za-z]/.test(value) && /\d/.test(value)) strength++;
    if (value.length >= 10 || /[^A-Za-z0-9]/.test(value)) strength++;

    if (strength <= 1) {
      bars[0].classList.add("weak");
      hint.textContent = "Weak password — add more characters and mix letters with numbers.";
    } else if (strength === 2) {
      bars[0].classList.add("medium");
      bars[1].classList.add("medium");
      hint.textContent = "Moderate password — adding a symbol or extra length makes it stronger.";
    } else {
      bars.forEach((b) => b.classList.add("strong"));
      hint.textContent = "Strong password!";
    }
  }

  function setupPasswordToggles() {
    document.querySelectorAll(".password-toggle").forEach((btn) => {
      btn.addEventListener("click", () => {
        const targetId = btn.dataset.toggleTarget;
        const input = document.getElementById(targetId);
        if (!input) return;
        const isPassword = input.type === "password";
        input.type = isPassword ? "text" : "password";
        btn.setAttribute("aria-label", isPassword ? "Hide password" : "Show password");
        const eyeOpen = btn.querySelector(".eye-open");
        const eyeClosed = btn.querySelector(".eye-closed");
        if (eyeOpen && eyeClosed) {
          eyeOpen.classList.toggle("hidden", isPassword);
          eyeClosed.classList.toggle("hidden", !isPassword);
        }
      });
    });
  }

  function setupAuthForms() {
    document.getElementById("tabLogin").addEventListener("click", () => switchAuthTab("login"));
    document.getElementById("tabRegister").addEventListener("click", () => switchAuthTab("register"));
    document.getElementById("switchToRegisterBtn").addEventListener("click", () => switchAuthTab("register"));
    document.getElementById("switchToLoginBtn").addEventListener("click", () => switchAuthTab("login"));

    const regPasswordInput = document.getElementById("regPassword");
    regPasswordInput.addEventListener("input", (e) => updatePasswordStrength(e.target.value));

    // Login Submit
    document.getElementById("loginForm").addEventListener("submit", (e) => {
      e.preventDefault();
      const emailEl = document.getElementById("loginEmail");
      const passEl = document.getElementById("loginPassword");
      const emailErr = document.getElementById("loginEmailError");
      const passErr = document.getElementById("loginPasswordError");
      const alertEl = document.getElementById("authGlobalAlert");

      let valid = true;
      showFormAlert(alertEl, "");

      if (!emailEl.value.trim()) {
        setFieldError(emailEl, emailErr, "Please enter your email address.");
        valid = false;
      } else if (!isValidEmail(emailEl.value)) {
        setFieldError(emailEl, emailErr, "Please enter a valid email address (e.g., name@domain.com).");
        valid = false;
      } else {
        setFieldError(emailEl, emailErr, "");
      }

      if (!passEl.value) {
        setFieldError(passEl, passErr, "Please enter your password.");
        valid = false;
      } else {
        setFieldError(passEl, passErr, "");
      }

      if (!valid) return;

      const users = getUsers();
      const found = users.find(
        (u) => u.email.toLowerCase() === emailEl.value.trim().toLowerCase()
      );

      if (!found || found.password !== passEl.value) {
        showFormAlert(alertEl, "Invalid email or password. Please check your credentials or create a new account.", "error");
        return;
      }

      localStorage.setItem(STORAGE_KEYS.SESSION, found.email);
      updateAuthUI();
      e.target.reset();
      showToast(`Welcome back, ${found.name.split(" ")[0]}!`, "success");
      navigate("dashboard");
    });

    // Register Submit
    document.getElementById("registerForm").addEventListener("submit", (e) => {
      e.preventDefault();
      const nameEl = document.getElementById("regName");
      const emailEl = document.getElementById("regEmail");
      const passEl = document.getElementById("regPassword");
      const confirmEl = document.getElementById("regConfirmPassword");

      const nameErr = document.getElementById("regNameError");
      const emailErr = document.getElementById("regEmailError");
      const passErr = document.getElementById("regPasswordError");
      const confirmErr = document.getElementById("regConfirmPasswordError");
      const alertEl = document.getElementById("authGlobalAlert");

      let valid = true;
      showFormAlert(alertEl, "");

      if (nameEl.value.trim().length < 2) {
        setFieldError(nameEl, nameErr, "Please enter your full name (at least 2 characters).");
        valid = false;
      } else {
        setFieldError(nameEl, nameErr, "");
      }

      if (!emailEl.value.trim()) {
        setFieldError(emailEl, emailErr, "Please enter your email address.");
        valid = false;
      } else if (!isValidEmail(emailEl.value)) {
        setFieldError(emailEl, emailErr, "Please enter a valid email address.");
        valid = false;
      } else {
        setFieldError(emailEl, emailErr, "");
      }

      if (passEl.value.length < 6) {
        setFieldError(passEl, passErr, "Password must be at least 6 characters long.");
        valid = false;
      } else {
        setFieldError(passEl, passErr, "");
      }

      if (confirmEl.value !== passEl.value) {
        setFieldError(confirmEl, confirmErr, "Passwords do not match. Please re-enter carefully.");
        valid = false;
      } else {
        setFieldError(confirmEl, confirmErr, "");
      }

      if (!valid) return;

      const users = getUsers();
      const normalizedEmail = emailEl.value.trim().toLowerCase();
      if (users.some((u) => u.email.toLowerCase() === normalizedEmail)) {
        showFormAlert(alertEl, "An account with this email already exists. Please sign in instead.", "error");
        return;
      }

      // Carry over any guest progress when creating an account
      const guestProgress = readJson(STORAGE_KEYS.GUEST_PROGRESS, null);
      const newUser = {
        name: nameEl.value.trim(),
        email: normalizedEmail,
        password: passEl.value,
        bio: "",
        joinedAt: new Date().toISOString(),
        progress: guestProgress || createEmptyProgress()
      };

      users.push(newUser);
      saveUsers(users);
      localStorage.setItem(STORAGE_KEYS.SESSION, newUser.email);
      localStorage.removeItem(STORAGE_KEYS.GUEST_PROGRESS);

      updateAuthUI();
      e.target.reset();
      updatePasswordStrength("");
      showToast(`Account created! Welcome to Phishly, ${newUser.name.split(" ")[0]}.`, "success");
      navigate("dashboard");
    });
  }

  // Logout Modal
  function openLogoutModal() {
    closeMobileDrawer();
    document.getElementById("logoutModal").classList.remove("hidden");
  }

  function closeLogoutModal() {
    document.getElementById("logoutModal").classList.add("hidden");
  }

  function performLogout() {
    localStorage.removeItem(STORAGE_KEYS.SESSION);
    updateAuthUI();
    closeLogoutModal();
    showToast("You have been logged out safely.", "info");
    navigate("home");
  }

  // =========================================================================
  // Dashboard Rendering
  // =========================================================================
  function renderDashboard() {
    const user = getCurrentUser();
    const progress = getProgress();
    const m = computeMetrics(progress);

    document.getElementById("dashGreeting").textContent = user
      ? `Welcome back, ${user.name.split(" ")[0]}!`
      : "Welcome to Your Phishly Dashboard";
    document.getElementById("dashSubtext").textContent = user
      ? "Here is a snapshot of your phishing awareness progress and recent activity."
      : "You are in Guest Mode. Create a free account anytime to save your progress permanently.";

    document.getElementById("kpiTotalActivities").textContent = m.totalActivities;
    document.getElementById("kpiAwarenessScore").textContent = `${m.awarenessScore}%`;
    document.getElementById("kpiScoreLevel").textContent = m.levelLabel;
    document.getElementById("kpiScansCount").textContent = m.scansCount;
    document.getElementById("kpiHighRiskCount").textContent = `${m.highRiskScans} high-risk caught`;
    document.getElementById("kpiModulesCount").textContent = `${m.modulesDone}/${m.totalModules}`;
    document.getElementById("kpiQuizMeta").textContent =
      progress.quizAttempts > 0 ? `Best quiz: ${m.quizPct}%` : "Quiz not taken yet";

    // Awareness score ring (circumference = 2 * pi * 50 = 314.16)
    const circumference = 314.16;
    const offset = circumference - (m.awarenessScore / 100) * circumference;
    document.getElementById("scoreRingFill").style.strokeDashoffset = offset.toFixed(2);
    document.getElementById("scoreRingValue").textContent = `${m.awarenessScore}%`;
    document.getElementById("scoreStatusTitle").textContent = m.levelLabel;
    document.getElementById("scoreStatusDesc").textContent = m.levelDesc;

    // Progress bars
    document.getElementById("progModulesLabel").textContent = `${m.modulePct}%`;
    document.getElementById("progModulesBar").style.width = `${m.modulePct}%`;
    document.getElementById("progLegalLabel").textContent = `${m.legalPct}%`;
    document.getElementById("progLegalBar").style.width = `${m.legalPct}%`;
    document.getElementById("progQuizLabel").textContent = `${m.quizPct}%`;
    document.getElementById("progQuizBar").style.width = `${m.quizPct}%`;

    // Recent activities
    const listEl = document.getElementById("dashboardRecentList");
    const recent = progress.history.slice(0, 5);
    if (recent.length === 0) {
      listEl.innerHTML = `
        <li class="empty-state">
          <p>No recent activities yet. Run a phishing scan or complete a learning module to get started.</p>
          <button type="button" class="btn btn-primary btn-sm" data-route="detection">Start First Scan</button>
        </li>`;
      return;
    }

    listEl.innerHTML = recent
      .map(
        (item) => `
        <li class="activity-item">
          <div>
            <div class="activity-title">${escapeHtml(item.title)}</div>
            <div class="activity-meta">${escapeHtml(item.type.toUpperCase())} · ${escapeHtml(formatDate(item.date))}</div>
          </div>
          <span class="badge ${escapeHtml(item.badgeClass)}">${escapeHtml(item.status)}</span>
        </li>`
      )
      .join("");
  }

  // =========================================================================
  // Phishing Detection
  // =========================================================================
  function setDetectorMode(mode) {
    detectorMode = mode;
    const isUrl = mode === "url";
    document.getElementById("modeUrlBtn").classList.toggle("active", isUrl);
    document.getElementById("modeMsgBtn").classList.toggle("active", !isUrl);
    document.getElementById("modeUrlBtn").setAttribute("aria-selected", String(isUrl));
    document.getElementById("modeMsgBtn").setAttribute("aria-selected", String(!isUrl));
    document.getElementById("urlInputGroup").classList.toggle("hidden", !isUrl);
    document.getElementById("msgInputGroup").classList.toggle("hidden", isUrl);
    document.getElementById("detectorError").classList.remove("visible");
  }

  function renderScanResult(result) {
    const body = document.getElementById("detectorResultBody");
    const badgeClass =
      result.level === "danger"
        ? "badge-danger"
        : result.level === "warn"
        ? "badge-warn"
        : "badge-safe";

    const flagsHtml =
      result.flags.length > 0
        ? result.flags
            .map(
              (f) => `
              <li class="flag-item">
                <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; margin-bottom:4px;">
                  <strong>${escapeHtml(f.title)}</strong>
                  <span class="badge ${f.severity === "High" ? "badge-danger" : f.severity === "Medium" ? "badge-warn" : "badge-blue"}">${escapeHtml(f.severity)}</span>
                </div>
                <div style="color:var(--slate-600); font-size:0.86rem;">${escapeHtml(f.detail)}</div>
              </li>`
            )
            .join("")
        : `<li class="flag-item"><strong>No major red flags detected.</strong> Keep practicing safe habits and verify unexpected requests independently.</li>`;

    body.innerHTML = `
      <div class="result-banner ${result.level}">
        <div style="display:flex; align-items:center; justify-content:space-between; gap:10px; flex-wrap:wrap; margin-bottom:6px;">
          <div class="result-verdict">${escapeHtml(result.verdict)}</div>
          <span class="badge ${badgeClass}">Risk: ${result.score}/100</span>
        </div>
        <div style="font-size:0.9rem;">${escapeHtml(result.summary)}</div>
      </div>

      <div style="margin-bottom: 16px;">
        <div class="mock-meter-label">
          <span>Risk Score Meter</span>
          <span>${result.score} / 100</span>
        </div>
        <div class="progress-track">
          <div class="progress-fill ${result.level}" style="width:${result.score}%;"></div>
        </div>
      </div>

      <div style="font-weight:700; font-size:0.9rem; color:var(--blue-950); margin-bottom:6px;">Findings (${result.flags.length})</div>
      <ul class="flag-list">${flagsHtml}</ul>

      <div style="margin-top:16px; padding:12px 14px; border-radius:10px; background:var(--blue-50); border:1px solid var(--blue-200); font-size:0.88rem; color:var(--blue-950);">
        <strong>Recommended Action:</strong> ${escapeHtml(result.recommendation)}
      </div>
    `;
  }

  function setupDetector() {
    document.getElementById("modeUrlBtn").addEventListener("click", () => setDetectorMode("url"));
    document.getElementById("modeMsgBtn").addEventListener("click", () => setDetectorMode("msg"));

    document.getElementById("detectorClearBtn").addEventListener("click", () => {
      document.getElementById("scanUrlInput").value = "";
      document.getElementById("scanMsgInput").value = "";
      document.getElementById("detectorError").classList.remove("visible");
      document.getElementById("detectorResultBody").innerHTML = `
        <div class="empty-state">
          <p>Enter a URL or message on the left and select <strong>Analyze Now</strong> to inspect it for phishing signals.</p>
          <span class="badge badge-blue">Private &amp; Instant Analysis</span>
        </div>`;
    });

    // Quick sample buttons
    document.getElementById("samplePhishingUrl").addEventListener("click", () => {
      setDetectorMode("url");
      document.getElementById("scanUrlInput").value = PHISHLY_DATA.sampleScans.phishingUrl;
    });
    document.getElementById("sampleSafeUrl").addEventListener("click", () => {
      setDetectorMode("url");
      document.getElementById("scanUrlInput").value = PHISHLY_DATA.sampleScans.safeUrl;
    });
    document.getElementById("samplePhishingMsg").addEventListener("click", () => {
      setDetectorMode("msg");
      document.getElementById("scanMsgInput").value = PHISHLY_DATA.sampleScans.phishingMsg;
    });
    document.getElementById("sampleSafeMsg").addEventListener("click", () => {
      setDetectorMode("msg");
      document.getElementById("scanMsgInput").value = PHISHLY_DATA.sampleScans.safeMsg;
    });

    document.getElementById("detectorForm").addEventListener("submit", (e) => {
      e.preventDefault();
      const errEl = document.getElementById("detectorError");
      const raw =
        detectorMode === "url"
          ? document.getElementById("scanUrlInput").value.trim()
          : document.getElementById("scanMsgInput").value.trim();

      if (!raw) {
        errEl.textContent =
          detectorMode === "url"
            ? "Please enter a website URL to scan."
            : "Please paste an email or SMS message to scan.";
        errEl.classList.add("visible");
        return;
      }

      errEl.classList.remove("visible");
      const result =
        detectorMode === "url"
          ? PhishlyDetector.analyzeUrl(raw)
          : PhishlyDetector.analyzeMessage(raw);

      renderScanResult(result);

      const badgeClass =
        result.level === "danger"
          ? "badge-danger"
          : result.level === "warn"
          ? "badge-warn"
          : "badge-safe";
      const snippet = raw.length > 56 ? raw.slice(0, 56) + "…" : raw;
      addActivity({
        type: "scan",
        title: `${result.mode}: ${snippet}`,
        status: `${result.score}/100 (${result.level === "danger" ? "High Risk" : result.level === "warn" ? "Suspicious" : "Safe"})`,
        badgeClass,
        detail: result.verdict
      });

      showToast("Scan completed and saved to History.", "success");
    });
  }

  // =========================================================================
  // Legal Awareness
  // =========================================================================
  function renderLegal() {
    const progress = getProgress();
    const cardsEl = document.getElementById("legalCardsContainer");

    cardsEl.innerHTML = PHISHLY_DATA.legalCards
      .map((card) => {
        const isRead = progress.readLegalGuides.includes(card.id);
        return `
        <article class="card ${isRead ? "module-card completed" : "module-card"}">
          <div>
            <div class="legal-card-meta">
              <span class="badge badge-blue">${escapeHtml(card.category)}</span>
              <span class="badge ${isRead ? "badge-safe" : "badge-warn"}">${isRead ? "Reviewed" : escapeHtml(card.badge)}</span>
            </div>
            <h3 class="card-title">${escapeHtml(card.title)}</h3>
            <p class="card-text">${escapeHtml(card.summary)}</p>
            <ul class="check-list" style="margin-top: 12px;">
              ${card.points
                .map((pt) => `<li><span class="check-icon">&#10003;</span><span>${escapeHtml(pt)}</span></li>`)
                .join("")}
            </ul>
          </div>
          <div style="margin-top: 8px;">
            <button type="button" class="btn ${isRead ? "btn-secondary" : "btn-primary"} btn-sm" data-legal-toggle="${card.id}">
              ${isRead ? "Reviewed ✓" : "Mark Guide Reviewed"}
            </button>
          </div>
        </article>`;
      })
      .join("");

    cardsEl.querySelectorAll("[data-legal-toggle]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const id = btn.dataset.legalToggle;
        const prog = getProgress();
        const card = PHISHLY_DATA.legalCards.find((c) => c.id === id);
        if (prog.readLegalGuides.includes(id)) {
          prog.readLegalGuides = prog.readLegalGuides.filter((x) => x !== id);
          saveProgress(prog);
        } else {
          prog.readLegalGuides.push(id);
          saveProgress(prog);
          addActivity({
            type: "legal",
            title: `Legal Guide: ${card ? card.title : id}`,
            status: "Reviewed",
            badgeClass: "badge-safe"
          });
          showToast("Legal guide marked as reviewed!", "success");
        }
        renderLegal();
      });
    });

    const faqEl = document.getElementById("legalFaqContainer");
    faqEl.innerHTML = PHISHLY_DATA.legalFaq
      .map(
        (item, idx) => `
        <div class="accordion-item ${idx === 0 ? "open" : ""}">
          <button type="button" class="accordion-trigger" aria-expanded="${idx === 0 ? "true" : "false"}">
            <span>${escapeHtml(item.q)}</span>
            <span aria-hidden="true">${idx === 0 ? "−" : "+"}</span>
          </button>
          <div class="accordion-body">${escapeHtml(item.a)}</div>
        </div>`
      )
      .join("");

    faqEl.querySelectorAll(".accordion-trigger").forEach((trigger) => {
      trigger.addEventListener("click", () => {
        const item = trigger.parentElement;
        const open = item.classList.toggle("open");
        trigger.setAttribute("aria-expanded", String(open));
        trigger.lastElementChild.textContent = open ? "−" : "+";
      });
    });
  }

  // =========================================================================
  // Learning Modules & Quiz
  // =========================================================================
  function renderLearning() {
    const progress = getProgress();
    const container = document.getElementById("learningModulesContainer");

    container.innerHTML = PHISHLY_DATA.learningModules
      .map((mod) => {
        const done = progress.completedModules.includes(mod.id);
        return `
        <article class="card module-card ${done ? "completed" : ""}">
          <div>
            <div class="legal-card-meta">
              <span class="badge badge-blue">${escapeHtml(mod.level)} · ${escapeHtml(mod.duration)}</span>
              <span class="badge ${done ? "badge-safe" : "badge-blue"}">${done ? "Completed" : "In Progress"}</span>
            </div>
            <h3 class="card-title">${escapeHtml(mod.title)}</h3>
            <p class="card-text">${escapeHtml(mod.summary)}</p>
            <ul class="check-list" style="margin-top: 12px;">
              ${mod.takeaways
                .map((t) => `<li><span class="check-icon">&#10003;</span><span>${escapeHtml(t)}</span></li>`)
                .join("")}
            </ul>
          </div>
          <div style="margin-top: 8px;">
            <button type="button" class="btn ${done ? "btn-secondary" : "btn-primary"} btn-sm" data-module-toggle="${mod.id}">
              ${done ? "Completed ✓ (Undo)" : "Mark Module Complete"}
            </button>
          </div>
        </article>`;
      })
      .join("");

    container.querySelectorAll("[data-module-toggle]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const id = btn.dataset.moduleToggle;
        const prog = getProgress();
        const mod = PHISHLY_DATA.learningModules.find((m) => m.id === id);
        if (prog.completedModules.includes(id)) {
          prog.completedModules = prog.completedModules.filter((x) => x !== id);
          saveProgress(prog);
        } else {
          prog.completedModules.push(id);
          saveProgress(prog);
          addActivity({
            type: "learning",
            title: `Lesson: ${mod ? mod.title : id}`,
            status: "Completed",
            badgeClass: "badge-safe"
          });
          showToast("Lesson completed! Your awareness score updated.", "success");
        }
        renderLearning();
      });
    });
  }

  function renderQuiz() {
    const questions = PHISHLY_DATA.quizQuestions;
    const badge = document.getElementById("quizProgressBadge");
    const container = document.getElementById("quizContainer");

    if (quizState.finished) {
      const pct = Math.round((quizState.score / questions.length) * 100);
      badge.textContent = "Completed";
      container.innerHTML = `
        <div class="result-banner ${pct >= 60 ? "safe" : "warn"}">
          <div class="result-verdict">You scored ${quizState.score} / ${questions.length} (${pct}%)</div>
          <div>${pct >= 80 ? "Excellent awareness! You spotted almost every phishing trick." : "Good effort! Review the learning modules above and try again anytime."}</div>
        </div>
        <button type="button" class="btn btn-primary" id="retakeQuizBtn">Retake Quiz</button>
      `;
      document.getElementById("retakeQuizBtn").addEventListener("click", () => {
        quizState = { index: 0, score: 0, answered: false, finished: false };
        renderQuiz();
      });
      return;
    }

    const q = questions[quizState.index];
    badge.textContent = `Question ${quizState.index + 1} of ${questions.length}`;

    container.innerHTML = `
      <div style="font-size: 1.04rem; font-weight: 700; color: var(--blue-950); margin-bottom: 14px;">
        ${escapeHtml(q.question)}
      </div>
      <div id="quizOptions">
        ${q.options
          .map(
            (opt, idx) =>
              `<button type="button" class="quiz-option" data-quiz-idx="${idx}">${escapeHtml(opt)}</button>`
          )
          .join("")}
      </div>
      <div id="quizFeedback" style="margin-top: 10px;"></div>
    `;

    container.querySelectorAll("[data-quiz-idx]").forEach((btn) => {
      btn.addEventListener("click", () => {
        if (quizState.answered) return;
        quizState.answered = true;
        const chosen = Number(btn.dataset.quizIdx);
        const isCorrect = chosen === q.answer;
        if (isCorrect) quizState.score++;

        container.querySelectorAll("[data-quiz-idx]").forEach((b, i) => {
          b.disabled = true;
          if (i === q.answer) b.classList.add("correct");
          else if (i === chosen && !isCorrect) b.classList.add("wrong");
        });

        const isLast = quizState.index === questions.length - 1;
        document.getElementById("quizFeedback").innerHTML = `
          <div style="padding:12px 14px; border-radius:10px; background:var(--blue-50); border:1px solid var(--blue-200); font-size:0.9rem; margin-bottom:14px;">
            <strong>${isCorrect ? "Correct!" : "Not quite."}</strong> ${escapeHtml(q.explanation)}
          </div>
          <button type="button" class="btn btn-primary btn-sm" id="quizNextBtn">${isLast ? "Finish & Save Score" : "Next Question →"}</button>
        `;

        document.getElementById("quizNextBtn").addEventListener("click", () => {
          if (isLast) {
            quizState.finished = true;
            const pct = Math.round((quizState.score / questions.length) * 100);
            const prog = getProgress();
            prog.quizAttempts = (prog.quizAttempts || 0) + 1;
            if (pct > (prog.bestQuizScore || 0)) {
              prog.bestQuizScore = pct;
            }
            saveProgress(prog);
            addActivity({
              type: "quiz",
              title: "Phishing Awareness Quick Quiz",
              status: `${pct}% (${quizState.score}/${questions.length})`,
              badgeClass: pct >= 60 ? "badge-safe" : "badge-warn"
            });
            showToast(`Quiz saved! Score: ${pct}%`, "success");
          } else {
            quizState.index++;
            quizState.answered = false;
          }
          renderQuiz();
        });
      });
    });
  }

  // =========================================================================
  // History
  // =========================================================================
  function renderHistory() {
    const progress = getProgress();
    const query = (document.getElementById("historySearch").value || "").trim().toLowerCase();
    const filter = document.getElementById("historyFilter").value || "all";

    const filtered = progress.history.filter((item) => {
      const matchesType = filter === "all" || item.type === filter;
      const matchesQuery =
        !query ||
        item.title.toLowerCase().includes(query) ||
        item.status.toLowerCase().includes(query) ||
        item.type.toLowerCase().includes(query);
      return matchesType && matchesQuery;
    });

    const tbody = document.getElementById("historyTableBody");
    const empty = document.getElementById("historyEmptyState");
    document.getElementById("historyCountLabel").textContent = `${filtered.length} ${filtered.length === 1 ? "item" : "items"}`;

    if (filtered.length === 0) {
      tbody.innerHTML = "";
      empty.classList.remove("hidden");
      return;
    }

    empty.classList.add("hidden");
    tbody.innerHTML = filtered
      .map(
        (item) => `
        <tr>
          <td><span class="badge badge-blue">${escapeHtml(item.type)}</span></td>
          <td style="font-weight: 600; color: var(--slate-900); max-width: 360px; word-break: break-word;">${escapeHtml(item.title)}</td>
          <td><span class="badge ${escapeHtml(item.badgeClass)}">${escapeHtml(item.status)}</span></td>
          <td style="white-space: nowrap; color: var(--slate-500); font-size: 0.84rem;">${escapeHtml(formatDate(item.date))}</td>
          <td style="text-align: right;">
            <button type="button" class="btn btn-ghost btn-sm" data-delete-history="${escapeHtml(item.id)}" aria-label="Delete item">Remove</button>
          </td>
        </tr>`
      )
      .join("");

    tbody.querySelectorAll("[data-delete-history]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const id = btn.dataset.deleteHistory;
        const prog = getProgress();
        prog.history = prog.history.filter((h) => h.id !== id);
        saveProgress(prog);
        renderHistory();
        showToast("Activity removed from history.", "info");
      });
    });
  }

  function setupHistory() {
    document.getElementById("historySearch").addEventListener("input", renderHistory);
    document.getElementById("historyFilter").addEventListener("change", renderHistory);
    document.getElementById("clearHistoryBtn").addEventListener("click", () => {
      const prog = getProgress();
      if (prog.history.length === 0) return;
      prog.history = [];
      saveProgress(prog);
      renderHistory();
      showToast("Activity history cleared.", "info");
    });
  }

  // =========================================================================
  // Profile
  // =========================================================================
  function renderProfile() {
    const user = getCurrentUser();
    const guestNotice = document.getElementById("profileGuestNotice");
    const grid = document.getElementById("profileContentGrid");

    if (!user) {
      guestNotice.classList.remove("hidden");
      grid.classList.add("hidden");
      return;
    }

    guestNotice.classList.add("hidden");
    grid.classList.remove("hidden");

    const m = computeMetrics(getProgress());
    document.getElementById("profileAvatarLg").textContent = getInitials(user.name);
    document.getElementById("profileDisplayName").textContent = user.name;
    document.getElementById("profileDisplayEmail").textContent = user.email;
    document.getElementById("profileScoreBadge").textContent = `Awareness Score: ${m.awarenessScore}%`;
    document.getElementById("profileJoinedDate").textContent = user.joinedAt
      ? `Joined ${new Date(user.joinedAt).toLocaleDateString(undefined, { month: "long", day: "numeric", year: "numeric" })}`
      : "Active member";

    document.getElementById("profileNameInput").value = user.name;
    document.getElementById("profileEmailInput").value = user.email;
    document.getElementById("profileBioInput").value = user.bio || "";
    showFormAlert(document.getElementById("profileAlert"), "");
    showFormAlert(document.getElementById("passwordAlert"), "");
  }

  function setupProfile() {
    document.getElementById("profileUpdateForm").addEventListener("submit", (e) => {
      e.preventDefault();
      const user = getCurrentUser();
      if (!user) return;
      const nameEl = document.getElementById("profileNameInput");
      const bioEl = document.getElementById("profileBioInput");
      const nameErr = document.getElementById("profileNameError");
      const alertEl = document.getElementById("profileAlert");

      if (nameEl.value.trim().length < 2) {
        setFieldError(nameEl, nameErr, "Full name must be at least 2 characters.");
        return;
      }
      setFieldError(nameEl, nameErr, "");

      const users = getUsers();
      const idx = users.findIndex((u) => u.email.toLowerCase() === user.email.toLowerCase());
      if (idx !== -1) {
        users[idx].name = nameEl.value.trim();
        users[idx].bio = bioEl.value.trim();
        saveUsers(users);
      }

      updateAuthUI();
      renderProfile();
      showFormAlert(alertEl, "Profile updated successfully!", "success");
      showToast("Profile changes saved.", "success");
    });

    document.getElementById("changePasswordForm").addEventListener("submit", (e) => {
      e.preventDefault();
      const user = getCurrentUser();
      if (!user) return;
      const curEl = document.getElementById("currentPassInput");
      const newEl = document.getElementById("newPassInput");
      const alertEl = document.getElementById("passwordAlert");

      if (curEl.value !== user.password) {
        showFormAlert(alertEl, "Your current password is incorrect.", "error");
        return;
      }
      if (newEl.value.length < 6) {
        showFormAlert(alertEl, "New password must be at least 6 characters long.", "error");
        return;
      }

      const users = getUsers();
      const idx = users.findIndex((u) => u.email.toLowerCase() === user.email.toLowerCase());
      if (idx !== -1) {
        users[idx].password = newEl.value;
        saveUsers(users);
      }
      e.target.reset();
      showFormAlert(alertEl, "Password updated successfully!", "success");
      showToast("Password changed.", "success");
    });

    document.getElementById("profileLogoutBtn").addEventListener("click", openLogoutModal);
  }

  // =========================================================================
  // Global Event Delegation & Bootstrap
  // =========================================================================
  function init() {
    // Route click handler for all [data-route] elements (including dynamically injected)
    document.addEventListener("click", (e) => {
      const routeTarget = e.target.closest("[data-route]");
      if (routeTarget) {
        e.preventDefault();
        navigate(routeTarget.dataset.route);
      }
    });

    // Hero Get Started smart button
    document.getElementById("heroGetStartedBtn").addEventListener("click", () => {
      navigate(getCurrentUser() ? "dashboard" : "register");
    });

    // Mobile drawer toggle
    const menuToggle = document.getElementById("menuToggle");
    menuToggle.addEventListener("click", () => {
      const drawer = document.getElementById("mobileDrawer");
      const isOpen = drawer.classList.toggle("open");
      drawer.setAttribute("aria-hidden", String(!isOpen));
      menuToggle.setAttribute("aria-expanded", String(isOpen));
      document.getElementById("menuIconOpen").classList.toggle("hidden", isOpen);
      document.getElementById("menuIconClose").classList.toggle("hidden", !isOpen);
    });

    // Close mobile drawer when clicking backdrop
    document.getElementById("mobileDrawer").addEventListener("click", (e) => {
      if (e.target.id === "mobileDrawer") closeMobileDrawer();
    });

    // Logout buttons & modal
    document.getElementById("navLogoutBtn").addEventListener("click", openLogoutModal);
    document.getElementById("mobileLogoutBtn").addEventListener("click", openLogoutModal);
    document.getElementById("cancelLogoutBtn").addEventListener("click", closeLogoutModal);
    document.getElementById("confirmLogoutBtn").addEventListener("click", performLogout);
    document.getElementById("logoutModal").addEventListener("click", (e) => {
      if (e.target.id === "logoutModal") closeLogoutModal();
    });

    // Feature modules setup
    setupPasswordToggles();
    setupAuthForms();
    setupDetector();
    setupHistory();
    setupProfile();

    // Update UI & route on load
    updateAuthUI();
    window.addEventListener("hashchange", handleHashRoute);
    handleHashRoute();
  }

  document.addEventListener("DOMContentLoaded", init);
})();
