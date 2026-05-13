import 'package:meta/meta.dart';

/// Record of a single completed focus interval, persisted locally and
/// used to compute streaks and analytics.
@immutable
class FocusSession {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.plannedDuration,
    required this.completed,
    required this.soundIds,
  });

  factory FocusSession.fromJson(Map<dynamic, dynamic> json) {
    final List<dynamic> rawSounds =
        (json['soundIds'] as List<dynamic>?) ?? const <dynamic>[];
    return FocusSession(
      id: json['id'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
      endedAt: DateTime.parse(json['endedAt'] as String),
      plannedDuration: Duration(seconds: json['plannedSeconds'] as int),
      completed: json['completed'] as bool? ?? false,
      soundIds: rawSounds.cast<String>(),
    );
  }

  final String id;
  final DateTime startedAt;
  final DateTime endedAt;
  final Duration plannedDuration;
  final bool completed;
  final List<String> soundIds;

  Duration get actualDuration => endedAt.difference(startedAt);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
        'plannedSeconds': plannedDuration.inSeconds,
        'completed': completed,
        'soundIds': soundIds,
      };
}
