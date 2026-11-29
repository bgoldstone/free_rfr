import 'package:material_ui/material_ui.dart';
import 'package:free_rfr/l10n/app_localizations.dart';

AlertDialog errorDialog(String msg, BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return AlertDialog(
    title: Text(l10n.errorConnectingToEos),
    content: Text(l10n.errorOccurred(msg)),
    actions: <Widget>[
      TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(l10n.ok)),
    ],
  );
}
