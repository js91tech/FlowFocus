import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/providers.dart';

class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier(this._ref)
      : super(_ref.read(preferencesRepositoryProvider).getThemeMode());

  final Ref _ref;

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await _ref.read(preferencesRepositoryProvider).setThemeMode(mode);
  }
}

final StateNotifierProvider<ThemeModeNotifier, ThemeMode> themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, ThemeMode>(
  (Ref ref) => ThemeModeNotifier(ref),
);
