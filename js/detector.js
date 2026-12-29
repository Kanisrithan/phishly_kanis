/* ==========================================================================
   Phishly — Client-Side Phishing Detection Engine (URL & Message Analyzer)
   ========================================================================== */

const PhishlyDetector = (() => {
  const SUSPICIOUS_TLDS = [
    ".xyz", ".top", ".click", ".zip", ".mov", ".loan", ".work",
    ".support", ".country", ".gq", ".ml", ".cf", ".tk", ".ga",
    ".buzz", ".rest", ".cam", ".icu", ".info"
  ];

  const URL_SHORTENERS = [
    "bit.ly", "tinyurl.com", "t.co", "goo.gl", "ow.ly",
    "is.gd", "buff.ly", "cutt.ly", "rb.gy", "shorturl.at"
  ];

  const BRAND_KEYWORDS = [
    "paypal", "apple", "google", "microsoft", "amazon", "netflix",
    "bank", "chase", "wellsfargo", "citibank", "hdfc", "icici", "sbi",
    "verify", "signin", "login", "secure", "account", "update", "wallet"
  ];

  const URGENCY_PATTERNS = [
    { regex: /\b(urgent|immediately|act now|final warning|within 24 hours|suspended|locked|permanently closed|terminated)\b/i, label: "High-pressure urgency language" },
    { regex: /\b(verify your (account|identity|password|card)|confirm your (login|details|bank)|reset your password)\b/i, label: "Credential harvesting request" },
    { regex: /\b(otp|one-time password|pin|cvv|ssn|social security|routing number|wire transfer|gift card|crypto)\b/i, label: "Sensitive financial or secret code request" },
    { regex: /\b(you won|congratulations|claim your prize|free gift|lottery|cash reward|unclaimed refund)\b/i, label: "Too-good-to-be-true reward lure" },
    { regex: /\b(unusual (activity|login)|unauthorized access|security alert|compromised)\b/i, label: "Fear-based security scare tactic" }
  ];

  function isIpAddress(hostname) {
    return /^(\d{1,3}\.){3}\d{1,3}$/.test(hostname) || /^\[?[0-9a-f:]+\]?$/i.test(hostname);
  }

  function analyzeUrl(rawInput) {
    const input = rawInput.trim();
    const flags = [];
    let score = 0;

    let normalized = input;
    if (!/^https?:\/\//i.test(normalized)) {
      normalized = "http://" + normalized;
    }

    let parsed;
    try {
      parsed = new URL(normalized);
    } catch {
      return {
        mode: "URL Scan",
        input,
        score: 65,
        verdict: "Suspicious",
        level: "warn",
        summary: "This input does not look like a valid standard web address.",
        flags: [
          {
            title: "Malformed URL structure",
            detail: "The address could not be parsed cleanly. Attackers sometimes use broken or obfuscated links to confuse users.",
            severity: "Medium"
          }
        ],
        recommendation: "Do not open this link. Double-check the spelling and visit the organization's official website directly."
      };
    }

    const host = parsed.hostname.toLowerCase();
    const fullLower = parsed.href.toLowerCase();

    // 1. Insecure HTTP
    if (parsed.protocol === "http:") {
      score += 18;
      flags.push({
        title: "Unencrypted HTTP connection",
        detail: "The link uses http:// instead of https://. Data entered on unencrypted sites can be intercepted.",
        severity: "Medium"
      });
    }

    // 2. IP Address used as domain
    if (isIpAddress(host)) {
      score += 38;
      flags.push({
        title: "Raw IP address instead of a domain name",
        detail: `The link points directly to "${host}". Legitimate banks and services rarely ask users to sign in via an IP address.`,
        severity: "High"
      });
    }

    // 3. '@' symbol trick
    if (input.includes("@")) {
      score += 30;
      flags.push({
        title: "Contains '@' redirect trick",
        detail: "Text before an '@' symbol in a URL can be ignored by browsers, masking the true destination.",
        severity: "High"
      });
    }

    // 4. Suspicious TLD
    const matchedTld = SUSPICIOUS_TLDS.find((tld) => host.endsWith(tld));
    if (matchedTld) {
      score += 24;
      flags.push({
        title: `High-risk domain ending (${matchedTld})`,
        detail: "This top-level domain is frequently abused in phishing campaigns due to low registration checks.",
        severity: "High"
      });
    }

    // 5. URL Shortener
    if (URL_SHORTENERS.some((s) => host === s || host.endsWith("." + s))) {
      score += 20;
      flags.push({
        title: "Shortened link hides destination",
        detail: "URL shorteners conceal where a link actually goes. Avoid entering sensitive information after clicking shortened URLs.",
        severity: "Medium"
      });
    }

    // 6. Excessive subdomains or hyphens
    const parts = host.split(".");
    if (parts.length >= 4 && !isIpAddress(host)) {
      score += 18;
      flags.push({
        title: "Excessive subdomains",
        detail: `Found ${parts.length} domain segments in "${host}". Scammers pile up trusted words as subdomains to hide the real domain.`,
        severity: "Medium"
      });
    }

    const hyphenCount = (host.match(/-/g) || []).length;
    if (hyphenCount >= 2) {
      score += 16;
      flags.push({
        title: "Multiple hyphens in domain",
        detail: `The domain contains ${hyphenCount} hyphens, a common tactic in lookalike phishing websites.`,
        severity: "Medium"
      });
    }

    // 7. Punycode / Homograph
    if (host.includes("xn--")) {
      score += 30;
      flags.push({
        title: "Possible lookalike (Punycode) characters",
        detail: "This domain uses internationalized encoding ('xn--'), which can visually imitate familiar brands.",
        severity: "High"
      });
    }

    // 8. Brand / security keyword stacking in hostname
    const matchedBrands = BRAND_KEYWORDS.filter((kw) => host.includes(kw));
    if (matchedBrands.length >= 2) {
      score += 22;
      flags.push({
        title: "Suspicious keyword stacking in domain",
        detail: `Detected sensitive keywords (${matchedBrands.slice(0, 4).join(", ")}) combined inside the web address.`,
        severity: "High"
      });
    } else if (matchedBrands.length === 1 && (matchedTld || hyphenCount >= 1 || parsed.protocol === "http:")) {
      score += 12;
      flags.push({
        title: "Sensitive keyword paired with risk signals",
        detail: `The address references "${matchedBrands[0]}" alongside other suspicious URL traits.`,
        severity: "Medium"
      });
    }

    // 9. Very long URL
    if (input.length > 85) {
      score += 10;
      flags.push({
        title: "Unusually long web address",
        detail: "Long URLs with many query parameters are often used to obscure the true destination or track victims.",
        severity: "Low"
      });
    }

    // 10. Suspicious path keywords
    if (/\/(verify|confirm|signin|login|webscr|password|suspend)/i.test(fullLower) && score >= 18) {
      score += 10;
      flags.push({
        title: "Account-verification path detected",
        detail: "The URL path directs to a login or verification page combined with other risk indicators.",
        severity: "Medium"
      });
    }

    score = Math.min(100, score);
    return buildResult("URL Scan", input, score, flags);
  }

  function analyzeMessage(rawInput) {
    const input = rawInput.trim();
    const flags = [];
    let score = 0;

    // Urgency & social engineering patterns
    for (const pattern of URGENCY_PATTERNS) {
      if (pattern.regex.test(input)) {
        score += 22;
        flags.push({
          title: pattern.label,
          detail: `This message contains phrasing commonly used to manipulate recipients into acting quickly without verifying.`,
          severity: "High"
        });
      }
    }

    // Check embedded links inside the message
    const urls = input.match(/https?:\/\/[^\s<>'"]+/gi) || [];
    if (urls.length > 0) {
      let maxUrlScore = 0;
      urls.slice(0, 3).forEach((u) => {
        const urlRes = analyzeUrl(u);
        if (urlRes.score > maxUrlScore) maxUrlScore = urlRes.score;
        if (urlRes.score >= 30) {
          flags.push({
            title: "Suspicious link embedded in message",
            detail: `Link "${u}" scored ${urlRes.score}/100 (${urlRes.verdict}).`,
            severity: urlRes.score >= 60 ? "High" : "Medium"
          });
        }
      });
      score += Math.round(maxUrlScore * 0.45);
    }

    // Excessive punctuation / all caps shout
    const capsWords = (input.match(/\b[A-Z]{4,}\b/g) || []).filter(
      (w) => !["HTTP", "HTTPS", "HTML", "FREE"].includes(w)
    );
    if (capsWords.length >= 2 || /!{2,}/.test(input)) {
      score += 10;
      flags.push({
        title: "Aggressive formatting (ALL CAPS / repeated '!')",
        detail: "Scam messages frequently use loud formatting to trigger panic or excitement.",
        severity: "Low"
      });
    }

    // Generic impersonal greeting
    if (/\b(dear customer|dear user|valued member|dear account holder)\b/i.test(input)) {
      score += 12;
      flags.push({
        title: "Generic greeting",
        detail: "Legitimate banks and employers usually address you by name rather than a generic title.",
        severity: "Low"
      });
    }

    score = Math.min(100, score);
    return buildResult("Message Scan", input, score, flags);
  }

  function buildResult(mode, input, score, flags) {
    let verdict = "Low Risk (Likely Safe)";
    let level = "safe";
    let summary = "No strong phishing indicators were detected, though you should always stay cautious with unexpected messages.";
    let recommendation = "Still verify the sender if you were not expecting this link or message, and never share OTPs or passwords.";

    if (score >= 60) {
      verdict = "High Risk — Likely Phishing";
      level = "danger";
      summary = "Multiple serious phishing warning signs were detected. Avoid clicking links or replying to this sender.";
      recommendation = "Do not enter any personal data. Capture a screenshot for evidence, block the sender, and report it via official cybercrime channels.";
    } else if (score >= 25) {
      verdict = "Suspicious — Proceed with Caution";
      level = "warn";
      summary = "Several unusual traits were found. Verify this source independently before taking any action.";
      recommendation = "Contact the organization using a trusted phone number or bookmarked website instead of using details inside the message.";
    }

    return {
      mode,
      input,
      score,
      verdict,
      level,
      summary,
      flags,
      recommendation
    };
  }

  return { analyzeUrl, analyzeMessage };
})();
