import 'dart:math' as math;
import '../models/detection_models.dart';

/// Defensive, offline phishing analysis service for URLs, emails, and SMS messages.
///
/// IMPORTANT: This service inspects text and URL strings purely locally and
/// NEVER automatically opens, fetches, or follows any suspicious link.
class PhishingAnalyzerService {
  PhishingAnalyzerService._();
  static final PhishingAnalyzerService instance = PhishingAnalyzerService._();

  static const List<String> _suspiciousTlds = [
    '.xyz', '.top', '.click', '.zip', '.mov', '.loan', '.work',
    '.support', '.country', '.gq', '.ml', '.cf', '.tk', '.ga',
    '.buzz', '.rest', '.cam', '.icu', '.vip', '.shop',
  ];

  static const List<String> _urlShorteners = [
    'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'ow.ly',
    'is.gd', 'buff.ly', 'cutt.ly', 'rb.gy', 'shorturl.at',
  ];

  static const List<String> _trustedBrands = [
    'paypal', 'apple', 'google', 'microsoft', 'amazon', 'netflix',
    'facebook', 'instagram', 'whatsapp', 'chase', 'citibank',
    'wellsfargo', 'hdfcbank', 'icicibank', 'sbi',
  ];

  static const List<String> _freeEmailDomains = [
    'gmail.com', 'yahoo.com', 'outlook.com', 'hotmail.com',
    'aol.com', 'mail.com', 'protonmail.com', 'yandex.com',
  ];

  static final RegExp _urlRegex = RegExp(
    r'https?://[^\s<>"]+|www\.[^\s<>"]+',
    caseSensitive: false,
  );

