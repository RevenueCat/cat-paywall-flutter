import 'package:cat_articles/core/designsystem/components/quota_banner.dart';
import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('quotaBannerText', () {
    final cases = <(int, String)>[
      (0, '0 / 3 free articles read today'),
      (2, '2 / 3 free articles read today'),
      (3, 'Daily limit reached. Subscribe for unlimited access'),
      (5, 'Daily limit reached. Subscribe for unlimited access'),
    ];
    for (final (count, expected) in cases) {
      test('count $count', () => expect(quotaBannerText(count), expected));
    }
  });

  testWidgets('renders the limit message once the quota is used up', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: catTheme(Brightness.light),
        home: const Scaffold(body: QuotaBanner(count: 3)),
      ),
    );
    expect(
      find.text('Daily limit reached. Subscribe for unlimited access'),
      findsOneWidget,
    );
  });
}
