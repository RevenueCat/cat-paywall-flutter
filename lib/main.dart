import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/data/purchases.dart';
import 'core/data/storage.dart';
import 'core/navigation/routes.dart';
import 'router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Configure RevenueCat once, before any screen reads entitlements.
  final isConfigured = await configurePurchases();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        purchasesProvider.overrideWithValue(
          PurchasesClient(isConfigured: isConfigured),
        ),
        sharedPreferencesProvider.overrideWithValue(preferences),
        routerProvider.overrideWithValue(createRouter()),
      ],
      child: const CatArticlesApp(),
    ),
  );
}
