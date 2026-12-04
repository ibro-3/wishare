// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get goToSend => 'Go to Send';

  @override
  String get appTitle => 'Wishare';

  @override
  String get navSend => 'Send';

  @override
  String get navReceive => 'Receive';

  @override
  String get navHistory => 'History';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get settingsUpdateTooltip => 'Settings, update available';

  @override
  String get pair => 'Pair';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get decline => 'Decline';

  @override
  String get approve => 'Approve';

  @override
  String get accept => 'Accept';

  @override
  String get retry => 'Retry';

  @override
  String get later => 'Later';

  @override
  String get change => 'Change';

  @override
  String get openFolder => 'Open folder';

  @override
  String get openFile => 'Open file';

  @override
  String get loading => 'Loading';

  @override
  String get certificateFingerprintLabel => 'Certificate fingerprint';

  @override
  String certificateFingerprintShort(String fingerprint) {
    return 'Certificate $fingerprint';
  }

  @override
  String networkError(Object error) {
    return 'Network error: $error';
  }

  @override
  String get pairRequestTitle => 'Pairing request';

  @override
  String pairRequestMessage(String name) {
    return '$name wants to pair with this device.';
  }

  @override
  String get pairRequestUnverified =>
      'This fingerprint was supplied by the other device, not observed from its TLS certificate. Confirm it out of band before approving.';

  @override
  String get pairRequestInstruction =>
      'Only approve if this matches the certificate fingerprint in the sender’s Settings.';

  @override
  String get transferCompleteTitle => 'Transfer complete';

  @override
  String transferCompleteMessage(num count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 sent to $peer.';
  }

  @override
  String get sectionThisDevice => 'This device';

  @override
  String get sectionUpdates => 'Updates';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionSharing => 'Sharing';

  @override
  String get sectionConnectionHelp => 'Connection help';

  @override
  String get sectionKeyboardShortcuts => 'Keyboard shortcuts';

  @override
  String get shortcutsIntro => 'Use these shortcuts to move between sections:';

  @override
  String get noDevicesHint =>
      'Both devices must be on the same Wi-Fi. If discovery is blocked, use Pair to scan a code or enter an address manually.';

  @override
  String get openConnectionHelp => 'Connection help';

  @override
  String get searchSettings => 'Search settings';

  @override
  String get noSettingsFound => 'No matching settings';

  @override
  String get searchKeywordsThisDevice =>
      'name, device, fingerprint, identity, rename';

  @override
  String get searchKeywordsUpdates =>
      'update, version, download, release, github';

  @override
  String get searchKeywordsAppearance =>
      'theme, language, colour, color, contrast, haptics, dark, light';

  @override
  String get searchKeywordsSharing =>
      'folder, download, discovery, broadcast, notification, minimized';

  @override
  String get searchKeywordsConnectionHelp =>
      'firewall, connection, help, wifi, network, port, troubleshooting';

  @override
  String get searchKeywordsKeyboardShortcuts =>
      'keyboard, shortcut, ctrl, keys, meta';

  @override
  String get haptics => 'Haptic feedback';

  @override
  String get hapticsSubtitle => 'Subtle feedback on actions and transfers';

  @override
  String get reconnecting => 'Connection lost — reconnecting…';

  @override
  String get resuming => 'Resuming from the last received byte';

  @override
  String get retryTransfer => 'Retry transfer';

  @override
  String get shareViaBrowser => 'Share via browser';

  @override
  String get browserShareTitle => 'Open this link on the other device';

  @override
  String get browserShareHint =>
      'Both devices must be on the same Wi-Fi. Your browser may warn about the self-signed certificate — compare the fingerprint shown on the receiving device before continuing.';

  @override
  String get browserShareExpiry => 'This link expires in 30 minutes.';

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Link copied to clipboard';

  @override
  String shortcutRow(String label, String keys) {
    return '$label — $keys';
  }

  @override
  String get deviceNameTitle => 'Device name';

  @override
  String get deviceNameLabel => 'Name';

  @override
  String get softwareUpdate => 'Software update';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String updateAvailableShort(String version, String time) {
    return 'Version $version is available$time';
  }

  @override
  String updateUpToDate(String version, String time) {
    return 'Up to date · Wishare $version$time';
  }

  @override
  String updateCheckError(String error) {
    return 'Couldn’t check · $error';
  }

  @override
  String updateIdle(String version) {
    return 'Wishare $version';
  }

  @override
  String downloadTitle(String version) {
    return 'Wishare $version';
  }

  @override
  String downloadStarted(String version) {
    return 'Downloading $version · see your Downloads';
  }

  @override
  String get downloadStartFailed => 'Couldn’t start the download';

  @override
  String get downloadLinkUnavailable => 'Download link is unavailable';

  @override
  String get downloadOpenFailed => 'Couldn’t open the download page';

  @override
  String updateDialogTitle(String version) {
    return 'Update available · $version';
  }

  @override
  String get releaseNotesFallback =>
      'A new version of Wishare is ready to download.';

  @override
  String get latestVersion => 'You’re on the latest version';

  @override
  String get checkFailed => 'Couldn’t check for updates';

  @override
  String get checkNow => 'Check now';

  @override
  String get checkOnStartup => 'Check on startup';

  @override
  String get contactsGithub => 'Contacts GitHub for new releases';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get dynamicColor => 'Dynamic colour';

  @override
  String get dynamicColorSubtitle => 'Use colours from the system theme';

  @override
  String get contrast => 'Contrast';

  @override
  String get contrastStandard => 'Standard';

  @override
  String get contrastMedium => 'Medium';

  @override
  String get contrastHigh => 'High';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get downloadFolder => 'Download folder';

  @override
  String get notSet => 'Not set';

  @override
  String get deviceDiscovery => 'Device discovery';

  @override
  String get deviceDiscoverySubtitle => 'Find and show nearby devices';

  @override
  String get broadcastPresence => 'Broadcast presence';

  @override
  String get broadcastPresenceSubtitle => 'Let other devices find this one';

  @override
  String get autoAccept => 'Auto-accept from paired devices';

  @override
  String get autoAcceptSubtitle =>
      'Skip the approval prompt for devices you already paired';

  @override
  String get notifications => 'Notifications';

  @override
  String get startMinimized => 'Start minimized (desktop)';

  @override
  String get connectionHelpTitle => 'If devices cannot see each other';

  @override
  String get connectionAdviceWindows =>
      'Allow Wishare through Windows Defender Firewall on private networks. Inbound TCP 45821 and UDP 45821/5353 must be permitted. Both devices must be on the same network.';

  @override
  String get connectionAdviceLinux =>
      'Allow UDP 45821 and 5353 and TCP 45821 in your firewall (for example: sudo ufw allow 45821/udp). If multicast is filtered, use the QR code or enter the other device’s IP address manually.';

  @override
  String get connectionAdviceMobile =>
      'Keep both devices on the same Wi-Fi network and disable mobile data during setup. If discovery is filtered, scan the pairing code or enter the other device’s IP address manually.';

  @override
  String appVersionFooter(String version) {
    return 'Wishare $version · local network only';
  }

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get filesAndFolders => 'Files and folders';

  @override
  String get files => 'Files';

  @override
  String get folder => 'Folder';

  @override
  String totalSize(String size) {
    return 'Total: $size';
  }

  @override
  String get sendingProgress => 'Sending progress';

  @override
  String get tapDeviceHint => 'Tap a device below to send these items';

  @override
  String get sendTo => 'Send to';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get scanningDevices => 'Scanning nearby devices…';

  @override
  String get scanningDevicesSemantics => 'Scanning nearby devices';

  @override
  String lastScan(String time) {
    return 'Last scan: $time';
  }

  @override
  String scanFailed(Object error) {
    return 'Scan failed: $error';
  }

  @override
  String discoveryError(String error) {
    return 'Discovery: $error';
  }

  @override
  String get noDevicesSemantics =>
      'No devices found. Use the Pair button to add one.';

  @override
  String get noDevices =>
      'No devices found yet. Use the Pair button to add one.';

  @override
  String get dropOverlay => 'Drop files or folders to send';

  @override
  String get dropZoneSemantics => 'Drop files or folders here';

  @override
  String get dropZoneText => 'Drag files or folders here';

  @override
  String get errorSemantics => 'Error';

  @override
  String dropReadError(Object error) {
    return 'Could not read dropped items: $error';
  }

  @override
  String folderReadError(Object error) {
    return 'Could not read folder: $error';
  }

  @override
  String get pairedDevice => 'paired device';

  @override
  String get nearbyDevice => 'nearby device';

  @override
  String deviceAddress(String address) {
    return 'Address $address';
  }

  @override
  String get chooseFilesFirst =>
      'Choose files or a folder first, then tap a device.';

  @override
  String get pairingCancelled => 'Pairing request cancelled';

  @override
  String get noVerifiedFingerprint =>
      'No verified fingerprint for this device. Use Pair → scan code or enter its details manually.';

  @override
  String pairedWith(String name) {
    return 'Paired with $name';
  }

  @override
  String couldNotPair(Object error) {
    return 'Could not pair: $error';
  }

  @override
  String get phaseConnecting => 'Connecting';

  @override
  String get phaseWaitingReceiver => 'Waiting for the receiver';

  @override
  String get phaseTransferring => 'Transferring';

  @override
  String get phasePaused => 'Paused';

  @override
  String get pauseTransfer => 'Pause transfer';

  @override
  String get resumeTransfer => 'Resume transfer';

  @override
  String get phaseReceiving => 'Receiving';

  @override
  String transferFailed(String message) {
    return 'Transfer failed: $message';
  }

  @override
  String get receiverDeclined => 'The receiver declined the transfer';

  @override
  String get receiverCancelled => 'The receiver cancelled the transfer';

  @override
  String get clearAll => 'Clear all';

  @override
  String removeItem(String name) {
    return 'Remove $name';
  }

  @override
  String moreItems(num count) {
    return '+ $count more';
  }

  @override
  String get nothingToReceive => 'Nothing to receive yet';

  @override
  String get receiveEmptyMessage =>
      'Incoming transfers from paired devices will appear here. You decide whether to accept each one.';

  @override
  String get pairADevice => 'Pair a device';

  @override
  String get waitingApproval => 'Waiting for your approval';

  @override
  String fromPeer(String peer) {
    return 'From $peer';
  }

  @override
  String get receivingNow => 'Receiving now';

  @override
  String get cancelTransfer => 'Cancel transfer';

  @override
  String receivingProgress(String peer) {
    return 'Receiving from $peer';
  }

  @override
  String get transferProgress => 'Transfer progress';

  @override
  String progressBytes(String transferred, String total) {
    return '$transferred of $total';
  }

  @override
  String get etaPrefix => 'ETA';

  @override
  String get etaSecondsUnit => 's';

  @override
  String get etaMinutesUnit => 'm';

  @override
  String get etaHoursUnit => 'h';

  @override
  String get filterAll => 'All';

  @override
  String get filterSent => 'Sent';

  @override
  String get filterReceived => 'Received';

  @override
  String get selectTransfer => 'Select a transfer to see its details';

  @override
  String get searchHistory => 'Search history';

  @override
  String get noTransfersFound => 'No matching transfers';

  @override
  String get sortHistory => 'Sort history';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortLargest => 'Largest first';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get sendAgain => 'Send again';

  @override
  String get resendFilesMissing => 'Those files are no longer on this device';

  @override
  String get noTransfers => 'No transfers yet';

  @override
  String get noSentTransfers => 'No sent transfers yet';

  @override
  String get noReceivedTransfers => 'No received transfers yet';

  @override
  String get statusDone => 'Done';

  @override
  String get statusFailed => 'Failed';

  @override
  String get statusStopped => 'Stopped';

  @override
  String get statusActive => 'Active';

  @override
  String statusSemantics(String status) {
    return 'Status: $status';
  }

  @override
  String historyItemSummary(num count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $size';
  }

  @override
  String get cancelTransferQuestion => 'Cancel transfer?';

  @override
  String cancelTransferBody(String peer) {
    return 'The transfer to $peer will stop and any partially received files will be discarded.';
  }

  @override
  String get keepGoing => 'Keep going';

  @override
  String get transferCancelled => 'Transfer cancelled';

  @override
  String get transferDetails => 'Transfer details';

  @override
  String couldNotOpen(String path) {
    return 'Could not open $path';
  }

  @override
  String get scanTitle => 'Scan pairing code';

  @override
  String get scanCodeTooltip => 'Scan a code';

  @override
  String get enterDetailsManually => 'Enter details manually';

  @override
  String get showMyCode => 'Show my code';

  @override
  String get cameraUnavailable => 'Camera unavailable';

  @override
  String get scanInstruction =>
      'Point the camera at the pairing code shown on the other device.';

  @override
  String get enterPairingDetails => 'Enter pairing details';

  @override
  String get manualIntro =>
      'Read the PIN and fingerprint from the other device’s pairing screen.';

  @override
  String get noCameraIntro =>
      'Camera scanning is unavailable on this platform. Ask the receiving device to show its pairing code, then enter its IP address, PIN and fingerprint below.';

  @override
  String get ipAddress => 'IP address';

  @override
  String get port => 'Port';

  @override
  String get pinLabel => '6-digit PIN';

  @override
  String get fetchFingerprint => 'Fetch fingerprint from device';

  @override
  String get defaultDeviceName => 'Wishare device';

  @override
  String get enterLanAddress => 'Enter the other device’s LAN IPv4 address';

  @override
  String fetchFailed(Object error) {
    return 'Could not reach device: $error';
  }

  @override
  String get validFingerprint =>
      'Enter a valid 64-character certificate fingerprint';

  @override
  String get validPort => 'Enter a valid port number';

  @override
  String get connectTitle => 'Connect to this device?';

  @override
  String nameField(String name) {
    return 'Name: $name';
  }

  @override
  String addressField(String host, num port) {
    return 'Address: $host:$port';
  }

  @override
  String get confirmFingerprintWarning =>
      'Only continue if this fingerprint matches the one shown on the other device.';

  @override
  String get connect => 'Connect';

  @override
  String get pairedSuccessfully => 'Device paired successfully';

  @override
  String pairingFailed(Object error) {
    return 'Pairing failed: $error';
  }

  @override
  String get showPairingCode => 'Show pairing code';

  @override
  String get letOtherScan => 'Let the other device scan this code';

  @override
  String get pairingIntro =>
      'Generate this code on the device that will receive files, then scan it from the sending device. It carries this device’s LAN address and certificate fingerprint.';

  @override
  String get generatePairingCode => 'Generate pairing code';

  @override
  String get orEnterPin => 'Or enter this PIN';

  @override
  String get newCode => 'New code';

  @override
  String get trayPair => 'Pair a device';

  @override
  String get traySettings => 'Settings';

  @override
  String get trayShow => 'Show Wishare';

  @override
  String get trayExit => 'Exit';

  @override
  String notificationIncoming(String sender) {
    return 'Incoming from $sender';
  }

  @override
  String notificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 waiting for your approval';
  }

  @override
  String get notificationChannelName => 'Incoming transfers';

  @override
  String get notificationChannelDescription =>
      'Someone wants to send you files';

  @override
  String get downloadLabel => 'Download';

  @override
  String get viewRelease => 'View release';

  @override
  String get searchingDevices => 'Searching for devices…';

  @override
  String get undo => 'Undo';

  @override
  String get selectionCleared => 'Selection cleared';

  @override
  String get dropZoneBrowseHint => 'or click to browse';
}
