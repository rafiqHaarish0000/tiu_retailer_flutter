import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tiu_retailer_flutter/ui/navigation/app_routes.dart';

void main() {
  testWidgets('replacement paints both screens during the corner reveal', (
    tester,
  ) async {
    final boundaryKey = GlobalKey();
    late BuildContext sourceContext;
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              sourceContext = context;
              return const ColoredBox(color: Colors.red);
            },
          ),
        ),
      ),
    );
    final navigator = Navigator.of(sourceContext);
    navigator.pushReplacement(
      CircularRevealPageRoute<void>(
        context: sourceContext,
        builder: (_) => const ColoredBox(color: Colors.blue),
      ),
    );
    await tester.pump();
    // A stalled frame must leave time for the sweep to paint on later frames.
    await tester.pump(const Duration(seconds: 1));
    expect(sourceContext.mounted, isTrue);
    for (var frame = 0; frame < 24; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final boundary =
        boundaryKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final colors = await tester.runAsync(() async {
      final frame = await boundary.toImage();
      try {
        final rgba = (await frame.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final cornerPixel =
            ((frame.height - 2) * frame.width + frame.width - 2) * 4;
        return [
          rgba.getUint32((frame.width + 1) * 4),
          rgba.getUint32(cornerPixel),
        ];
      } finally {
        frame.dispose();
      }
    });
    expect(colors, [0xF44336FF, 0x2196F3FF]);
    await tester.pumpAndSettle();
    expect(navigator.canPop(), isFalse);
    expect(sourceContext.mounted, isFalse);
  });

  test(
    'reveal starts hidden and expands from the exact bottom-right corner',
    () {
      const size = Size(400, 800);
      expect(
        const CircularRevealClipper(progress: 0).getClip(size).getBounds(),
        Rect.fromLTWH(400, 800, 0, 0),
      );
      final partial = const CircularRevealClipper(progress: .2).getClip(size);
      expect(partial.contains(const Offset(399, 799)), isTrue);
      expect(partial.contains(const Offset(200, 400)), isFalse);
      expect(partial.contains(const Offset(1, 1)), isFalse);
    },
  );

  test('completed reveal covers portrait and landscape viewports', () {
    for (final size in [const Size(400, 800), const Size(900, 420)]) {
      final clip = const CircularRevealClipper(progress: 1).getClip(size);
      for (final point in [
        Offset.zero,
        Offset(size.width, 0),
        Offset(0, size.height),
        Offset(size.width, size.height),
      ]) {
        expect(clip.contains(point), isTrue);
      }
    }
  });
}
