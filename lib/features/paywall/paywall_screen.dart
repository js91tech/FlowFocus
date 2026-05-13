import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:focusflow/features/paywall/premium_controller.dart';

/// Paywall UI surfaced when a free-tier user attempts a premium action.
class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (BuildContext _) => const PaywallScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('FocusFlow Premium')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('Unlock deeper focus', style: text.headlineSmall),
            const SizedBox(height: 12),
            const _Bullet(text: 'AI-adaptive soundscapes'),
            const _Bullet(text: '50+ premium ambient loops'),
            const _Bullet(text: 'Mix up to 8 sounds at once'),
            const _Bullet(text: 'Advanced analytics & streaks'),
            const _Bullet(text: 'No advertisements'),
            const Spacer(),
            FilledButton(
              onPressed: () => _simulatePurchase(context, ref),
              child: const Text(r'Try free for 7 days — $29.99/yr'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => _simulatePurchase(context, ref),
              child: const Text(r'Monthly — $3.99'),
            ),
            const SizedBox(height: 8),
            Text(
              'Subscriptions auto-renew until cancelled. Manage in Google Play.',
              style: text.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _simulatePurchase(BuildContext context, WidgetRef ref) async {
    // In production, replace with the real BillingClient flow. This
    // simulation only flips the local entitlement so the UI is
    // navigable during development; it intentionally does not unlock
    // anything tied to real revenue.
    await ref.read(premiumControllerProvider.notifier).setEntitlement(
          isPremium: true,
          expiresAt: DateTime.now().add(const Duration(days: 365)),
        );
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.check_circle_outline, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
