import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:free_rfr/configurations/context.dart';
import 'package:free_rfr/l10n/app_localizations.dart';
import 'package:free_rfr/widgets/responsive_font.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class Connections extends StatefulWidget {
  final Future<void> Function(
          Map<String, dynamic> activeConnection, int index, FreeRFRContext ctx)
      setActiveConnection;
  final int currentConnectionIndex;
  const Connections(this.setActiveConnection,
      {super.key, required this.currentConnectionIndex});

  @override
  State<Connections> createState() => _ConnectionsState();
}

class _ConnectionsState extends State<Connections> {
  Map<String, dynamic> config = {"connections": []};

  final String configFile = 'free_rfr.json';
  Directory directory = Directory('');
  TextEditingController userIdController = TextEditingController();
  late final Future<void> configLoaded;

  @override
  void initState() {
    super.initState();
    userIdController.text = '0';
    configLoaded = loadConfig();
  }

  Future<void> loadConfig() async {
    directory = await getApplicationDocumentsDirectory();
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    final file = File('${directory.path}/$configFile');
    if (!file.existsSync()) {
      writeConfig();
      return;
    }
    try {
      final decoded = jsonDecode(file.readAsStringSync(encoding: utf8));
      if (decoded is Map<String, dynamic> && decoded['connections'] is List) {
        if (!mounted) return;
        setState(() {
          config = decoded;
        });
        return;
      }
    } catch (_) {}
    writeConfig();
  }

  bool writeConfig() {
    try {
      final file = File('${directory.path}/$configFile');
      file.writeAsStringSync(jsonEncode(config), encoding: utf8);
      return true;
    } catch (error) {
      debugPrint('Failed to write config: $error');
      return false;
    }
  }

  bool saveConnections() => writeConfig();

  void showConfigWriteError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(AppLocalizations.of(context)!.unableToSaveConnections)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          donateButton(context),
          IconButton(
            icon: const Icon(Icons.help),
            onPressed: showHelpDialog,
            tooltip: l10n.help,
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(context: context, builder: createConnection);
        },
        tooltip: l10n.addConnection,
        backgroundColor: Colors.black,
        child: Icon(
          Icons.add,
          color: Theme.of(context).primaryColor,
          size: 30,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: connectionsList(context.read<FreeRFRContext>()),
          )
        ],
      ),
    );
  }

  void showHelpDialog() async {
    Image helpImage = Image.asset('assets/osc_config.png');
    AlertDialog helpDialog = AlertDialog(
      title: Text(AppLocalizations.of(context)!.help),
      content: Column(children: [
        const Text(
            "Please Configure your Eos Console OSC Settings Like the image below:"),
        FittedBox(
          fit: BoxFit.contain,
          child: helpImage,
        )
      ]),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(AppLocalizations.of(context)!.ok),
        ),
      ],
    );
    showDialog(context: context, builder: (context) => helpDialog);
  }

  FutureBuilder connectionsList(FreeRFRContext ctx) {
    var currentConnection = widget.currentConnectionIndex;
    return FutureBuilder<void>(
        future: configLoaded,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          final connections = config['connections'] as List<dynamic>;
          if (connections.isNotEmpty) {
            return ListView.builder(
                itemCount: connections.length,
                itemBuilder: (context, index) {
                  return Dismissible(
                    key: Key('Connection $index'),
                    child: Card(
                      child: ListTile(
                        title: Text(connections[index]['name']),
                        subtitle: Text(AppLocalizations.of(context)!
                            .connectionSubtitle(
                                connections[index]['ip'].toString(),
                                connections[index]['userId'].toString())),
                        onTap: () async {
                          if (currentConnection != index) {
                            currentConnection = index;
                          } else {
                            currentConnection = -1;
                          }
                          await widget.setActiveConnection(
                              connections[index], currentConnection, ctx);
                          if (!context.mounted) return;
                          Navigator.of(context).pushNamed('/home');
                        },
                        tileColor: index == currentConnection
                            ? Colors.blueGrey
                            : Colors.grey,
                      ),
                    ),
                    onDismissed: (direction) {
                      setState(() {
                        config['connections'].removeAt(index);
                      });
                      if (!saveConnections()) showConfigWriteError();
                    },
                  );
                });
          } else {
            return Center(
                child: Text(AppLocalizations.of(context)!.noConnections));
          }
        });
  }

  AlertDialog createConnection(BuildContext context) {
    String consoleName = '';
    String consoleIP = '';
    int userId = 0;

    return AlertDialog(
      title: Text(AppLocalizations.of(context)!.addConnection),
      content: Column(
        children: [
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Console Name',
              ),
              onChanged: (value) {
                consoleName = value;
              },
            ),
          ),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Console IP',
              ),
              onChanged: (value) {
                consoleIP = value;
              },
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          Expanded(
            child: TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'User ID',
              ),
              controller: userIdController,
              onChanged: (value) {
                try {
                  userId = int.parse(value).abs();
                  userIdController.text = userId.toString();
                } catch (e) {
                  userId = 0;
                }
                userIdController.text = userId.toString();
              },
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(AppLocalizations.of(context)!.cancel),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            setState(() {
              config['connections'].add(
                  {'name': consoleName, 'ip': consoleIP, 'userId': userId});
            });
            if (!saveConnections()) showConfigWriteError();
          },
          child: Text(AppLocalizations.of(context)!.add),
        )
      ],
    );
  }
}

IconButton donateButton(BuildContext context) {
  return IconButton(
    onPressed: () {
      showDialog(
          context: context,
          builder: (context) => AlertDialog(
                title: Text(AppLocalizations.of(context)!.donate),
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      "Like What I do? Please consider making a donation!",
                      style: TextStyle(
                        fontSize: responsiveFontSize(context, 15),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                        icon: const FaIcon(FontAwesomeIcons.paypal),
                        onPressed: () => launchUrl(
                            Uri.parse("https://paypal.me/BenjaminGoldstone")),
                        tooltip: AppLocalizations.of(context)!.paypal,
                        iconSize: 100,
                        color: Colors.blue[900]),
                    IconButton(
                      icon: const FaIcon(FontAwesomeIcons.vimeo),
                      onPressed: () => launchUrl(
                          Uri.parse("https://www.venmo.com/bgoldstone")),
                      tooltip: AppLocalizations.of(context)!.venmo,
                      iconSize: 100,
                      color: Colors.blue,
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                      child: Text(AppLocalizations.of(context)!.ok),
                      onPressed: () => Navigator.of(context).pop())
                ],
              ));
    },
    icon: const Icon(Icons.monetization_on),
    tooltip: AppLocalizations.of(context)!.donate,
  );
}
