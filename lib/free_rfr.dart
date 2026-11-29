import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:free_rfr/configurations/context.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:free_rfr/objects/osc_control.dart';
import 'package:free_rfr/pages/channel_check.dart';
import 'package:free_rfr/pages/controls.dart';
import 'package:free_rfr/pages/cues.dart';
import 'package:free_rfr/pages/direct_selects.dart';
import 'package:free_rfr/pages/facepanel.dart';
import 'package:free_rfr/pages/facepanels/faders.dart';
import 'package:free_rfr/pages/facepanels/keypad.dart';
import 'package:free_rfr/shortcuts.dart';
import 'package:free_rfr/widgets/bottom_nav_label_style.dart';
import 'package:free_rfr/widgets/responsive_font.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:provider/provider.dart';

class FreeRFR extends StatefulWidget {
  final OSC osc;
  final void Function(int) setCurrentConnection;
  const FreeRFR(
      {super.key, required this.osc, required this.setCurrentConnection});

  @override
  State<FreeRFR> createState() => _FreeRFRState();
}

class _FreeRFRState extends State<FreeRFR> {
  Map<String, dynamic> activeConnection = {};
  int index = 0;
  List<Widget> pages = [];
  late final FreeRFRContext rfrContext;
  bool _pageHotKeysRegistered = false;

  int currentConnectionIndex = -1;

  @override
  void initState() {
    super.initState();
    pages = [
      FacePanel(key: const Key('Facepanel'), osc: widget.osc),
      FaderControls(osc: widget.osc),
      ChannelCheck(osc: widget.osc),
      Controls(
        key: const Key('Controls'),
        osc: widget.osc,
      ),
      Cues(
        key: const Key('CueList'),
        osc: widget.osc,
      ),
      DirectSelects(osc: widget.osc),
    ];
    rfrContext = context.read<FreeRFRContext>();
    rfrContext.addListener(_handleContextChange);
    //if desktop os and popup is not open
    if (!(Platform.isAndroid || Platform.isIOS)) {
      registerHotKeys(widget.osc);
      setFreeRFRHotKeys();
    }
  }

  void _handleContextChange() {
    if (Platform.isAndroid || Platform.isIOS) return;
    if (rfrContext.hasHotKeyBeenUninitialized) {
      setFreeRFRHotKeys();
      rfrContext.hasHotKeyBeenUninitialized = false;
    }
  }

  void setFreeRFRHotKeys() {
    if (_pageHotKeysRegistered) return;
    _pageHotKeysRegistered = true;
    HotKey pageLeft =
        HotKey(key: LogicalKeyboardKey.home, scope: HotKeyScope.inapp);
    hotKeyManager.register(pageLeft, keyDownHandler: (key) {
      if (index > 0) {
        setState(() => index--);
      }
    });
    HotKey pageRight =
        HotKey(key: LogicalKeyboardKey.end, scope: HotKeyScope.inapp);
    hotKeyManager.register(pageRight, keyDownHandler: (key) {
      if (index + 1 < pages.length) {
        setState(() => index++);
      }
    });
  }

