import 'package:focusflow/core/storage/hive_setup.dart';
import 'package:focusflow/domain/entities/focus_session.dart';
import 'package:hive/hive.dart';

/// Persists [FocusSession] records and exposes queries used by the
/// stats screen.
///
/// Data is stored as plain JSON-safe maps (not typed adapters) so the
/// schema can evolve without breaking existing installs.
class SessionRepository {
  SessionRepository({Box<dynamic>? box})
      : _box = box ?? Hive.box<dynamic>(HiveBoxes.sessions);

  final Box<dynamic> _box;

  Future<void> add(FocusSession session) async {
    await _box.put(session.id, session.toJson());
  }

  List<FocusSession> all() {
    return _box.values
        .whereType<Map<dynamic, dynamic>>()
        .map(FocusSession.fromJson)
        .toList(growable: false);
  }

  /// Completed sessions starting on or after [from] (inclusive).
  List<FocusSession> completedSince(DateTime from) {
    return all()
        .where((FocusSession s) => s.completed && !s.startedAt.isBefore(from))
        .toList(growable: false);
  }

  /// Calculate the current consecutive-day streak. A day "counts" if at
  /// least one completed focus session began that day in the user's
  /// local timezone.
  int currentStreak({DateTime? now}) {
    final DateTime today = _truncateToDay(now ?? DateTime.now());
    final Set<DateTime> daysWithSessions = all()
        .where((FocusSession s) => s.completed)
        .map((FocusSession s) => _truncateToDay(s.startedAt))
        .toSet();
    if (daysWithSessions.isEmpty) return 0;
    int streak = 0;
    DateTime cursor = today;
    // Allow today to "count" even if user hasn't done a session yet today
    // — start the walk from yesterday if today is missing so we don't
    // prematurely reset the streak before bedtime.
    if (!daysWithSessions.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (daysWithSessions.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Duration totalFocusThisWeek({DateTime? now}) {
    final DateTime n = now ?? DateTime.now();
    final DateTime monday =
        _truncateToDay(n).subtract(Duration(days: n.weekday - 1));
    final List<FocusSession> weekSessions = completedSince(monday);
    return weekSessions.fold<Duration>(
      Duration.zero,
      (Duration acc, FocusSession s) => acc + s.actualDuration,
    );
  }

  static DateTime _truncateToDay(DateTime d) =>
      DateTime(d.year, d.month, d.day);
}
