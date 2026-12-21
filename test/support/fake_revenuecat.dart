import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Answers the method channels behind purchases_flutter and
/// purchases_ui_flutter, so tests run the SDKs' real Dart code (argument
/// encoding, result decoding) with no native side.
class FakeRevenueCat {
  static const _purchases = MethodChannel('purchases_flutter');
  static const _ui = MethodChannel('purchases_ui_flutter');
  static const _checkpointCallbacks = MethodChannel(
    'com.revenuecat.purchasesui/Checkpoints',
  );

  /// Every call the app made, on both channels, in order.
  final calls = <MethodCall>[];

  /// What `presentPaywall` reports, as the native side encodes it.
  String paywallResult = 'CANCELLED';

  /// What `getCustomerInfo` returns.
  Map<String, Object?> customerInfo = customerInfoJson();

  /// When set, `getCustomerInfo` answers only once this completes.
  Completer<void>? customerInfoGate;

  /// What `isAnonymous` returns.
  bool isAnonymous = true;

  /// Methods that fail, with the error the native side reports.
  final failures = <String, PlatformException>{};

  final _pendingCheckpoints = <Completer<Object?>>[];

  List<MethodCall> get checkpointCalls =>
      calls.where((call) => call.method == 'checkpoint').toList();

  List<MethodCall> callsTo(String method) =>
      calls.where((call) => call.method == method).toList();

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger
      ..setMockMethodCallHandler(_purchases, _handle)
      ..setMockMethodCallHandler(_ui, _handle)
      ..setMockMethodCallHandler(_checkpointCallbacks, (call) async => null);
    addTearDown(() {
      messenger
        ..setMockMethodCallHandler(_purchases, null)
        ..setMockMethodCallHandler(_ui, null)
        ..setMockMethodCallHandler(_checkpointCallbacks, null);
    });
  }

  /// Lets the n-th checkpoint call pass, the way the native SDK replies when
  /// no rule matched or the Flow let the reader through.
  void pass(int call, {required bool premium}) {
    _pendingCheckpoints[call].complete({
      'flow': null,
      'customer': customerInfoJson(premium: premium),
    });
  }

  /// Delivers a CustomerInfo the way the native SDK pushes updates to the
  /// listeners.
  Future<void> sendCustomerInfoUpdate(Map<String, Object?> json) async {
    // The SDK registers its handler for native events lazily, with its first
    // call over the channel. Without one, the update would be dropped.
    await Purchases.isConfigured;
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          _purchases.name,
          const StandardMethodCodec().encodeMethodCall(
            MethodCall('Purchases-CustomerInfoUpdated', json),
          ),
          (_) {},
        );
  }

  Future<Object?> _handle(MethodCall call) {
    calls.add(call);
    final failure = failures[call.method];
    if (failure != null) return Future.error(failure);
    switch (call.method) {
      case 'checkpoint':
        // Native replies only when the checkpoint passes; a reader who backs
        // out of a hard paywall never gets one.
        final pending = Completer<Object?>();
        _pendingCheckpoints.add(pending);
        return pending.future;
      case 'presentPaywall':
        return Future.value(paywallResult);
      case 'isConfigured':
        return Future.value(true);
      case 'isAnonymous':
        return Future.value(isAnonymous);
      case 'getCustomerInfo':
        final gate = customerInfoGate;
        if (gate == null) return Future.value(customerInfo);
        return gate.future.then((_) => customerInfo);
      default:
        return Future.value();
    }
  }
}

/// A CustomerInfo as the native SDKs send it over the channel.
Map<String, Object?> customerInfoJson({
  bool premium = false,
  String? expirationDate = '2026-12-31T12:00:00Z',
  String productIdentifier = 'cat_monthly',
  List<String> activeSubscriptions = const [],
  String firstSeen = '2026-11-18T01:19:16Z',
  String originalAppUserId = r'$RCAnonymousID:abc',
}) {
  final entitlement = {
    'identifier': 'premium',
    'isActive': true,
    'willRenew': true,
    'latestPurchaseDate': '2026-12-01T12:00:00Z',
    'originalPurchaseDate': '2026-12-01T12:00:00Z',
    'expirationDate': expirationDate,
    'productIdentifier': productIdentifier,
    'isSandbox': true,
    'ownershipType': 'PURCHASED',
    'store': 'TEST_STORE',
    'periodType': 'NORMAL',
    'verification': 'NOT_REQUESTED',
  };
  final active = premium ? {'premium': entitlement} : <String, Object?>{};
  return {
    'entitlements': {
      'all': active,
      'active': active,
      'verification': 'NOT_REQUESTED',
    },
    'allPurchaseDates': <String, Object?>{},
    'activeSubscriptions': activeSubscriptions,
    'allPurchasedProductIdentifiers': activeSubscriptions,
    'nonSubscriptionTransactions': <Object?>[],
    'firstSeen': firstSeen,
    'originalAppUserId': originalAppUserId,
    'allExpirationDates': <String, Object?>{},
    'requestDate': '2026-12-21T00:00:00Z',
  };
}
