import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';
import 'package:focusflow/domain/entities/timer_state.dart';
import 'package:focusflow/domain/services/timer_service.dart';

class _RecordingListener implements TimerListener {
  final List<MapEntry<SessionPhase, Duration>> starts = <MapEntry<SessionPhase, Duration>>[];
  final List<MapEntry<SessionPhase, Duration>> completes = <MapEntry<SessionPhase, Duration>>[];

  @override
  void onPhaseStart(SessionPhase phase, Duration total) {
    starts.add(MapEntry<SessionPhase, Duration>(phase, total));
  }

  @override
  void onPhaseComplete(SessionPhase phase, Duration planned) {
    completes.add(MapEntry<SessionPhase, Duration>(phase, planned));
  }
}

void main() {
  group('TimerService', () {
    test('starts in idle with focus duration as remaining', () {
      final TimerSettings settings = TimerSettings.defaults();
      final TimerService service = TimerService(
        settings: settings,
        listener: _RecordingListener(),
      );
      expect(service.state.phase, SessionPhase.idle);
      expect(service.state.remaining, settings.focus);
      expect(service.state.isRunning, isFalse);
    });

    test('start() begins focus phase and notifies listener', () {
      final _RecordingListener listener = _RecordingListener();
      final TimerService service = TimerService(
        settings: TimerSettings.defaults(),
        listener: listener,
      )..start();

      expect(service.state.phase, SessionPhase.focus);
      expect(service.state.isRunning, isTrue);
      expect(listener.starts.length, 1);
      expect(listener.starts.first.key, SessionPhase.focus);
    });

    test('pause() preserves remaining time accurately', () async {
      DateTime fake = DateTime(2026);
      DateTime clock() => fake;
      final TimerService service = TimerService(
        settings: const TimerSettings(
          focus: Duration(seconds: 30),
          shortBreak: Duration(seconds: 5),
          longBreak: Duration(seconds: 10),
          cyclesBeforeLongBreak: 4,
          autoStartNext: false,
        ),
        listener: _RecordingListener(),
        clock: clock,
      )..start();
      fake = fake.add(const Duration(seconds: 10));
      service.pause();

      expect(service.state.isRunning, isFalse);
      expect(service.state.remaining, const Duration(seconds: 20));
    });

    test('reset() returns to initial idle state', () {
      final TimerService service = TimerService(
        settings: TimerSettings.defaults(),
        listener: _RecordingListener(),
      )
        ..start()
        ..reset();
      expect(service.state.phase, SessionPhase.idle);
      expect(service.state.isRunning, isFalse);
      expect(service.state.completedFocusCycles, 0);
    });

    test('advancing focus -> short break after 1 cycle (manual tick)',
        () async {
      DateTime fake = DateTime(2026);
      DateTime clock() => fake;
      final _RecordingListener listener = _RecordingListener();
      final TimerService service = TimerService(
        settings: const TimerSettings(
          focus: Duration(seconds: 1),
          shortBreak: Duration(seconds: 1),
          longBreak: Duration(seconds: 1),
          cyclesBeforeLongBreak: 4,
          autoStartNext: false,
        ),
        listener: listener,
        clock: clock,
      )..start();
      // Fast-forward past the focus interval and pump the ticker.
      fake = fake.add(const Duration(seconds: 2));
      // The ticker fires every 250ms; give it time.
      await Future<void>.delayed(const Duration(milliseconds: 400));

      expect(service.state.phase, SessionPhase.shortBreak);
      expect(service.state.completedFocusCycles, 1);
      expect(listener.completes.first.key, SessionPhase.focus);
    });

    test('skip() does not increment completedFocusCycles', () {
      final TimerService service = TimerService(
        settings: TimerSettings.defaults(),
        listener: _RecordingListener(),
      )
        ..start()
        ..skip();
      expect(service.state.completedFocusCycles, 0);
      expect(service.state.phase, SessionPhase.shortBreak);
    });

    test('progress is clamped to [0,1] and never NaN', () {
      final TimerState s = TimerState.initial(TimerSettings.defaults());
      final TimerState zero = s.copyWith(totalForPhase: Duration.zero);
      expect(zero.progress, 0);
      expect(s.progress, inInclusiveRange(0, 1));
    });
  });
}
