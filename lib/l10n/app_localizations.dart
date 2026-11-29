// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Free RFR'**
  String get appTitle;

  /// No description provided for @commandLine.
  ///
  /// In en, this message translates to:
  /// **'Command Line'**
  String get commandLine;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @shutDownEosConsole.
  ///
  /// In en, this message translates to:
  /// **'Shut Down Eos Console'**
  String get shutDownEosConsole;

  /// No description provided for @shutDownEosConsoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to shut down your Eos Console?'**
  String get shutDownEosConsoleConfirm;

  /// No description provided for @shutDownMultiConsole.
  ///
  /// In en, this message translates to:
  /// **'Shut Down MultiConsole'**
  String get shutDownMultiConsole;

  /// No description provided for @facepanel.
  ///
  /// In en, this message translates to:
  /// **'Facepanel'**
  String get facepanel;

  /// No description provided for @faders.
  ///
  /// In en, this message translates to:
  /// **'Faders'**
  String get faders;

  /// No description provided for @channelCheck.
  ///
  /// In en, this message translates to:
  /// **'Channel Check'**
  String get channelCheck;

  /// No description provided for @controls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get controls;

  /// No description provided for @playback.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get playback;

  /// No description provided for @directSelects.
  ///
  /// In en, this message translates to:
  /// **'Direct Selects'**
  String get directSelects;

  /// No description provided for @keypad.
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get keypad;

  /// No description provided for @clearCommandLine.
  ///
  /// In en, this message translates to:
  /// **'Clear Command Line'**
  String get clearCommandLine;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @addConnection.
  ///
  /// In en, this message translates to:
  /// **'Add Connection'**
  String get addConnection;

  /// No description provided for @donate.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get donate;

  /// No description provided for @paypal.
  ///
  /// In en, this message translates to:
  /// **'Paypal'**
  String get paypal;

  /// No description provided for @venmo.
  ///
  /// In en, this message translates to:
  /// **'Venmo'**
  String get venmo;

  /// No description provided for @configureOscSettings.
  ///
  /// In en, this message translates to:
  /// **'Please Configure your Eos Console OSC Settings Like the image below:'**
  String get configureOscSettings;

  /// No description provided for @consoleName.
  ///
  /// In en, this message translates to:
  /// **'Console Name'**
  String get consoleName;

  /// No description provided for @consoleIp.
  ///
  /// In en, this message translates to:
  /// **'Console IP'**
  String get consoleIp;

  /// No description provided for @userId.
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// No description provided for @noConnections.
  ///
  /// In en, this message translates to:
  /// **'No Connections'**
  String get noConnections;

  /// No description provided for @connectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Host: {host}\nUser ID: {userId}'**
  String connectionSubtitle(String host, String userId);

  /// No description provided for @connectionHostUserId.
  ///
  /// In en, this message translates to:
  /// **'Host: {host}\nUser ID: {userId}'**
  String connectionHostUserId(String host, String userId);

  /// No description provided for @unableToSaveConnections.
  ///
  /// In en, this message translates to:
  /// **'Unable to save connections'**
  String get unableToSaveConnections;

  /// No description provided for @donateMessage.
  ///
  /// In en, this message translates to:
  /// **'Like What I do? Please consider making a donation!'**
  String get donateMessage;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @intensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get intensity;

  /// No description provided for @panTilt.
  ///
  /// In en, this message translates to:
  /// **'Pan/Tilt'**
  String get panTilt;

  /// No description provided for @focus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get focus;

  /// No description provided for @colorPicker.
  ///
  /// In en, this message translates to:
  /// **'Color Picker'**
  String get colorPicker;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @form.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get form;

  /// No description provided for @noControlsForChannel.
  ///
  /// In en, this message translates to:
  /// **'No {parameterType} Controls for this channel'**
  String noControlsForChannel(String parameterType);

  /// No description provided for @cueList.
  ///
  /// In en, this message translates to:
  /// **'Cue List: {cueList}'**
  String cueList(String cueList);

  /// No description provided for @previousCue.
  ///
  /// In en, this message translates to:
  /// **'Previous Cue'**
  String get previousCue;

  /// No description provided for @currentCue.
  ///
  /// In en, this message translates to:
  /// **'Current Cue'**
  String get currentCue;

  /// No description provided for @nextCue.
  ///
  /// In en, this message translates to:
  /// **'Next Cue'**
  String get nextCue;

  /// No description provided for @stopBack.
  ///
  /// In en, this message translates to:
  /// **'Stop/Back'**
  String get stopBack;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @modifyCue.
  ///
  /// In en, this message translates to:
  /// **'Modify Cue'**
  String get modifyCue;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New Label'**
  String get newLabel;

  /// No description provided for @channels.
  ///
  /// In en, this message translates to:
  /// **'Channels'**
  String get channels;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @macros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get macros;

  /// No description provided for @presets.
  ///
  /// In en, this message translates to:
  /// **'Presets'**
  String get presets;

  /// No description provided for @intensityPalettes.
  ///
  /// In en, this message translates to:
  /// **'Intensity Palettes'**
  String get intensityPalettes;

  /// No description provided for @focusPalettes.
  ///
  /// In en, this message translates to:
  /// **'Focus Palettes'**
  String get focusPalettes;

  /// No description provided for @colorPalettes.
  ///
  /// In en, this message translates to:
  /// **'Color Palettes'**
  String get colorPalettes;

  /// No description provided for @beamPalettes.
  ///
  /// In en, this message translates to:
  /// **'Beam Palettes'**
  String get beamPalettes;

  /// No description provided for @curves.
  ///
  /// In en, this message translates to:
  /// **'Curves'**
  String get curves;

  /// No description provided for @snapshots.
  ///
  /// In en, this message translates to:
  /// **'Snapshots'**
  String get snapshots;

  /// No description provided for @effects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get effects;

  /// No description provided for @pixelMaps.
  ///
  /// In en, this message translates to:
  /// **'Pixel Maps'**
  String get pixelMaps;

  /// No description provided for @scenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get scenes;

  /// No description provided for @pageUp.
  ///
  /// In en, this message translates to:
  /// **'Page Up'**
  String get pageUp;

  /// No description provided for @pageDown.
  ///
  /// In en, this message translates to:
  /// **'Page Down'**
  String get pageDown;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page: {page}'**
  String page(int page);

  /// No description provided for @editLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit Label'**
  String get editLabel;

  /// No description provided for @enterNewLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter new label'**
  String get enterNewLabel;

  /// No description provided for @targets.
  ///
  /// In en, this message translates to:
  /// **'Targets'**
  String get targets;

  /// No description provided for @additionalKeys.
  ///
  /// In en, this message translates to:
  /// **'Additional Keys'**
  String get additionalKeys;

  /// No description provided for @loadingFaders.
  ///
  /// In en, this message translates to:
  /// **'Loading Faders...'**
  String get loadingFaders;

  /// No description provided for @fadersPage.
  ///
  /// In en, this message translates to:
  /// **'Faders (Page {page})'**
  String fadersPage(int page);

  /// No description provided for @goToCue.
  ///
  /// In en, this message translates to:
  /// **'Go To Cue'**
  String get goToCue;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @addr.
  ///
  /// In en, this message translates to:
  /// **'Addr'**
  String get addr;

  /// No description provided for @last.
  ///
  /// In en, this message translates to:
  /// **'Last'**
  String get last;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @thru.
  ///
  /// In en, this message translates to:
  /// **'Thru'**
  String get thru;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @out.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get out;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @at.
  ///
  /// In en, this message translates to:
  /// **'At'**
  String get at;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @enter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get enter;

  /// No description provided for @part.
  ///
  /// In en, this message translates to:
  /// **'Part'**
  String get part;

  /// No description provided for @cue.
  ///
  /// In en, this message translates to:
  /// **'Cue'**
  String get cue;

  /// No description provided for @record.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// No description provided for @preset.
  ///
  /// In en, this message translates to:
  /// **'Preset'**
  String get preset;

  /// No description provided for @sub.
  ///
  /// In en, this message translates to:
  /// **'Sub'**
  String get sub;

  /// No description provided for @delay.
  ///
  /// In en, this message translates to:
  /// **'Delay'**
  String get delay;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @copyTo.
  ///
  /// In en, this message translates to:
  /// **'Copy To'**
  String get copyTo;

  /// No description provided for @recallFrom.
  ///
  /// In en, this message translates to:
  /// **'Recall From'**
  String get recallFrom;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @qOnlyTrack.
  ///
  /// In en, this message translates to:
  /// **'Q-Only/Track'**
  String get qOnlyTrack;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @mark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mark;

  /// No description provided for @sneak.
  ///
  /// In en, this message translates to:
  /// **'Sneak'**
  String get sneak;

  /// No description provided for @remDim.
  ///
  /// In en, this message translates to:
  /// **'Rem Dim'**
  String get remDim;

  /// No description provided for @selectManual.
  ///
  /// In en, this message translates to:
  /// **'Select Manual'**
  String get selectManual;

  /// No description provided for @selectLast.
  ///
  /// In en, this message translates to:
  /// **'Select Last'**
  String get selectLast;

  /// No description provided for @selectActive.
  ///
  /// In en, this message translates to:
  /// **'Select Active'**
  String get selectActive;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @level.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get level;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @blind.
  ///
  /// In en, this message translates to:
  /// **'Blind'**
  String get blind;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @intensityValue.
  ///
  /// In en, this message translates to:
  /// **'Intensity: {value}'**
  String intensityValue(String value);

  /// No description provided for @noIntensityControlForChannel.
  ///
  /// In en, this message translates to:
  /// **'No Intensity Control for this channel'**
  String get noIntensityControlForChannel;

  /// No description provided for @panValue.
  ///
  /// In en, this message translates to:
  /// **'Pan: {value}'**
  String panValue(String value);

  /// No description provided for @tiltValue.
  ///
  /// In en, this message translates to:
  /// **'Tilt: {value}'**
  String tiltValue(String value);

  /// No description provided for @colorHome.
  ///
  /// In en, this message translates to:
  /// **'Color Home'**
  String get colorHome;

  /// No description provided for @max.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get max;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get min;

  /// No description provided for @plusTen.
  ///
  /// In en, this message translates to:
  /// **'+10'**
  String get plusTen;

  /// No description provided for @plusOne.
  ///
  /// In en, this message translates to:
  /// **'+1'**
  String get plusOne;

  /// No description provided for @minusOne.
  ///
  /// In en, this message translates to:
  /// **'-1'**
  String get minusOne;

  /// No description provided for @minusTen.
  ///
  /// In en, this message translates to:
  /// **'-10'**
  String get minusTen;

  /// No description provided for @errorConnectingToEos.
  ///
  /// In en, this message translates to:
  /// **'An error occured connecting to eos!'**
  String get errorConnectingToEos;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'Error has occured: {msg}'**
  String errorOccurred(String msg);

  /// No description provided for @directSelectObject.
  ///
  /// In en, this message translates to:
  /// **'{name}\n({number})'**
  String directSelectObject(String name, String number);

  /// No description provided for @parameterValue.
  ///
  /// In en, this message translates to:
  /// **'{name} [{value}]'**
  String parameterValue(String name, String value);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
