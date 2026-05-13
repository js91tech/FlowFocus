import 'package:flutter/material.dart' show ThemeMode;
import 'package:focusflow/core/storage/hive_setup.dart';
import 'package:focusflow/domain/entities/timer_settings.dart';
import 'package:hive/hive.dart';

/// User-settable preferences (theme, timer config, premium status).
///
/// SECURITY: This stores only non-sensitive flags. Real subscription
/// entitlement should always be re-verified against Google Play Billing
/// — the local cache here exists purely for offline UI state and is
/// authoritatively overwritten by the billing controller on every launch.
class PreferencesRepository {
  PreferencesRepository({Box<dynamic>? box})
      : _box = box ?? Hive.box<dynamic>(HiveBoxes.preferences);

  static const String _kThemeMode = 'theme_mode';
  static const String _kTimerSettings = 'timer_settings';
  static const String _kPremiumCached = 'premium_cached';

  final Box<dynamic> _box;

  ThemeMode getThemeMode() {
    final String? raw = _box.get(_kThemeMode) as String?;
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _box.put(_kThemeMode, mode.name);

  TimerSettings getTimerSettings() {
    final Map<dynamic, dynamic>? raw =
        _box.get(_kTimerSettings) as Map<dynamic, dynamic>?;
    if (raw == null) return TimerSettings.defaults();
    return TimerSettings(
      focus: Duration(seconds: (raw['focus'] as num).toInt()),
      shortBreak: Duration(seconds: (raw['shortBreak'] as num).toInt()),
      longBreak: Duration(seconds: (raw['longBreak'] as num).toInt()),
      cyclesBeforeLongBreak: (raw['cycles'] as num).toInt(),
      autoStartNext: raw['auto'] as bool? ?? false,
    );
  }

  Future<void> setTimerSettings(TimerSettings s) => _box.put(_kTimerSettings, {
        'focus': s.focus.inSeconds,
        'shortBreak': s.shortBreak.inSeconds,
        'longBreak': s.longBreak.inSeconds,
        'cycles': s.cyclesBeforeLongBreak,
        'auto': s.autoStartNext,
      });

  bool getCachedPremium() => _box.get(_kPremiumCached) as bool? ?? false;

  Future<void> setCachedPremium({required bool isPremium}) =>
      _box.put(_kPremiumCached, isPremium);
}
