// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Free RFR';

  @override
  String get commandLine => 'Command Line';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get shutDownEosConsole => 'Shut Down Eos Console';

  @override
  String get shutDownEosConsoleConfirm =>
      'Are you sure you want to shut down your Eos Console?';

  @override
  String get shutDownMultiConsole => 'Shut Down MultiConsole';

  @override
  String get facepanel => 'Facepanel';

  @override
  String get faders => 'Faders';

  @override
  String get channelCheck => 'Channel Check';

  @override
  String get controls => 'Controls';

  @override
  String get playback => 'Playback';

  @override
  String get directSelects => 'Direct Selects';

  @override
  String get keypad => 'Keypad';

  @override
  String get clearCommandLine => 'Clear Command Line';

  @override
  String get help => 'Help';

  @override
  String get addConnection => 'Add Connection';

  @override
  String get donate => 'Donate';

  @override
  String get paypal => 'Paypal';

  @override
  String get venmo => 'Venmo';

  @override
  String get configureOscSettings =>
      'Please Configure your Eos Console OSC Settings Like the image below:';

  @override
  String get consoleName => 'Console Name';

  @override
  String get consoleIp => 'Console IP';

  @override
  String get userId => 'User ID';

  @override
  String get noConnections => 'No Connections';

  @override
  String connectionSubtitle(String host, String userId) {
    return 'Host: $host\nUser ID: $userId';
  }

  @override
  String connectionHostUserId(String host, String userId) {
    return 'Host: $host\nUser ID: $userId';
  }

  @override
  String get unableToSaveConnections => 'Unable to save connections';

  @override
  String get donateMessage =>
      'Like What I do? Please consider making a donation!';

  @override
  String get add => 'Add';

  @override
  String get intensity => 'Intensity';

  @override
  String get panTilt => 'Pan/Tilt';

  @override
  String get focus => 'Focus';

  @override
  String get colorPicker => 'Color Picker';

  @override
  String get color => 'Color';

  @override
  String get image => 'Image';

  @override
  String get form => 'Form';

  @override
  String noControlsForChannel(String parameterType) {
    return 'No $parameterType Controls for this channel';
  }

  @override
  String cueList(String cueList) {
    return 'Cue List: $cueList';
  }

  @override
  String get previousCue => 'Previous Cue';

  @override
  String get currentCue => 'Current Cue';

  @override
  String get nextCue => 'Next Cue';

  @override
  String get stopBack => 'Stop/Back';

  @override
  String get go => 'Go';

  @override
  String get modifyCue => 'Modify Cue';

  @override
  String get newLabel => 'New Label';

  @override
  String get channels => 'Channels';

  @override
  String get groups => 'Groups';

  @override
  String get macros => 'Macros';

  @override
  String get presets => 'Presets';

  @override
  String get intensityPalettes => 'Intensity Palettes';

  @override
  String get focusPalettes => 'Focus Palettes';

  @override
  String get colorPalettes => 'Color Palettes';

  @override
  String get beamPalettes => 'Beam Palettes';

  @override
  String get curves => 'Curves';

  @override
  String get snapshots => 'Snapshots';

  @override
  String get effects => 'Effects';

  @override
  String get pixelMaps => 'Pixel Maps';

  @override
  String get scenes => 'Scenes';

  @override
  String get pageUp => 'Page Up';

  @override
  String get pageDown => 'Page Down';

  @override
  String page(int page) {
    return 'Page: $page';
  }

  @override
  String get editLabel => 'Edit Label';

  @override
  String get enterNewLabel => 'Enter new label';

  @override
  String get targets => 'Targets';

  @override
  String get additionalKeys => 'Additional Keys';

  @override
  String get loadingFaders => 'Loading Faders...';

  @override
  String fadersPage(int page) {
    return 'Faders (Page $page)';
  }

  @override
  String get goToCue => 'Go To Cue';

  @override
  String get address => 'Address';

  @override
  String get addr => 'Addr';

  @override
  String get last => 'Last';

  @override
  String get next => 'Next';

  @override
  String get thru => 'Thru';

  @override
  String get group => 'Group';

  @override
  String get out => 'Out';

  @override
  String get full => 'Full';

  @override
  String get at => 'At';

  @override
  String get clear => 'Clear';

  @override
  String get enter => 'Enter';

  @override
  String get part => 'Part';

  @override
  String get cue => 'Cue';

  @override
  String get record => 'Record';

  @override
  String get preset => 'Preset';

  @override
  String get sub => 'Sub';

  @override
  String get delay => 'Delay';

  @override
  String get delete => 'Delete';

  @override
  String get copyTo => 'Copy To';

  @override
  String get recallFrom => 'Recall From';

  @override
  String get update => 'Update';

  @override
  String get qOnlyTrack => 'Q-Only/Track';

  @override
  String get save => 'Save';

  @override
  String get mark => 'Mark';

  @override
  String get sneak => 'Sneak';

  @override
  String get remDim => 'Rem Dim';

  @override
  String get selectManual => 'Select Manual';

  @override
  String get selectLast => 'Select Last';

  @override
  String get selectActive => 'Select Active';

  @override
  String get home => 'Home';

  @override
  String get level => 'Level';

  @override
  String get time => 'Time';

  @override
  String get live => 'Live';

  @override
  String get blind => 'Blind';

  @override
  String get undo => 'Undo';

  @override
  String get check => 'Check';

  @override
  String intensityValue(String value) {
    return 'Intensity: $value';
  }

  @override
  String get noIntensityControlForChannel =>
      'No Intensity Control for this channel';

  @override
  String panValue(String value) {
    return 'Pan: $value';
  }

  @override
  String tiltValue(String value) {
    return 'Tilt: $value';
  }

  @override
  String get colorHome => 'Color Home';

  @override
  String get max => 'Max';

  @override
  String get min => 'Min';

  @override
  String get plusTen => '+10';

  @override
  String get plusOne => '+1';

  @override
  String get minusOne => '-1';

  @override
  String get minusTen => '-10';

  @override
  String get errorConnectingToEos => 'An error occured connecting to eos!';

  @override
  String errorOccurred(String msg) {
    return 'Error has occured: $msg';
  }

  @override
  String directSelectObject(String name, String number) {
    return '$name\n($number)';
  }

  @override
  String parameterValue(String name, String value) {
    return '$name [$value]';
  }
}
