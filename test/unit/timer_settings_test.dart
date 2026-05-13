import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';

void main() {
  group('TimerSettings.checked', () {
    test('rejects non-positive focus duration', () {
      expect(
        () => TimerSettings.checked(
          focus: Duration.zero,
          shortBreak: const Duration(minutes: 5),
          longBreak: const Duration(minutes: 15),
          cyclesBeforeLongBreak: 4,
          autoStartNext: false,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects non-positive short break', () {
      expect(
        () => TimerSettings.checked(
          focus: const Duration(minutes: 25),
          shortBreak: const Duration(seconds: -1),
          longBreak: const Duration(minutes: 15),
          cyclesBeforeLongBreak: 4,
          autoStartNext: false,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects non-positive cycle count via const ctor assert', () {
      expect(
        () => TimerSettings(
          focus: const Duration(minutes: 25),
          shortBreak: const Duration(minutes: 5),
          longBreak: const Duration(minutes: 15),
          cyclesBeforeLongBreak: 0,
          autoStartNext: false,
        ),
        throwsA(isA<AssertionError>()),
      );
    });

    test('copyWith returns a new instance with updated fields', () {
      final TimerSettings base = TimerSettings.defaults();
      final TimerSettings updated =
          base.copyWith(focus: const Duration(minutes: 45));
      expect(updated.focus, const Duration(minutes: 45));
      expect(updated.shortBreak, base.shortBreak);
      expect(identical(base, updated), isFalse);
    });
  });
}
