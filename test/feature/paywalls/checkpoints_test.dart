import 'dart:async';

import 'package:cat_articles/core/model/article.dart';
import 'package:cat_articles/core/navigation/routes.dart';
import 'package:cat_articles/feature/paywalls/checkpoints.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_revenuecat.dart';
import '../../support/test_app.dart';

const article = Article(
  title: 'Cat Titles',
  content: 'Cat Content',
  description: 'Cat description',
  author: 'Cat Author',
  date: 'Cat Date',
  cover: 'Cat Cover',
  premium: false,
);

void main() {
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  Checkpoints checkpoints(TestApp app) => app.read(checkpointsProvider);

  group('article_opened', () {
    for (final reached in [true, false]) {
      testWidgets('sends daily_limit_reached = $reached', (tester) async {
        final app = await pumpTestApp(tester);

        checkpoints(app).openArticle(article, dailyLimitReached: reached);
        await tester.pump();

        // The wire format comes from the SDK's own encoding, not this test.
        final call = revenueCat.checkpointCalls.single;
        final arguments = call.arguments as Map<Object?, Object?>;
        expect(arguments['identifier'], 'article_opened');
        expect(arguments['customVariables'], {'daily_limit_reached': reached});
      });
    }

    testWidgets('opens the article only once the checkpoint passes', (
      tester,
    ) async {
      final app = await pumpTestApp(tester);

      checkpoints(app).openArticle(article, dailyLimitReached: false);
      await tester.pumpAndSettle();
      expect(app.routes, [Routes.home]);

      // The dashboard decides who gets past; the app opens whatever passed.
      revenueCat.pass(0, premium: false);
      await tester.pumpAndSettle();
      expect(app.routes, [Routes.home, Routes.article]);
      expect(app.router.state.extra, article);
    });

    testWidgets('pushes one article for a double tap whose checkpoints both '
        'pass', (tester) async {
      final app = await pumpTestApp(tester);

      checkpoints(app)
        ..openArticle(article, dailyLimitReached: false)
        ..openArticle(article, dailyLimitReached: false);
      await tester.pump();
      revenueCat
        ..pass(0, premium: false)
        ..pass(1, premium: false);
      await tester.pumpAndSettle();

      expect(app.routes, [Routes.home, Routes.article]);
    });

    testWidgets('does not open the article once Home is no longer on top', (
      tester,
    ) async {
      final app = await pumpTestApp(tester);

      checkpoints(app).openArticle(article, dailyLimitReached: false);
      await tester.pump();
      unawaited(app.router.push<void>(Routes.bookmarks));
      await tester.pumpAndSettle();
      revenueCat.pass(0, premium: false);
      await tester.pumpAndSettle();

      expect(app.routes, [Routes.home, Routes.bookmarks]);
    });
  });

  group('bookmark_tapped', () {
    testWidgets('bookmarks only when premium is active after the checkpoint', (
      tester,
    ) async {
      final app = await pumpTestApp(tester);

      checkpoints(app).toggleBookmark('A');
      await tester.pump();
      final call = revenueCat.checkpointCalls.single;
      final arguments = call.arguments as Map<Object?, Object?>;
      expect(arguments['identifier'], 'bookmark_tapped');
      expect(arguments['customVariables'], isNull);
      revenueCat.pass(0, premium: false);
      await tester.pumpAndSettle();
      expect(app.bookmarks, isEmpty);

      checkpoints(app).toggleBookmark('A');
      await tester.pump();
      revenueCat.pass(1, premium: true);
      await tester.pumpAndSettle();
      expect(app.bookmarks, ['A']);
    });

    testWidgets('keeps a double tap from cancelling itself', (tester) async {
      final app = await pumpTestApp(tester);

      checkpoints(app)
        ..toggleBookmark('A')
        ..toggleBookmark('A');
      await tester.pump();
      revenueCat
        ..pass(0, premium: true)
        ..pass(1, premium: true);
      await tester.pumpAndSettle();

      expect(app.bookmarks, ['A']);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getStringList('bookmarked_articles'), ['A']);
    });

    testWidgets('keeps a double tap from cancelling itself when the passes '
        'arrive apart', (tester) async {
      final app = await pumpTestApp(tester);

      checkpoints(app)
        ..toggleBookmark('A')
        ..toggleBookmark('A');
      await tester.pump();
      revenueCat.pass(0, premium: true);
      await tester.pumpAndSettle();
      expect(app.bookmarks, ['A']);
      // The second pass sees the first one's bookmark, but both taps meant
      // "bookmark".
      revenueCat.pass(1, premium: true);
      await tester.pumpAndSettle();

      expect(app.bookmarks, ['A']);
    });

    testWidgets('removes a bookmark tapped while bookmarked', (tester) async {
      final app = await pumpTestApp(
        tester,
        preferences: {
          'flutter.bookmarked_articles': ['A'],
        },
      );
      expect(app.bookmarks, ['A']);

      checkpoints(app).toggleBookmark('A');
      await tester.pump();
      revenueCat.pass(0, premium: true);
      await tester.pumpAndSettle();

      expect(app.bookmarks, isEmpty);
    });
  });

  group('when the checkpoint cannot start', () {
    testWidgets('names the missing API key instead of calling the SDK', (
      tester,
    ) async {
      final app = await pumpTestApp(tester, configured: false);

      checkpoints(app).openArticle(article, dailyLimitReached: false);
      await tester.pumpAndSettle();

      expect(revenueCat.checkpointCalls, isEmpty);
      expect(find.text('Checkpoint unavailable'), findsOneWidget);
      expect(find.textContaining('RevenueCat is not configured'), findsOne);
      expect(app.routes, [Routes.home]);
    });

    testWidgets('shows the SDK error on a platform without checkpoints', (
      tester,
    ) async {
      final app = await pumpTestApp(tester);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        checkpoints(app).toggleBookmark('A');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
      await tester.pumpAndSettle();

      expect(revenueCat.checkpointCalls, isEmpty);
      expect(find.text('Checkpoint unavailable'), findsOneWidget);
      expect(find.text('Checkpoints require iOS 15+ or Android.'), findsOne);
    });
  });
}
