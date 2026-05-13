import 'dart:math';

import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/sound.dart';

/// On-device adaptation rules engine.
///
/// The blueprint specifies that the "AI" should be a lightweight, private,
/// rules-based system rather than a server-backed neural network. This
/// keeps the app fast, free, and avoids exposing user behaviour to a
/// remote service (a real privacy win and also a Play-Store-policy win).
///
/// The engine maintains a per-sound score in `[0, +inf)` updated by:
///   - +1 when the user starts a session that includes the sound
///   - +2 when the session completes
///   - -1 when the user removes the sound mid-session
///   - exponential time-decay (`decayFactor` per day) so stale preferences
///     don't dominate forever.
class AiAdaptationEngine {
  AiAdaptationEngine({
    this.decayFactor = 0.97,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Map<String, _ScoreEntry> _scores = <String, _ScoreEntry>{};
  final double decayFactor;
  final DateTime Function() _clock;

  Map<String, double> debugScores() {
    final DateTime now = _clock();
    return _scores.map(
      (String k, _ScoreEntry v) =>
          MapEntry<String, double>(k, v.decayed(now, decayFactor)),
    );
  }

  void recordSessionStart(Iterable<String> soundIds) {
    final DateTime now = _clock();
    for (final String id in soundIds) {
      _bump(id, 1, now);
    }
  }

  void recordSessionCompleted(Iterable<String> soundIds) {
    final DateTime now = _clock();
    for (final String id in soundIds) {
      _bump(id, 2, now);
    }
  }

  void recordSoundRemoved(String soundId) {
    _bump(soundId, -1, _clock());
  }

  void _bump(String id, double delta, DateTime now) {
    final _ScoreEntry? prev = _scores[id];
    final double base = prev == null ? 0 : prev.decayed(now, decayFactor);
    final double next = max(0, base + delta).toDouble();
    _scores[id] = _ScoreEntry(score: next, updatedAt: now);
  }

  /// Recommend up to [count] sounds for the given phase. Recommendations
  /// blend:
  ///   - personal score (decayed) — learned from behaviour
  ///   - phase affinity (focus vs. break) — encoded via [Sound.tags]
  ///   - a small deterministic-random tiebreaker to keep things fresh
  List<Sound> recommend({
    required SessionPhase phase,
    required List<Sound> candidates,
    int count = 3,
    int seed = 0,
  }) {
    final DateTime now = _clock();
    final Random rng = Random(seed ^ now.day);
    final List<MapEntry<Sound, double>> scored = candidates.map((Sound s) {
      final double personal = _scores[s.id]?.decayed(now, decayFactor) ?? 0;
      final double affinity = _phaseAffinity(phase, s);
      final double jitter = rng.nextDouble() * 0.1;
      return MapEntry<Sound, double>(s, personal + affinity * 1.5 + jitter);
    }).toList()
      ..sort(
        (MapEntry<Sound, double> a, MapEntry<Sound, double> b) =>
            b.value.compareTo(a.value),
      );
    return scored
        .take(count)
        .map((MapEntry<Sound, double> e) => e.key)
        .toList(growable: false);
  }

  static double _phaseAffinity(SessionPhase phase, Sound s) {
    final List<String> tags = s.tags;
    switch (phase) {
      case SessionPhase.focus:
        if (tags.contains('focus') || tags.contains('deep_work')) return 1;
        if (tags.contains('work') || tags.contains('study')) return 0.7;
        return 0;
      case SessionPhase.shortBreak:
      case SessionPhase.longBreak:
        if (tags.contains('relax') || tags.contains('break')) return 1;
        if (tags.contains('sleep') || tags.contains('cozy')) return 0.6;
        return 0;
      case SessionPhase.idle:
        return 0.3;
    }
  }
}

class _ScoreEntry {
  const _ScoreEntry({required this.score, required this.updatedAt});

  final double score;
  final DateTime updatedAt;

  double decayed(DateTime now, double dailyFactor) {
    final double days =
        now.difference(updatedAt).inHours / 24.0;
    if (days <= 0) return score;
    return score * pow(dailyFactor, days).toDouble();
  }
}
