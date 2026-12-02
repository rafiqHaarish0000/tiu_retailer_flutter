import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tiu_retailer_flutter/main.dart';
import 'package:tiu_retailer_flutter/ui/auth/screens/login_screen.dart';
import 'package:tiu_retailer_flutter/ui/splash/screens/splash_screen.dart';

void main() {
  testWidgets('launches through the animated splash to the retailer login', (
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

    await tester.pumpWidget(const TopitupRetailerApp());
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('RETAILER SUPER APP'), findsOneWidget);
    expect(find.text('Supplier Payments'), findsOneWidget);

    await tester.pump(
      SplashScreen.animationDuration + const Duration(milliseconds: 100),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Retailer'), findsOneWidget);
    expect(find.text('Supplier'), findsOneWidget);

    final unexpected = errors.where(
      (details) => !details.exceptionAsString().contains('overflowed'),
    );
    expect(unexpected, isEmpty);
  });
}
