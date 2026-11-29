import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:free_rfr/configurations/scroll_behavior.dart';
import 'package:free_rfr/free_rfr.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:free_rfr/objects/osc_control.dart';
import 'package:free_rfr/pages/connections.dart';
import 'package:free_rfr/widgets/error_dialog.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:provider/provider.dart';

import 'configurations/context.dart';

const Color primaryColor = Color.fromARGB(255, 255, 196, 0);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //if desktop os
  if (!(Platform.isAndroid || Platform.isIOS)) {
    await hotKeyManager.unregisterAll();
  }
  runApp(ChangeNotifierProvider(
    create: (context) => FreeRFRContext(),
    child: ScreenUtilInit(builder: (context, child) => const MyApp()),
  ));
}

class MyApp extends StatefulWidget {
  final int tcpPort = 3032;
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  OSC? _oscCache;
  Socket? _socketCache;
  Future<OSC>? _oscFuture;
  String? _activeConnectionKey;
  bool isOSCInitialized = false;
  Map<String, dynamic> activeConnection = {};
  int currentConnectionIndex = -1;

  String connectionKey(Map<String, dynamic> connection) {
    return '${connection['ip']}::${connection['userId']}';
  }

  Future<void> closeConnection() async {
    final osc = _oscCache;
    final socket = _socketCache;
    _oscCache = null;
    _socketCache = null;
    _oscFuture = null;
    _activeConnectionKey = null;
    isOSCInitialized = false;
    if (osc != null) {
      await osc.close();
      return;
    }
    if (socket != null) {
      try {
        await socket.flush();
        await socket.close();
      } catch (_) {}
    }
  }

  Future<void> setActiveConnection(
      Map<String, dynamic> connection, int index, FreeRFRContext ctx) async {
    final key = connectionKey(connection);
    if (key != _activeConnectionKey) {
      await closeConnection();
    }
    debugPrint(connection.toString());

    setState(() {
      debugPrint('Initilizing OSC...');
      activeConnection = connection;
      currentConnectionIndex = index;
      isOSCInitialized = true;
      _activeConnectionKey = key;
      _oscFuture = getOSC(ctx);
    });
  }

  Future<OSC> getOSC(FreeRFRContext ctx) async {
    if (_oscCache != null) return _oscCache!;
    if (_socketCache == null) {
      InternetAddress address = await InternetAddress.lookup(
              activeConnection['ip'],
              type: InternetAddressType.IPv4)
          .then((value) => value.first);
      _socketCache = await Socket.connect(address, widget.tcpPort);
    }

    _oscCache = OSC(
        ctx,
        int.tryParse(activeConnection['userId'].toString()) ?? 0,
        _socketCache!);
    return _oscCache!;
  }

  void setCurrentConnection(int index) {
    if (index == -1) {
      activeConnection = {};
      unawaited(closeConnection());
    }
    setState(() {
      currentConnectionIndex = index;
    });
  }

  @override
  void dispose() {
    unawaited(closeConnection());
    super.dispose();
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scrollBehavior: FreeRFRScrollBehavior(),
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeResolutionCallback: (locale, supportedLocales) {
        for (final supportedLocale in supportedLocales) {
          if (supportedLocale.languageCode == locale?.languageCode) {
            return supportedLocale;
          }
        }
        return const Locale('en');
      },
      theme: ThemeData(
        primaryColor: primaryColor,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.yellow,
        primaryColor: primaryColor,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      routes: {
        '/': (context) {
          return Connections(
            setActiveConnection,
            currentConnectionIndex: currentConnectionIndex,
          );
        },
        '/home': (context) {
          return FutureBuilder<OSC>(
              future: _oscFuture,
              builder: (ctx, snapshot) {
                if (snapshot.hasData) {
                  return FreeRFR(
                      osc: snapshot.data!,
                      setCurrentConnection: setCurrentConnection);
                } else if (snapshot.hasError) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setCurrentConnection(-1);
                  });
                  return errorDialog(snapshot.error.toString(), context);
                } else {
                  return const Center(child: CircularProgressIndicator());
                }
              });
        }
      },
      initialRoute: '/',
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Shortcuts(
          shortcuts: {
            LogicalKeySet(LogicalKeyboardKey.arrowUp): const DoNothingIntent(),
            LogicalKeySet(LogicalKeyboardKey.arrowDown):
                const DoNothingIntent(),
            LogicalKeySet(LogicalKeyboardKey.arrowLeft):
                const DoNothingIntent(),
            LogicalKeySet(LogicalKeyboardKey.arrowRight):
                const DoNothingIntent(),
            LogicalKeySet(LogicalKeyboardKey.tab): const DoNothingIntent(),
            LogicalKeySet(LogicalKeyboardKey.tab, LogicalKeyboardKey.shift):
                const DoNothingIntent(),
          },
          child: Actions(
            actions: {
              DoNothingIntent: CallbackAction<DoNothingIntent>(
                onInvoke: (intent) => null, // Swallow it
              ),
            },
            child: child!,
          ),
        );
      },
    );
  }
}
