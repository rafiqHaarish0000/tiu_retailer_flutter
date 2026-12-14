import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiu_retailer_flutter/ui/splash/data/splash_products.dart';
import 'package:tiu_retailer_flutter/ui/splash/screens/splash_screen.dart';

Future<void> waitForSplashAnimation(WidgetTester tester) async {
  final fill = find.byKey(const ValueKey('splash_progress_fill'));
  for (var frame = 0; frame < 20 && tester.getSize(fill).width == 0; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(tester.getSize(fill).width, greaterThan(0));
}

void main() {
  testWidgets('products emerge from the center logo before holding the orbit', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    final logo = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/topitup_splash_logo.png',
    );
    final center = tester.getCenter(logo);
    final firstProduct = find.byKey(const ValueKey('Blu Voucher'));
    expect((tester.getCenter(firstProduct) - center).distance, lessThan(1));

    await waitForSplashAnimation(tester);

    await tester.pump(const Duration(milliseconds: 1800));
    for (final product in splashProducts) {
      final card = find.byKey(ValueKey<String>(product.name));
      expect((tester.getCenter(card) - center).distance, greaterThan(75));
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('products remain around the logo near loading completion', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await waitForSplashAnimation(tester);
    final product = find.byKey(const ValueKey('Blu Voucher'));
    final logo = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/topitup_splash_logo.png',
    );

    await tester.pump(const Duration(milliseconds: 1800));
    final center = tester.getCenter(logo);
    final orbitDistance = (tester.getCenter(product) - center).distance;

    await tester.pump(const Duration(milliseconds: 3100));
    final finalDistance = (tester.getCenter(product) - center).distance;
    expect(finalDistance, greaterThan(orbitDistance * 0.75));

    await tester.pump(const Duration(milliseconds: 300));
    expect(
      (tester.getCenter(product) - center).distance,
      greaterThan(orbitDistance * 0.75),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('loading bar fills across the splash timeline', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    final fill = find.byKey(const ValueKey('splash_progress_fill'));
    expect(tester.getSize(fill).width, 0);
    await waitForSplashAnimation(tester);

    await tester.pump(const Duration(milliseconds: 2600));
    final middleWidth = tester.getSize(fill).width;
    expect(middleWidth, greaterThan(20));
    expect(middleWidth, lessThan(85));

    await tester.pump(const Duration(milliseconds: 2600));
    expect(tester.getSize(fill).width, closeTo(104, 0.1));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  const sizes = <Size>[
    Size(320, 568),
    Size(390, 844),
    Size(430, 932),
    Size(768, 1024),
    Size(1024, 768),
  ];

  for (final size in sizes) {
    testWidgets(
      'splash lays out without overflow at ${size.width}x${size.height}',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
        await waitForSplashAnimation(tester);
        for (var frame = 0; frame < 18; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.text('Blu Voucher'), findsOneWidget);
        expect(find.text('VoIP'), findsOneWidget);
        expect(
          find.text(
            'Topitup Retailer brings everyday services together for your business.',
          ),
          findsOneWidget,
        );
        expect(find.text('T+'), findsNothing);
        expect(find.text('Your business.'), findsNothing);
        expect(
          find.text('Connecting opportunities. Empowering retailers.'),
          findsNothing,
        );
        final logo = find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/topitup_splash_logo.png',
        );
        expect(logo, findsOneWidget);
        final logoRect = tester.getRect(logo);
        for (final product in splashProducts) {
          final artwork = find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is ResizeImage &&
                (widget.image as ResizeImage).imageProvider is AssetImage &&
                ((widget.image as ResizeImage).imageProvider as AssetImage)
                        .assetName ==
                    product.asset,
          );
          final directArtwork = find.byWidgetPredicate(
            (widget) =>
                widget is Image &&
                widget.image is AssetImage &&
                (widget.image as AssetImage).assetName == product.asset,
          );
          final imageFinder = product.id == 'visa_card'
              ? artwork
              : directArtwork;
          expect(imageFinder, findsOneWidget);
          expect(tester.widget<Image>(imageFinder).fit, BoxFit.contain);
        }

        double? cardWidth;
        for (final product in splashProducts) {
          final rect = tester.getRect(
            find.byKey(ValueKey<String>(product.name)),
          );
          expect(rect.left, greaterThanOrEqualTo(-0.5));
          expect(rect.top, greaterThanOrEqualTo(-0.5));
          expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
          expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
          expect(rect.overlaps(logoRect.inflate(8)), isFalse);
          cardWidth ??= rect.width;
          expect(rect.width, closeTo(cardWidth, 0.01));
        }

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
