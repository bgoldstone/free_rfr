import 'package:material_ui/material_ui.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:free_rfr/configurations/context.dart';
import 'package:free_rfr/objects/osc_control.dart';
import 'package:free_rfr/pages/facepanels/controls/color.dart';
import 'package:free_rfr/pages/facepanels/controls/color_picker.dart';
import 'package:free_rfr/pages/facepanels/controls/pan_tilt.dart';
import 'package:free_rfr/widgets/bottom_nav_label_style.dart';
import 'package:provider/provider.dart';

import '../objects/parameters.dart';
import 'facepanels/controls/focus.dart';
import 'facepanels/controls/form.dart';
import 'facepanels/controls/image.dart';
import 'facepanels/controls/intensity.dart';
// import 'facepanels/controls/shutter.dart';

class Controls extends StatefulWidget {
  final OSC osc;
  const Controls({required this.osc, super.key});

  @override
  State<Controls> createState() => _ControlsState();
}

class _ControlsState extends State<Controls> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final ctx = context.watch<FreeRFRContext>();
    List<Widget> pages = [
      IntensityControl(
        osc: widget.osc,
      ),
      (ctx.currentChannel[ParameterType.pan] != null &&
              ctx.currentChannel[ParameterType.tilt] != null &&
              ctx.currentChannel[ParameterType.maxPan] != null &&
              ctx.currentChannel[ParameterType.maxTilt] != null &&
              ctx.currentChannel[ParameterType.minPan] != null &&
              ctx.currentChannel[ParameterType.minTilt] != null)
          ? PanTiltControl(
              osc: widget.osc,
            )
          : noParametersForThisChannel("Pan Tilt"),
      FocusControl(
        osc: widget.osc,
      ),
      getParameterForType(ctx.currentChannel, ParameterRole.color).isNotEmpty
          ? ColorPickerControl(widget.osc)
          : noParametersForThisChannel("Color Picker"),
      ColorControl(osc: widget.osc),
      // ShutterControl(
      //   osc: widget.osc,
      //   currentChannel: widget.getCurrentChannel(),
      // ),
      ImageControl(
        osc: widget.osc,
      ),
      FormControl(
        osc: widget.osc,
      )
    ];
    final labelStyle = bottomNavLabelStyle(context);
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedLabelStyle: labelStyle,
        unselectedLabelStyle: labelStyle,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.brightness_medium_rounded),
            label: AppLocalizations.of(context)!.intensity,
            tooltip: AppLocalizations.of(context)!.intensity,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.pan_tool),
            label: AppLocalizations.of(context)!.panTilt,
            tooltip: AppLocalizations.of(context)!.panTilt,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.center_focus_strong),
            label: AppLocalizations.of(context)!.focus,
            tooltip: AppLocalizations.of(context)!.focus,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.colorize),
            label: AppLocalizations.of(context)!.colorPicker,
            tooltip: AppLocalizations.of(context)!.colorPicker,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.palette),
            label: AppLocalizations.of(context)!.color,
            tooltip: AppLocalizations.of(context)!.color,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.image),
            label: AppLocalizations.of(context)!.image,
            tooltip: AppLocalizations.of(context)!.image,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.crop_free),
            label: AppLocalizations.of(context)!.form,
            tooltip: AppLocalizations.of(context)!.form,
          ),
        ],
        currentIndex: index,
        onTap: (index) => setState(() {
          this.index = index;
        }),
        selectedItemColor: Colors.yellow,
        unselectedItemColor:
            MediaQuery.of(context).platformBrightness == Brightness.dark
                ? Colors.white
                : Colors.black,
      ),
      body: pages[index],
    );
  }

  @override
  void initState() {
    super.initState();
  }
}

Widget noParametersForThisChannel(String parameterTypes) {
  return Center(
    child: Text(
      "No $parameterTypes Controls for this channel",
      textAlign: TextAlign.center,
    ),
  );
}
