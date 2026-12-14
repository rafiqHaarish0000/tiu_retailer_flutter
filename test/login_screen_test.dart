import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiu_retailer_flutter/ui/auth/screens/login_screen.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/pin_controls.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/premium_pin_cards.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/retailer_status_app_bar.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/service_promo_carousel.dart';
import 'package:tiu_retailer_flutter/ui/dashboard/screens/dashboard_screen.dart';
import 'package:tiu_retailer_flutter/ui/navigation/app_routes.dart';

void main() {
  Future<void> showLogin(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    PinAuthenticator? authenticate,
    EdgeInsets padding = EdgeInsets.zero,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: padding,
            textScaler: TextScaler.linear(textScale),
          ),
          child: LoginScreen(authenticate: authenticate),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> key(WidgetTester tester, String digit) async {
    await tester.tap(find.byKey(ValueKey('pin-key-$digit')));
    await tester.pump(const Duration(milliseconds: 250));
  }

  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(375, 667),
    const Size(360, 800),
    const Size(390, 844),
    const Size(393, 852),
    const Size(412, 915),
    const Size(430, 932),
  ]) {
    testWidgets('PIN login fits $size with system safe areas', (tester) async {
      await showLogin(
        tester,
        size: size,
        padding: const EdgeInsets.only(top: 44, bottom: 34),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TactilePinKey), findsNWidgets(12));
      final cards = tester
          .widgetList<PremiumPinCard>(find.byType(PremiumPinCard))
          .toList();
      expect(cards, hasLength(4));
      expect(cards.where((card) => card.active), hasLength(1));
      final cardRects = List.generate(
        4,
        (index) => tester.getRect(find.byKey(ValueKey('pin-card-$index'))),
      );
      for (final rect in cardRects.skip(1)) {
        expect(rect.width, closeTo(cardRects.first.width, .01));
      }
      expect(cardRects.first.height, 52);
      final statusBar = find.byType(RetailerStatusAppBar);
      expect(statusBar, findsOneWidget);
      expect(tester.getSize(statusBar).width, size.width);
      expect(
        tester.widget<RetailerStatusAppBar>(statusBar).preferredSize.height,
        64,
      );
      expect(tester.getSize(statusBar).height, 64 + 44);
      final logo = find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/topitup_logo.png',
      );
      expect(
        tester.getRect(logo).top,
        greaterThanOrEqualTo(tester.getRect(statusBar).bottom),
      );
      final eyeRect = tester.getRect(find.byType(PinVisibilityButton));
      expect(eyeRect.width, greaterThanOrEqualTo(48));
      expect(eyeRect.right, lessThanOrEqualTo(size.width));
      expect(cardRects.last.right, lessThan(eyeRect.left));
      for (final element in find.byType(TactilePinKey).evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(rect.width, greaterThanOrEqualTo(48));
      }
      if (size.height >= 792) {
        expect(find.byType(SingleChildScrollView), findsNothing);
        expect(
          tester.getRect(find.byType(ServicePromoCarousel)).bottom,
          lessThanOrEqualTo(size.height - 34),
        );
      } else {
        expect(find.byType(SingleChildScrollView), findsOneWidget);
      }
    });
  }

  testWidgets('phone login shows a taller banner without scrolling', (
    tester,
  ) async {
    await showLogin(
      tester,
      size: const Size(360, 800),
      padding: const EdgeInsets.only(top: 24),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(
      tester.getSize(find.byType(ServicePromoCarousel)).height,
      greaterThanOrEqualTo(140),
    );
    final banner = tester.getRect(find.byType(PageView));
    final heading = tester.getRect(find.text('Discover more'));
    final caption = tester.getRect(find.text('Made for your business'));
    expect(heading.left, closeTo(banner.left, 1));
    expect(caption.right, closeTo(banner.right, 1));
  });

  testWidgets(
    'PIN input is capped, masked, deleted and cleared without auto-submit',
    (tester) async {
      var requests = 0;
      await showLogin(
        tester,
        authenticate: (_) async {
          requests++;
        },
      );
      expect(
        tester
            .widget<AnimatedLoginButton>(find.byType(AnimatedLoginButton))
            .enabled,
        isFalse,
      );
      for (final digit in ['1', '2', '3', '4', '5']) {
        await key(tester, digit);
      }
      expect(requests, 0);
      expect(
        find.bySemanticsLabel('4 of 4 PIN digits entered'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<AnimatedLoginButton>(find.byType(AnimatedLoginButton))
            .enabled,
        isTrue,
      );
      final indicators = tester.widgetList<PremiumPinCard>(
        find.byType(PremiumPinCard),
      );
      expect(indicators.every((dot) => !dot.visible), isTrue);
      await tester.tap(find.byTooltip('Show PIN'));
      await tester.pump();
      expect(
        tester
            .widgetList<PremiumPinCard>(find.byType(PremiumPinCard))
            .every((dot) => dot.visible),
        isTrue,
      );
      await tester.pump(const Duration(seconds: 5));
      expect(
        tester
            .widgetList<PremiumPinCard>(find.byType(PremiumPinCard))
            .every((dot) => !dot.visible),
        isTrue,
      );
      await key(tester, 'Backspace');
      expect(
        find.bySemanticsLabel('3 of 4 PIN digits entered'),
        findsOneWidget,
      );
      await key(tester, 'Clear');
      expect(
        find.bySemanticsLabel('0 of 4 PIN digits entered'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<AnimatedLoginButton>(find.byType(AnimatedLoginButton))
            .enabled,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pending verification prevents duplicate requests and handles rejection',
    (tester) async {
      final request = Completer<void>();
      var requests = 0;
      await showLogin(
        tester,
        authenticate: (_) {
          requests++;
          return request.future;
        },
      );
      for (final digit in ['1', '2', '3', '4']) {
        await key(tester, digit);
      }
      await tester.tap(
        find.descendant(
          of: find.byType(AnimatedLoginButton),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byType(AnimatedLoginButton),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();
      expect(requests, 1);
      expect(
        tester
            .widget<AnimatedLoginButton>(find.byType(AnimatedLoginButton))
            .loading,
        isTrue,
      );
      request.completeError(
        const PinAuthenticationException('PIN was not accepted.'),
      );
      await tester.pumpAndSettle();
      expect(find.text('PIN was not accepted.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('0 of 4 PIN digits entered'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('large text has an accessible alternative', (tester) async {
    await showLogin(tester, textScale: 1.6);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo PIN requires verification before dashboard', (
    tester,
  ) async {
    await showLogin(tester);
    for (final digit in ['1', '2', '3', '4']) {
      await key(tester, digit);
    }
    await tester.tap(
      find.descendant(
        of: find.byType(AnimatedLoginButton),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text("Verify it's you."), findsOneWidget);
    expect(find.text('Verify & continue'), findsOneWidget);
    for (final digit in ['5', '6', '7', '8', '9', '0']) {
      await tester.tap(find.byKey(ValueKey('verification-key-$digit')));
      await tester.pump();
    }
    expect(find.text('6 of 6'), findsOneWidget);
    await tester.tap(find.text('Verify & continue'));
    await tester.pump(const Duration(milliseconds: 950));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text("You're verified!"), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Continue to dashboard'), findsNothing);
    await tester.pump(const Duration(milliseconds: 2500));
    final activeReveal = find.byWidgetPredicate(
      (widget) =>
          widget is ClipPath &&
          widget.clipper is CircularRevealClipper &&
          (widget.clipper! as CircularRevealClipper).progress > 0 &&
          (widget.clipper! as CircularRevealClipper).progress < 1,
    );
    for (
      var frame = 0;
      frame < 30 && activeReveal.evaluate().isEmpty;
      frame++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(activeReveal, findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    for (var frame = 0; frame < 50; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
