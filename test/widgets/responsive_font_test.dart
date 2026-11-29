import 'package:flutter_test/flutter_test.dart';
import 'package:free_rfr/widgets/responsive_font.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('responsiveFontSize clamps small widths to 50 percent',
      (tester) async {
    await expectResponsiveFontSize(tester, 200, 12, 6.0);
  });

  testWidgets('responsiveFontSize preserves base size at 800 pixels',
      (tester) async {
    await expectResponsiveFontSize(tester, 800, 12, 12.0);
  });

  testWidgets('responsiveFontSize clamps large widths to 200 percent',
      (tester) async {
    await expectResponsiveFontSize(tester, 1600, 12, 24.0);
  });
}

Future<void> expectResponsiveFontSize(
  WidgetTester tester,
  int width,
  double baseSize,
  double expected,
) async {
  final originalSize = tester.view.physicalSize;
  final originalDevicePixelRatio = tester.view.devicePixelRatio;
  addTearDown(() {
    tester.view.physicalSize = originalSize;
    tester.view.devicePixelRatio = originalDevicePixelRatio;
  });
  tester.view.physicalSize = Size(width.toDouble(), 800);
  tester.view.devicePixelRatio = 1;

  double? actual;
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          actual = responsiveFontSize(context, baseSize);
          return const SizedBox.shrink();
        },
      ),
    ),
  );

  expect(actual, closeTo(expected, 0.01));
}
