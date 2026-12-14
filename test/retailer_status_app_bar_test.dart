import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiu_retailer_flutter/ui/auth/widgets/retailer_status_app_bar.dart';

void main() {
  testWidgets('graphite AppBar is full width and shows supplied balances', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          appBar: RetailerStatusAppBar(
            terminalId: 'PTG999',
            demo: true,
            online: true,
            standardBalance: 'R 1,702.36',
            billsBalance: 'R 12,864.25',
            commissionBalance: 'R 744.83',
            swipeBalance: 'R 14,097.21',
          ),
        ),
      ),
    );
    final header = find.byType(RetailerStatusAppBar);
    expect(tester.getSize(header), const Size(320, 64));
    for (final label in ['Standard', 'Bills', 'Commission', 'Swipe']) {
      expect(find.text(label), findsOneWidget);
    }
    for (final value in [
      'R 1,702.36',
      'R 12,864.25',
      'R 744.83',
      'R 14,097.21',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    expect(
      tester.widget<Text>(find.text('R 744.83')).style?.color,
      const Color(0xFF86E5BD),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing unauthenticated data is not fabricated', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(appBar: RetailerStatusAppBar())),
    );
    expect(find.text('R —'), findsNWidgets(4));
    expect(find.text('PTG999'), findsNothing);
    expect(find.text('DEMO'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
