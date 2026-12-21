import 'package:cat_articles/core/data/articles_provider.dart';
import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:cat_articles/core/model/article.dart';
import 'package:cat_articles/core/navigation/routes.dart';
import 'package:cat_articles/feature/home/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Future<TestApp> pumpHome(
  WidgetTester tester, {
  bool configured = true,
  Map<String, Object> preferences = const {},
}) async {
  final app = await pumpTestApp(
    tester,
    configured: configured,
    preferences: preferences,
    home: Theme(data: catTheme(Brightness.light), child: const HomeScreen()),
    overrides: [
      articlesProvider.overrideWith((ref) => [freeArticle, premiumArticle]),
    ],
  );
  await tester.pumpAndSettle();
  return app;
}

Map<Object?, Object?> arguments(MethodCall call) =>
    call.arguments as Map<Object?, Object?>;

void main() {
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  testWidgets('a premium article without premium presents the paywall, not a '
      'checkpoint', (tester) async {
    await pumpHome(tester);

    await tester.tap(
      find.bySemanticsLabel(
        'Modern Android Testing, Premium, '
        'locked',
      ),
    );
    await tester.pumpAndSettle();

    expect(revenueCat.callsTo('presentPaywall'), hasLength(1));
    expect(revenueCat.checkpointCalls, isEmpty);
  });

  testWidgets('a free article at the limit goes to article_opened with '
      'daily_limit_reached', (tester) async {
    await pumpHome(
      tester,
      preferences: {
        'flutter.last_reset_date': localDate(),
        'flutter.read_articles_today': ['a', 'b', 'c'],
      },
    );
    expect(
      find.text('Daily limit reached. Subscribe for unlimited access'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Effective Kotlin'));
    await tester.pump();

    final call = revenueCat.checkpointCalls.single;
    expect(arguments(call)['identifier'], 'article_opened');
    expect(arguments(call)['customVariables'], {'daily_limit_reached': true});
    expect(revenueCat.callsTo('presentPaywall'), isEmpty);
  });

  testWidgets('a premium reader opens a premium article through '
      'article_opened', (tester) async {
    revenueCat.customerInfo = customerInfoJson(premium: true);
    final app = await pumpHome(tester);
    expect(find.textContaining('free articles read today'), findsNothing);

    await tester.tap(find.bySemanticsLabel('Modern Android Testing, Premium'));
    await tester.pump();
    revenueCat.pass(0, premium: true);
    await tester.pumpAndSettle();

    expect(revenueCat.callsTo('presentPaywall'), isEmpty);
    expect(app.routes, [Routes.home, Routes.article]);
  });

  testWidgets('a bookmark tap goes to bookmark_tapped', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.byTooltip('Add bookmark').first);
    await tester.pump();

    expect(
      arguments(revenueCat.checkpointCalls.single)['identifier'],
      'bookmark_tapped',
    );
  });

  testWidgets('names the missing API key in a banner', (tester) async {
    await pumpHome(tester, configured: false);
    expect(find.textContaining('RevenueCat is not configured'), findsOne);
    expect(find.text('0 / 3 free articles read today'), findsOneWidget);
  });
}

String localDate() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}