  // =========================================================================
  // URL ANALYSIS (Defensive — never opens the URL)
  // =========================================================================
  DetectionResult analyzeUrl(String rawInput) {
    final input = rawInput.trim();
    final warnings = <WarningSign>[];
    var score = 0;

    final hasScheme = RegExp(r'^https?://', caseSensitive: false).hasMatch(input);
    final normalized = hasScheme ? input : 'http://$input';
    final uri = Uri.tryParse(normalized);

    if (uri == null || uri.host.isEmpty) {
      return DetectionResult(
        sourceType: AnalysisSourceType.url,
        inputPreview: input,
        riskScore: 65,
        riskLevel: RiskLevel.suspicious,
        summary: 'This web address could not be parsed reliably.',
        explanation:
            'Malformed or obfuscated URLs are sometimes used to hide the true destination or confuse security checks.',
        warningSigns: const [
          WarningSign(
            title: 'Invalid or obfuscated URL format',
            description:
                'The entered value does not follow a standard website address structure.',
            severity: WarningSeverity.medium,
            category: 'URL Pattern',
          ),
        ],
        safetyActions: _actionsForLevel(RiskLevel.suspicious),
        analyzedAt: DateTime.now(),
      );
    }

    final host = uri.host.toLowerCase();
    final fullLower = uri.toString().toLowerCase();

    // 1. HTTPS usage
    if (!hasScheme) {
      score += 12;
      warnings.add(const WarningSign(
        title: 'Missing HTTPS scheme',
        description:
            'No secure "https://" prefix was included. Always verify you are on an encrypted site before signing in.',
        severity: WarningSeverity.low,
        category: 'Protocol',
      ));
    } else if (uri.scheme.toLowerCase() == 'http') {
      score += 20;
      warnings.add(const WarningSign(
        title: 'Unencrypted HTTP connection',
        description:
            'This link uses http:// instead of https://. Passwords or payment data entered on HTTP sites can be intercepted.',
        severity: WarningSeverity.medium,
        category: 'Protocol',
      ));
    }

    // 2. Raw IP address instead of domain
    if (_isIpAddress(host)) {
      score += 40;
      warnings.add(WarningSign(
        title: 'Raw IP address used as domain',
        description:
            'The URL points directly to "$host" instead of a verified company domain name.',
        severity: WarningSeverity.high,
        category: 'URL Pattern',
      ));
    }

    // 3. '@' redirect trick
    if (input.contains('@')) {
      score += 32;
      warnings.add(const WarningSign(
        title: 'Contains "@" redirect symbol',
        description:
            'Everything before an "@" symbol in a URL can be ignored by browsers, masking the real host.',
        severity: WarningSeverity.high,
        category: 'URL Pattern',
      ));
    }

    // 4. Punycode / homograph characters
    if (host.contains('xn--')) {
      score += 30;
      warnings.add(const WarningSign(
        title: 'Possible lookalike (Punycode) domain',
        description:
            'Internationalized "xn--" encoding can visually mimic trusted brand names using foreign characters.',
        severity: WarningSeverity.high,
        category: 'Spelling',
      ));
    }

    // 5. Suspicious TLD
    final matchedTld = _suspiciousTlds.where(host.endsWith).firstOrNull;
    if (matchedTld != null) {
      score += 24;
      warnings.add(WarningSign(
        title: 'High-risk domain ending ($matchedTld)',
        description:
            'The "$matchedTld" top-level domain is frequently used for disposable phishing pages.',
        severity: WarningSeverity.high,
        category: 'Domain',
      ));
    }

    // 6. URL shortener
    final isShortener =
        _urlShorteners.any((s) => host == s || host.endsWith('.$s'));
    if (isShortener) {
      score += 22;
      warnings.add(const WarningSign(
        title: 'Shortened URL hides destination',
        description:
            'Short links obscure where you will actually land. Do not enter sensitive information after following them.',
        severity: WarningSeverity.medium,
        category: 'URL Pattern',
      ));
    }

    // 7. Misleading / excessive subdomains
    final parts = host.split('.');
    if (parts.length >= 4 && !_isIpAddress(host)) {
      score += 18;
      warnings.add(WarningSign(
        title: 'Excessive subdomains (${parts.length} levels)',
        description:
            'Attackers stack familiar words inside subdomains of "$host" to disguise the real registered domain.',
        severity: WarningSeverity.medium,
        category: 'Subdomain',
      ));
    }

    final registeredDomain =
        parts.length >= 2 ? parts[parts.length - 2] : host;
    final subdomainPortion = parts.length > 2
        ? parts.sublist(0, parts.length - 2).join('.')
        : '';

    for (final brand in _trustedBrands) {
      if (subdomainPortion.contains(brand) &&
          !registeredDomain.contains(brand)) {
        score += 28;
        warnings.add(WarningSign(
          title: 'Misleading brand name in subdomain',
          description:
              '"$brand" appears in the subdomain rather than the true domain ("$registeredDomain").',
          severity: WarningSeverity.high,
          category: 'Subdomain',
        ));
        break;
      }
    }

    // 8. Domain spelling irregularities / typosquatting
    final cleanedDomain = registeredDomain.replaceAll(RegExp(r'[-_]'), '');
    final hasDigitSubstitution =
        RegExp(r'[a-z][0135]|[0135][a-z]').hasMatch(registeredDomain);

    String? lookalikeMatch;
    for (final brand in _trustedBrands) {
      if (brand.length < 5) continue;
      final normalizedBrandLookalike = cleanedDomain
          .replaceAll('0', 'o')
          .replaceAll('1', 'l')
          .replaceAll('3', 'e')
          .replaceAll('5', 's');
      final dist = _levenshtein(normalizedBrandLookalike, brand);
      if (dist > 0 && dist <= 2) {
        lookalikeMatch = brand;
        break;
      }
    }

    if (lookalikeMatch != null) {
      score += 32;
      warnings.add(WarningSign(
        title: 'Possible domain typosquatting',
        description:
            'The domain "$registeredDomain" closely resembles "$lookalikeMatch" with subtle spelling changes.',
        severity: WarningSeverity.high,
        category: 'Spelling',
      ));
    } else if (hasDigitSubstitution) {
      score += 14;
      warnings.add(const WarningSign(
        title: 'Mixed letters and digits in domain name',
        description:
            'Digits inside words (like "0" for "o" or "1" for "l") are a common lookalike spoofing trick.',
        severity: WarningSeverity.medium,
        category: 'Spelling',
      ));
    }

    // 9. Multiple hyphens
    final hyphenCount = '-'.allMatches(host).length;
    if (hyphenCount >= 2) {
      score += 15;
      warnings.add(WarningSign(
        title: 'Multiple hyphens in domain ($hyphenCount found)',
        description:
            'Fake login portals often string multiple keywords together with hyphens (e.g., "secure-bank-verify").',
        severity: WarningSeverity.medium,
        category: 'Spelling',
      ));
    }

    // 10. Suspicious path / query keywords
    final sensitiveMatches = RegExp(
      r'\b(login|signin|verify|confirm|password|update|suspend|wallet|webscr|secure)\b',
    ).allMatches(fullLower).length;

    if (sensitiveMatches >= 2 && score >= 14) {
      score += 14;
      warnings.add(const WarningSign(
        title: 'Account-verification keywords detected',
        description:
            'The URL combines login or verification terms with other risk signals typical of credential harvesting.',
        severity: WarningSeverity.medium,
        category: 'URL Pattern',
      ));
    }

    // 11. Unusually long URL
    if (input.length > 85) {
      score += 10;
      warnings.add(const WarningSign(
        title: 'Unusually long web address',
        description:
            'Excessively long URLs with extra parameters can obscure the real destination.',
        severity: WarningSeverity.low,
        category: 'URL Pattern',
      ));
    }

    return _buildResult(
      sourceType: AnalysisSourceType.url,
      inputPreview: input,
      rawScore: score,
      warnings: warnings,
    );
  }

