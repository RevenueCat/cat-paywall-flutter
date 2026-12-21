import 'package:cat_articles/core/data/purchases.dart';
import 'package:cat_articles/core/model/article.dart';
import 'package:cat_articles/core/navigation/routes.dart';
import 'package:cat_articles/feature/paywalls/premium_article_paywall.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_revenuecat.dart';
import '../../support/test_app.dart';

const premiumArticle = Article(
  title: 'Modern Android Testing',
  content: 'Cat Content',
  description: 'Cat description',
  author: 'Cat Author',
  date: 'Cat Date',
  cover: 'Cat Cover',
  premium: true,
);

void main() {
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  void givenPaywall(String result, {required bool premiumAfterwards}) {
    revenueCat
      ..paywallResult = result
      ..customerInfo = customerInfoJson(premium: premiumAfterwards);
  }

  group('presentPremiumPaywall', () {
    const purchases = PurchasesClient(isConfigured: true);

    test('unlocks after a purchase', () async {
      givenPaywall('PURCHASED', premiumAfterwards: true);
      expect(await presentPremiumPaywall(purchases), isTrue);
    });

    // Android keeps the paywall open after a restore; closing the exit offer
    // then reports CANCELLED.
    test('unlocks when premium is active even though the paywall reports '
        'CANCELLED', () async {
      givenPaywall('CANCELLED', premiumAfterwards: true);
      expect(await presentPremiumPaywall(purchases), isTrue);
    });

    test('stays locked when the user leaves without buying', () async {
      givenPaywall('CANCELLED', premiumAfterwards: false);
      expect(await presentPremiumPaywall(purchases), isFalse);
    });

    test('stays locked when a restore finds no premium purchase', () async {
      givenPaywall('RESTORED', premiumAfterwards: false);
      expect(await presentPremiumPaywall(purchases), isFalse);
    });

    test('does not report a failed purchase inside the paywall as a '
        'presentation error', () async {
      givenPaywall('ERROR', premiumAfterwards: false);
      expect(await presentPremiumPaywall(purchases), isFalse);
    });

    test('presents the current offering with a close button and no '
        'entitlement gate', () async {
      givenPaywall('CANCELLED', premiumAfterwards: false);
      await presentPremiumPaywall(purchases);

      // presentPaywall, the call that shows exit offers, not the "IfNeeded"
      // variant or an embedded view.
      final call = revenueCat.callsTo('presentPaywall').single;
      final arguments = call.arguments as Map<Object?, Object?>;
      expect(arguments['offeringIdentifier'], isNull);
      expect(arguments['displayCloseButton'], isTrue);
      expect(revenueCat.callsTo('presentPaywallIfNeeded'), isEmpty);
    });
  });

  group('PremiumArticlePaywall.open', () {
    testWidgets('opens the article once premium is unlocked', (tester) async {
      final app = await pumpTestApp(tester);
      givenPaywall('PURCHASED', premiumAfterwards: true);

      await app.read(premiumArticlePaywallProvider).open(premiumArticle);
      await tester.pumpAndSettle();

      expect(app.routes, [Routes.home, Routes.article]);
      expect(app.router.state.extra, premiumArticle);
    });

    testWidgets('keeps the reader on Home when they leave without buying', (
      tester,
    ) async {
      final app = await pumpTestApp(tester);
      givenPaywall('CANCELLED', premiumAfterwards: false);

      await app.read(premiumArticlePaywallProvider).open(premiumArticle);
      await tester.pumpAndSettle();

      expect(app.routes, [Routes.home]);
    });

    testWidgets('presents one paywall for a double tap', (tester) async {
      final app = await pumpTestApp(tester);
      givenPaywall('CANCELLED', premiumAfterwards: false);
      final paywall = app.read(premiumArticlePaywallProvider);

      await Future.wait([
        paywall.open(premiumArticle),
        paywall.open(premiumArticle),
      ]);

      expect(revenueCat.callsTo('presentPaywall'), hasLength(1));
    });

    testWidgets('names the missing API key instead of presenting', (
      tester,
    ) async {
      final app = await pumpTestApp(tester, configured: false);

      await app.read(premiumArticlePaywallProvider).open(premiumArticle);
      await tester.pumpAndSettle();

      expect(revenueCat.callsTo('presentPaywall'), isEmpty);
      expect(find.text('No paywall available'), findsOneWidget);
      expect(app.routes, [Routes.home]);
    });
  });
}
