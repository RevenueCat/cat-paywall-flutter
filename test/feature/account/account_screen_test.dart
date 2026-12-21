import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:cat_articles/feature/account/account_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_revenuecat.dart';
import '../../support/test_app.dart';

void main() {
  late FakeRevenueCat revenueCat;

  setUp(() {
    revenueCat = FakeRevenueCat()..install();
  });

  testWidgets('a failed login names the reason', (tester) async {
    revenueCat.failures['logIn'] = PlatformException(
      code: '10',
      message: 'There was a network error.',
    );
    await pumpTestApp(
      tester,
      home: Theme(
        data: catTheme(Brightness.light),
        child: const AccountScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'cat-tester-1');
    await tester.pump();
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Login failed. Please try again.'), findsOneWidget);
    expect(find.text('There was a network error.'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });
}