  // =========================================================================
  // EMAIL PHISHING DETECTION
  // =========================================================================
  DetectionResult analyzeEmail({
    String sender = '',
    required String body,
  }) {
    final trimmedSender = sender.trim();
    final trimmedBody = body.trim();
    final combined = '$trimmedSender\n$trimmedBody';
    final warnings = <WarningSign>[];
    var score = 0;

    // 1. Suspicious sender details
    if (trimmedSender.isNotEmpty) {
      final senderLower = trimmedSender.toLowerCase();
      final domainMatch = RegExp(r'@([a-z0-9.\-]+\.[a-z]{2,})').firstMatch(senderLower);
      final senderDomain = domainMatch?.group(1) ?? '';

      if (senderDomain.isNotEmpty &&
          _freeEmailDomains.contains(senderDomain) &&
          RegExp(r'\b(bank|support|security|admin|payroll|hr|paypal|apple|amazon|google|microsoft|tax|irs)\b')
              .hasMatch(senderLower)) {
        score += 26;
        warnings.add(WarningSign(
          title: 'Official claim from a free email provider',
          description:
              'Sender "$trimmedSender" references an organization or support team while using "$senderDomain".',
          severity: WarningSeverity.high,
          category: 'Sender',
        ));
      }

      if (senderDomain.isNotEmpty) {
        final matchedTld = _suspiciousTlds.where(senderDomain.endsWith).firstOrNull;
        if (matchedTld != null) {
          score += 24;
          warnings.add(WarningSign(
            title: 'Suspicious sender domain ($matchedTld)',
            description:
                'The sender domain "$senderDomain" uses a high-risk extension common in spam and phishing.',
            severity: WarningSeverity.high,
            category: 'Sender',
          ));
        }
      }

      if (RegExp(r'\b(noreply|no-reply).*verify|security-alert|account-update\b')
          .hasMatch(senderLower)) {
        score += 14;
        warnings.add(const WarningSign(
          title: 'Suspicious automated sender address',
          description:
              'The sender address uses alert or verification phrasing commonly forged in phishing emails.',
          severity: WarningSeverity.medium,
          category: 'Sender',
        ));
      }
    }

    // 2. Urgent / fear-based language
    if (RegExp(
      r'\b(urgent|immediately|act now|within 24 hours|final warning|suspended|locked|permanently closed|unauthorized access|unusual login|terminated)\b',
      caseSensitive: false,
    ).hasMatch(combined)) {
      score += 24;
      warnings.add(const WarningSign(
        title: 'Urgent or threatening language',
        description:
            'The email pressures you to act fast to avoid penalties or account suspension—a classic phishing trigger.',
        severity: WarningSeverity.high,
        category: 'Urgency',
      ));
    }

    // 3. Requests for confidential information
    if (RegExp(
      r'\b(password|passcode|otp|one-time password|pin|cvv|credit card|bank account|social security|ssn|login credentials|verify your identity|confirm your account)\b',
      caseSensitive: false,
    ).hasMatch(combined)) {
      score += 30;
      warnings.add(const WarningSign(
        title: 'Requests confidential information',
        description:
            'Legitimate organizations never ask you to reply with passwords, OTPs, PINs, or card details via email.',
        severity: WarningSeverity.high,
        category: 'Confidential Data',
      ));
    }

    // 4. Generic impersonal greeting
    if (RegExp(
      r'\b(dear customer|dear user|valued member|dear account holder|dear client)\b',
      caseSensitive: false,
    ).hasMatch(trimmedBody)) {
      score += 12;
      warnings.add(const WarningSign(
        title: 'Generic greeting',
        description:
            'Addressing you as "Dear Customer" instead of your real name is common in mass phishing campaigns.',
        severity: WarningSeverity.low,
        category: 'Social Engineering',
      ));
    }

    // 5. Embedded links
    final urls = _urlRegex
        .allMatches(trimmedBody)
        .map((m) => m.group(0)!)
        .toSet()
        .take(3);

    for (final foundUrl in urls) {
      final urlRes = analyzeUrl(foundUrl);
      if (urlRes.riskScore >= 25) {
        score += (urlRes.riskScore * 0.45).round();
        warnings.add(WarningSign(
          title: 'Suspicious link embedded in email',
          description:
              'Link "$foundUrl" scored ${urlRes.riskScore}/100 (${urlRes.riskLevel.label}). Do not open it.',
          severity: urlRes.riskLevel == RiskLevel.high
              ? WarningSeverity.high
              : WarningSeverity.medium,
          category: 'Links',
        ));
      }
    }

    // 6. Aggressive formatting
    if (RegExp(r'!{2,}').hasMatch(trimmedBody)) {
      score += 8;
      warnings.add(const WarningSign(
        title: 'Excessive exclamation marks',
        description:
            'Repeated punctuation is often used to create panic or false excitement.',
        severity: WarningSeverity.low,
        category: 'Formatting',
      ));
    }

    return _buildResult(
      sourceType: AnalysisSourceType.email,
      inputPreview: trimmedSender.isNotEmpty
          ? 'From: $trimmedSender\n$trimmedBody'
          : trimmedBody,
      rawScore: score,
      warnings: warnings,
    );
  }

