import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/core/audio/audio_engine.dart';
import 'package:focusflow/data/repositories/preferences_repository.dart';
import 'package:focusflow/data/repositories/session_repository.dart';
import 'package:focusflow/domain/services/ai_adaptation.dart';

/// Singletons shared across features. Centralising them avoids
/// accidental circular imports between feature folders.

final Provider<AudioEngine> audioEngineProvider = Provider<AudioEngine>((
  Ref ref,
) {
  final AudioEngine engine = AudioEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

final Provider<SessionRepository> sessionRepositoryProvider =
    Provider<SessionRepository>((Ref _) => SessionRepository());

final Provider<PreferencesRepository> preferencesRepositoryProvider =
    Provider<PreferencesRepository>(
  (Ref _) => PreferencesRepository(),
);

final Provider<AiAdaptationEngine> aiAdaptationProvider =
    Provider<AiAdaptationEngine>((Ref _) => AiAdaptationEngine());
