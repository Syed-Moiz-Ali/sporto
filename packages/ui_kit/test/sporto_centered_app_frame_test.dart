import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

Future<Size> _pumpFrame(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      home: SportoCenteredAppFrame(
        child: Builder(
          builder: (context) {
            final media = MediaQuery.sizeOf(context);
            return SizedBox(
              key: const ValueKey('frame-child'),
              width: media.width,
              height: media.height,
            );
          },
        ),
      ),
    ),
  );
  await tester.pump();
  return tester.getSize(find.byKey(const ValueKey('frame-child')));
}

void main() {
  testWidgets('phone portrait fills the full width', (tester) async {
    final size = await _pumpFrame(tester, const Size(412, 915));
    expect(size.width, 412);
    expect(size.height, 915);
  });

  testWidgets('phone landscape fills the full width (no centered column)',
      (tester) async {
    // shortestSide is still phone-sized, so the 430 cap must not apply.
    final size = await _pumpFrame(tester, const Size(915, 412));
    expect(size.width, 915);
  });

  testWidgets('tablet keeps the centered phone-width column', (tester) async {
    final size = await _pumpFrame(tester, const Size(1024, 768));
    expect(size.width, 430);
    expect(size.height, 768);
  });

  testWidgets('tablet portrait keeps the centered column too', (tester) async {
    final size = await _pumpFrame(tester, const Size(800, 1280));
    expect(size.width, 430);
  });
}
