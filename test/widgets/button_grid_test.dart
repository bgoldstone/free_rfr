import 'package:flutter_test/flutter_test.dart';
import 'package:free_rfr/widgets/button.dart';
import 'package:free_rfr/widgets/grid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:free_rfr/l10n/app_localizations.dart';

void main() {
  testWidgets('Button invokes tap and long press callbacks', (tester) async {
    var taps = 0;
    var longPresses = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Button(
            'Press',
            () => taps++,
            onLongPress: () => longPresses++,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Press'));
    await tester.longPress(find.text('Press'));
    await tester.pump();

    expect(taps, 1);
    expect(longPresses, 1);
  });

  testWidgets('Button highlights selected text', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Button('Selected', () {}, isSelected: true),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Selected'));
    expect(text.style?.color, Colors.yellow);
  });

  testWidgets('Button does not constrain label with FittedBox', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 80,
              height: 48,
              child: Button('A very long button label', () {}),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(FittedBox), findsNothing);
    final text = tester.widget<Text>(find.text('A very long button label'));
    expect(text.style?.fontSize, closeTo(16.0, 0.01));
  });

  testWidgets('Button uses minimal inner padding', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Button('Padded', () {}),
        ),
      ),
    );

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.style?.padding?.resolve(<WidgetState>{}),
        const EdgeInsets.all(1));
    expect(button.style?.minimumSize?.resolve(<WidgetState>{}), Size.zero);
    final outerPadding = tester.widget<Padding>(
      find
          .ancestor(
            of: find.byType(ElevatedButton),
            matching: find.byType(Padding),
          )
          .first,
    );
    expect(outerPadding.padding, const EdgeInsets.all(2));
  });

  testWidgets('Button scales label font with wide viewports', (tester) async {
    final originalSize = tester.view.physicalSize;
    final originalDevicePixelRatio = tester.view.devicePixelRatio;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalDevicePixelRatio;
    });
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Button('Scaled', () {}),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Scaled'));
    expect(text.style?.fontSize, closeTo(24.0, 0.01));
  });

  testWidgets('Button scales label font with narrow viewports', (tester) async {
    final originalSize = tester.view.physicalSize;
    final originalDevicePixelRatio = tester.view.devicePixelRatio;
    addTearDown(() {
      tester.view.physicalSize = originalSize;
      tester.view.devicePixelRatio = originalDevicePixelRatio;
    });
    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Button('Scaled', () {}),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('Scaled'));
    expect(text.style?.fontSize, closeTo(12.0, 0.01));
  });

  testWidgets('Grid renders nothing when empty', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: Grid(3, []),
          ),
        ),
      ),
    );

    expect(find.byType(GridView), findsNothing);
  });

  testWidgets('Grid lays out children with configured spacing', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 200,
            child: Grid(
              3,
              [
                const Text('One'),
                const Text('Two'),
                const Text('Three'),
                const Text('Four'),
              ],
              scale: 8.0,
            ),
          ),
        ),
      ),
    );

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 3);
    expect(delegate.mainAxisSpacing, 8.0);
    expect(delegate.crossAxisSpacing, 8.0);
    expect(grid.shrinkWrap, isTrue);
    expect(grid.physics, isA<NeverScrollableScrollPhysics>());
    expect(grid.childrenDelegate.estimatedChildCount, 4);

    final itemWidth = (300 - 2 * 8.0) / 3;
    final itemHeight = (200 - 1 * 8.0) / 2;
    expect(delegate.childAspectRatio, closeTo(itemWidth / itemHeight, 0.0001));
  });
}
