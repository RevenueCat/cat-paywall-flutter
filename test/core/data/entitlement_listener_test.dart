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

// These tests push CustomerInfo updates, which the SDK caches in a static field
// that nothing resets. They live apart from entitlement_provider_test.dart,
// whose tests need that cache empty; every test file runs in its own isolate.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  test('keeps a listener update over a slower initial read', () async {
    revenueCat
      ..customerInfo = customerInfoJson(premium: false)
      ..customerInfoGate = Completer<void>();
    final container = createContainer();
    container.read(entitlementProvider);

    // A purchase lands before the initial read answers with older data.
    await revenueCat.sendCustomerInfoUpdate(customerInfoJson(premium: true));
    revenueCat.customerInfoGate!.complete();
    await pumpEventQueue();

    expect(container.read(entitlementProvider).isPremium, isTrue);
  });

  test('starts ready when the SDK already has a CustomerInfo', () async {
    await revenueCat.sendCustomerInfoUpdate(customerInfoJson(premium: true));
    revenueCat.customerInfoGate = Completer<void>();

    // The SDK hands the cached CustomerInfo to a new listener while the
    // provider is still building.
    final state = createContainer().read(entitlementProvider);
    expect(state.isReady, isTrue);
    expect(state.isPremium, isTrue);
  });
}
