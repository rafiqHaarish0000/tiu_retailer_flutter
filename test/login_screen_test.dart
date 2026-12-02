import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiu_retailer_flutter/ui/auth/screens/login_screen.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/pin_controls.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/premium_pin_cards.dart';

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
      expect(cardRects.map((rect) => rect.width).toSet(), hasLength(1));
      expect(cardRects.first.height, 56);
      final eyeRect = tester.getRect(find.byType(PinVisibilityButton));
      expect(eyeRect.width, greaterThanOrEqualTo(48));
      expect(eyeRect.right, lessThanOrEqualTo(size.width));
      expect(cardRects.last.right, lessThan(eyeRect.left));
      final firstKey = tester.getRect(find.byKey(const ValueKey('pin-key-1')));
      final lastKey = tester.getRect(find.byKey(const ValueKey('pin-key-3')));
      expect(cardRects.first.left, closeTo(firstKey.left, .01));
      expect(eyeRect.right, closeTo(lastKey.right, .01));
      for (final element in find.byType(TactilePinKey).evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(rect.width, greaterThanOrEqualTo(48));
      }
      if (size.height >= 667) {
        expect(find.byType(SingleChildScrollView), findsNothing);
      }
    });
  }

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

  testWidgets('unconfigured authentication never opens the dashboard', (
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
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(
      find.textContaining('PIN sign-in is not available yet.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
