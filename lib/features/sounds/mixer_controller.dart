import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/providers.dart';
import 'package:focusflow/core/audio/audio_engine.dart';
import 'package:focusflow/core/audio/sound_library.dart';
import 'package:focusflow/core/utils/logger.dart';
import 'package:focusflow/domain/entities/mixer_channel.dart';
import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/sound.dart';
import 'package:focusflow/domain/services/ai_adaptation.dart';
import 'package:focusflow/features/paywall/premium_controller.dart';

/// Public state for the sound mixer: the current list of active channels.
class MixerState {
  const MixerState({required this.channels});

  factory MixerState.empty() => const MixerState(channels: <MixerChannel>[]);

  final List<MixerChannel> channels;

  int get length => channels.length;
  bool get isFull => channels.length >= maxChannelsHard;

  /// Free tier: up to 3 simultaneous sounds. Premium: up to 8. We expose
  /// the per-tier limit lazily via [limitFor] so the controller can also
  /// degrade gracefully if the user downgrades.
  static const int maxChannelsFree = 3;
  static const int maxChannelsPremium = 8;
  // The audio engine guards against catastrophic over-allocation.
  static const int maxChannelsHard = 10;

  static int limitFor({required bool isPremium}) =>
      isPremium ? maxChannelsPremium : maxChannelsFree;

  MixerState copyWith({List<MixerChannel>? channels}) =>
      MixerState(channels: channels ?? this.channels);
}

class MixerController extends StateNotifier<MixerState> {
  MixerController(this._ref) : super(MixerState.empty());

  final Ref _ref;

  AudioEngine get _engine => _ref.read(audioEngineProvider);

  bool _hasChannelFor(String soundId) =>
      state.channels.any((MixerChannel c) => c.sound.id == soundId);

  /// Toggle a sound on/off in the mixer. Returns false when the action
  /// was rejected (e.g. premium-only sound for a free user, or limit
  /// reached) so the UI can show an appropriate prompt.
  Future<bool> toggle(Sound sound) async {
    if (_hasChannelFor(sound.id)) {
      await remove(sound.id);
      return true;
    }
    return add(sound);
  }

  Future<bool> add(Sound sound) async {
    final bool isPremium = _ref.read(premiumControllerProvider).isPremium;
    if (sound.isPremium && !isPremium) return false;
    final int limit = MixerState.limitFor(isPremium: isPremium);
    if (state.channels.length >= limit) return false;
    final MixerChannel channel = MixerChannel.initial(sound);
    state = state.copyWith(
      channels: <MixerChannel>[...state.channels, channel],
    );
    try {
      await _engine.setChannel(sound, channel.effectiveVolume);
    } on Object catch (e, st) {
      AppLogger.error('Mixer', 'add failed', st, e);
    }
    return true;
  }

  Future<void> remove(String soundId) async {
    state = state.copyWith(
      channels: state.channels
          .where((MixerChannel c) => c.sound.id != soundId)
          .toList(growable: false),
    );
    await _engine.removeChannel(soundId);
    _ref.read(aiAdaptationProvider).recordSoundRemoved(soundId);
  }

  Future<void> setVolume(String soundId, double volume) async {
    state = state.copyWith(
      channels: state.channels
          .map(
            (MixerChannel c) =>
                c.sound.id == soundId ? c.copyWith(volume: volume) : c,
          )
          .toList(growable: false),
    );
    await _engine.setVolume(soundId, volume);
  }

  Future<void> setMuted(String soundId, {required bool muted}) async {
    state = state.copyWith(
      channels: state.channels.map((MixerChannel c) {
        if (c.sound.id != soundId) return c;
        return c.copyWith(muted: muted);
      }).toList(growable: false),
    );
    final MixerChannel? channel =
        state.channels.where((MixerChannel c) => c.sound.id == soundId).firstOrNull;
    if (channel != null) {
      await _engine.setVolume(soundId, channel.effectiveVolume);
    }
  }

  /// Called by the timer when transitioning into a break. Auto-swaps
  /// the active mix toward restorative sounds picked by the AI engine.
  void switchToBreakMix() {
    final AiAdaptationEngine ai = _ref.read(aiAdaptationProvider);
    final List<Sound> recs = ai.recommend(
      phase: SessionPhase.shortBreak,
      candidates: SoundLibrary.free,
      count: 2,
    );
    // Replace existing channels gradually: keep ones still recommended,
    // remove others, then add missing recommendations.
    final Set<String> keepIds = recs.map((Sound s) => s.id).toSet();
    for (final MixerChannel c
        in List<MixerChannel>.from(state.channels)) {
      if (!keepIds.contains(c.sound.id)) {
        // Fire-and-forget — the engine handles its own failure logging.
        unawaited(remove(c.sound.id));
      }
    }
    for (final Sound s in recs) {
      if (!_hasChannelFor(s.id)) {
        unawaited(add(s));
      }
    }
  }
}

// Tiny utility used above to make `await`less promises explicit.
void unawaited(Future<void> future) {
  future.ignore();
}

final StateNotifierProvider<MixerController, MixerState>
    mixerControllerProvider =
    StateNotifierProvider<MixerController, MixerState>(
  (Ref ref) => MixerController(ref),
);

extension _IterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final Iterator<T> it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
