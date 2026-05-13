# FocusFlow

> AI-powered focus timer with adaptive ambient soundscapes, built from
> the *FocusFlow App Blueprint* PDF.

An Android Flutter app that combines a Pomodoro timer with a mix-and-
match ambient sound library and an on-device adaptation engine that
learns which sounds keep the user in flow. Free tier is monetised with
AdMob, premium tier with Google Play Billing.

---

## Status

| Layer | What's implemented | Where to look |
| --- | --- | --- |
| Domain | Pomodoro state machine, sessions, mixer, AI engine | `lib/domain/` |
| Data | Hive repositories for sessions + preferences | `lib/data/` |
| Core | Audio engine, sound library, ads/billing/notifications stubs, env-driven secrets | `lib/core/` |
| UI | Material 3 Focus / Sounds / Stats / Settings / Paywall | `lib/features/` |
| Tests | 20 unit tests covering timer, AI engine, settings, streaks | `test/unit/` |
| Lint | `very_good_analysis` configured, `flutter analyze` clean | `analysis_options.yaml` |
| Android | Manifest, permissions, R8 + ProGuard rules, foreground-service config | `android/` |

> The audio assets bundled under `assets/sounds/` are tiny *placeholders*.
> Replace them with royalty-free OGG Vorbis files before release. See
> `assets/sounds/README.md` for sourcing guidelines.

---

## Getting started

### Prerequisites

- Flutter 3.27+
- Android Studio with the Android SDK (API 24 minimum, API 34 target)
- A Google Play Console developer account ($25 one-time) when ready to
  publish.

### Install dependencies

```bash
flutter pub get
```

### Run

```bash
flutter run -d android
```

### Lint + static analysis

```bash
flutter analyze
```

`analysis_options.yaml` extends [`very_good_analysis`][vga] which on top
of Flutter and pedantic lints enforces strict casts, strict inference,
strict raw types, and treats unawaited futures as errors.

### Tests

```bash
flutter test
```

The suite covers:

- **TimerService** state transitions (idle → focus → break, pause/reset,
  skip semantics, progress clamping).
- **AiAdaptationEngine** scoring, time decay, and phase-aware
  recommendations.
- **TimerSettings** runtime validation.
- **SessionRepository** streak math, weekly totals, and exclusion of
  incomplete sessions.

[vga]: https://pub.dev/packages/very_good_analysis

### Production build

```bash
flutter build appbundle \
    --release \
    --dart-define=ADMOB_APP_ID=ca-app-pub-XXXXXXXX~YYYYYYYY \
    --dart-define=ADMOB_BANNER_UNIT_ID=ca-app-pub-XXXXXXXX/ZZZZZZZZ \
    --dart-define=ADMOB_INTERSTITIAL_UNIT_ID=... \
    --dart-define=ADMOB_REWARDED_UNIT_ID=...
```

> **Never** commit real ad-unit IDs or billing public keys to source.
> They are passed via `--dart-define` and read by `lib/core/utils/env.dart`.

---

## Architecture overview

```
lib/
  app/                    bootstrap, theme, navigation shell, shared providers
  core/
    audio/                AudioEngine (just_audio mixer) + SoundLibrary
    ads/                  AdsController (stub + AdMob plug point)
    billing/              BillingController (stub + BillingClient plug point)
    notifications/        flutter_local_notifications wrapper
    storage/              Hive box names + adapter registration
    utils/                Logger, build-time env
  data/
    repositories/         SessionRepository, PreferencesRepository
  domain/
    entities/             TimerSettings, TimerState, Sound, MixerChannel, FocusSession
    services/             TimerService, AiAdaptationEngine
  features/
    timer/                Pomodoro Riverpod controller + screen
    sounds/               Mixer Riverpod controller + screen
    stats/                Stats screen
    settings/             Settings + ThemeController
    paywall/              PremiumController + paywall screen
```

State is managed with **Riverpod 2.x**, the timer is **wall-clock based**
(see `domain/services/timer_service.dart` for the rationale), and the
AI engine is a deliberately lightweight, on-device rules engine — no
data ever leaves the device.

---

## Monetisation wiring

1. **AdMob** — `lib/core/ads/ads_controller.dart` exposes a small
   interface. Replace `NoopAdsController` with a real implementation
   backed by `google_mobile_ads`. Ads are automatically suppressed
   while the user is premium *and* if real ad-unit IDs have not been
   injected (so you cannot ship an APK that accidentally serves test
   traffic against real ad units).
2. **Google Play Billing** — `lib/core/billing/billing_controller.dart`
   exposes the equivalent abstraction. The current stub grants a local
   entitlement so the UI flow can be developed end-to-end without a
   Play account; replace with the `in_app_purchase` plugin (or
   `google_play_billing_client`) and **add server-side receipt
   verification** before launch.

---

## Security checklist

The following considerations were applied to this build; revisit them
before every release.

| Area | Mitigation |
| --- | --- |
| Secrets | All ad unit / billing IDs come from `--dart-define`; defaults route to Google test IDs and a no-op billing stub so a misconfigured build cannot serve real ads or grant real entitlements (`lib/core/utils/env.dart`). |
| Permissions | Android manifest requests only `POST_NOTIFICATIONS`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PLAYBACK`, and `WAKE_LOCK`. No microphone, storage, location, or network beyond Flutter defaults. |
| Cleartext traffic | `android:usesCleartextTraffic="false"` blocks accidental plaintext network calls. |
| Backups | `android:allowBackup="false"` keeps Hive databases out of Google auto-backup, eliminating a data-exfiltration vector. |
| Code shrinking | R8 / ProGuard configured in `android/app/proguard-rules.pro`. Release builds also strip `android.util.Log.{d,v,i}` calls so the binary cannot leak diagnostic info to logcat. |
| Logging | Custom `AppLogger` is a no-op in release builds (`kDebugMode`-gated). |
| Premium entitlement | Local cache treated as advisory only; never grant premium content from the cache without re-verification against Google Play Billing. Comments in `premium_controller.dart` and `preferences_repository.dart` reinforce this. |
| Audio mixer | Hard cap (`AudioEngine.maxConcurrentChannels`) prevents OOM via pathological mixer configuration. |
| Timer math | `TimerState.progress` clamps to `[0, 1]` and guards `totalForPhase == 0` to avoid NaN propagation into the UI. |
| Crash & error handling | All async I/O in `AudioEngine`, `TimerController`, and `MixerController` is wrapped in `on Object catch` blocks that log without crashing the app. |
| Dependency hygiene | No native code added beyond plugin defaults; dependencies pinned to known-good majors in `pubspec.yaml`. Run `flutter pub outdated` before each release. |

---

## Marketing / ASO

The blueprint's recommended Play Store metadata is captured in
`docs/aso.md` — title, short/long descriptions, and keyword clusters —
so it can be lifted directly into the Play Console.

---

## License

This project is published for evaluation/educational purposes. Make
sure all bundled audio assets are properly licensed before any public
release.
