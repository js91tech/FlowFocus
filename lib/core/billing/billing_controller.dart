import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focusflow/core/utils/env.dart';
import 'package:focusflow/core/utils/logger.dart';
import 'package:focusflow/features/paywall/premium_controller.dart';

/// Google Play Billing facade.
///
/// SECURITY NOTES:
///   - Never grant a premium entitlement from client-side input alone.
///     For higher-value subscriptions this implementation should be
///     extended with server-side receipt validation against the Play
///     Developer API before flipping the premium flag.
///   - SKU IDs come from build-time `--dart-define` flags so they can
///     differ between debug/staging/production builds without being
///     committed to source control.
abstract class BillingController {
  Future<void> init();
  Future<bool> purchaseMonthly();
  Future<bool> purchaseYearly();

  /// Re-query existing purchases on startup and on user "Restore" tap.
  Future<void> restorePurchases();
}

class NoopBillingController implements BillingController {
  const NoopBillingController(this._ref);

  final Ref _ref;

  @override
  Future<void> init() async {
    AppLogger.info('Billing', 'Stub BillingController in use (debug builds)');
  }

  @override
  Future<bool> purchaseMonthly() => _grantLocal();

  @override
  Future<bool> purchaseYearly() => _grantLocal();

  Future<bool> _grantLocal() async {
    AppLogger.warn(
      'Billing',
      'Granting local entitlement (stub). Replace with Google Play '
          'BillingClient before release.',
    );
    await _ref.read(premiumControllerProvider.notifier).setEntitlement(
          isPremium: true,
          expiresAt: DateTime.now().add(const Duration(days: 365)),
        );
    return true;
  }

  @override
  Future<void> restorePurchases() async {
    AppLogger.info(
      'Billing',
      'restorePurchases() no-op in stub. SKUs: '
          '${Env.monthlySkuId}, ${Env.yearlySkuId}',
    );
  }
}

final Provider<BillingController> billingControllerProvider =
    Provider<BillingController>((Ref ref) => NoopBillingController(ref));
