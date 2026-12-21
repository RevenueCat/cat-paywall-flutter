import 'package:cat_articles/core/data/articles_provider.dart';
import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:cat_articles/core/model/article.dart';
import 'package:cat_articles/core/navigation/routes.dart';
import 'package:cat_articles/feature/bookmarks/bookmarks_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_revenuecat.dart';
import '../../support/test_app.dart';

const freeArticle = Article(
  title: 'Effective Kotlin',
  content: 'c',
  description: 'd',
  author: 'a',
  date: '2021-07-20',
  cover: '',
  premium: false,
);
const premiumArticle = Article(
  title: 'Modern Android Testing',
  content: 'c',
  description: 'd',
  author: 'a',
  date: '2023-01-14',
  cover: '',
  premium: true,
);

/// The Bookmarks screen as the bottom of the stack, with both articles
/// bookmarked and today's free quota already used up.
Future<TestApp> pumpBookmarks(WidgetTester tester) async {
  final app = await pumpTestApp(
    tester,
    preferences: {
      'flutter.bookmarked_articles': [freeArticle.title, premiumArticle.title],
      'flutter.last_reset_date': localDate(),
      'flutter.read_articles_today': ['a', 'b', 'c'],
    },
    home: Theme(
      data: catTheme(Brightness.light),
      child: const BookmarksScreen(),
    ),
    overrides: [
      articlesProvider.overrideWith((ref) => [freeArticle, premiumArticle]),
    ],
  );
  await tester.pumpAndSettle();
  return app;
}

void main() {
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  testWidgets('a lapsed reader tapping a premium bookmark gets the premium '
      'paywall', (tester) async {
    final app = await pumpBookmarks(tester);

    await tester.tap(
      find.bySemanticsLabel('Modern Android Testing, Premium, locked'),
    );
    await tester.pumpAndSettle();

    expect(revenueCat.callsTo('presentPaywall'), hasLength(1));
    expect(revenueCat.checkpointCalls, isEmpty);
    expect(app.routes, [Routes.home]);
  });

  testWidgets('a free bookmark opens directly, past the daily quota', (
    tester,
  ) async {
    final app = await pumpBookmarks(tester);

    await tester.tap(find.bySemanticsLabel('Effective Kotlin'));
    await tester.pumpAndSettle();

    expect(revenueCat.checkpointCalls, isEmpty);
    expect(revenueCat.callsTo('presentPaywall'), isEmpty);
    expect(app.routes, [Routes.home, Routes.article]);
    expect(app.router.state.extra, freeArticle);
  });

  testWidgets('a subscriber opens a premium bookmark directly', (tester) async {
    revenueCat.customerInfo = customerInfoJson(premium: true);
    final app = await pumpBookmarks(tester);

    await tester.tap(find.bySemanticsLabel('Modern Android Testing, Premium'));
    await tester.pumpAndSettle();

    expect(revenueCat.callsTo('presentPaywall'), isEmpty);
    expect(app.routes, [Routes.home, Routes.article]);
  });
}

String localDate() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}
