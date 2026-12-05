import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// ActivityService — GitHub-style activity data for the current user.
///
/// Counts how many tasks the user completed per day (tasks assigned to
/// them with status 'done', bucketed by `updatedAt` day). Powers the
/// profile ActivityHeatmap and the dashboard Highlights card.
class ActivityService {
  ActivityService._();
  static final ActivityService instance = ActivityService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static DateTime dayKey(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Live map of day → completed-task count for tasks assigned to me.
  Stream<Map<DateTime, int>> myCompletionCounts() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const {});
    return _firestore
        .collectionGroup('tasks')
        .where('assignedTo', isEqualTo: uid)
        .snapshots()
        .map((snap) {
      final counts = <DateTime, int>{};
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['status'] != 'done') continue;
        final ts = (data['updatedAt'] as Timestamp?) ??
            (data['createdAt'] as Timestamp?);
        if (ts == null) continue;
        final key = dayKey(ts.toDate());
        counts[key] = (counts[key] ?? 0) + 1;
      }
      return counts;
    });
  }

  /// Tasks completed in the last 7 days (including today).
  static int completedThisWeek(Map<DateTime, int> counts) {
    final today = dayKey(DateTime.now());
    var total = 0;
    for (var i = 0; i < 7; i++) {
      total += counts[today.subtract(Duration(days: i))] ?? 0;
    }
    return total;
  }

  /// Current streak: consecutive days (ending today, or yesterday if
  /// today has none yet) with at least one completed task.
  static int currentStreak(Map<DateTime, int> counts) {
    var cursor = dayKey(DateTime.now());
    if ((counts[cursor] ?? 0) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while ((counts[cursor] ?? 0) > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Total completed tasks across all recorded days.
  static int totalCompleted(Map<DateTime, int> counts) =>
      counts.values.fold(0, (a, b) => a + b);

  /// The single most productive day (null when no activity).
  static MapEntry<DateTime, int>? bestDay(Map<DateTime, int> counts) {
    MapEntry<DateTime, int>? best;
    for (final e in counts.entries) {
      if (best == null || e.value > best.value) best = e;
    }
    return best;
  }
}