  @override
  void dispose() {
    rfrContext.removeListener(_handleContextChange);
    //if desktop os
    if (!(Platform.isAndroid || Platform.isIOS)) {
      hotKeyManager.unregisterAll();
    }
    _pageHotKeysRegistered = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctx = context.read<FreeRFRContext>();
    final l10n = AppLocalizations.of(context)!;
    final labelStyle = bottomNavLabelStyle(context);
    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        widget.setCurrentConnection(-1);
      },
      child: Scaffold(
        appBar: AppBar(
          title: TextButton(
            key: const Key('CommandLineButton'),
            onPressed: () {
              AlertDialog alert = AlertDialog(
                  title: Text(l10n.commandLine),
                  content: Text(ctx.commandLine),
                  actions: [
                    TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(l10n.ok)),

                    /// 4. Controls: a page with controls for selecting parameters, setting values,
                    ///    and setting cues.
                    /// 5. Playback: a page with controls for playing back cues.
                    ///
                    /// The command line is shown when the button in the app bar is pressed. The
                    /// command line shows the current command line of the Hog 4 console.
                  ]);
              showDialog(context: context, builder: (context) => alert);
            },
            child: AnimatedBuilder(
              animation: ctx,
              builder: (context, _) => Text(
                ctx.commandLine,
                textAlign: TextAlign.left,
                style: TextStyle(
                  color: ctx.commandLine.startsWith('BLIND')
                      ? Colors.blue
                      : Theme.of(context).primaryColor,
                  fontSize: responsiveFontSize(context, 15),
                ),
              ),
            ),
          ),
          actions: [
            clearCommandLine(context),
            shutdownMultiConsole(context),
            keypad(context),
          ],
        ),
        body: pages.isEmpty
            ? const CircularProgressIndicator()
            : IndexedStack(index: index, children: pages),
        bottomNavigationBar: BottomNavigationBar(
          items: [
            BottomNavigationBarItem(
                icon: const Icon(Icons.keyboard),
                label: l10n.facepanel,
                tooltip: l10n.facepanel),
            BottomNavigationBarItem(
                icon: const Icon(Symbols.instant_mix),
                label: l10n.faders,
                tooltip: l10n.faders),
            BottomNavigationBarItem(
                icon: const Icon(Icons.lightbulb),
                label: l10n.channelCheck,
                tooltip: l10n.channelCheck),
            BottomNavigationBarItem(
                icon: const Icon(Icons.settings),
                label: l10n.controls,
                tooltip: l10n.controls),
            BottomNavigationBarItem(
                icon: const Icon(Symbols.play_pause),
                label: l10n.playback,
                tooltip: l10n.playback),
            BottomNavigationBarItem(
                icon: const Icon(Symbols.grid_on),
                label: l10n.directSelects,
                tooltip: l10n.directSelects),
          ],
          selectedLabelStyle: labelStyle,
          unselectedLabelStyle: labelStyle,
          selectedItemColor: Colors.yellow,
          currentIndex: index,
          unselectedItemColor:
              MediaQuery.of(context).platformBrightness == Brightness.dark
                  ? Colors.white
                  : Colors.black,
          onTap: (i) => setState(() {
            index = i;
          }),
          showSelectedLabels: true,
          showUnselectedLabels: true,
        ),
      ),
    );
  }

  IconButton keypad(BuildContext context) {
    return IconButton(
      onPressed: () {
        keypadWindow(context, clearCommandLine(context));
        // Navigator.of(context).push(MaterialPageRoute(builder: (context) {
        //   return keypadWindow(context);
        // }));
      },
      icon: const Icon(Icons.dialpad_rounded),
      tooltip: AppLocalizations.of(context)!.keypad,
    );
  }

  IconButton clearCommandLine(BuildContext context) {
    final ctx = context.read<FreeRFRContext>();
    return IconButton(
      icon: const Icon(Icons.backspace),
      color: MediaQuery.of(context).platformBrightness == Brightness.dark
          ? Colors.white
          : Colors.black,
      onPressed: () {
        widget.osc.sendKey('clear_cmdline');
        ctx.commandLine = 'LIVE: ';
      },
      tooltip: AppLocalizations.of(context)!.clearCommandLine,
    );
  }

  IconButton shutdownMultiConsole(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      onPressed: () => showDialog(
          context: context,
          builder: (context) {
            final dialogL10n = AppLocalizations.of(context)!;
            return AlertDialog(
              title: Text(dialogL10n.shutDownEosConsole),
              content: Text(dialogL10n.shutDownEosConsoleConfirm),
              actions: [
                TextButton(
                    onPressed: (() {
                      Navigator.of(context).pop();
                    }),
                    child: Text(dialogL10n.cancel)),
                TextButton(
                    onPressed: () async {
                      await widget.osc.shutdownMultiConsole();
                      if (context.mounted) {
                        Navigator.of(context).pop();
                        Navigator.pop(context);
                        widget.setCurrentConnection(-1);
                      }
                    },
                    child: Text(dialogL10n.ok)),
              ],
            );
          }),
      icon: const Icon(Icons.power_settings_new),
      tooltip: l10n.shutDownMultiConsole,
    );
  }

  void keypadWindow(BuildContext context, IconButton clearCommandLine) {
    showGeneralDialog(
        context: context,
        pageBuilder: (context, anim1, anim2) {
          final ctx = context.read<FreeRFRContext>();
          return Scaffold(
            appBar: AppBar(
                automaticallyImplyLeading: false,
                title: TextButton(
                  key: const Key('CommandLineButton'),
                  onPressed: () {
                    AlertDialog alert = AlertDialog(
                      title: Text(AppLocalizations.of(context)!.commandLine),
                      content: Text(ctx.commandLine),
                      actions: [
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(AppLocalizations.of(context)!.ok)),
                      ],
                    );
                    showDialog(context: context, builder: (context) => alert);
                  },
                  child: AnimatedBuilder(
                    animation: ctx,
                    builder: (context, _) => Text(
                      ctx.commandLine,
                      textAlign: TextAlign.left,
                      style: TextStyle(
                        color: ctx.commandLine.startsWith('BLIND')
                            ? Colors.blue
                            : Theme.of(context).primaryColor,
                        fontSize: responsiveFontSize(context, 15),
                      ),
                    ),
                  ),
                ),
                actions: [
                  clearCommandLine,
                  IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close))
                ]),
            body: Keypad(
              osc: widget.osc,
              isKeypadWindow: true,
            ),
          );
        });
  }
}
