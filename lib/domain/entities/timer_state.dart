import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';
import 'package:meta/meta.dart';

/// Snapshot of the timer service exposed via Riverpod.
@immutable
class TimerState {
  const TimerState({
    required this.phase,
    required this.remaining,
    required this.totalForPhase,
    required this.completedFocusCycles,
    required this.isRunning,
    required this.settings,
  });

  factory TimerState.initial(TimerSettings settings) => TimerState(
        phase: SessionPhase.idle,
        remaining: settings.focus,
        totalForPhase: settings.focus,
        completedFocusCycles: 0,
        isRunning: false,
        settings: settings,
      );

  final SessionPhase phase;
  final Duration remaining;
  final Duration totalForPhase;
  final int completedFocusCycles;
  final bool isRunning;
  final TimerSettings settings;

  /// Progress in [0.0, 1.0]. Returns 0.0 if [totalForPhase] is zero to
  /// avoid divide-by-zero NaN propagation into the UI.
  double get progress {
    final int total = totalForPhase.inMilliseconds;
    if (total <= 0) return 0;
    final int elapsed = total - remaining.inMilliseconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  TimerState copyWith({
    SessionPhase? phase,
    Duration? remaining,
    Duration? totalForPhase,
    int? completedFocusCycles,
    bool? isRunning,
    TimerSettings? settings,
  }) {
    return TimerState(
      phase: phase ?? this.phase,
      remaining: remaining ?? this.remaining,
      totalForPhase: totalForPhase ?? this.totalForPhase,
      completedFocusCycles:
          completedFocusCycles ?? this.completedFocusCycles,
      isRunning: isRunning ?? this.isRunning,
      settings: settings ?? this.settings,
    );
  }
}
