// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get pageNotFound => 'Seite nicht gefunden';

  @override
  String get goToSend => 'Zu Senden wechseln';

  @override
  String get appTitle => 'Wishare';

  @override
  String get navSend => 'Senden';

  @override
  String get navReceive => 'Empfangen';

  @override
  String get navHistory => 'Verlauf';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsTooltip => 'Einstellungen';

  @override
  String get settingsUpdateTooltip => 'Einstellungen, Update verfügbar';

  @override
  String get pair => 'Koppeln';

  @override
  String get done => 'Fertig';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get decline => 'Ablehnen';

  @override
  String get approve => 'Genehmigen';

  @override
  String get accept => 'Annehmen';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get later => 'Später';

  @override
  String get change => 'Ändern';

  @override
  String get openFolder => 'Ordner öffnen';

  @override
  String get openFile => 'Datei öffnen';

  @override
  String get loading => 'Lädt';

  @override
  String get certificateFingerprintLabel => 'Zertifikats-Fingerabdruck';

  @override
  String certificateFingerprintShort(String fingerprint) {
    return 'Fingerabdruck: $fingerprint';
  }

  @override
  String networkError(Object error) {
    return 'Netzwerkfehler: $error';
  }

  @override
  String get pairRequestTitle => 'Kopplungsanfrage';

  @override
  String pairRequestMessage(String name) {
    return '$name möchte sich mit diesem Gerät koppeln.';
  }

  @override
  String get pairRequestUnverified =>
      'Dieser Fingerabdruck wurde vom anderen Gerät gemeldet, nicht aus seinem TLS-Zertifikat gelesen. Bestätige ihn vor der Genehmigung auf anderem Weg.';

  @override
  String get pairRequestInstruction =>
      'Nur genehmigen, wenn er mit dem Zertifikats-Fingerabdruck in den Einstellungen des Senders übereinstimmt.';

  @override
  String get transferCompleteTitle => 'Übertragung abgeschlossen';

  @override
  String transferCompleteMessage(num count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0 an $peer gesendet.';
  }

  @override
  String get sectionThisDevice => 'Dieses Gerät';

  @override
  String get sectionUpdates => 'Updates';

  @override
  String get sectionAppearance => 'Darstellung';

  @override
  String get sectionSharing => 'Teilen';

  @override
  String get sectionConnectionHelp => 'Verbindungshilfe';

  @override
  String get sectionKeyboardShortcuts => 'Tastenkürzel';

  @override
  String get shortcutsIntro =>
      'Mit diesen Kürzeln wechselst du zwischen den Bereichen:';

  @override
  String get noDevicesHint =>
      'Beide Geräte müssen im selben Wi-Fi sein. Falls die Erkennung blockiert ist, nutze Koppeln zum Scannen eines Codes oder gib eine Adresse manuell ein.';

  @override
  String get openConnectionHelp => 'Verbindungshilfe';

  @override
  String get searchSettings => 'Einstellungen durchsuchen';

  @override
  String get noSettingsFound => 'Keine passenden Einstellungen';

  @override
  String get searchKeywordsThisDevice =>
      'Name, Gerät, Fingerabdruck, Identität, umbenennen';

  @override
  String get searchKeywordsUpdates =>
      'Update, Updates, Version, herunterladen, Release, github';

  @override
  String get searchKeywordsAppearance =>
      'Design, Sprache, Farbe, Farben, Kontrast, Haptik, dunkel, hell';

  @override
  String get searchKeywordsSharing =>
      'Ordner, Download, Erkennung, Broadcast, Benachrichtigungen, minimiert';

  @override
  String get searchKeywordsConnectionHelp =>
      'Firewall, Verbindung, Hilfe, wifi, Netzwerk, Port, Fehlerbehebung';

  @override
  String get searchKeywordsKeyboardShortcuts =>
      'Tastatur, Kürzel, Tastenkürzel, ctrl, Tasten';

  @override
  String get haptics => 'Haptisches Feedback';

  @override
  String get hapticsSubtitle =>
      'Subtiles Feedback bei Aktionen und Übertragungen';

  @override
  String get reconnecting => 'Verbindung verloren — erneute Verbindung…';

  @override
  String get resuming => 'Fortsetzen ab dem letzten empfangenen Byte';

  @override
  String get retryTransfer => 'Übertragung erneut versuchen';

  @override
  String get shareViaBrowser => 'Über Browser teilen';

  @override
  String get browserShareTitle => 'Öffne diesen Link auf dem anderen Gerät';

  @override
  String get browserShareHint =>
      'Beide Geräte müssen im selben Wi-Fi sein. Dein Browser warnt eventuell vor dem selbstsignierten Zertifikat — vergleiche den auf dem empfangenden Gerät angezeigten Fingerabdruck, bevor du fortfährst.';

  @override
  String get browserShareExpiry => 'Dieser Link läuft in 30 Minuten ab.';

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get linkCopied => 'Link in die Zwischenablage kopiert';

  @override
  String shortcutRow(String label, String keys) {
    return '$label — $keys';
  }

  @override
  String get deviceNameTitle => 'Gerätename';

  @override
  String get deviceNameLabel => 'Name';

  @override
  String get softwareUpdate => 'Software-Update';

  @override
  String get updateChecking => 'Suche nach Updates…';

  @override
  String updateAvailableShort(String version, String time) {
    return 'Version $version ist verfügbar$time';
  }

  @override
  String updateUpToDate(String version, String time) {
    return 'Aktuell · Wishare $version$time';
  }

  @override
  String updateCheckError(String error) {
    return 'Prüfung fehlgeschlagen · $error';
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
    return 'Download von $version · sieh in deine Downloads';
  }

  @override
  String get downloadStartFailed => 'Download konnte nicht gestartet werden';

  @override
  String get downloadLinkUnavailable => 'Download-Link nicht verfügbar';

  @override
  String get downloadOpenFailed =>
      'Download-Seite konnte nicht geöffnet werden';

  @override
  String updateDialogTitle(String version) {
    return 'Update verfügbar · $version';
  }

  @override
  String get releaseNotesFallback =>
      'Eine neue Version von Wishare steht zum Download bereit.';

  @override
  String get latestVersion => 'Du nutzt die neueste Version';

  @override
  String get checkFailed => 'Updates konnten nicht geprüft werden';

  @override
  String get checkNow => 'Jetzt prüfen';

  @override
  String get checkOnStartup => 'Beim Start prüfen';

  @override
  String get contactsGithub => 'Fragt GitHub nach neuen Versionen ab';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get dynamicColor => 'Dynamische Farben';

  @override
  String get dynamicColorSubtitle => 'Farben aus dem Systemdesign verwenden';

  @override
  String get contrast => 'Kontrast';

  @override
  String get contrastStandard => 'Standard';

  @override
  String get contrastMedium => 'Mittel';

  @override
  String get contrastHigh => 'Hoch';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'System';

  @override
  String get downloadFolder => 'Download-Ordner';

  @override
  String get notSet => 'Nicht festgelegt';

  @override
  String get deviceDiscovery => 'Geräteerkennung';

  @override
  String get deviceDiscoverySubtitle =>
      'Geräte in der Nähe finden und anzeigen';

  @override
  String get broadcastPresence => 'Präsenz senden';

  @override
  String get broadcastPresenceSubtitle =>
      'Anderen Geräten erlauben, dieses zu finden';

  @override
  String get autoAccept => 'Automatisch annehmen von gekoppelten Geräten';

  @override
  String get autoAcceptSubtitle =>
      'Bestätigung für bereits gekoppelte Geräte überspringen';

  @override
  String get notifications => 'Benachrichtigungen';

  @override
  String get startMinimized => 'Minimiert starten (Desktop)';

  @override
  String get connectionHelpTitle => 'Wenn Geräte einander nicht sehen';

  @override
  String get connectionAdviceWindows =>
      'Erlaube Wishare in der Windows Defender Firewall für private Netzwerke. TCP 45821 sowie UDP 45821/5353 müssen erlaubt sein. Beide Geräte müssen im selben Netzwerk sein.';

  @override
  String get connectionAdviceLinux =>
      'Erlaube UDP 45821 und 5353 sowie TCP 45821 in deiner Firewall (z. B. sudo ufw allow 45821/udp). Falls Multicast gefiltert wird, nutze den QR-Code oder gib die IP-Adresse des anderen Geräts manuell ein.';

  @override
  String get connectionAdviceMobile =>
      'Beide Geräte müssen im selben Wi-Fi bleiben und während der Einrichtung sind Mobilfunkdaten zu deaktivieren. Falls die Erkennung gefiltert wird, scanne den Kopplungscode oder gib die IP-Adresse des anderen Geräts manuell ein.';

  @override
  String appVersionFooter(String version) {
    return 'Wishare $version · nur lokales Netzwerk';
  }

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get filesAndFolders => 'Dateien und Ordner';

  @override
  String get files => 'Dateien';

  @override
  String get folder => 'Ordner';

  @override
  String totalSize(String size) {
    return 'Gesamt: $size';
  }

  @override
  String get sendingProgress => 'Sendefortschritt';

  @override
  String get tapDeviceHint =>
      'Tippe unten auf ein Gerät, um diese Elemente zu senden';

  @override
  String get sendTo => 'Senden an';

  @override
  String get scanAgain => 'Erneut scannen';

  @override
  String get scanningDevices => 'Geräte in der Nähe werden gesucht…';

  @override
  String get scanningDevicesSemantics => 'Geräte in der Nähe werden gesucht';

  @override
  String lastScan(String time) {
    return 'Letzte Suche: $time';
  }

  @override
  String scanFailed(Object error) {
    return 'Suche fehlgeschlagen: $error';
  }

  @override
  String discoveryError(String error) {
    return 'Erkennung: $error';
  }

  @override
  String get noDevicesSemantics =>
      'Keine Geräte gefunden. Nutze die Schaltfläche Koppeln, um eines hinzuzufügen.';

  @override
  String get noDevices =>
      'Noch keine Geräte gefunden. Nutze die Schaltfläche Koppeln, um eines hinzuzufügen.';

  @override
  String get dropOverlay => 'Dateien oder Ordner zum Senden hier ablegen';

  @override
  String get dropZoneSemantics => 'Dateien oder Ordner hier ablegen';

  @override
  String get dropZoneText => 'Dateien oder Ordner hierher ziehen';

  @override
  String get errorSemantics => 'Fehler';

  @override
  String dropReadError(Object error) {
    return 'Abgelegte Elemente konnten nicht gelesen werden: $error';
  }

  @override
  String folderReadError(Object error) {
    return 'Ordner konnte nicht gelesen werden: $error';
  }

  @override
  String get pairedDevice => 'gekoppeltes Gerät';

  @override
  String get nearbyDevice => 'Gerät in der Nähe';

  @override
  String deviceAddress(String address) {
    return 'Adresse $address';
  }

  @override
  String get chooseFilesFirst =>
      'Wähle zuerst Dateien oder einen Ordner und tippe dann auf ein Gerät.';

  @override
  String get pairingCancelled => 'Kopplungsanfrage abgebrochen';

  @override
  String get noVerifiedFingerprint =>
      'Kein verifizierter Fingerabdruck für dieses Gerät. Nutze Koppeln → Code scannen oder gib die Daten manuell ein.';

  @override
  String pairedWith(String name) {
    return 'Gekoppelt mit $name';
  }

  @override
  String couldNotPair(Object error) {
    return 'Koppeln fehlgeschlagen: $error';
  }

  @override
  String get phaseConnecting => 'Verbinde';

  @override
  String get phaseWaitingReceiver => 'Warte auf den Empfänger';

  @override
  String get phaseTransferring => 'Übertragung läuft';

  @override
  String get phasePaused => 'Pausiert';

  @override
  String get pauseTransfer => 'Übertragung pausieren';

  @override
  String get resumeTransfer => 'Übertragung fortsetzen';

  @override
  String get phaseReceiving => 'Empfang läuft';

  @override
  String transferFailed(String message) {
    return 'Übertragung fehlgeschlagen: $message';
  }

  @override
  String get receiverDeclined => 'Der Empfänger hat die Übertragung abgelehnt';

  @override
  String get receiverCancelled =>
      'Der Empfänger hat die Übertragung abgebrochen';

  @override
  String get clearAll => 'Alles löschen';

  @override
  String removeItem(String name) {
    return '$name entfernen';
  }

  @override
  String moreItems(num count) {
    return '+ $count weitere';
  }

  @override
  String get nothingToReceive => 'Noch nichts zu empfangen';

  @override
  String get receiveEmptyMessage =>
      'Eingehende Übertragungen gekoppelter Geräte erscheinen hier. Du entscheidest, ob du sie annimmst.';

  @override
  String get pairADevice => 'Gerät koppeln';

  @override
  String get waitingApproval => 'Warte auf deine Genehmigung';

  @override
  String fromPeer(String peer) {
    return 'Von $peer';
  }

  @override
  String get receivingNow => 'Empfang läuft';

  @override
  String get cancelTransfer => 'Übertragung abbrechen';

  @override
  String receivingProgress(String peer) {
    return 'Empfang von $peer';
  }

  @override
  String get transferProgress => 'Übertragungsfortschritt';

  @override
  String progressBytes(String transferred, String total) {
    return '$transferred von $total';
  }

  @override
  String get etaPrefix => 'Verbleibend';

  @override
  String get etaSecondsUnit => 's';

  @override
  String get etaMinutesUnit => 'min';

  @override
  String get etaHoursUnit => 'h';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterSent => 'Gesendet';

  @override
  String get filterReceived => 'Empfangen';

  @override
  String get selectTransfer =>
      'Wähle eine Übertragung, um die Details zu sehen';

  @override
  String get searchHistory => 'Verlauf durchsuchen';

  @override
  String get noTransfersFound => 'Keine passenden Übertragungen';

  @override
  String get sortHistory => 'Verlauf sortieren';

  @override
  String get sortNewest => 'Neueste zuerst';

  @override
  String get sortOldest => 'Älteste zuerst';

  @override
  String get sortLargest => 'Größte zuerst';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String get sendAgain => 'Erneut senden';

  @override
  String get resendFilesMissing =>
      'Diese Dateien befinden sich nicht mehr auf diesem Gerät';

  @override
  String get noTransfers => 'Noch keine Übertragungen';

  @override
  String get noSentTransfers => 'Noch keine gesendeten Übertragungen';

  @override
  String get noReceivedTransfers => 'Noch keine empfangenen Übertragungen';

  @override
  String get statusDone => 'Fertig';

  @override
  String get statusFailed => 'Fehlgeschlagen';

  @override
  String get statusStopped => 'Gestoppt';

  @override
  String get statusActive => 'Aktiv';

  @override
  String statusSemantics(String status) {
    return 'Status: $status';
  }

  @override
  String historyItemSummary(num count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0 · $size';
  }

  @override
  String get cancelTransferQuestion => 'Übertragung abbrechen?';

  @override
  String cancelTransferBody(String peer) {
    return 'Die Übertragung an $peer wird gestoppt und teilweise empfangene Dateien werden verworfen.';
  }

  @override
  String get keepGoing => 'Fortfahren';

  @override
  String get transferCancelled => 'Übertragung abgebrochen';

  @override
  String get transferDetails => 'Übertragungsdetails';

  @override
  String couldNotOpen(String path) {
    return '$path konnte nicht geöffnet werden';
  }

  @override
  String get scanTitle => 'Kopplungscode scannen';

  @override
  String get scanCodeTooltip => 'Code scannen';

  @override
  String get enterDetailsManually => 'Daten manuell eingeben';

  @override
  String get showMyCode => 'Meinen Code anzeigen';

  @override
  String get cameraUnavailable => 'Kamera nicht verfügbar';

  @override
  String get scanInstruction =>
      'Richte die Kamera auf den Kopplungscode des anderen Geräts.';

  @override
  String get enterPairingDetails => 'Kopplungsdaten eingeben';

  @override
  String get manualIntro =>
      'Lies die PIN und den Fingerabdruck vom Kopplungsbildschirm des anderen Geräts.';

  @override
  String get noCameraIntro =>
      'Das Scannen mit der Kamera ist auf dieser Plattform nicht verfügbar. Lass dir vom empfangenden Gerät den Kopplungscode anzeigen und gib unten seine IP-Adresse, PIN und seinen Fingerabdruck ein.';

  @override
  String get ipAddress => 'IP-Adresse';

  @override
  String get port => 'Port';

  @override
  String get pinLabel => '6-stellige PIN';

  @override
  String get fetchFingerprint => 'Fingerabdruck vom Gerät abrufen';

  @override
  String get defaultDeviceName => 'Wishare-Gerät';

  @override
  String get enterLanAddress =>
      'Gib die LAN-IPv4-Adresse des anderen Geräts ein';

  @override
  String fetchFailed(Object error) {
    return 'Gerät nicht erreichbar: $error';
  }

  @override
  String get validFingerprint =>
      'Gib einen gültigen 64-stelligen Zertifikats-Fingerabdruck ein';

  @override
  String get validPort => 'Gib eine gültige Portnummer ein';

  @override
  String get connectTitle => 'Mit diesem Gerät verbinden?';

  @override
  String nameField(String name) {
    return 'Name: $name';
  }

  @override
  String addressField(String host, num port) {
    return 'Adresse: $host:$port';
  }

  @override
  String get confirmFingerprintWarning =>
      'Fahre nur fort, wenn dieser Fingerabdruck mit dem auf dem anderen Gerät angezeigten übereinstimmt.';

  @override
  String get connect => 'Verbinden';

  @override
  String get pairedSuccessfully => 'Gerät erfolgreich gekoppelt';

  @override
  String pairingFailed(Object error) {
    return 'Koppeln fehlgeschlagen: $error';
  }

  @override
  String get showPairingCode => 'Kopplungscode anzeigen';

  @override
  String get letOtherScan => 'Lass das andere Gerät diesen Code scannen';

  @override
  String get pairingIntro =>
      'Erzeuge diesen Code auf dem Gerät, das die Dateien empfangen wird, und scanne ihn dann vom sendenden Gerät. Er enthält die LAN-Adresse und den Zertifikats-Fingerabdruck dieses Geräts.';

  @override
  String get generatePairingCode => 'Kopplungscode erzeugen';

  @override
  String get orEnterPin => 'Oder gib diese PIN ein';

  @override
  String get newCode => 'Neuer Code';

  @override
  String get trayPair => 'Gerät koppeln';

  @override
  String get traySettings => 'Einstellungen';

  @override
  String get trayShow => 'Wishare anzeigen';

  @override
  String get trayExit => 'Beenden';

  @override
  String notificationIncoming(String sender) {
    return 'Eingehend von $sender';
  }

  @override
  String notificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Elemente',
      one: '1 Element',
    );
    return '$_temp0 wartet auf deine Genehmigung';
  }

  @override
  String get notificationChannelName => 'Eingehende Übertragungen';

  @override
  String get notificationChannelDescription =>
      'Jemand möchte dir Dateien senden';

  @override
  String get downloadLabel => 'Herunterladen';

  @override
  String get viewRelease => 'Release ansehen';

  @override
  String get searchingDevices => 'Geräte werden gesucht…';

  @override
  String get undo => 'Rückgängig';

  @override
  String get selectionCleared => 'Auswahl gelöscht';

  @override
  String get dropZoneBrowseHint => 'oder klicken zum Durchsuchen';
}
