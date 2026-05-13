import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';
import 'package:focusflow/domain/entities/timer_state.dart';

/// Callbacks emitted by the timer at phase boundaries. Implemented by the
/// notifier so it can persist completed sessions and trigger audio.
abstract class TimerListener {
  void onPhaseStart(SessionPhase phase, Duration total);
  void onPhaseComplete(SessionPhase phase, Duration planned);
}

/// Headless Pomodoro state machine.
///
/// IMPORTANT: This implementation is wall-clock based — it stores the
/// absolute end time and computes `remaining` from `DateTime.now()` on
/// every tick. A naive timer that just decrements a counter every second
/// would drift badly (and would also undercount when the app is
/// backgrounded). Using a wall-clock anchor avoids both issues and
/// matches what the OS scheduler does for the user-visible countdown.
class TimerService extends ChangeNotifier {
  TimerService({
    required TimerSettings settings,
    required TimerListener listener,
    DateTime Function()? clock,
  })  : _state = TimerState.initial(settings),
        _listener = listener,
        _clock = clock ?? DateTime.now;

  final TimerListener _listener;
  final DateTime Function() _clock;

  TimerState _state;
  Timer? _ticker;
  DateTime? _endsAt;

  TimerState get state => _state;

  void updateSettings(TimerSettings settings) {
    final bool wasIdle = _state.phase == SessionPhase.idle;
    _state = _state.copyWith(
      settings: settings,
      // Only reset remaining when idle — otherwise we'd cut the user's
      // in-progress session short.
      remaining: wasIdle ? settings.focus : _state.remaining,
      totalForPhase: wasIdle ? settings.focus : _state.totalForPhase,
    );
    notifyListeners();
  }

  void start() {
    if (_state.isRunning) return;
    final SessionPhase nextPhase = _state.phase == SessionPhase.idle
        ? SessionPhase.focus
        : _state.phase;
    final Duration phaseTotal =
        _state.phase == SessionPhase.idle
            ? _state.settings.focus
            : _state.totalForPhase;
    final Duration remaining =
        _state.phase == SessionPhase.idle ? phaseTotal : _state.remaining;
    _endsAt = _clock().add(remaining);
    _state = _state.copyWith(
      phase: nextPhase,
      remaining: remaining,
      totalForPhase: phaseTotal,
      isRunning: true,
    );
    _listener.onPhaseStart(nextPhase, phaseTotal);
    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (!_state.isRunning) return;
    _ticker?.cancel();
    _ticker = null;
    final DateTime? endsAt = _endsAt;
    final Duration remaining =
        endsAt == null ? _state.remaining : endsAt.difference(_clock());
    _state = _state.copyWith(
      isRunning: false,
      remaining: remaining < Duration.zero ? Duration.zero : remaining,
    );
    _endsAt = null;
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    _state = TimerState.initial(_state.settings);
    notifyListeners();
  }

  /// Skip to the next phase without completing the current one. The
  /// current phase is reported as **not** completed so streaks and
  /// stats aren't inflated.
  void skip() {
    final SessionPhase finishedPhase = _state.phase;
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    _listener.onPhaseComplete(finishedPhase, _state.totalForPhase);
    _advancePhase(completed: false);
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    final DateTime? endsAt = _endsAt;
    if (endsAt == null) return;
    final Duration remaining = endsAt.difference(_clock());
    if (remaining <= Duration.zero) {
      _ticker?.cancel();
      _ticker = null;
      _endsAt = null;
      final SessionPhase finishedPhase = _state.phase;
      _state = _state.copyWith(remaining: Duration.zero);
      _listener.onPhaseComplete(finishedPhase, _state.totalForPhase);
      _advancePhase(completed: true);
      return;
    }
    _state = _state.copyWith(remaining: remaining);
    notifyListeners();
  }

  void _advancePhase({required bool completed}) {
    final TimerSettings s = _state.settings;
    SessionPhase next;
    int cycles = _state.completedFocusCycles;
    Duration nextDuration;
    if (_state.phase == SessionPhase.focus) {
      if (completed) cycles += 1;
      final bool longBreak = cycles > 0 && cycles % s.cyclesBeforeLongBreak == 0;
      next = longBreak ? SessionPhase.longBreak : SessionPhase.shortBreak;
      nextDuration = longBreak ? s.longBreak : s.shortBreak;
    } else {
      next = SessionPhase.focus;
      nextDuration = s.focus;
    }
    _state = _state.copyWith(
      phase: next,
      remaining: nextDuration,
      totalForPhase: nextDuration,
      completedFocusCycles: cycles,
      isRunning: false,
    );
    notifyListeners();
    if (s.autoStartNext) {
      start();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }
}
