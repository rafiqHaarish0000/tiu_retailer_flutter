import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiu_retailer_flutter/ui/onboarding/screens/onboarding_screen.dart';

void main() {
  testWidgets('copy keeps revealing after a fast page change and replays on return', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
    await tester.pumpAndSettle();
    final controller = tester.widget<PageView>(find.byType(PageView)).controller!;

    controller.jumpToPage(1);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    final heading = find.byWidgetPredicate((widget) => widget is MaskedHeadingLine && widget.text == 'Less effort.');
    final firstProgress = tester.widget<MaskedHeadingLine>(heading).progress;
    expect(firstProgress, greaterThan(0));
    expect(firstProgress, lessThan(1));
    final transforms = tester.widgetList<Transform>(find.descendant(of: heading, matching: find.byType(Transform)));
    expect(transforms.first.transform.storage[13], greaterThan(0));
    expect(transforms.first.transform.storage[12], 0);
    await tester.pumpAndSettle();
    expect(tester.widget<MaskedHeadingLine>(heading).progress, 1);

    controller.jumpToPage(0);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    final returning = find.byWidgetPredicate((widget) => widget is MaskedHeadingLine && widget.text == 'Small shop.');
    expect(tester.widget<MaskedHeadingLine>(returning).progress, lessThan(1));
    await tester.pumpAndSettle();
    expect(tester.widget<MaskedHeadingLine>(returning).progress, 1);
    expect(tester.takeException(), isNull);
  });

  const sizes = <Size>[Size(320, 568), Size(390, 844), Size(768, 1024)];

  for (final size in sizes) {
    testWidgets('onboarding fits ${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final errors = <FlutterErrorDetails>[];
      final previousOnError = FlutterError.onError;
      FlutterError.onError = errors.add;
      addTearDown(() => FlutterError.onError = previousOnError);

      await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));
      await tester.pump(const Duration(milliseconds: 800));

      expect(find.text('Small shop.'), findsOneWidget);
      expect(find.text('Big ambitions.'), findsOneWidget);
      FlutterError.onError = previousOnError;
      expect(errors.where((error) => error.exceptionAsString().contains('overflowed')), isEmpty);
    });
  }

  testWidgets('final slide footer fits on a compact phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previousOnError);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EditorialContentPanel(
            data: const OnboardingSlideData(
              background: Color(0xFF4A306F),
              accent: Color(0xFF7049A5),
              word: 'MORE',
              category: 'VAS APP',
              lineOne: 'Everyday needs.',
              lineTwo: 'New possibilities.',
              description: 'Offer more digital services and make your shop the go-to destination for your customers.',
              kind: IllustrationKind.phone,
            ),
            progress: 1,
            compact: true,
            currentIndex: 3,
            onNext: _noop,
            onSelect: _selectNoop,
          ),
        ),
      ),
    );
    await tester.pump();
    FlutterError.onError = previousOnError;
    expect(errors.where((error) => error.exceptionAsString().contains('overflowed')), isEmpty);
  });
}

void _noop() {}
void _selectNoop(int _) {}
