import 'package:flutter/material.dart';

/// Expandable topic shown on the Legal Awareness screen.
class LegalTopic {
  const LegalTopic({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.explanation,
    required this.keyPoints,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String explanation;
  final List<String> keyPoints;
}

/// Information Technology Act, 2000 provision summary.
class CyberLawProvision {
  const CyberLawProvision({
    required this.section,
    required this.title,
    required this.summary,
    required this.penaltyNote,
    required this.relevance,
  });

  final String section;
  final String title;
  final String summary;
  final String penaltyNote;
  final String relevance;
}

/// Step inside the Indian Cybercrime Reporting guide.
class ReportingStep {
  const ReportingStep({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
  });

  final int number;
  final String title;
  final String description;
  final IconData icon;
}

/// Interactive lesson card for the Phishing Awareness Lessons module.
class PhishingLesson {
  const PhishingLesson({
    required this.id,
    required this.title,
    required this.tagline,
    required this.description,
    required this.exampleTitle,
    required this.exampleText,
    required this.redFlags,
    required this.protectionTip,
    required this.icon,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String tagline;
  final String description;
  final String exampleTitle;
  final String exampleText;
  final List<String> redFlags;
  final String protectionTip;
  final IconData icon;
  final Color accentColor;
}

/// Detailed safety tip card for the Cybersecurity Safety Tips screen.
class DetailedSecurityTip {
  const DetailedSecurityTip({
    required this.title,
    required this.category,
    required this.summary,
    required this.icon,
    required this.checklist,
  });

  final String title;
  final String category;
  final String summary;
  final IconData icon;
  final List<String> checklist;
}
