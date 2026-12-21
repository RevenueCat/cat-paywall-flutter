import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../../core/data/entitlement_provider.dart';
import '../../core/data/purchases.dart';
import '../../core/model/article.dart';
import '../../core/model/errors.dart';
import '../../core/navigation/root_alert.dart';
import '../../core/navigation/routes.dart';

/// Presents the current offering's paywall for a premium-only article and
/// completes with whether the user now has `premium`.
///
/// presentPaywall, not the embedded PaywallView: only the presented paywall
/// shows the dashboard-configured exit offer when the user leaves. The future
/// completes after the paywall and any exit offer are gone. No
/// requiredEntitlementIdentifier: the caller already decided the paywall must
/// show. The close button is requested like React Native's default; only
/// original template paywalls read it, V2 paywalls draw their own.
///
/// The unlock is read from CustomerInfo, not from the PaywallResult: on
/// Android a restore keeps the paywall open, and closing the exit offer that
/// follows reports cancelled although premium is now active. Purchase and
/// restore errors are shown by the paywall itself.
Future<bool> presentPremiumPaywall(PurchasesClient purchases) async {
  purchases.assertConfigured();
  await RevenueCatUI.presentPaywall(displayCloseButton: true);
  return hasPremium(await purchases.fetchCustomerInfo());
}

/// Shows the premium paywall and opens the tapped article once it is
/// unlocked. Shared by Home and Bookmarks.
class PremiumArticlePaywall {
  PremiumArticlePaywall(this._ref);

  final Ref _ref;
  bool _presenting = false;

  Future<void> open(Article article) async {
    if (_presenting) return;
    _presenting = true;
    final router = _ref.read(routerProvider);
    try {
      final unlocked = await presentPremiumPaywall(
        _ref.read(purchasesProvider),
      );
      await _ref.read(entitlementProvider.notifier).refresh();
      if (unlocked) {
        unawaited(router.push<void>(Routes.article, extra: article));
      }
    } catch (error) {
      showRootAlert(
        router,
        title: 'No paywall available',
        message: errorMessage(error),
      );
    } finally {
      _presenting = false;
    }
  }
}

final premiumArticlePaywallProvider = Provider<PremiumArticlePaywall>(
  PremiumArticlePaywall.new,
);
