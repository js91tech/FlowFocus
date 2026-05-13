import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focusflow/app/providers.dart';
import 'package:focusflow/core/audio/audio_engine.dart';
import 'package:focusflow/core/utils/logger.dart';
import 'package:focusflow/domain/entities/focus_session.dart';
import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';
import 'package:focusflow/domain/entities/timer_state.dart';
import 'package:focusflow/domain/services/timer_service.dart';
import 'package:focusflow/features/sounds/mixer_controller.dart';
import 'package:uuid/uuid.dart';

class TimerController extends StateNotifier<TimerState>
    implements TimerListener {
  TimerController(this._ref, TimerSettings initial)
      : super(TimerState.initial(initial)) {
    _service = TimerService(settings: initial, listener: this);
    _service.addListener(_onServiceChanged);
  }

  final Ref _ref;
  late final TimerService _service;
  DateTime? _phaseStartedAt;
  String? _phaseSessionId;

  static const Uuid _uuid = Uuid();

  void start() => _service.start();
  void pause() => _service.pause();
  void reset() => _service.reset();
  void skip() => _service.skip();
  void updateSettings(TimerSettings s) => _service.updateSettings(s);

  void _onServiceChanged() => state = _service.state;

  @override
  void onPhaseStart(SessionPhase phase, Duration total) {
    _phaseStartedAt = DateTime.now();
    _phaseSessionId = _uuid.v4();
    final AudioEngine audio = _ref.read(audioEngineProvider);
    final List<String> active = audio.activeSoundIds.toList();
    if (phase == SessionPhase.focus) {
      _ref.read(aiAdaptationProvider).recordSessionStart(active);
      audio.resumeAll().catchError(
            (Object e, StackTrace st) =>
                AppLogger.error('TimerController', 'resumeAll failed', st, e),
          );
    } else {
      _ref.read(mixerControllerProvider.notifier).switchToBreakMix();
    }
  }

  @override
  void onPhaseComplete(SessionPhase phase, Duration planned) {
    final DateTime? startedAt = _phaseStartedAt;
    final String? sessionId = _phaseSessionId;
    final AudioEngine audio = _ref.read(audioEngineProvider);
    final List<String> soundIds = audio.activeSoundIds.toList();
    if (phase == SessionPhase.focus && startedAt != null && sessionId != null) {
      final FocusSession session = FocusSession(
        id: sessionId,
        startedAt: startedAt,
        endedAt: DateTime.now(),
        plannedDuration: planned,
        completed: true,
        soundIds: soundIds,
      );
      _ref
          .read(sessionRepositoryProvider)
          .add(session)
          .catchError((Object e, StackTrace st) {
        AppLogger.error('TimerController', 'persist session failed', st, e);
      });
      _ref.read(aiAdaptationProvider).recordSessionCompleted(soundIds);
      audio
          .fadeOutAndStop()
          .catchError(
            (Object e, StackTrace st) =>
                AppLogger.error('TimerController', 'fadeOut failed', st, e),
          );
    }
    _phaseStartedAt = null;
    _phaseSessionId = null;
  }

  @override
  void dispose() {
    _service
      ..removeListener(_onServiceChanged)
      ..dispose();
    super.dispose();
  }
}

final StateNotifierProvider<TimerController, TimerState> timerControllerProvider =
    StateNotifierProvider<TimerController, TimerState>((Ref ref) {
  final TimerSettings initial =
      ref.watch(preferencesRepositoryProvider).getTimerSettings();
  return TimerController(ref, initial);
});
