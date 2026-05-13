import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/audio/audio_engine.dart';

void main() {
  group('AudioEngine', () {
    test('declares sane channel limits', () {
      expect(AudioEngine.maxConcurrentChannels, greaterThan(8));
    });
  });
}
