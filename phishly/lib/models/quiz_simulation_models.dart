/// Represents a single multiple-choice question in the cybersecurity quiz.
class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.category,
  });

  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String category;
}

/// Summary of a completed quiz attempt.
class QuizAttemptSummary {
  const QuizAttemptSummary({
    required this.score,
    required this.totalQuestions,
    required this.completedAt,
  });

  final int score;
  final int totalQuestions;
  final DateTime completedAt;

  int get percentage =>
      totalQuestions == 0 ? 0 : ((score / totalQuestions) * 100).round();

  Map<String, dynamic> toMap() => {
        'score': score,
        'totalQuestions': totalQuestions,
        'percentage': percentage,
        'completedAt': completedAt.toIso8601String(),
      };
}

/// A selectable clue inside an educational phishing simulation.
class SimulationClue {
  const SimulationClue({
    required this.id,
    required this.label,
    required this.isSuspicious,
    required this.explanation,
  });

  final String id;
  final String label;
  final bool isSuspicious;
  final String explanation;
}

/// A fictional email or SMS phishing simulation scenario.
class SimulationScenario {
  const SimulationScenario({
    required this.id,
    required this.channel,
    required this.title,
    required this.sender,
    required this.subject,
    required this.body,
    required this.clues,
  });

  /// "Email" or "SMS"
  final String channel;
  final String id;
  final String title;
  final String sender;
  final String subject;
  final String body;
  final List<SimulationClue> clues;
}
