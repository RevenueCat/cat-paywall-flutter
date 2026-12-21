import 'dart:async';

import 'package:cat_articles/core/data/entitlement_provider.dart';
import 'package:cat_articles/core/data/reading_tracker.dart';
import 'package:cat_articles/core/data/reading_tracker_provider.dart';
import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:cat_articles/core/model/article.dart';
import 'package:cat_articles/feature/article/article_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_revenuecat.dart';
import '../../support/test_app.dart';

const article = Article(
  title: 'Effective Kotlin',
  content: 'Cat Content',
  description: 'd',
  author: 'Natalie Kim',
  date: '2021-07-20',
  cover: '',
  premium: false,
);

Future<TestApp> pumpArticle(
  WidgetTester tester, {
  List<String> readToday = const [],
}) async {
  final app = await pumpTestApp(
    tester,
    preferences: {
      if (readToday.isNotEmpty) ...{
        'flutter.last_reset_date': localDateString(),
        'flutter.read_articles_today': readToday,
      },
    },
    home: Theme(
      data: catTheme(Brightness.light),
      child: const ArticleScreen(article: article),
    ),
  );
  await tester.pump();
  await tester.pump();
  return app;
}

int readCount(TestApp app) =>
    app.container.read(readingTrackerProvider).todayReadCount;

void main() {
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  testWidgets('counts a free read and shows the members-only prompt', (
    tester,
  ) async {
    final app = await pumpArticle(tester);

    expect(readCount(app), 1);
    expect(find.text('Cat Content'), findsOneWidget);
    expect(find.text('Join Cat Articles'), findsOneWidget);
    expect(find.text("You're on a roll! 🎉"), findsNothing);
  });

  testWidgets('offers the promo sheet on the third read of the day', (
    tester,
  ) async {
    final app = await pumpArticle(tester, readToday: ['a', 'b']);

    expect(readCount(app), 3);
    expect(find.text("You're on a roll! 🎉"), findsOneWidget);
    expect(find.text('Daily limit reached'), findsNothing);
  });

  testWidgets('offers the promo sheet once per article screen', (tester) async {
    final app = await pumpArticle(tester, readToday: ['a', 'b']);
    expect(find.text("You're on a roll! 🎉"), findsOneWidget);

    // Any later entitlement update reaches the screen's listener again.
    await app.container.read(entitlementProvider.notifier).refresh();
    await tester.pump();
    await tester.pump();

    expect(find.text("You're on a roll! 🎉"), findsOneWidget);
  });

  testWidgets('blocks the fourth article with the daily limit', (tester) async {
    final app = await pumpArticle(tester, readToday: ['a', 'b', 'c']);

    expect(readCount(app), 4);
    expect(find.text('Daily limit reached'), findsOneWidget);
    expect(find.text('Cat Content'), findsNothing);
    expect(find.text("You're on a roll! 🎉"), findsNothing);
  });

  testWidgets('never counts a subscriber\'s read, or fades their article', (
    tester,
  ) async {
    revenueCat.customerInfo = customerInfoJson(premium: true);
    final app = await pumpArticle(tester, readToday: ['a', 'b', 'c']);

    expect(readCount(app), 3);
    expect(find.text('Cat Content'), findsOneWidget);
    expect(find.text('Join Cat Articles'), findsNothing);
  });

  testWidgets('waits for the entitlement before counting', (tester) async {
    revenueCat
      ..customerInfo = customerInfoJson(premium: true)
      ..customerInfoGate = Completer<void>();
    final app = await pumpArticle(tester);
    expect(readCount(app), 0);

    revenueCat.customerInfoGate!.complete();
    await tester.pumpAndSettle();

    expect(readCount(app), 0);
  });
}
