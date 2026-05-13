import 'dart:async';

import 'package:focusflow/core/utils/logger.dart';
import 'package:focusflow/domain/entities/sound.dart';
import 'package:just_audio/just_audio.dart';

/// Status of a single channel within the engine.
class ChannelStatus {
  const ChannelStatus({
    required this.soundId,
    required this.volume,
    required this.isPlaying,
  });

  final String soundId;
  final double volume;
  final bool isPlaying;
}

/// Low-level audio mixer. Owns one [AudioPlayer] per playing [Sound] and
/// keeps them in `LoopMode.one` for gapless playback.
///
/// This class is intentionally framework-agnostic so it can be tested
/// without a Flutter binding (just_audio mocks can be injected via the
/// `playerFactory` constructor parameter).
class AudioEngine {
  AudioEngine({AudioPlayer Function()? playerFactory})
      : _newPlayer = playerFactory ?? AudioPlayer.new;

  final AudioPlayer Function() _newPlayer;
  final Map<String, AudioPlayer> _players = <String, AudioPlayer>{};
  final Map<String, double> _volumes = <String, double>{};

  /// Hard cap to defend against pathological mixer configurations that
  /// would otherwise consume excessive resources. The free tier exposes
  /// 3 channels, premium 8, plus a small margin for transitions.
  static const int maxConcurrentChannels = 10;

  /// Currently playing sound IDs.
  Iterable<String> get activeSoundIds => _players.keys;

  /// Add or replace a sound at the given volume. Returns silently if
  /// the channel limit is reached to avoid silent OOM crashes.
  Future<void> setChannel(Sound sound, double volume) async {
    final double clamped = volume.clamp(0.0, 1.0);
    final AudioPlayer? existing = _players[sound.id];
    if (existing != null) {
      _volumes[sound.id] = clamped;
      await existing.setVolume(clamped);
      return;
    }
    if (_players.length >= maxConcurrentChannels) {
      AppLogger.warn(
        'AudioEngine',
        'Refusing to add ${sound.id}: channel limit reached',
      );
      return;
    }
    final AudioPlayer player = _newPlayer();
    try {
      await player.setAsset(sound.assetPath);
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(clamped);
      _players[sound.id] = player;
      _volumes[sound.id] = clamped;
      await player.play();
    } on Object catch (e, st) {
      AppLogger.error('AudioEngine', 'Failed to load ${sound.id}: $e', st);
      await player.dispose();
    }
  }

  Future<void> removeChannel(String soundId) async {
    final AudioPlayer? player = _players.remove(soundId);
    _volumes.remove(soundId);
    if (player != null) {
      await player.stop();
      await player.dispose();
    }
  }

  Future<void> setVolume(String soundId, double volume) async {
    final AudioPlayer? p = _players[soundId];
    if (p == null) return;
    final double clamped = volume.clamp(0.0, 1.0);
    _volumes[soundId] = clamped;
    await p.setVolume(clamped);
  }

  Future<void> pauseAll() async {
    await Future.wait(_players.values.map((AudioPlayer p) => p.pause()));
  }

  Future<void> resumeAll() async {
    await Future.wait(_players.values.map((AudioPlayer p) => p.play()));
  }

  /// Smoothly fade the master mix to silent then stop all channels.
  /// Used at the end of a focus session to avoid jarring audio cutoff.
  Future<void> fadeOutAndStop({
    Duration duration = const Duration(seconds: 2),
    int steps = 20,
  }) async {
    if (_players.isEmpty) return;
    final Map<String, double> snapshot = Map<String, double>.from(_volumes);
    final Duration stepDur =
        Duration(milliseconds: duration.inMilliseconds ~/ steps);
    for (int i = steps - 1; i >= 0; i--) {
      final double factor = i / steps;
      for (final MapEntry<String, double> entry in snapshot.entries) {
        final AudioPlayer? p = _players[entry.key];
        if (p != null) {
          await p.setVolume(entry.value * factor);
        }
      }
      await Future<void>.delayed(stepDur);
    }
    await stopAll();
    // Restore logical volumes so the next session uses the user's mix.
    _volumes.addAll(snapshot);
  }

  Future<void> stopAll() async {
    final List<AudioPlayer> toDispose = _players.values.toList();
    _players.clear();
    for (final AudioPlayer p in toDispose) {
      try {
        await p.stop();
      } finally {
        await p.dispose();
      }
    }
  }

  List<ChannelStatus> snapshot() {
    return _players.entries
        .map(
          (MapEntry<String, AudioPlayer> e) => ChannelStatus(
            soundId: e.key,
            volume: _volumes[e.key] ?? 0,
            isPlaying: e.value.playing,
          ),
        )
        .toList(growable: false);
  }

  Future<void> dispose() => stopAll();
}
