import 'package:material_ui/material_ui.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:free_rfr/configurations/context.dart';
import 'package:free_rfr/pages/facepanels/controls/color.dart';
import 'package:provider/provider.dart';

import '../../../mocks/MockOSC.dart';

MockOSC osc = MockOSC();
FreeRFRContext freeRFRContext = FreeRFRContext();
void main() {
  testWidgets('Test ColorControl Widget', (WidgetTester tester) async {
    await setUp(tester, osc, freeRFRContext);
    expect(find.byType(ColorControl), findsOneWidget);
    // Implement your test
  });
}

Future<void> setUp(
    WidgetTester tester, MockOSC mockOSC, FreeRFRContext freeRFRContext) async {
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (context) => freeRFRContext,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ColorControl(osc: mockOSC),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
