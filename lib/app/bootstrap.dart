import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:focusflow/core/storage/hive_setup.dart';
import 'package:focusflow/core/utils/logger.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// One-time application bootstrap. Initializes platform integrations
/// that must be ready before the first frame.
///
/// SECURITY: This intentionally does NOT initialize Firebase, AdMob, or
/// Google Play Billing with real credentials at startup. Real credentials
/// must be supplied via build-time `--dart-define` flags (see
/// `lib/core/utils/env.dart`) so that they are never committed to source.
Future<void> bootstrap() async {
  FlutterError.onError = (FlutterErrorDetails details) {
    // Surface framework errors in debug; in release a crash reporter
    // (e.g. Firebase Crashlytics) should take over.
    AppLogger.error(
      'FlutterError',
      details.exceptionAsString(),
      details.stack,
    );
  };

  // Lock portrait until the user changes it in settings to ensure the
  // timer UI lays out predictably on launch.
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  await Hive.initFlutter();
  await registerHiveAdapters();
  await openHiveBoxes();

  await _configureAudioSession();
}

Future<void> _configureAudioSession() async {
  try {
    final AudioSession session = await AudioSession.instance;
    await session.configure(
      const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions:
            AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        avAudioSessionSetActiveOptions:
            AVAudioSessionSetActiveOptions.notifyOthersOnDeactivation,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          usage: AndroidAudioUsage.media,
        ),
      ),
    );
  } on Object catch (e, st) {
    if (kDebugMode) {
      AppLogger.error('AudioSession', e.toString(), st);
    }
  }
}
