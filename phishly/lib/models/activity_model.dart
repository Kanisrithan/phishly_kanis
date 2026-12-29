import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

/// Categories of tracked user activities.
enum ActivityCategory {
  assessment,
  lesson,
  quiz,
  simulation,
  legal,
}

extension ActivityCategoryInfo on ActivityCategory {
  String get label {
    switch (this) {
      case ActivityCategory.assessment:
        return 'Assessment';
      case ActivityCategory.lesson:
        return 'Lesson';
      case ActivityCategory.quiz:
        return 'Quiz';
      case ActivityCategory.simulation:
        return 'Simulation';
      case ActivityCategory.legal:
        return 'Legal Guide';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityCategory.assessment:
        return Icons.radar_rounded;
      case ActivityCategory.lesson:
        return Icons.menu_book_rounded;
      case ActivityCategory.quiz:
        return Icons.quiz_rounded;
      case ActivityCategory.simulation:
        return Icons.psychology_outlined;
      case ActivityCategory.legal:
        return Icons.gavel_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ActivityCategory.assessment:
        return AppTheme.primaryBlue;
      case ActivityCategory.lesson:
        return AppTheme.successGreen;
      case ActivityCategory.quiz:
        return const Color(0xFF2563EB);
      case ActivityCategory.simulation:
        return AppTheme.warningAmber;
      case ActivityCategory.legal:
        return AppTheme.deepBlue;
    }
  }

  Color get backgroundColor {
    switch (this) {
      case ActivityCategory.assessment:
        return AppTheme.softBlue;
      case ActivityCategory.lesson:
        return AppTheme.successBg;
      case ActivityCategory.quiz:
        return AppTheme.softBlue;
      case ActivityCategory.simulation:
        return AppTheme.warningBg;
      case ActivityCategory.legal:
        return const Color(0xFFEFF6FF);
    }
  }
}

/// Represents a saved activity record shown on the Activity History screen.
class ActivityRecord {
  const ActivityRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.resultSummary,
    required this.timestamp,
  });

  final String id;
  final String title;
  final ActivityCategory category;
  final String resultSummary;
  final DateTime timestamp;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'category': category.name,
        'resultSummary': resultSummary,
        'timestamp': timestamp.toIso8601String(),
      };

  factory ActivityRecord.fromMap(Map<String, dynamic> map) {
    final categoryName = map['category'] as String? ?? 'assessment';
    final category = ActivityCategory.values.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => ActivityCategory.assessment,
    );
    return ActivityRecord(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? 'Activity',
      category: category,
      resultSummary: map['resultSummary'] as String? ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