  // =========================================================================
  // SMS PHISHING (SMISHING) DETECTION
  // =========================================================================
  DetectionResult analyzeSms({
    String sender = '',
    required String message,
  }) {
    final trimmedSender = sender.trim();
    final trimmedMessage = message.trim();
    final warnings = <WarningSign>[];
    var score = 0;

    // 1. Impersonation of banks, couriers, tax/gov, telecom
    if (RegExp(
      r'\b(bank|hdfc|icici|sbi|chase|wellsfargo|paypal|irs|tax|customs|parcel|courier|dhl|fedex|ups|usps|netflix|amazon|electricity|kyc|telecom|sim block)\b',
      caseSensitive: false,
    ).hasMatch('$trimmedSender $trimmedMessage') &&
        RegExp(
          r'\b(verify|blocked|suspended|update|fee|held|expired|urgent|click|link|penalty)\b',
          caseSensitive: false,
        ).hasMatch(trimmedMessage)) {
      score += 26;
      warnings.add(const WarningSign(
        title: 'Possible organization impersonation',
        description:
            'The SMS mimics a trusted bank, courier, utility, or government agency demanding urgent action.',
        severity: WarningSeverity.high,
        category: 'Impersonation',
      ));
    }

    // 2. Fake offers / prizes / refunds
    if (RegExp(
      r'\b(you won|winner|congratulations|free gift|claim your prize|lottery|cashback|bonus reward|limited offer|unclaimed refund|instant loan|guaranteed return)\b',
      caseSensitive: false,
    ).hasMatch(trimmedMessage)) {
      score += 28;
      warnings.add(const WarningSign(
        title: 'Too-good-to-be-true offer or prize',
        description:
            'Unexpected rewards, lottery wins, or instant refunds are common lures used in SMS scams.',
        severity: WarningSeverity.high,
        category: 'Fake Offer',
      ));
    }

    // 3. Requests for personal / financial info
    if (RegExp(
      r'\b(otp|pin|cvv|password|kyc|aadhaar|pan|ssn|card number|bank details|account number|date of birth|share code)\b',
      caseSensitive: false,
    ).hasMatch(trimmedMessage)) {
      score += 30;
      warnings.add(const WarningSign(
        title: 'Requests personal or financial information',
        description:
            'Never share OTPs, PINs, ID numbers, or KYC details over text message.',
        severity: WarningSeverity.high,
        category: 'Personal Info',
      ));
    }

    // 4. Urgent wording
    if (RegExp(
      r'\b(urgent|immediately|today only|last chance|within \d+ hours|expires today|deactivated|disconnected)\b',
      caseSensitive: false,
    ).hasMatch(trimmedMessage)) {
      score += 18;
      warnings.add(const WarningSign(
        title: 'High-pressure urgency cue',
        description:
            'Scam texts push immediate action so you tap links before thinking carefully.',
        severity: WarningSeverity.medium,
        category: 'Urgency',
      ));
    }

    // 5. Suspicious or shortened links in SMS
    final urls = _urlRegex
        .allMatches(trimmedMessage)
        .map((m) => m.group(0)!)
        .toSet()
        .take(3);

    for (final foundUrl in urls) {
      final urlRes = analyzeUrl(foundUrl);
      if (urlRes.riskScore >= 20) {
        score += (urlRes.riskScore * 0.5).round();
        warnings.add(WarningSign(
          title: 'Suspicious link in SMS',
          description:
              'Embedded link "$foundUrl" scored ${urlRes.riskScore}/100 (${urlRes.riskLevel.label}).',
          severity: urlRes.riskLevel == RiskLevel.high
              ? WarningSeverity.high
              : WarningSeverity.medium,
          category: 'Links',
        ));
      }
    }

    // 6. Unrecognized personal/long sender number claiming urgent business
    if (trimmedSender.isNotEmpty &&
        RegExp(r'^\+?\d{10,15}$').hasMatch(trimmedSender.replaceAll(' ', '')) &&
        score >= 20) {
      score += 12;
      warnings.add(WarningSign(
        title: 'Unverified mobile number sender',
        description:
            'Official alerts rarely come from ordinary personal phone numbers like "$trimmedSender".',
        severity: WarningSeverity.medium,
        category: 'Impersonation',
      ));
    }

    return _buildResult(
      sourceType: AnalysisSourceType.sms,
      inputPreview: trimmedSender.isNotEmpty
          ? 'Sender: $trimmedSender\n$trimmedMessage'
          : trimmedMessage,
      rawScore: score,
      warnings: warnings,
    );
  }

