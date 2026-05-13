import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/app/providers.dart';

/// User entitlement state.
///
/// SECURITY/MONETIZATION NOTE: Real entitlement comes from Google Play
/// Billing. The cached value here exists only for offline UI hinting and
/// is *always* reconciled with the platform on startup by the billing
/// controller. Never grant premium content based solely on this cache;
/// always re-check the billing-controller entitlement before unlocking
/// premium-only assets.
class PremiumState {
  const PremiumState({required this.isPremium, required this.expiresAt});

  factory PremiumState.free() => const PremiumState(
        isPremium: false,
        expiresAt: null,
      );

  final bool isPremium;
  final DateTime? expiresAt;

  PremiumState copyWith({bool? isPremium, DateTime? expiresAt}) =>
      PremiumState(
        isPremium: isPremium ?? this.isPremium,
        expiresAt: expiresAt ?? this.expiresAt,
      );
}

class PremiumController extends StateNotifier<PremiumState> {
  PremiumController(this._ref)
      : super(
          PremiumState(
            isPremium:
                _ref.read(preferencesRepositoryProvider).getCachedPremium(),
            expiresAt: null,
          ),
        );

  final Ref _ref;

  /// Called by the billing controller after it has verified entitlement
  /// against Google Play Billing. Persists the cache for offline UX.
  Future<void> setEntitlement({
    required bool isPremium,
    DateTime? expiresAt,
  }) async {
    state = state.copyWith(isPremium: isPremium, expiresAt: expiresAt);
    await _ref
        .read(preferencesRepositoryProvider)
        .setCachedPremium(isPremium: isPremium);
  }
}

final StateNotifierProvider<PremiumController, PremiumState>
    premiumControllerProvider =
    StateNotifierProvider<PremiumController, PremiumState>(
  (Ref ref) => PremiumController(ref),
);
