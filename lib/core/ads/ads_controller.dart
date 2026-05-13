import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focusflow/core/utils/env.dart';
import 'package:focusflow/core/utils/logger.dart';
import 'package:focusflow/features/paywall/premium_controller.dart';

/// Ad lifecycle owner.
///
/// This MVP ships with an intentionally minimal abstraction so that the
/// real AdMob SDK (`google_mobile_ads`) can be plugged in without
/// touching any feature code. Tests can also swap in a `_NoopAds`
/// implementation, which is what they get by default.
///
/// POLICY-SAFE DEFAULTS:
///   - Ads are disabled unless production AdMob credentials are present
///     (see [Env.hasProductionAdmob]).
///   - Ads are disabled for premium users (revenue model already covered).
///   - No ad is shown during an active focus session (the timer
///     controller never triggers them).
abstract class AdsController {
  Future<void> init();
  Future<void> showInterstitial();
  Future<bool> showRewarded();
  bool get isEnabled;
}

class NoopAdsController implements AdsController {
  const NoopAdsController({this.reason = 'no-prod-creds'});

  final String reason;

  @override
  Future<void> init() async {
    AppLogger.info('Ads', 'AdsController disabled: $reason');
  }

  @override
  bool get isEnabled => false;

  @override
  Future<void> showInterstitial() async {}

  @override
  Future<bool> showRewarded() async => false;
}

final Provider<AdsController> adsControllerProvider =
    Provider<AdsController>((Ref ref) {
  // Premium users never see ads.
  final bool isPremium = ref.watch(premiumControllerProvider).isPremium;
  if (isPremium) {
    return const NoopAdsController(reason: 'premium-user');
  }
  if (!Env.hasProductionAdmob) {
    return const NoopAdsController();
  }
  // In production, return a real AdMobController here. We keep this MVP
  // free of the heavy `google_mobile_ads` plugin to minimise the binary
  // size and the surface area for SDK-introduced vulnerabilities until
  // real credentials and a launch-day legal review are in place.
  return const NoopAdsController(reason: 'real-impl-pending');
});
