import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tiu_retailer_flutter/ui/dashboard/screens/dashboard_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final size in [
    const Size(320, 568),
    const Size(360, 640),
    const Size(390, 844),
    const Size(430, 932),
  ]) {
    testWidgets('dashboard fits $size and preserves service navigation', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Business at a glance.'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('View all 19  →'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('View all 19  →'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Pay'), findsOneWidget);
      expect(find.text('Order'), findsOneWidget);
      expect(find.text('Balance'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
    });
  }

  testWidgets('search filters the existing service catalog', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField).first, 'voucher');
    await tester.pump();
    expect(find.text('Top It Up Voucher'), findsOneWidget);
    expect(find.text('Transfer to Wallet'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo Rand balances stay stable and respect privacy', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();
    final randAmount = RegExp(r'^R \d{1,3}(,\d{3})*\.\d{2}$');
    final visible = tester
        .widgetList<Text>(find.byType(Text))
        .where((text) => randAmount.hasMatch(text.data ?? ''))
        .map((text) => text.data!)
        .toList();
    expect(visible, hasLength(2));
    await tester.tap(find.byTooltip('Hide balance'));
    await tester.pumpAndSettle();
    expect(find.text('R ••••••'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Show balance'));
    await tester.pumpAndSettle();
    for (final amount in visible) {
      expect(find.text(amount), findsOneWidget);
    }
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const ValueKey('nav-glass-panel'))).height,
      68,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('search loses focus when another dashboard action is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(TextField),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextField), 'wallet');
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    await tester.ensureVisible(find.text('All').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All').first);
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('support sheet has clear options and a full Done button', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.headset_mic_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Call support'), findsOneWidget);
    expect(find.text('Live chat'), findsOneWidget);
    expect(find.text('Email support'), findsOneWidget);
    final done = find.ancestor(
      of: find.text('Done'),
      matching: find.byType(FilledButton),
    );
    expect(done, findsOneWidget);
    await tester.tap(done);
    await tester.pumpAndSettle();
    expect(find.text('Help & support'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
