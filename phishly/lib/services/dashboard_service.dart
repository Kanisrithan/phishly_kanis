import 'package:flutter/material.dart';
import '../models/activity_model.dart';
import '../models/dashboard_models.dart';
import '../models/quiz_simulation_models.dart';
import 'auth_service.dart';
import 'firebase_progress_service.dart';

/// Provides learning resources, security tips, activity history, quiz tracking,
/// and progress metrics for Phishly. Automatically syncs with
/// [FirebaseProgressService] when cloud sync is active.
class DashboardService {
  DashboardService._();
  static final DashboardService instance = DashboardService._();

  final List<LearningItem> _learningItems = [
    const LearningItem(
      id: 'url-anatomy',
      title: 'Spotting Fake URLs',
      subtitle: 'Read domains right-to-left and detect lookalike subdomains.',
      duration: '5 min',
      level: 'Beginner',
      icon: Icons.link_rounded,
      isCompleted: true,
    ),
    const LearningItem(
      id: 'urgent-language',
      title: 'Urgency & Fear Tactics',
      subtitle: 'Recognize pressure cues in banking and delivery alerts.',
      duration: '4 min',
      level: 'Beginner',
      icon: Icons.warning_amber_rounded,
      isCompleted: true,
    ),
    const LearningItem(
      id: 'smishing-qr',
      title: 'SMS & QR Code Scams',
      subtitle: 'Verify shortened links and preview QR destinations first.',
      duration: '6 min',
      level: 'Intermediate',
      icon: Icons.qr_code_scanner_rounded,
      isCompleted: false,
    ),
    const LearningItem(
      id: 'digital-hygiene',
      title: 'Account Recovery Basics',
      subtitle: 'Use 2FA and preserve evidence if credentials are exposed.',
      duration: '5 min',
      level: 'Intermediate',
      icon: Icons.verified_user_rounded,
      isCompleted: false,
    ),
  ];

  final List<SecurityTip> securityTips = const [
    SecurityTip(
      title: 'Pause Before Tapping',
      description:
          'Legitimate banks and agencies rarely threaten immediate account closure via SMS or email.',
      icon: Icons.timer_outlined,
    ),
    SecurityTip(
      title: 'Never Share OTPs',
      description:
          'A one-time password grants direct access. Keep it private even if a caller sounds official.',
      icon: Icons.pin_outlined,
    ),
    SecurityTip(
      title: 'Save Screenshots Early',
      description:
          'Preserve sender details, URLs, and timestamps before deleting suspicious messages for legal reporting.',
      icon: Icons.screenshot_outlined,
    ),
  ];

  final List<ActivityRecord> _activities = [
    ActivityRecord(
      id: 'seed_1',
      title: 'Completed: Spotting Fake URLs',
      category: ActivityCategory.lesson,
      resultSummary: 'Lesson Completed',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
    ),
    ActivityRecord(
      id: 'seed_2',
      title: 'URL Scan: https://www.wikipedia.org/wiki/Phishing',
      category: ActivityCategory.assessment,
      resultSummary: 'Low Risk (0/100)',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
    ),
  ];

  final List<QuizAttemptSummary> _quizAttempts = [];

  int _scansCompleted = 3;
  int _legalGuidesRead = 2;
  static const int _totalLegalGuides = 4;

  List<LearningItem> get learningItems => List.unmodifiable(_learningItems);
  List<ActivityRecord> get activities => List.unmodifiable(_activities);
  List<QuizAttemptSummary> get quizAttempts => List.unmodifiable(_quizAttempts);

  int get completedLessonsCount =>
      _learningItems.where((i) => i.isCompleted).length;

  int get bestQuizPercentage {
    if (_quizAttempts.isEmpty) return 0;
    return _quizAttempts
        .map((a) => a.percentage)
        .reduce((a, b) => a > b ? a : b);
  }

  void toggleLearningItem(String id) {
    final idx = _learningItems.indexWhere((item) => item.id == id);
    if (idx != -1) {
      final current = _learningItems[idx];
      final updated = current.copyWith(isCompleted: !current.isCompleted);
      _learningItems[idx] = updated;

      if (updated.isCompleted) {
        logActivity(
          title: 'Completed: ${updated.title}',
          category: ActivityCategory.lesson,
          resultSummary: 'Lesson Completed',
        );
      }

      final user = AuthService.instance.currentUser;
      if (user != null) {
        FirebaseProgressService.instance.saveLearningProgress(
          uid: user.email,
          completedLessonIds: _learningItems
              .where((i) => i.isCompleted)
              .map((i) => i.id)
              .toList(),
        );
      }
    }
  }

  void incrementScans({String? label, String? resultSummary}) {
    _scansCompleted += 1;
    if (label != null && resultSummary != null) {
      logActivity(
        title: label,
        category: ActivityCategory.assessment,
        resultSummary: resultSummary,
      );
    }
  }

  void markLegalGuideRead({String? title}) {
    if (_legalGuidesRead < _totalLegalGuides) {
      _legalGuidesRead += 1;
    }
    if (title != null) {
      logActivity(
        title: title,
        category: ActivityCategory.legal,
        resultSummary: 'Reviewed',
      );
    }
  }

  void recordQuizAttempt({
    required int score,
    required int totalQuestions,
  }) {
    final attempt = QuizAttemptSummary(
      score: score,
      totalQuestions: totalQuestions,
      completedAt: DateTime.now(),
    );
    _quizAttempts.insert(0, attempt);

    logActivity(
      title: 'Cybersecurity Quiz ($totalQuestions Questions)',
      category: ActivityCategory.quiz,
      resultSummary: '$score/$totalQuestions (${attempt.percentage}%)',
    );

    final user = AuthService.instance.currentUser;
    if (user != null) {
      FirebaseProgressService.instance.saveQuizResult(
        uid: user.email,
        attempt: attempt,
      );
    }
  }

  void recordSimulationResult({
    required String scenarioTitle,
    required int found,
    required int totalSuspicious,
  }) {
    logActivity(
      title: 'Simulation: $scenarioTitle',
      category: ActivityCategory.simulation,
      resultSummary: 'Spotted $found/$totalSuspicious signs',
    );
  }

  void logActivity({
    required String title,
    required ActivityCategory category,
    required String resultSummary,
  }) {
    final record = ActivityRecord(
      id: 'act_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      category: category,
      resultSummary: resultSummary,
      timestamp: DateTime.now(),
    );
    _activities.insert(0, record);

    final user = AuthService.instance.currentUser;
    if (user != null) {
      FirebaseProgressService.instance.saveActivity(
        uid: user.email,
        activity: record,
      );
    }
  }

  void clearActivities() {
    _activities.clear();
  }

  ProgressOverview getProgressOverview() {
    final completedModules = completedLessonsCount;
    final totalModules = _learningItems.length;
    final moduleRatio = totalModules == 0 ? 0.0 : completedModules / totalModules;
    final legalRatio = _legalGuidesRead / _totalLegalGuides;
    final scanBonus = (_scansCompleted / 5).clamp(0.0, 1.0);
    final quizBonus = _quizAttempts.isEmpty ? 0.0 : bestQuizPercentage / 100.0;

    final score = ((moduleRatio * 0.35 +
                legalRatio * 0.25 +
                scanBonus * 0.15 +
                quizBonus * 0.25) *
            100)
        .round();

    return ProgressOverview(
      awarenessScore: score,
      completedModules: completedModules,
      totalModules: totalModules,
      scansCompleted: _scansCompleted,
      legalGuidesRead: _legalGuidesRead,
      totalLegalGuides: _totalLegalGuides,
    );
  }
}
