import 'package:material_ui/material_ui.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:free_rfr/objects/osc_control.dart';
import 'package:free_rfr/pages/facepanels/keypad.dart';
import 'package:free_rfr/pages/facepanels/additional_keys.dart';
import 'package:free_rfr/pages/facepanels/targets.dart';
import 'package:free_rfr/widgets/bottom_nav_label_style.dart';

class FacePanel extends StatefulWidget {
  final OSC osc;
  const FacePanel({required this.osc, super.key});

  @override
  State<FacePanel> createState() => _FacePanelState();
}

class _FacePanelState extends State<FacePanel> {
  int index = 1;
  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      Target(
        osc: widget.osc,
      ),
      Keypad(
        osc: widget.osc,
      ),
      AdditionalKeys(
        osc: widget.osc,
      )
    ];
    final labelStyle = bottomNavLabelStyle(context);

    return Scaffold(
      body: pages.isEmpty ? const CircularProgressIndicator() : pages[index],
      bottomNavigationBar: BottomNavigationBar(
        selectedLabelStyle: labelStyle,
        unselectedLabelStyle: labelStyle,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.adjust),
              label: AppLocalizations.of(context)!.targets),
          BottomNavigationBarItem(
              icon: const Icon(Icons.keyboard),
              label: AppLocalizations.of(context)!.keypad),
          BottomNavigationBarItem(
              icon: const Icon(Icons.light_mode),
              label: AppLocalizations.of(context)!.additionalKeys),
        ],
        onTap: (index) => setState(() {
          this.index = index;
        }),
        unselectedItemColor:
            MediaQuery.of(context).platformBrightness == Brightness.dark
                ? Colors.white
                : Colors.black,
        selectedItemColor: Colors.yellow,
        currentIndex: index,
      ),
    );
  }
}
