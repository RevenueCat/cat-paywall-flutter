import 'package:cat_articles/core/data/bookmarks_provider.dart';
import 'package:cat_articles/core/data/purchases.dart';
import 'package:cat_articles/core/data/storage.dart';
import 'package:cat_articles/core/navigation/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A real router and provider container around placeholder screens, so tests
/// can read where navigation went.
class TestApp {
  TestApp(this.container, this.router);

  final ProviderContainer container;
  final GoRouter router;

  /// The stack, bottom first, as route paths.
  List<String> get routes => [
    for (final match in router.routerDelegate.currentConfiguration.matches)
      match.matchedLocation,
  ];

  List<String> get bookmarks => container.read(bookmarksProvider);

  T read<T>(Provider<T> provider) => container.read(provider);
}

Future<TestApp> pumpTestApp(
  WidgetTester tester, {
  bool configured = true,
  Map<String, Object> preferences = const {},
  CatStorage Function(SharedPreferences preferences)? storage,
  Widget? home,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  final sharedPreferences = await SharedPreferences.getInstance();
  final router = GoRouter(
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => home ?? const Text('screen /'),
      ),
      for (final path in [Routes.article, Routes.bookmarks, Routes.paywalls])
        GoRoute(path: path, builder: (context, state) => Text('screen $path')),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      purchasesProvider.overrideWithValue(
        PurchasesClient(isConfigured: configured),
      ),
      sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      if (storage != null)
        catStorageProvider.overrideWithValue(storage(sharedPreferences)),
      routerProvider.overrideWithValue(router),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  return TestApp(container, router);
}
