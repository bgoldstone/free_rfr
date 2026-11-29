import 'package:material_ui/material_ui.dart';
import 'package:free_rfr/configurations/context.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:free_rfr/objects/osc_control.dart';
import 'package:free_rfr/shortcuts.dart';
import 'package:free_rfr/widgets/responsive_font.dart';
import 'package:provider/provider.dart';

class Cues extends StatelessWidget {
  final OSC osc;
  const Cues({required this.osc, super.key});

  @override
  Widget build(BuildContext context) {
    final ctx = context.watch<FreeRFRContext>();
    final l10n = AppLocalizations.of(context)!;
    final bool isPreviousCueAvailable = ctx.previousCue >= 0;
    final bool isNextCueAvailable = ctx.nextCue >= 0;
    final bool isCurrentCueAvailable = ctx.currentCue >= 0;
    const currentCueStyle = TextStyle(fontWeight: FontWeight.bold);
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Center(
              child: Text(
            l10n.cueList(ctx.currentCueList.toString()),
            style: TextStyle(
              fontSize: responsiveFontSize(context, 30),
              fontWeight: FontWeight.bold,
            ),
          )),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Card(
            child: ListTile(
              title: Text(l10n.previousCue),
              subtitle: Text(ctx.previousCueText),
              onLongPress: () => isPreviousCueAvailable
                  ? editCueLabel(context, ctx.previousCue)
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Card(
            color: Theme.of(context).secondaryHeaderColor,
            child: ListTile(
              title: Text(
                l10n.currentCue,
                style: currentCueStyle,
              ),
              subtitle: Text(
                ctx.currentCueText,
                style: currentCueStyle,
              ),
              onLongPress: () => isCurrentCueAvailable
                  ? editCueLabel(context, ctx.currentCue)
                  : null,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Card(
            child: ListTile(
              title: Text(l10n.nextCue),
              subtitle: Text(ctx.nextCueText),
              onLongPress: () => isNextCueAvailable
                  ? editCueLabel(context, ctx.nextCue)
                  : null,
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceAround,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                  onPressed: () =>
                      ctx.currentCue > 0.0 ? osc.sendKey('stop') : null,
                  style: const ButtonStyle(
                      foregroundColor:
                          WidgetStatePropertyAll<Color>(Colors.red)),
                  child: Text(l10n.stopBack)),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                  onPressed: () =>
                      ctx.nextCueText.isNotEmpty ? osc.sendKey('go_0') : null,
                  style: const ButtonStyle(
                      foregroundColor:
                          WidgetStatePropertyAll<Color>(Colors.green)),
                  child: Text(l10n.go)),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> editCueLabel(BuildContext context, double cueNumber) async {
    var ctx = context.read<FreeRFRContext>();
    await unregisterHotKeys(context);
    await editLabel(context, cueNumber);
    ctx.hasHotKeyBeenUninitialized = true;
    await registerHotKeys(osc);
  }

  Future<void> editLabel(BuildContext context, double cueNumber) async {
    String text = '';
    await showDialog(
        context: context,
        builder: (context) {
          final dialogL10n = AppLocalizations.of(context)!;
          return AlertDialog(
            title: Text(dialogL10n.modifyCue),
            content: TextField(
                decoration: InputDecoration(label: Text(dialogL10n.newLabel)),
                onChanged: (newText) => text = newText),
            actions: <Widget>[
              TextButton(
                child: Text(dialogL10n.cancel),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: Text(dialogL10n.ok),
                onPressed: () {
                  osc.setLabel(cueNumber, text);
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        });
  }
}

class Cue {
  final OSC osc;
  final String name;
  final String label;
  final double cueNumber;
  final String scene;
  const Cue(this.osc, this.name, this.cueNumber,
      {this.label = '', this.scene = ''});
}
