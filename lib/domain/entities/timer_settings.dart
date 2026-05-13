import 'package:meta/meta.dart';

/// Immutable Pomodoro session configuration.
///
/// Durations are stored as [Duration] rather than minutes to avoid
/// off-by-one rounding errors in the timer service.
@immutable
class TimerSettings {
  const TimerSettings({
    required this.focus,
    required this.shortBreak,
    required this.longBreak,
    required this.cyclesBeforeLongBreak,
    required this.autoStartNext,
  }) : assert(
          cyclesBeforeLongBreak > 0,
          'cyclesBeforeLongBreak must be > 0',
        );

  // Non-const validating factory: enforces positive durations at runtime
  // (can't be enforced in a const ctor because Duration getters aren't
  // available in constant evaluation).
  factory TimerSettings.checked({
    required Duration focus,
    required Duration shortBreak,
    required Duration longBreak,
    required int cyclesBeforeLongBreak,
    required bool autoStartNext,
  }) {
    if (focus <= Duration.zero) {
      throw ArgumentError.value(focus, 'focus', 'must be positive');
    }
    if (shortBreak <= Duration.zero) {
      throw ArgumentError.value(shortBreak, 'shortBreak', 'must be positive');
    }
    if (longBreak <= Duration.zero) {
      throw ArgumentError.value(longBreak, 'longBreak', 'must be positive');
    }
    return TimerSettings(
      focus: focus,
      shortBreak: shortBreak,
      longBreak: longBreak,
      cyclesBeforeLongBreak: cyclesBeforeLongBreak,
      autoStartNext: autoStartNext,
    );
  }

  /// Default 25/5/15 Pomodoro config, used on first launch.
  factory TimerSettings.defaults() => const TimerSettings(
        focus: Duration(minutes: 25),
        shortBreak: Duration(minutes: 5),
        longBreak: Duration(minutes: 15),
        cyclesBeforeLongBreak: 4,
        autoStartNext: false,
      );

  final Duration focus;
  final Duration shortBreak;
  final Duration longBreak;
  final int cyclesBeforeLongBreak;
  final bool autoStartNext;

  TimerSettings copyWith({
    Duration? focus,
    Duration? shortBreak,
    Duration? longBreak,
    int? cyclesBeforeLongBreak,
    bool? autoStartNext,
  }) {
    return TimerSettings(
      focus: focus ?? this.focus,
      shortBreak: shortBreak ?? this.shortBreak,
      longBreak: longBreak ?? this.longBreak,
      cyclesBeforeLongBreak:
          cyclesBeforeLongBreak ?? this.cyclesBeforeLongBreak,
      autoStartNext: autoStartNext ?? this.autoStartNext,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimerSettings &&
        other.focus == focus &&
        other.shortBreak == shortBreak &&
        other.longBreak == longBreak &&
        other.cyclesBeforeLongBreak == cyclesBeforeLongBreak &&
        other.autoStartNext == autoStartNext;
  }

  @override
  int get hashCode => Object.hash(
        focus,
        shortBreak,
        longBreak,
        cyclesBeforeLongBreak,
        autoStartNext,
      );
}
