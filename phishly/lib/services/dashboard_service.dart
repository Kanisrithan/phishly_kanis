import 'package:flutter/material.dart';
import '../models/dashboard_models.dart';

/// Provides learning resources, security tips, and progress metrics for Phishly.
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

  int _scansCompleted = 3;
  int _legalGuidesRead = 2;
  static const int _totalLegalGuides = 4;

  List<LearningItem> get learningItems => List.unmodifiable(_learningItems);

  void toggleLearningItem(String id) {
    final idx = _learningItems.indexWhere((item) => item.id == id);
    if (idx != -1) {
      final current = _learningItems[idx];
      _learningItems[idx] = current.copyWith(isCompleted: !current.isCompleted);
    }
  }

  void incrementScans() {
    _scansCompleted += 1;
  }

  void markLegalGuideRead() {
    if (_legalGuidesRead < _totalLegalGuides) {
      _legalGuidesRead += 1;
    }
  }

  ProgressOverview getProgressOverview() {
    final completedModules = _learningItems.where((i) => i.isCompleted).length;
    final totalModules = _learningItems.length;
    final moduleRatio = totalModules == 0 ? 0.0 : completedModules / totalModules;
    final legalRatio = _legalGuidesRead / _totalLegalGuides;
    final scanBonus = (_scansCompleted / 5).clamp(0.0, 1.0);

    final score = ((moduleRatio * 0.45 + legalRatio * 0.35 + scanBonus * 0.20) * 100).round();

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
