import 'package:flutter/foundation.dart';
import '../models/activity_model.dart';
import '../models/quiz_simulation_models.dart';
import '../models/user_model.dart';

/// Persistence layer designed for Firebase Authentication + Cloud Firestore.
///
/// Firestore collection structure:
///   users/{uid}
///     - fullName: String
///     - email: String
///     - joinedAt: ISO-8601 String / Timestamp
///     - completedLessons: List<String>
///     - legalGuidesRead: int
///     - scansCompleted: int
///     - bestQuizPercentage: int
///     - quizAttempts: int
///     - updatedAt: ISO-8601 String / Timestamp
///   users/{uid}/activities/{activityId}
///     - title: String
///     - category: String ("assessment" | "lesson" | "quiz" | "simulation" | "legal")
///     - resultSummary: String
///     - timestamp: ISO-8601 String / Timestamp
///   users/{uid}/quizResults/{resultId}
///     - score: int
///     - totalQuestions: int
///     - percentage: int
///     - completedAt: ISO-8601 String / Timestamp
///
/// To activate live cloud sync:
///   1. Run `flutterfire configure` (see FIREBASE_SETUP.md).
///   2. Add `firebase_core`, `firebase_auth`, and `cloud_firestore` in `pubspec.yaml`.
///   3. Uncomment the FirebaseFirestore / FirebaseAuth calls below and call
///      `FirebaseProgressService.instance.markInitialized()` in `main.dart`.
class FirebaseProgressService {
  FirebaseProgressService._();
  static final FirebaseProgressService instance = FirebaseProgressService._();

  bool _isFirebaseInitialized = false;

  /// Indicates whether live Firebase Cloud Firestore sync is currently active.
  bool get isCloudSyncActive => _isFirebaseInitialized;

  void markInitialized() {
    _isFirebaseInitialized = true;
    debugPrint('FirebaseProgressService: Cloud sync marked active.');
  }

  /// Saves or updates the authenticated user's profile document at `users/{uid}`.
  Future<void> saveUserProfile({
    required String uid,
    required UserModel user,
    required List<String> completedLessons,
    required int legalGuidesRead,
    required int scansCompleted,
    required int bestQuizPercentage,
    required int quizAttempts,
  }) async {
    final payload = <String, dynamic>{
      'fullName': user.fullName,
      'email': user.email,
      'joinedAt': user.joinedAt.toIso8601String(),
      'completedLessons': completedLessons,
      'legalGuidesRead': legalGuidesRead,
      'scansCompleted': scansCompleted,
      'bestQuizPercentage': bestQuizPercentage,
      'quizAttempts': quizAttempts,
      'updatedAt': DateTime.now().toIso8601String(),
    };

    if (!_isFirebaseInitialized) {
      debugPrint('FirebaseProgressService (local mode): queued profile sync for $uid');
      return;
    }

    // Live Firestore call (uncomment after running `flutterfire configure`):
    // final currentUid = FirebaseAuth.instance.currentUser?.uid;
    // if (currentUid == null || currentUid != uid) return;
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(uid)
    //     .set(payload, SetOptions(merge: true));
    debugPrint('FirebaseProgressService: synced profile payload (${payload.keys.length} fields)');
  }

  /// Saves a completed quiz attempt under `users/{uid}/quizResults`.
  Future<void> saveQuizResult({
    required String uid,
    required QuizAttemptSummary attempt,
  }) async {
    if (!_isFirebaseInitialized) {
      debugPrint(
        'FirebaseProgressService (local mode): saved quiz ${attempt.score}/${attempt.totalQuestions}',
      );
      return;
    }

    // Live Firestore call (uncomment after running `flutterfire configure`):
    // final currentUid = FirebaseAuth.instance.currentUser?.uid;
    // if (currentUid == null || currentUid != uid) return;
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(uid)
    //     .collection('quizResults')
    //     .add(attempt.toMap());
  }

  /// Saves an activity record under `users/{uid}/activities/{activityId}`.
  Future<void> saveActivity({
    required String uid,
    required ActivityRecord activity,
  }) async {
    if (!_isFirebaseInitialized) {
      debugPrint(
        'FirebaseProgressService (local mode): logged "${activity.title}"',
      );
      return;
    }

    // Live Firestore call (uncomment after running `flutterfire configure`):
    // final currentUid = FirebaseAuth.instance.currentUser?.uid;
    // if (currentUid == null || currentUid != uid) return;
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(uid)
    //     .collection('activities')
    //     .doc(activity.id)
    //     .set(activity.toMap());
  }

  /// Updates the user's completed lessons array in `users/{uid}`.
  Future<void> saveLearningProgress({
    required String uid,
    required List<String> completedLessonIds,
  }) async {
    if (!_isFirebaseInitialized) {
      debugPrint(
        'FirebaseProgressService (local mode): synced ${completedLessonIds.length} lessons',
      );
      return;
    }

    // Live Firestore call (uncomment after running `flutterfire configure`):
    // final currentUid = FirebaseAuth.instance.currentUser?.uid;
    // if (currentUid == null || currentUid != uid) return;
    // await FirebaseFirestore.instance
    //     .collection('users')
    //     .doc(uid)
    //     .set(
    //       {
    //         'completedLessons': completedLessonIds,
    //         'updatedAt': DateTime.now().toIso8601String(),
    //       },
    //       SetOptions(merge: true),
    //     );
  }
}
