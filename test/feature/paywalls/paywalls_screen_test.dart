import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:cat_articles/feature/paywalls/paywalls_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_revenuecat.dart';
import '../../support/test_app.dart';

Future<void> pumpPaywalls(WidgetTester tester, Brightness brightness) async {
  await pumpTestApp(
    tester,
    configured: false,
    home: Theme(data: catTheme(brightness), child: const PaywallsScreen()),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    FakeRevenueCat().install();
  });

  // The screen has no app bar, so it must set the status bar itself; the
  // style the red header left behind is white text.
  testWidgets('uses dark status bar text in the light theme', (tester) async {
    await pumpPaywalls(tester, Brightness.light);

    expect(find.text('No paywall available'), findsOneWidget);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.dark);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
  });

  testWidgets('uses light status bar text in the dark theme', (tester) async {
    await pumpPaywalls(tester, Brightness.dark);

    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);
  });
}
