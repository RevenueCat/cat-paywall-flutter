import 'dart:async';

import 'package:cat_articles/core/data/entitlement_provider.dart';
import 'package:cat_articles/core/data/purchases.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_revenuecat.dart';

ProviderContainer createContainer({bool configured = true}) {
  final container = ProviderContainer(
    overrides: [
      purchasesProvider.overrideWithValue(
        PurchasesClient(isConfigured: configured),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  test('is ready right away without an API key', () {
    final state = createContainer(configured: false).read(entitlementProvider);
    expect(state.isReady, isTrue);
    expect(state.isPremium, isFalse);
    expect(revenueCat.calls, isEmpty);
  });

  test('is not ready until the first CustomerInfo arrives', () async {
    revenueCat
      ..customerInfo = customerInfoJson(premium: true)
      ..customerInfoGate = Completer<void>();
    final container = createContainer();
    expect(container.read(entitlementProvider).isReady, isFalse);

    revenueCat.customerInfoGate!.complete();
    await pumpEventQueue();

    final state = container.read(entitlementProvider);
    expect(state.isReady, isTrue);
    expect(state.isPremium, isTrue);
  });
}
