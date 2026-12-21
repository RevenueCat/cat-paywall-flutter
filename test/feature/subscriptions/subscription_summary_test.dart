import 'package:cat_articles/feature/subscriptions/subscription_summary.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../support/fake_revenuecat.dart';

// The SDK sends UTC instants and the app shows them in the device's time zone.
// The fixtures use local times, so the expected dates hold in every zone.
CustomerInfo customerInfo({
  bool premium = false,
  String? expirationDate = '2026-12-31T12:00:00',
  String productIdentifier = 'cat_monthly',
  List<String> activeSubscriptions = const [],
}) => CustomerInfo.fromJson(
  customerInfoJson(
    premium: premium,
    expirationDate: expirationDate,
    productIdentifier: productIdentifier,
    activeSubscriptions: activeSubscriptions,
    firstSeen: '2026-11-18T12:00:00',
  ),
);

void main() {
  group('formatDate', () {
    test('formats as MMM dd, yyyy', () {
      expect(formatDate('2026-12-31T12:00:00'), 'Dec 31, 2026');
      expect(formatDate('2026-03-05T00:00:00'), 'Mar 05, 2026');
    });

    test('shows N/A for a missing or unparseable date', () {
      expect(formatDate(null), 'N/A');
      expect(formatDate('not a date'), 'N/A');
    });
  });

  group('summarizeSubscription', () {
    test('summarizes an active premium subscriber', () {
      final summary = summarizeSubscription(
        customerInfo(
          premium: true,
          activeSubscriptions: ['cat_yearly', 'cat_monthly'],
        ),
      );
      expect(
        summary,
        const SubscriptionSummary(
          isPremium: true,
          nextBillingDate: 'Dec 31, 2026',
          productIdentifier: 'cat_monthly',
          activeSubscriptions: ['cat_monthly', 'cat_yearly'],
          memberSince: 'Nov 18, 2026',
          userId: r'$RCAnonymousID:abc',
        ),
      );
    });

    test('summarizes a free user', () {
      final summary = summarizeSubscription(customerInfo());
      expect(summary.isPremium, isFalse);
      expect(summary.nextBillingDate, isNull);
      expect(summary.productIdentifier, isNull);
    });

    test('has no billing date for a non-expiring premium grant', () {
      final summary = summarizeSubscription(
        customerInfo(
          premium: true,
          expirationDate: null,
          productIdentifier: 'lifetime',
        ),
      );
      expect(summary.nextBillingDate, isNull);
      expect(summary.productIdentifier, 'lifetime');
    });
  });
}
