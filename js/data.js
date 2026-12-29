/* ==========================================================================
   Phishly — Educational Content, Legal Awareness Guides & Quiz Data
   ========================================================================== */

const PHISHLY_DATA = {
  sampleScans: {
    phishingUrl: "http://secure-login-verify-bank.account-update.xyz/signin?user=confirm",
    safeUrl: "https://www.wikipedia.org/wiki/Phishing",
    phishingMsg:
      "URGENT: Your bank account has been suspended due to unusual login activity! Verify your identity and password within 24 hours at http://192.168.1.45/bank-verify or your account will be permanently closed.",
    safeMsg:
      "Hi team, just a reminder that our monthly project review is scheduled for Thursday at 2:00 PM in Conference Room B. Please bring your updated slides."
  },

  legalCards: [
    {
      id: "legal-identity-theft",
      category: "Cybercrime & Fraud",
      badge: "Know Your Rights",
      title: "Identity Theft & Online Impersonation",
      summary:
        "Creating fake banking pages, impersonating trusted organizations, or stealing login credentials is a punishable cybercrime in most jurisdictions worldwide.",
      points: [
        "Fraudulent impersonation using computers or mobile devices carries fines and imprisonment under cybercrime statutes.",
        "Victims have the right to request account freezes, transaction disputes, and deletion of unauthorized data.",
        "Banks and payment providers generally have zero-liability reporting windows for unauthorized phishing transfers."
      ]
    },
    {
      id: "legal-evidence",
      category: "Evidence Preservation",
      badge: "First Steps",
      title: "Preserving Digital Evidence Safely",
      summary:
        "Before deleting a phishing email or blocking a scammer's number, preserve clear proof so cybercrime investigators and banks can trace the attack.",
      points: [
        "Take clear screenshots showing the full URL, sender address, phone number, and timestamp.",
        "Do not forward the message as plain text alone—save the original email headers (.eml) when possible.",
        "Document any bank reference numbers, UPI/transaction IDs, and communication logs immediately."
      ]
    },
    {
      id: "legal-privacy",
      category: "Data Protection",
      badge: "Privacy Law",
      title: "Data Breach & Privacy Protections",
      summary:
        "Laws such as GDPR, CCPA, and national digital data protection acts require organizations to safeguard your personal information and notify you after breaches.",
      points: [
        "You have the right to know what personal data a company collects and how it is protected.",
        "If a phishing attack follows a company data leak, you can request confirmation and remediation.",
        "Report suspicious misuse of your personal data to your national data protection authority."
      ]
    },
    {
      id: "legal-reporting",
      category: "Official Channels",
      badge: "Action Guide",
      title: "Reporting Phishing & Recovering Accounts",
      summary:
        "Fast reporting significantly improves the chance of blocking malicious websites, reversing unauthorized transactions, and protecting other users.",
      points: [
        "Contact your bank's official fraud helpline immediately—never use a phone number from the suspicious message.",
        "File a report with your national cybercrime portal (e.g., cybercrime.gov.in, IC3.gov, or Action Fraud UK).",
        "Change compromised passwords right away and enable two-factor authentication (2FA) on all critical accounts."
      ]
    }
  ],

  legalFaq: [
    {
      q: "What should I do in the first 30 minutes after clicking a phishing link?",
      a: "Disconnect the device if anything downloaded automatically, change passwords for affected accounts from a clean device, enable two-factor authentication (2FA), alert your bank if financial details were shared, and save screenshots as evidence."
    },
    {
      q: "Am I legally liable if someone tricks me into sharing a one-time password (OTP)?",
      a: "Liability depends on local banking regulations and how quickly you report the incident. Prompt reporting, filing a cybercrime complaint, and documenting that you were targeted by social engineering strengthens your dispute claim."
    },
    {
      q: "Can phishing emails or SMS messages be reported even if I did not lose money?",
      a: "Yes. Reporting attempted phishing helps telecom providers, email services, and law enforcement block scam domains and phone numbers before they harm someone else."
    },
    {
      q: "Is clicking a phishing link by mistake illegal?",
      a: "No. Victims of phishing are protected under cybercrime and consumer protection laws. Law enforcement distinguishes between innocent victims and malicious attackers."
    }
  ],

  learningModules: [
    {
      id: "mod-url-anatomy",
      level: "Beginner",
      duration: "5 min read",
      title: "Anatomy of a Phishing URL",
      summary:
        "Learn how attackers disguise fake websites using misleading subdomains, misspelled brand names, IP addresses, and risky top-level domains.",
      takeaways: [
        "Always read a domain from right to left—the real domain sits right before the first single slash (/).",
        "Watch out for hyphens, lookalike characters (0 instead of o, 1 instead of l), and unexpected endings like .xyz or .top.",
        "HTTPS with a padlock only means the connection is encrypted; phishing sites can use HTTPS too."
      ]
    },
    {
      id: "mod-social-engineering",
      level: "Beginner",
      duration: "6 min read",
      title: "Spotting Urgent & Emotional Triggers",
      summary:
        "Discover why scammers rely on fear, urgency, and fake rewards to rush people into sharing passwords, OTPs, or payment details.",
      takeaways: [
        "Phrases like 'Account suspended in 24 hours' or 'Claim your prize now' are classic manipulation cues.",
        "Legitimate banks and government agencies rarely ask for passwords or PINs through email or SMS.",
        "Pause for 30 seconds and verify using an official app or bookmarked website."
      ]
    },
    {
      id: "mod-sms-voice",
      level: "Intermediate",
      duration: "5 min read",
      title: "Smishing, Vishing & QR Scams",
      summary:
        "Phishing goes beyond email. Understand how text messages, spoofed phone calls, and tampered QR codes target everyday mobile users.",
      takeaways: [
        "Smishing uses shortened links in delivery, bank, or tax SMS alerts.",
        "Vishing callers may pretend to be tech support or bank fraud officers using spoofed caller IDs.",
        "Always inspect the URL preview before opening a scanned QR code."
      ]
    },
    {
      id: "mod-legal-safety",
      level: "Intermediate",
      duration: "7 min read",
      title: "Cyber Laws & Digital Hygiene",
      summary:
        "Build lasting habits combining strong security practices with awareness of your legal rights when reporting cyber fraud.",
      takeaways: [
        "Use unique passwords for every account and turn on app-based or hardware 2FA.",
        "Keep software and mobile browsers updated to close known security gaps.",
        "Preserve screenshots and transaction IDs immediately when filing a cybercrime report."
      ]
    }
  ],

  quizQuestions: [
    {
      question: "Which part of 'https://bank-security.example-login.xyz/verify' is the actual domain?",
      options: [
        "bank-security",
        "example-login.xyz",
        "verify",
        "https://"
      ],
      answer: 1,
      explanation: "The real domain is the portion immediately before the first single slash ('/'): example-login.xyz."
    },
    {
      question: "An SMS claims your parcel is held and asks for a small fee via a shortened link. What should you do?",
      options: [
        "Click the link quickly to avoid losing the parcel",
        "Reply with your home address and card details",
        "Verify directly on the courier's official website or app",
        "Forward the link to friends to see if it works"
      ],
      answer: 2,
      explanation: "Always verify delivery notices through the official courier app or website rather than tapping unexpected links."
    },
    {
      question: "True or False: A website with HTTPS and a padlock icon is guaranteed to be legitimate.",
      options: [
        "True — only verified companies can get HTTPS",
        "False — attackers can also use HTTPS on fake phishing sites",
        "True — HTTPS blocks all social engineering attacks",
        "False — HTTPS only works on mobile devices"
      ],
      answer: 1,
      explanation: "HTTPS encrypts traffic between you and the site, but it does not prove the site belongs to a trustworthy organization."
    },
    {
      question: "If you accidentally enter your password on a phishing site, what is the best first step?",
      options: [
        "Ignore it and hope nothing happens",
        "Change your password immediately on the real site and enable 2FA",
        "Email the attacker asking them to delete it",
        "Delete the email before saving any evidence"
      ],
      answer: 1,
      explanation: "Changing your password right away and turning on 2FA limits damage while you preserve evidence and monitor your account."
    },
    {
      question: "Which of the following is the best legal evidence to save after a phishing incident?",
      options: [
        "Only a verbal memory of the message",
        "Screenshots showing sender details, full URL, timestamps, and transaction IDs",
        "Nothing — investigators cannot use screenshots",
        "Your personal PIN written on paper"
      ],
      answer: 1,
      explanation: "Clear screenshots, original headers, and transaction reference numbers help banks and cybercrime agencies investigate effectively."
    }
  ]
};
