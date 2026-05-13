import 'package:hive_flutter/hive_flutter.dart';

/// Names of Hive boxes used across the app. Centralizing them avoids
/// typo-based mis-reads/writes which are a common source of subtle data
/// corruption bugs.
abstract final class HiveBoxes {
  static const String sessions = 'sessions_v1';
  static const String preferences = 'preferences_v1';
  static const String soundUsage = 'sound_usage_v1';
  static const String mixerPresets = 'mixer_presets_v1';
}

/// Register custom Hive adapters here. We currently store JSON-friendly
/// maps which need no adapter, but the function is kept so adding new
/// typed adapters in the future does not require touching `bootstrap`.
Future<void> registerHiveAdapters() async {
  // Intentionally empty for now (no @HiveType adapters).
}

Future<void> openHiveBoxes() async {
  await Future.wait<dynamic>(<Future<dynamic>>[
    Hive.openBox<dynamic>(HiveBoxes.sessions),
    Hive.openBox<dynamic>(HiveBoxes.preferences),
    Hive.openBox<dynamic>(HiveBoxes.soundUsage),
    Hive.openBox<dynamic>(HiveBoxes.mixerPresets),
  ]);
}
