import 'package:flutter/material.dart';

/// Represents a bite-sized phishing learning resource on the dashboard.
class LearningItem {
  const LearningItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.level,
    required this.icon,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String duration;
  final String level;
  final IconData icon;
  final bool isCompleted;

  LearningItem copyWith({bool? isCompleted}) {
    return LearningItem(
      id: id,
      title: title,
      subtitle: subtitle,
      duration: duration,
      level: level,
      icon: icon,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Represents a quick security tip shown on the dashboard.
class SecurityTip {
  const SecurityTip({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final IconData icon;
}

/// Aggregated progress metrics for the user dashboard.
class ProgressOverview {
  const ProgressOverview({
    required this.awarenessScore,
    required this.completedModules,
    required this.totalModules,
    required this.scansCompleted,
    required this.legalGuidesRead,
    required this.totalLegalGuides,
  });

  final int awarenessScore;
  final int completedModules;
  final int totalModules;
  final int scansCompleted;
  final int legalGuidesRead;
  final int totalLegalGuides;

  double get moduleProgress => totalModules == 0 ? 0 : completedModules / totalModules;
  double get legalProgress => totalLegalGuides == 0 ? 0 : legalGuidesRead / totalLegalGuides;
}
