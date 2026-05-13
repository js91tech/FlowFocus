/// Build-time environment configuration.
///
/// SECURITY: Production credentials (ad unit IDs, billing public keys,
/// remote-config keys) MUST be injected at build time via
/// `--dart-define=KEY=VALUE` and never committed to source control.
/// The empty defaults below intentionally cause AdMob/Billing to fall
/// back to Google's test IDs in debug or to a no-op in release if not
/// configured. This prevents accidental policy violations from running
/// real ads against test traffic.
abstract final class Env {
  static const String admobAppId = String.fromEnvironment(
    'ADMOB_APP_ID',
  );

  static const String admobBannerUnitId = String.fromEnvironment(
    'ADMOB_BANNER_UNIT_ID',
    defaultValue: 'ca-app-pub-3940256099942544/6300978111', // Google test ID
  );

  static const String admobInterstitialUnitId = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_UNIT_ID',
    defaultValue: 'ca-app-pub-3940256099942544/1033173712', // Google test ID
  );

  static const String admobRewardedUnitId = String.fromEnvironment(
    'ADMOB_REWARDED_UNIT_ID',
    defaultValue: 'ca-app-pub-3940256099942544/5224354917', // Google test ID
  );

  static const String monthlySkuId = String.fromEnvironment(
    'BILLING_MONTHLY_SKU',
    defaultValue: 'focusflow_premium_monthly',
  );

  static const String yearlySkuId = String.fromEnvironment(
    'BILLING_YEARLY_SKU',
    defaultValue: 'focusflow_premium_yearly',
  );

  /// True only if real production AdMob credentials have been injected.
  /// Used by the ads controller to refuse to load live ads otherwise.
  static bool get hasProductionAdmob => admobAppId.isNotEmpty;
}
