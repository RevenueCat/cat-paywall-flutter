import 'package:cat_articles/core/designsystem/components/slide_to_unlock.dart';
import 'package:cat_articles/core/designsystem/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const texts = HintTexts(
  idle: 'Slide',
  loading: 'Wait',
  success: 'Done',
  error: 'Failed',
);
const trackWidth = 300.0;
// The knob can travel the track minus its own width and the padding on both
// sides.
const maxOffset = trackWidth - 48 - 12;

final knob = find.byKey(const ValueKey('slide-to-unlock-knob'));

Future<List<int>> pumpSlider(WidgetTester tester, SlideState state) async {
  final completions = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: catTheme(Brightness.light),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: trackWidth,
            child: SlideToUnlock(
              state: state,
              hintTexts: texts,
              onSlideCompleted: () => completions.add(1),
            ),
          ),
        ),
      ),
    ),
  );
  return completions;
}

void main() {
  group('hintText', () {
    test('maps every state to its text', () {
      expect(hintText(SlideState.idle, texts), 'Slide');
      expect(hintText(SlideState.loading, texts), 'Wait');
      expect(hintText(SlideState.success, texts), 'Done');
      expect(hintText(SlideState.error, texts), 'Failed');
    });

    test('falls back to the loading text for success and error', () {
      const fallback = HintTexts(idle: 'Slide', loading: 'Wait');
      expect(hintText(SlideState.success, fallback), 'Wait');
      expect(hintText(SlideState.error, fallback), 'Wait');
    });
  });

  group('SlideToUnlock', () {
    testWidgets('completes when the knob is dragged to the end', (
      tester,
    ) async {
      final completions = await pumpSlider(tester, SlideState.idle);
      await tester.drag(knob, const Offset(maxOffset, 0));
      await tester.pumpAndSettle();
      expect(completions, hasLength(1));
    });

    testWidgets('springs back without completing when released before the '
        'threshold', (tester) async {
      final completions = await pumpSlider(tester, SlideState.idle);
      final start = tester.getTopLeft(knob);
      await tester.drag(knob, const Offset(maxOffset * 0.5, 0));
      await tester.pumpAndSettle();
      expect(completions, isEmpty);
      expect(tester.getTopLeft(knob).dx, closeTo(start.dx, 0.5));
    });

    testWidgets('completes through the screen reader action', (tester) async {
      final completions = await pumpSlider(tester, SlideState.idle);
      tester.semantics.tap(find.semantics.byLabel('Slide'));
      expect(completions, hasLength(1));
    });

    testWidgets(
      'ignores the screen reader action while a purchase is running',
      (tester) async {
        final completions = await pumpSlider(tester, SlideState.loading);
        expect(
          () => tester.semantics.tap(find.semantics.byLabel('Wait')),
          throwsA(anything),
        );
        expect(completions, isEmpty);
        expect(find.text('Wait'), findsOneWidget);
      },
    );

    testWidgets('does not drag while locked', (tester) async {
      final completions = await pumpSlider(tester, SlideState.loading);
      final end = tester.getTopLeft(knob);
      await tester.drag(knob, const Offset(-maxOffset, 0));
      // The loading spinner never settles.
      await tester.pump(const Duration(seconds: 1));
      expect(completions, isEmpty);
      expect(tester.getTopLeft(knob).dx, closeTo(end.dx, 0.5));
    });
  });
}
