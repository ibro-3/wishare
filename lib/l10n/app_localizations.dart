import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// 404 page title
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// 404 page recovery action
  ///
  /// In en, this message translates to:
  /// **'Go to Send'**
  String get goToSend;

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Wishare'**
  String get appTitle;

  /// Send navigation destination
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get navSend;

  /// Receive navigation destination
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get navReceive;

  /// History navigation destination
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// Settings page and app-bar title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// App-bar settings button tooltip
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// Settings tooltip when an update is available
  ///
  /// In en, this message translates to:
  /// **'Settings, update available'**
  String get settingsUpdateTooltip;

  /// Pairing action label
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pair;

  /// Generic done/confirmation button
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Generic cancel button
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Generic save button
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Decline an incoming request
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// Approve an incoming request
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// Accept an incoming transfer
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// Retry a failed operation
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Dismiss an update prompt
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// Change a setting value
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// Open the saved transfer folder
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get openFolder;

  /// Open the received file
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get openFile;

  /// Loading indicator semantics label
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// Label of the fingerprint input field
  ///
  /// In en, this message translates to:
  /// **'Certificate fingerprint'**
  String get certificateFingerprintLabel;

  /// Abbreviated fingerprint shown in dialogs
  ///
  /// In en, this message translates to:
  /// **'Certificate {fingerprint}'**
  String certificateFingerprintShort(String fingerprint);

  /// Network failure message
  ///
  /// In en, this message translates to:
  /// **'Network error: {error}'**
  String networkError(Object error);

  /// Title of the pairing approval dialog
  ///
  /// In en, this message translates to:
  /// **'Pairing request'**
  String get pairRequestTitle;

  /// Body of the pairing approval dialog
  ///
  /// In en, this message translates to:
  /// **'{name} wants to pair with this device.'**
  String pairRequestMessage(String name);

  /// Warning when the fingerprint is not TLS-observed
  ///
  /// In en, this message translates to:
  /// **'This fingerprint was supplied by the other device, not observed from its TLS certificate. Confirm it out of band before approving.'**
  String get pairRequestUnverified;

  /// Instruction in the pairing approval dialog
  ///
  /// In en, this message translates to:
  /// **'Only approve if this matches the certificate fingerprint in the sender’s Settings.'**
  String get pairRequestInstruction;

  /// Completion dialog title
  ///
  /// In en, this message translates to:
  /// **'Transfer complete'**
  String get transferCompleteTitle;

  /// Completion dialog body
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} sent to {peer}.'**
  String transferCompleteMessage(num count, String peer);

  /// Settings section heading
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sectionThisDevice;

  /// Settings section heading
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get sectionUpdates;

  /// Settings section heading
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get sectionAppearance;

  /// Settings section heading
  ///
  /// In en, this message translates to:
  /// **'Sharing'**
  String get sectionSharing;

  /// Settings section heading
  ///
  /// In en, this message translates to:
  /// **'Connection help'**
  String get sectionConnectionHelp;

  /// Settings section heading
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get sectionKeyboardShortcuts;

  /// Intro text in the keyboard shortcuts card
  ///
  /// In en, this message translates to:
  /// **'Use these shortcuts to move between sections:'**
  String get shortcutsIntro;

  /// Actionable guidance in the empty device list
  ///
  /// In en, this message translates to:
  /// **'Both devices must be on the same Wi-Fi. If discovery is blocked, use Pair to scan a code or enter an address manually.'**
  String get noDevicesHint;

  /// Link to connection troubleshooting in Settings
  ///
  /// In en, this message translates to:
  /// **'Connection help'**
  String get openConnectionHelp;

  /// Placeholder for the settings search field
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get searchSettings;

  /// Shown when settings search has no matches
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get noSettingsFound;

  /// No description provided for @searchKeywordsThisDevice.
  ///
  /// In en, this message translates to:
  /// **'name, device, fingerprint, identity, rename'**
  String get searchKeywordsThisDevice;

  /// No description provided for @searchKeywordsUpdates.
  ///
  /// In en, this message translates to:
  /// **'update, version, download, release, github'**
  String get searchKeywordsUpdates;

  /// No description provided for @searchKeywordsAppearance.
  ///
  /// In en, this message translates to:
  /// **'theme, language, colour, color, contrast, haptics, dark, light'**
  String get searchKeywordsAppearance;

  /// No description provided for @searchKeywordsSharing.
  ///
  /// In en, this message translates to:
  /// **'folder, download, discovery, broadcast, notification, minimized'**
  String get searchKeywordsSharing;

  /// No description provided for @searchKeywordsConnectionHelp.
  ///
  /// In en, this message translates to:
  /// **'firewall, connection, help, wifi, network, port, troubleshooting'**
  String get searchKeywordsConnectionHelp;

  /// No description provided for @searchKeywordsKeyboardShortcuts.
  ///
  /// In en, this message translates to:
  /// **'keyboard, shortcut, ctrl, keys, meta'**
  String get searchKeywordsKeyboardShortcuts;

  /// Setting title for subtle vibration feedback
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get haptics;

  /// Subtitle for haptic feedback setting
  ///
  /// In en, this message translates to:
  /// **'Subtle feedback on actions and transfers'**
  String get hapticsSubtitle;

  /// Send phase while retrying a dropped connection
  ///
  /// In en, this message translates to:
  /// **'Connection lost — reconnecting…'**
  String get reconnecting;

  /// Send phase when continuing an interrupted transfer
  ///
  /// In en, this message translates to:
  /// **'Resuming from the last received byte'**
  String get resuming;

  /// Button to retry a failed transfer from its last offset
  ///
  /// In en, this message translates to:
  /// **'Retry transfer'**
  String get retryTransfer;

  /// Send-screen action to share selected files with a browser on the LAN
  ///
  /// In en, this message translates to:
  /// **'Share via browser'**
  String get shareViaBrowser;

  /// Title of the browser share dialog
  ///
  /// In en, this message translates to:
  /// **'Open this link on the other device'**
  String get browserShareTitle;

  /// Instructions in the browser share dialog
  ///
  /// In en, this message translates to:
  /// **'Both devices must be on the same Wi-Fi. Your browser may warn about the self-signed certificate — compare the fingerprint shown on the receiving device before continuing.'**
  String get browserShareHint;

  /// Expiry note in the browser share dialog
  ///
  /// In en, this message translates to:
  /// **'This link expires in 30 minutes.'**
  String get browserShareExpiry;

  /// Button to copy the share URL
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// Snackbar after copying the share URL
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard'**
  String get linkCopied;

  /// A shortcut row: destination label and its key combination
  ///
  /// In en, this message translates to:
  /// **'{label} — {keys}'**
  String shortcutRow(String label, String keys);

  /// Editable device name setting
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get deviceNameTitle;

  /// Text field label in the edit-name dialog
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get deviceNameLabel;

  /// Update card title
  ///
  /// In en, this message translates to:
  /// **'Software update'**
  String get softwareUpdate;

  /// Update status while checking
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get updateChecking;

  /// Update status when a release is available
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available{time}'**
  String updateAvailableShort(String version, String time);

  /// Update status when up to date
  ///
  /// In en, this message translates to:
  /// **'Up to date · Wishare {version}{time}'**
  String updateUpToDate(String version, String time);

  /// Update status when the check failed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check · {error}'**
  String updateCheckError(String error);

  /// Update status before any check
  ///
  /// In en, this message translates to:
  /// **'Wishare {version}'**
  String updateIdle(String version);

  /// Title of the Android download notification
  ///
  /// In en, this message translates to:
  /// **'Wishare {version}'**
  String downloadTitle(String version);

  /// Snackbar after enqueueing an APK download
  ///
  /// In en, this message translates to:
  /// **'Downloading {version} · see your Downloads'**
  String downloadStarted(String version);

  /// Snackbar when a download could not be queued
  ///
  /// In en, this message translates to:
  /// **'Couldn’t start the download'**
  String get downloadStartFailed;

  /// Snackbar when the release URL is invalid
  ///
  /// In en, this message translates to:
  /// **'Download link is unavailable'**
  String get downloadLinkUnavailable;

  /// Snackbar when the browser could not be launched
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the download page'**
  String get downloadOpenFailed;

  /// Update prompt title
  ///
  /// In en, this message translates to:
  /// **'Update available · {version}'**
  String updateDialogTitle(String version);

  /// Text used when release notes are empty
  ///
  /// In en, this message translates to:
  /// **'A new version of Wishare is ready to download.'**
  String get releaseNotesFallback;

  /// Snackbar after a manual up-to-date check
  ///
  /// In en, this message translates to:
  /// **'You’re on the latest version'**
  String get latestVersion;

  /// Snackbar after a failed manual update check
  ///
  /// In en, this message translates to:
  /// **'Couldn’t check for updates'**
  String get checkFailed;

  /// Manual update check button
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get checkNow;

  /// Setting title for the passive update check
  ///
  /// In en, this message translates to:
  /// **'Check on startup'**
  String get checkOnStartup;

  /// Subtitle for the passive update check setting
  ///
  /// In en, this message translates to:
  /// **'Contacts GitHub for new releases'**
  String get contactsGithub;

  /// Appearance setting heading
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Theme mode following the system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme mode
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Dark theme mode
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Setting title for dynamic colour
  ///
  /// In en, this message translates to:
  /// **'Dynamic colour'**
  String get dynamicColor;

  /// Subtitle for dynamic colour
  ///
  /// In en, this message translates to:
  /// **'Use colours from the system theme'**
  String get dynamicColorSubtitle;

  /// Appearance setting heading
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get contrast;

  /// Standard contrast level
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get contrastStandard;

  /// Medium contrast level
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get contrastMedium;

  /// High contrast level
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get contrastHigh;

  /// App language setting
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Follow the system locale
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// Folder where incoming files are saved
  ///
  /// In en, this message translates to:
  /// **'Download folder'**
  String get downloadFolder;

  /// Placeholder for an unset path
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// Setting title for nearby device discovery
  ///
  /// In en, this message translates to:
  /// **'Device discovery'**
  String get deviceDiscovery;

  /// Subtitle for device discovery
  ///
  /// In en, this message translates to:
  /// **'Find and show nearby devices'**
  String get deviceDiscoverySubtitle;

  /// Setting title for broadcasting this device
  ///
  /// In en, this message translates to:
  /// **'Broadcast presence'**
  String get broadcastPresence;

  /// Subtitle for broadcasting presence
  ///
  /// In en, this message translates to:
  /// **'Let other devices find this one'**
  String get broadcastPresenceSubtitle;

  /// No description provided for @autoAccept.
  ///
  /// In en, this message translates to:
  /// **'Auto-accept from paired devices'**
  String get autoAccept;

  /// No description provided for @autoAcceptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Skip the approval prompt for devices you already paired'**
  String get autoAcceptSubtitle;

  /// Setting title for notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Setting title for desktop startup behaviour
  ///
  /// In en, this message translates to:
  /// **'Start minimized (desktop)'**
  String get startMinimized;

  /// Disclosure tile title
  ///
  /// In en, this message translates to:
  /// **'If devices cannot see each other'**
  String get connectionHelpTitle;

  /// Windows firewall guidance
  ///
  /// In en, this message translates to:
  /// **'Allow Wishare through Windows Defender Firewall on private networks. Inbound TCP 45821 and UDP 45821/5353 must be permitted. Both devices must be on the same network.'**
  String get connectionAdviceWindows;

  /// Linux firewall guidance
  ///
  /// In en, this message translates to:
  /// **'Allow UDP 45821 and 5353 and TCP 45821 in your firewall (for example: sudo ufw allow 45821/udp). If multicast is filtered, use the QR code or enter the other device’s IP address manually.'**
  String get connectionAdviceLinux;

  /// Android network guidance
  ///
  /// In en, this message translates to:
  /// **'Keep both devices on the same Wi-Fi network and disable mobile data during setup. If discovery is filtered, scan the pairing code or enter the other device’s IP address manually.'**
  String get connectionAdviceMobile;

  /// Version line at the bottom of Settings
  ///
  /// In en, this message translates to:
  /// **'Wishare {version} · local network only'**
  String appVersionFooter(String version);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Send screen heading
  ///
  /// In en, this message translates to:
  /// **'Files and folders'**
  String get filesAndFolders;

  /// Button for picking files
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// Button for picking a folder
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get folder;

  /// Total size of the selected files
  ///
  /// In en, this message translates to:
  /// **'Total: {size}'**
  String totalSize(String size);

  /// Send progress semantics label
  ///
  /// In en, this message translates to:
  /// **'Sending progress'**
  String get sendingProgress;

  /// Hint shown after selecting files
  ///
  /// In en, this message translates to:
  /// **'Tap a device below to send these items'**
  String get tapDeviceHint;

  /// Send screen device list heading
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get sendTo;

  /// Tooltip for the rescan button
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get scanAgain;

  /// Visible status while rescanning
  ///
  /// In en, this message translates to:
  /// **'Scanning nearby devices…'**
  String get scanningDevices;

  /// Semantics label while rescanning
  ///
  /// In en, this message translates to:
  /// **'Scanning nearby devices'**
  String get scanningDevicesSemantics;

  /// Time of the last discovery scan
  ///
  /// In en, this message translates to:
  /// **'Last scan: {time}'**
  String lastScan(String time);

  /// Error shown when a rescan fails
  ///
  /// In en, this message translates to:
  /// **'Scan failed: {error}'**
  String scanFailed(Object error);

  /// Discovery error card
  ///
  /// In en, this message translates to:
  /// **'Discovery: {error}'**
  String discoveryError(String error);

  /// Semantics label for the empty device list
  ///
  /// In en, this message translates to:
  /// **'No devices found. Use the Pair button to add one.'**
  String get noDevicesSemantics;

  /// Visible text for the empty device list
  ///
  /// In en, this message translates to:
  /// **'No devices found yet. Use the Pair button to add one.'**
  String get noDevices;

  /// Overlay shown while dragging files
  ///
  /// In en, this message translates to:
  /// **'Drop files or folders to send'**
  String get dropOverlay;

  /// Semantics label for the drop area
  ///
  /// In en, this message translates to:
  /// **'Drop files or folders here'**
  String get dropZoneSemantics;

  /// Visible text in the drop area
  ///
  /// In en, this message translates to:
  /// **'Drag files or folders here'**
  String get dropZoneText;

  /// Semantics label for error banners
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorSemantics;

  /// Error after dropping unreadable items
  ///
  /// In en, this message translates to:
  /// **'Could not read dropped items: {error}'**
  String dropReadError(Object error);

  /// Error after picking an unreadable folder
  ///
  /// In en, this message translates to:
  /// **'Could not read folder: {error}'**
  String folderReadError(Object error);

  /// Device row semantics for a paired peer
  ///
  /// In en, this message translates to:
  /// **'paired device'**
  String get pairedDevice;

  /// Device row semantics for an unpaired peer
  ///
  /// In en, this message translates to:
  /// **'nearby device'**
  String get nearbyDevice;

  /// Device row semantics with its endpoint
  ///
  /// In en, this message translates to:
  /// **'Address {address}'**
  String deviceAddress(String address);

  /// Error when sending with no selection
  ///
  /// In en, this message translates to:
  /// **'Choose files or a folder first, then tap a device.'**
  String get chooseFilesFirst;

  /// Snackbar after cancelling a pair request
  ///
  /// In en, this message translates to:
  /// **'Pairing request cancelled'**
  String get pairingCancelled;

  /// Snackbar when a peer has no usable fingerprint
  ///
  /// In en, this message translates to:
  /// **'No verified fingerprint for this device. Use Pair → scan code or enter its details manually.'**
  String get noVerifiedFingerprint;

  /// Snackbar after successful pairing
  ///
  /// In en, this message translates to:
  /// **'Paired with {name}'**
  String pairedWith(String name);

  /// Snackbar after a failed pairing attempt
  ///
  /// In en, this message translates to:
  /// **'Could not pair: {error}'**
  String couldNotPair(Object error);

  /// Send phase while connecting
  ///
  /// In en, this message translates to:
  /// **'Connecting'**
  String get phaseConnecting;

  /// Send phase while waiting for acceptance
  ///
  /// In en, this message translates to:
  /// **'Waiting for the receiver'**
  String get phaseWaitingReceiver;

  /// Send phase while streaming data
  ///
  /// In en, this message translates to:
  /// **'Transferring'**
  String get phaseTransferring;

  /// No description provided for @phasePaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get phasePaused;

  /// No description provided for @pauseTransfer.
  ///
  /// In en, this message translates to:
  /// **'Pause transfer'**
  String get pauseTransfer;

  /// No description provided for @resumeTransfer.
  ///
  /// In en, this message translates to:
  /// **'Resume transfer'**
  String get resumeTransfer;

  /// Receive phase while streaming data
  ///
  /// In en, this message translates to:
  /// **'Receiving'**
  String get phaseReceiving;

  /// Error banner after a failed transfer
  ///
  /// In en, this message translates to:
  /// **'Transfer failed: {message}'**
  String transferFailed(String message);

  /// Failure reason when the receiver declines
  ///
  /// In en, this message translates to:
  /// **'The receiver declined the transfer'**
  String get receiverDeclined;

  /// Failure reason when the receiver cancels
  ///
  /// In en, this message translates to:
  /// **'The receiver cancelled the transfer'**
  String get receiverCancelled;

  /// Clear the selected files
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// Tooltip for removing one selected file
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeItem(String name);

  /// Overflow count for long lists
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String moreItems(num count);

  /// Receive screen empty state title
  ///
  /// In en, this message translates to:
  /// **'Nothing to receive yet'**
  String get nothingToReceive;

  /// Receive screen empty state body
  ///
  /// In en, this message translates to:
  /// **'Incoming transfers from paired devices will appear here. You decide whether to accept each one.'**
  String get receiveEmptyMessage;

  /// Receive empty-state action
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get pairADevice;

  /// Heading for pending offers
  ///
  /// In en, this message translates to:
  /// **'Waiting for your approval'**
  String get waitingApproval;

  /// Pending offer sender
  ///
  /// In en, this message translates to:
  /// **'From {peer}'**
  String fromPeer(String peer);

  /// Heading for active incoming transfers
  ///
  /// In en, this message translates to:
  /// **'Receiving now'**
  String get receivingNow;

  /// Cancel an active transfer
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer'**
  String get cancelTransfer;

  /// Receive progress semantics label
  ///
  /// In en, this message translates to:
  /// **'Receiving from {peer}'**
  String receivingProgress(String peer);

  /// Generic progress semantics label
  ///
  /// In en, this message translates to:
  /// **'Transfer progress'**
  String get transferProgress;

  /// Transferred bytes out of the total
  ///
  /// In en, this message translates to:
  /// **'{transferred} of {total}'**
  String progressBytes(String transferred, String total);

  /// Prefix for the estimated time remaining
  ///
  /// In en, this message translates to:
  /// **'ETA'**
  String get etaPrefix;

  /// Seconds unit in an ETA
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get etaSecondsUnit;

  /// Minutes unit in an ETA
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get etaMinutesUnit;

  /// Hours unit in an ETA
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get etaHoursUnit;

  /// History filter showing all transfers
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// History filter for outgoing transfers
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get filterSent;

  /// History filter for incoming transfers
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get filterReceived;

  /// Two-pane History placeholder
  ///
  /// In en, this message translates to:
  /// **'Select a transfer to see its details'**
  String get selectTransfer;

  /// No description provided for @searchHistory.
  ///
  /// In en, this message translates to:
  /// **'Search history'**
  String get searchHistory;

  /// No description provided for @noTransfersFound.
  ///
  /// In en, this message translates to:
  /// **'No matching transfers'**
  String get noTransfersFound;

  /// No description provided for @sortHistory.
  ///
  /// In en, this message translates to:
  /// **'Sort history'**
  String get sortHistory;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// No description provided for @sortLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest first'**
  String get sortLargest;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @resendFilesMissing.
  ///
  /// In en, this message translates to:
  /// **'Those files are no longer on this device'**
  String get resendFilesMissing;

  /// Empty History message
  ///
  /// In en, this message translates to:
  /// **'No transfers yet'**
  String get noTransfers;

  /// Empty History message for sent filter
  ///
  /// In en, this message translates to:
  /// **'No sent transfers yet'**
  String get noSentTransfers;

  /// Empty History message for received filter
  ///
  /// In en, this message translates to:
  /// **'No received transfers yet'**
  String get noReceivedTransfers;

  /// Completed transfer status chip
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// Failed transfer status chip
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get statusFailed;

  /// Cancelled or declined transfer status chip
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get statusStopped;

  /// In-progress transfer status chip
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// Semantics label for a status chip
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusSemantics(String status);

  /// History tile subtitle
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} · {size}'**
  String historyItemSummary(num count, String size);

  /// Cancel confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Cancel transfer?'**
  String get cancelTransferQuestion;

  /// Cancel confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'The transfer to {peer} will stop and any partially received files will be discarded.'**
  String cancelTransferBody(String peer);

  /// Dismiss the cancel confirmation
  ///
  /// In en, this message translates to:
  /// **'Keep going'**
  String get keepGoing;

  /// Snackbar after cancelling a transfer
  ///
  /// In en, this message translates to:
  /// **'Transfer cancelled'**
  String get transferCancelled;

  /// Transfer detail sheet title
  ///
  /// In en, this message translates to:
  /// **'Transfer details'**
  String get transferDetails;

  /// Snackbar when a file cannot be revealed
  ///
  /// In en, this message translates to:
  /// **'Could not open {path}'**
  String couldNotOpen(String path);

  /// Scanner page title
  ///
  /// In en, this message translates to:
  /// **'Scan pairing code'**
  String get scanTitle;

  /// Switch from manual entry to the camera
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get scanCodeTooltip;

  /// Switch from the camera to manual entry
  ///
  /// In en, this message translates to:
  /// **'Enter details manually'**
  String get enterDetailsManually;

  /// Open the QR generator page
  ///
  /// In en, this message translates to:
  /// **'Show my code'**
  String get showMyCode;

  /// Camera error state title
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get cameraUnavailable;

  /// Instruction below the camera preview
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the pairing code shown on the other device.'**
  String get scanInstruction;

  /// Manual pairing form heading
  ///
  /// In en, this message translates to:
  /// **'Enter pairing details'**
  String get enterPairingDetails;

  /// Manual form instruction when a camera is available
  ///
  /// In en, this message translates to:
  /// **'Read the PIN and fingerprint from the other device’s pairing screen.'**
  String get manualIntro;

  /// Manual form instruction on desktop
  ///
  /// In en, this message translates to:
  /// **'Camera scanning is unavailable on this platform. Ask the receiving device to show its pairing code, then enter its IP address, PIN and fingerprint below.'**
  String get noCameraIntro;

  /// Manual form field label
  ///
  /// In en, this message translates to:
  /// **'IP address'**
  String get ipAddress;

  /// Manual form field label
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port;

  /// Manual form field label
  ///
  /// In en, this message translates to:
  /// **'6-digit PIN'**
  String get pinLabel;

  /// Fetch the remote certificate fingerprint
  ///
  /// In en, this message translates to:
  /// **'Fetch fingerprint from device'**
  String get fetchFingerprint;

  /// Fallback name in the pairing confirmation
  ///
  /// In en, this message translates to:
  /// **'Wishare device'**
  String get defaultDeviceName;

  /// Validation error for the host field
  ///
  /// In en, this message translates to:
  /// **'Enter the other device’s LAN IPv4 address'**
  String get enterLanAddress;

  /// Error after a failed fingerprint fetch
  ///
  /// In en, this message translates to:
  /// **'Could not reach device: {error}'**
  String fetchFailed(Object error);

  /// Validation error for the fingerprint field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 64-character certificate fingerprint'**
  String get validFingerprint;

  /// Validation error for the port field
  ///
  /// In en, this message translates to:
  /// **'Enter a valid port number'**
  String get validPort;

  /// Pairing confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Connect to this device?'**
  String get connectTitle;

  /// Pairing confirmation row
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String nameField(String name);

  /// Pairing confirmation row
  ///
  /// In en, this message translates to:
  /// **'Address: {host}:{port}'**
  String addressField(String host, num port);

  /// Fingerprint warning in the pairing confirmation
  ///
  /// In en, this message translates to:
  /// **'Only continue if this fingerprint matches the one shown on the other device.'**
  String get confirmFingerprintWarning;

  /// Confirm pairing
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Snackbar after manual pairing
  ///
  /// In en, this message translates to:
  /// **'Device paired successfully'**
  String get pairedSuccessfully;

  /// Error after failed manual pairing
  ///
  /// In en, this message translates to:
  /// **'Pairing failed: {error}'**
  String pairingFailed(Object error);

  /// QR generator page title
  ///
  /// In en, this message translates to:
  /// **'Show pairing code'**
  String get showPairingCode;

  /// Heading on the QR generator page
  ///
  /// In en, this message translates to:
  /// **'Let the other device scan this code'**
  String get letOtherScan;

  /// Explanation on the QR generator page
  ///
  /// In en, this message translates to:
  /// **'Generate this code on the device that will receive files, then scan it from the sending device. It carries this device’s LAN address and certificate fingerprint.'**
  String get pairingIntro;

  /// Generate a one-time pairing QR code
  ///
  /// In en, this message translates to:
  /// **'Generate pairing code'**
  String get generatePairingCode;

  /// Label above the generated PIN
  ///
  /// In en, this message translates to:
  /// **'Or enter this PIN'**
  String get orEnterPin;

  /// Regenerate the pairing QR code
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get newCode;

  /// No description provided for @trayPair.
  ///
  /// In en, this message translates to:
  /// **'Pair a device'**
  String get trayPair;

  /// No description provided for @traySettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get traySettings;

  /// Desktop tray menu item
  ///
  /// In en, this message translates to:
  /// **'Show Wishare'**
  String get trayShow;

  /// Desktop tray menu item
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get trayExit;

  /// Notification title for an incoming offer
  ///
  /// In en, this message translates to:
  /// **'Incoming from {sender}'**
  String notificationIncoming(String sender);

  /// Body of an incoming offer notification
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}} waiting for your approval'**
  String notificationBody(num count);

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Incoming transfers'**
  String get notificationChannelName;

  /// Android notification channel description
  ///
  /// In en, this message translates to:
  /// **'Someone wants to send you files'**
  String get notificationChannelDescription;

  /// Update button when a platform asset exists
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadLabel;

  /// Update button when opening the release page
  ///
  /// In en, this message translates to:
  /// **'View release'**
  String get viewRelease;

  /// Send tab state while peer discovery is still starting
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get searchingDevices;

  /// Snackbar action that restores the cleared file selection
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// Snackbar message after clearing the file selection
  ///
  /// In en, this message translates to:
  /// **'Selection cleared'**
  String get selectionCleared;

  /// Second line of the Send drop zone, inviting a click to open the picker
  ///
  /// In en, this message translates to:
  /// **'or click to browse'**
  String get dropZoneBrowseHint;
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
      <String>['ar', 'de', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
