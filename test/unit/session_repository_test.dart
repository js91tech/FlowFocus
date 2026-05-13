import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:focusflow/core/storage/hive_setup.dart';
import 'package:focusflow/data/repositories/session_repository.dart';
import 'package:focusflow/domain/entities/focus_session.dart';
import 'package:hive/hive.dart';

void main() {
  group('SessionRepository', () {
    late SessionRepository repo;
    late Directory tmp;

    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('focusflow-test-');
      Hive.init(tmp.path);
      final Box<dynamic> box = await Hive.openBox<dynamic>(HiveBoxes.sessions);
      await box.clear();
      repo = SessionRepository(box: box);
    });

    tearDown(() async {
      await Hive.close();
      if (tmp.existsSync()) await tmp.delete(recursive: true);
    });

    test('streak counts consecutive days', () async {
      final DateTime today = DateTime(2026, 5, 15, 9);
      await repo.add(
        FocusSession(
          id: 'a',
          startedAt: today,
          endedAt: today.add(const Duration(minutes: 25)),
          plannedDuration: const Duration(minutes: 25),
          completed: true,
          soundIds: const <String>[],
        ),
      );
      await repo.add(
        FocusSession(
          id: 'b',
          startedAt: today.subtract(const Duration(days: 1)),
          endedAt: today
              .subtract(const Duration(days: 1))
              .add(const Duration(minutes: 25)),
          plannedDuration: const Duration(minutes: 25),
          completed: true,
          soundIds: const <String>[],
        ),
      );

      expect(repo.currentStreak(now: today), 2);
    });

    test('streak skips a missed day', () async {
      final DateTime today = DateTime(2026, 5, 15);
      // Yesterday is missing.
      await repo.add(
        FocusSession(
          id: 'a',
          startedAt: today,
          endedAt: today.add(const Duration(minutes: 1)),
          plannedDuration: const Duration(minutes: 1),
          completed: true,
          soundIds: const <String>[],
        ),
      );
      await repo.add(
        FocusSession(
          id: 'b',
          startedAt: today.subtract(const Duration(days: 2)),
          endedAt: today
              .subtract(const Duration(days: 2))
              .add(const Duration(minutes: 1)),
          plannedDuration: const Duration(minutes: 1),
          completed: true,
          soundIds: const <String>[],
        ),
      );

      expect(repo.currentStreak(now: today), 1);
    });

    test('incomplete sessions are excluded from streaks and weekly hours',
        () async {
      final DateTime today = DateTime(2026, 5, 15);
      await repo.add(
        FocusSession(
          id: 'a',
          startedAt: today,
          endedAt: today.add(const Duration(minutes: 10)),
          plannedDuration: const Duration(minutes: 25),
          completed: false,
          soundIds: const <String>[],
        ),
      );
      expect(repo.currentStreak(now: today), 0);
      expect(repo.totalFocusThisWeek(now: today), Duration.zero);
    });
  });
}
