import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../model/article_access.dart';
import '../model/errors.dart';

// Compile-time constants from `--dart-define-from-file=env.json`.
const _iosApiKey = String.fromEnvironment('REVENUECAT_IOS_API_KEY');
const _androidApiKey = String.fromEnvironment('REVENUECAT_ANDROID_API_KEY');

bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

String get apiKeyEnvName =>
    _isIOS ? 'REVENUECAT_IOS_API_KEY' : 'REVENUECAT_ANDROID_API_KEY';

String get missingApiKeyMessage =>
    'RevenueCat is not configured. Set $apiKeyEnvName in env.json, then '
    'restart the app with `flutter run --dart-define-from-file=env.json`.';

/// Configures the SDK once at launch. Without an API key the articles still
/// load, but every RevenueCat feature reports [missingApiKeyMessage] instead
/// of failing silently.
Future<bool> configurePurchases() async {
  final apiKey = (_isIOS ? _iosApiKey : _androidApiKey).trim();
  if (apiKey.isEmpty) {
    debugPrint(missingApiKeyMessage);
    return false;
  }
  await Purchases.setLogLevel(LogLevel.debug);
  await Purchases.configure(
    PurchasesConfiguration(apiKey)..diagnosticsEnabled = true,
  );
  return true;
}

bool hasPremium(CustomerInfo? customerInfo) =>
    customerInfo?.entitlements.active[entitlementPremium]?.isActive ?? false;

bool isPurchaseCancelled(Object error) =>
    error is PlatformException &&
    PurchasesErrorHelper.getErrorCode(error) ==
        PurchasesErrorCode.purchaseCancelledError;

/// The SDK calls the screens make, each refusing with [missingApiKeyMessage]
/// when there is no API key.
class PurchasesClient {
  const PurchasesClient({required this.isConfigured});

  final bool isConfigured;

  void assertConfigured() {
    if (!isConfigured) throw AppException(missingApiKeyMessage);
  }

  Future<Offering> fetchCurrentOffering() async {
    assertConfigured();
    final offerings = await Purchases.getOfferings();
    final current = offerings.current;
    if (current == null) {
      throw const AppException('No current offering available');
    }
    return current;
  }

  Future<CustomerInfo> fetchCustomerInfo() async {
    assertConfigured();
    return Purchases.getCustomerInfo();
  }

  Future<bool> fetchIsAnonymous() async {
    assertConfigured();
    return Purchases.isAnonymous;
  }

  Future<CustomerInfo> logIn(String appUserId) async {
    assertConfigured();
    final result = await Purchases.logIn(appUserId);
    return result.customerInfo;
  }

  Future<CustomerInfo> logOut() async {
    assertConfigured();
    return Purchases.logOut();
  }

  Future<CustomerInfo> purchase(Package package) async {
    assertConfigured();
    final result = await Purchases.purchase(PurchaseParams.package(package));
    return result.customerInfo;
  }
}

/// Overridden in `main()` once [configurePurchases] has run.
final purchasesProvider = Provider<PurchasesClient>(
  (ref) => throw UnimplementedError('Override purchasesProvider in main()'),
);
