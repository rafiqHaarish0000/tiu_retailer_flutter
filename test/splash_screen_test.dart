import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiu_retailer_flutter/ui/splash/data/splash_products.dart';
import 'package:tiu_retailer_flutter/ui/splash/screens/splash_screen.dart';

void main() {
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

        final errors = <FlutterErrorDetails>[];
        final previousOnError = FlutterError.onError;
        FlutterError.onError = errors.add;
        addTearDown(() => FlutterError.onError = previousOnError);

        await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
        for (var frame = 0; frame < 28; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        expect(find.text('Supplier Payments'), findsOneWidget);
        expect(find.text('Top It Up Voucher'), findsOneWidget);
        expect(find.text('RETAILER SUPER APP'), findsOneWidget);

        for (final product in splashProducts) {
          final rect = tester.getRect(
            find.byKey(ValueKey<String>(product.title)),
          );
          expect(rect.left, greaterThanOrEqualTo(-0.5));
          expect(rect.top, greaterThanOrEqualTo(-0.5));
          expect(rect.right, lessThanOrEqualTo(size.width + 0.5));
          expect(rect.bottom, lessThanOrEqualTo(size.height + 0.5));
        }

        expect(errors, isEmpty);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
