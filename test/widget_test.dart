import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:tiu_retailer_flutter/main.dart';
import 'package:tiu_retailer_flutter/ui/onboarding/screens/onboarding_screen.dart';
import 'package:tiu_retailer_flutter/ui/splash/screens/splash_screen.dart';

void main() {
  testWidgets('launches through the animated splash to onboarding', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // The default test font (Ahem) inflates text width, which overflows the
    // fixed-width reCAPTCHA row on the login screen. Collect layout errors so
    // they do not mask the assertions below.
    final errors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previousOnError);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const TopitupRetailerApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(
      find.text(
        'Topitup Retailer brings everyday services together for your business.',
      ),
      findsOneWidget,
    );
    expect(find.text('Blu Voucher'), findsOneWidget);

    final fill = find.byKey(const ValueKey('splash_progress_fill'));
    for (
      var frame = 0;
      frame < 20 && tester.getSize(fill).width == 0;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.getSize(fill).width, greaterThan(0));

    await tester.pump(
      SplashScreen.animationDuration + const Duration(milliseconds: 100),
    );
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Small shop.'), findsOneWidget);
    expect(find.text('Big ambitions.'), findsOneWidget);

    final unexpected = errors.where(
      (details) => !details.exceptionAsString().contains('overflowed'),
    );
    expect(unexpected, isEmpty);
  });
}