  // =========================================================================
  // Helpers
  // =========================================================================
  DetectionResult _buildResult({
    required AnalysisSourceType sourceType,
    required String inputPreview,
    required int rawScore,
    required List<WarningSign> warnings,
  }) {
    final score = rawScore.clamp(0, 100);
    final RiskLevel level;
    final String summary;
    final String explanation;

    if (score >= 60) {
      level = RiskLevel.high;
      summary = 'High probability of a phishing or scam attempt.';
      explanation =
          'Multiple strong warning signs were detected in this ${sourceType.name}. Attackers commonly combine these patterns to steal passwords, OTPs, or money.';
    } else if (score >= 25) {
      level = RiskLevel.suspicious;
      summary = 'Unusual indicators found — verify carefully before trusting.';
      explanation =
          'This ${sourceType.name} does not conclusively prove fraud, but it contains traits often used in deceptive messages or websites. Always double-check independently.';
    } else {
      level = RiskLevel.low;
      summary = 'No major phishing warning signs were detected.';
      explanation =
          'Based on our offline defensive checks, this ${sourceType.name} appears relatively low risk. Even so, stay cautious with unexpected requests or downloads.';
    }

    return DetectionResult(
      sourceType: sourceType,
      inputPreview: inputPreview,
      riskScore: score,
      riskLevel: level,
      summary: summary,
      explanation: explanation,
      warningSigns: warnings,
      safetyActions: _actionsForLevel(level),
      analyzedAt: DateTime.now(),
    );
  }

  List<String> _actionsForLevel(RiskLevel level) {
    switch (level) {
      case RiskLevel.high:
        return const [
          'Do NOT click any links, download attachments, or reply to the sender.',
          'Never share passwords, OTPs, PINs, or banking information.',
          'Capture a screenshot showing sender details and timestamps as legal evidence.',
          'Block the sender and report the incident to your bank or national cybercrime portal.',
          'If you already clicked or shared credentials, change passwords and enable 2FA immediately.',
        ];
      case RiskLevel.suspicious:
        return const [
          'Verify the request by contacting the company through its official app or website.',
          'Do not rely on phone numbers or links included inside the suspicious message.',
          'Inspect the real domain name carefully before entering any personal data.',
          'Keep a screenshot if you plan to report repeated attempts.',
        ];
      case RiskLevel.low:
        return const [
          'Still confirm the sender if the message was unexpected.',
          'Avoid sharing sensitive credentials unless you initiated the request yourself.',
          'Keep two-factor authentication (2FA) turned on for important accounts.',
        ];
    }
  }

  bool _isIpAddress(String host) {
    return RegExp(r'^(\d{1,3}\.){3}\d{1,3}$').hasMatch(host) ||
        (host.startsWith('[') && host.endsWith(']'));
  }

  int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    final prev = List<int>.generate(b.length + 1, (i) => i);
    final curr = List<int>.filled(b.length + 1, 0);

    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      for (var j = 0; j <= b.length; j++) {
        prev[j] = curr[j];
      }
    }
    return prev[b.length];
  }
}
