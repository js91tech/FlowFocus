import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/audio/sound_library.dart';
import 'package:focusflow/domain/entities/session_phase.dart';
import 'package:focusflow/domain/entities/sound.dart';
import 'package:focusflow/domain/services/ai_adaptation.dart';

void main() {
  group('AiAdaptationEngine', () {
    test('recommend() returns the requested count', () {
      final AiAdaptationEngine engine = AiAdaptationEngine();
      final List<Sound> recs = engine.recommend(
        phase: SessionPhase.focus,
        candidates: SoundLibrary.free,
      );
      expect(recs.length, 3);
    });

    test('phase affinity dominates initial recommendations', () {
      final AiAdaptationEngine engine = AiAdaptationEngine();
      final List<Sound> focusRecs = engine.recommend(
        phase: SessionPhase.focus,
        candidates: SoundLibrary.all(),
      );
      // All top-3 focus recommendations should have a focus-friendly tag.
      for (final Sound s in focusRecs) {
        final bool hasFocusy = s.tags.contains('focus') ||
            s.tags.contains('deep_work') ||
            s.tags.contains('work') ||
            s.tags.contains('study');
        expect(hasFocusy, isTrue, reason: '${s.id} ranked too high for focus');
      }
    });

    test('completing a session bumps score over removing it', () {
      final DateTime now = DateTime(2026);
      final AiAdaptationEngine engine = AiAdaptationEngine(clock: () => now)
        ..recordSessionCompleted(<String>['rain'])
        ..recordSoundRemoved('cafe');

      final Map<String, double> scores = engine.debugScores();
      expect(scores['rain']! > scores['cafe']!, isTrue);
      expect(scores['cafe'], 0);
    });

    test('score decays over time', () {
      DateTime now = DateTime(2026);
      final AiAdaptationEngine engine = AiAdaptationEngine(
        clock: () => now,
        decayFactor: 0.5,
      )..recordSessionCompleted(<String>['rain']);
      final double initial = engine.debugScores()['rain']!;

      now = now.add(const Duration(days: 4));
      final double later = engine.debugScores()['rain']!;
      expect(later < initial, isTrue);
    });
  });
}
