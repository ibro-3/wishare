// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get pageNotFound => 'Page introuvable';

  @override
  String get goToSend => 'Aller à Envoyer';

  @override
  String get appTitle => 'Wishare';

  @override
  String get navSend => 'Envoyer';

  @override
  String get navReceive => 'Recevoir';

  @override
  String get navHistory => 'Historique';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsTooltip => 'Paramètres';

  @override
  String get settingsUpdateTooltip => 'Paramètres, mise à jour disponible';

  @override
  String get pair => 'Appairer';

  @override
  String get done => 'Terminé';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get decline => 'Refuser';

  @override
  String get approve => 'Approuver';

  @override
  String get accept => 'Accepter';

  @override
  String get retry => 'Réessayer';

  @override
  String get later => 'Plus tard';

  @override
  String get change => 'Modifier';

  @override
  String get openFolder => 'Ouvrir le dossier';

  @override
  String get openFile => 'Ouvrir le fichier';

  @override
  String get loading => 'Chargement';

  @override
  String get certificateFingerprintLabel => 'Empreinte du certificat';

  @override
  String certificateFingerprintShort(String fingerprint) {
    return 'Empreinte : $fingerprint';
  }

  @override
  String networkError(Object error) {
    return 'Erreur réseau : $error';
  }

  @override
  String get pairRequestTitle => 'Demande d’appairage';

  @override
  String pairRequestMessage(String name) {
    return '$name souhaite s’appairer avec cet appareil.';
  }

  @override
  String get pairRequestUnverified =>
      'Cette empreinte a été fournie par l’autre appareil et non observée depuis son certificat TLS. Confirmez-la par un autre canal avant d’approuver.';

  @override
  String get pairRequestInstruction =>
      'N’approuvez que si elle correspond à l’empreinte du certificat dans les Paramètres de l’expéditeur.';

  @override
  String get transferCompleteTitle => 'Transfert terminé';

  @override
  String transferCompleteMessage(num count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0 envoyés à $peer.';
  }

  @override
  String get sectionThisDevice => 'Cet appareil';

  @override
  String get sectionUpdates => 'Mises à jour';

  @override
  String get sectionAppearance => 'Apparence';

  @override
  String get sectionSharing => 'Partage';

  @override
  String get sectionConnectionHelp => 'Aide à la connexion';

  @override
  String get sectionKeyboardShortcuts => 'Raccourcis clavier';

  @override
  String get shortcutsIntro =>
      'Utilisez ces raccourcis pour naviguer entre les sections :';

  @override
  String get noDevicesHint =>
      'Les deux appareils doivent être sur le même Wi-Fi. Si la découverte est bloquée, utilisez Appairer pour scanner un code ou saisir une adresse manuellement.';

  @override
  String get openConnectionHelp => 'Aide à la connexion';

  @override
  String get searchSettings => 'Rechercher dans les paramètres';

  @override
  String get noSettingsFound => 'Aucun paramètre correspondant';

  @override
  String get searchKeywordsThisDevice =>
      'nom, appareil, empreinte, identité, renommer';

  @override
  String get searchKeywordsUpdates =>
      'mise à jour, mises à jour, version, télécharger, version, github';

  @override
  String get searchKeywordsAppearance =>
      'thème, langue, couleur, couleurs, contraste, retours haptiques, sombre, clair';

  @override
  String get searchKeywordsSharing =>
      'dossier, téléchargement, découverte, diffusion, notifications, minimisé';

  @override
  String get searchKeywordsConnectionHelp =>
      'pare-feu, connexion, aide, wifi, réseau, port, dépannage';

  @override
  String get searchKeywordsKeyboardShortcuts =>
      'clavier, raccourci, raccourcis, ctrl, touches';

  @override
  String get haptics => 'Retours haptiques';

  @override
  String get hapticsSubtitle =>
      'Retours subtils lors des actions et transferts';

  @override
  String get reconnecting => 'Connexion perdue — reconnexion…';

  @override
  String get resuming => 'Reprise depuis le dernier octet reçu';

  @override
  String get retryTransfer => 'Réessayer le transfert';

  @override
  String get shareViaBrowser => 'Partager via le navigateur';

  @override
  String get browserShareTitle => 'Ouvrez ce lien sur l’autre appareil';

  @override
  String get browserShareHint =>
      'Les deux appareils doivent être sur le même Wi-Fi. Votre navigateur peut avertir sur le certificat auto-signé — comparez l’empreinte affichée sur l’appareil récepteur avant de continuer.';

  @override
  String get browserShareExpiry => 'Ce lien expire dans 30 minutes.';

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get linkCopied => 'Lien copié dans le presse-papiers';

  @override
  String shortcutRow(String label, String keys) {
    return '$label — $keys';
  }

  @override
  String get deviceNameTitle => 'Nom de l’appareil';

  @override
  String get deviceNameLabel => 'Nom';

  @override
  String get softwareUpdate => 'Mise à jour logicielle';

  @override
  String get updateChecking => 'Recherche de mises à jour…';

  @override
  String updateAvailableShort(String version, String time) {
    return 'La version $version est disponible$time';
  }

  @override
  String updateUpToDate(String version, String time) {
    return 'À jour · Wishare $version$time';
  }

  @override
  String updateCheckError(String error) {
    return 'Impossible de vérifier · $error';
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
    return 'Téléchargement de $version · voir vos Téléchargements';
  }

  @override
  String get downloadStartFailed => 'Impossible de démarrer le téléchargement';

  @override
  String get downloadLinkUnavailable => 'Lien de téléchargement indisponible';

  @override
  String get downloadOpenFailed =>
      'Impossible d’ouvrir la page de téléchargement';

  @override
  String updateDialogTitle(String version) {
    return 'Mise à jour disponible · $version';
  }

  @override
  String get releaseNotesFallback =>
      'Une nouvelle version de Wishare est prête à être téléchargée.';

  @override
  String get latestVersion => 'Vous utilisez la dernière version';

  @override
  String get checkFailed => 'Impossible de vérifier les mises à jour';

  @override
  String get checkNow => 'Vérifier maintenant';

  @override
  String get checkOnStartup => 'Vérifier au démarrage';

  @override
  String get contactsGithub => 'Consulte GitHub pour les nouvelles versions';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get dynamicColor => 'Couleur dynamique';

  @override
  String get dynamicColorSubtitle => 'Utiliser les couleurs du thème système';

  @override
  String get contrast => 'Contraste';

  @override
  String get contrastStandard => 'Standard';

  @override
  String get contrastMedium => 'Moyen';

  @override
  String get contrastHigh => 'Élevé';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Système';

  @override
  String get downloadFolder => 'Dossier de téléchargement';

  @override
  String get notSet => 'Non défini';

  @override
  String get deviceDiscovery => 'Découverte des appareils';

  @override
  String get deviceDiscoverySubtitle =>
      'Trouver et afficher les appareils à proximité';

  @override
  String get broadcastPresence => 'Diffuser sa présence';

  @override
  String get broadcastPresenceSubtitle =>
      'Permettre aux autres appareils de trouver celui-ci';

  @override
  String get autoAccept => 'Acceptation automatique des appareils appariés';

  @override
  String get autoAcceptSubtitle =>
      'Ignorer la confirmation pour les appareils déjà appariés';

  @override
  String get notifications => 'Notifications';

  @override
  String get startMinimized => 'Démarrer minimisé (ordinateur)';

  @override
  String get connectionHelpTitle => 'Si les appareils ne se voient pas';

  @override
  String get connectionAdviceWindows =>
      'Autorisez Wishare dans le Pare-feu Windows Defender sur les réseaux privés. Les ports TCP 45821 et UDP 45821/5353 doivent être autorisés. Les deux appareils doivent être sur le même réseau.';

  @override
  String get connectionAdviceLinux =>
      'Autorisez UDP 45821 et 5353 ainsi que TCP 45821 dans votre pare-feu (par exemple : sudo ufw allow 45821/udp). Si la multicast est filtrée, utilisez le code QR ou saisissez manuellement l’adresse IP de l’autre appareil.';

  @override
  String get connectionAdviceMobile =>
      'Gardez les deux appareils sur le même réseau Wi-Fi et désactivez les données mobiles pendant la configuration. Si la découverte est filtrée, scannez le code d’appairage ou saisissez manuellement l’adresse IP de l’autre appareil.';

  @override
  String appVersionFooter(String version) {
    return 'Wishare $version · réseau local uniquement';
  }

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get filesAndFolders => 'Fichiers et dossiers';

  @override
  String get files => 'Fichiers';

  @override
  String get folder => 'Dossier';

  @override
  String totalSize(String size) {
    return 'Total : $size';
  }

  @override
  String get sendingProgress => 'Progression de l’envoi';

  @override
  String get tapDeviceHint =>
      'Touchez un appareil ci-dessous pour envoyer ces éléments';

  @override
  String get sendTo => 'Envoyer à';

  @override
  String get scanAgain => 'Rescanner';

  @override
  String get scanningDevices => 'Recherche d’appareils à proximité…';

  @override
  String get scanningDevicesSemantics => 'Recherche d’appareils à proximité';

  @override
  String lastScan(String time) {
    return 'Dernière recherche : $time';
  }

  @override
  String scanFailed(Object error) {
    return 'Échec de la recherche : $error';
  }

  @override
  String discoveryError(String error) {
    return 'Découverte : $error';
  }

  @override
  String get noDevicesSemantics =>
      'Aucun appareil trouvé. Utilisez le bouton Appairer pour en ajouter un.';

  @override
  String get noDevices =>
      'Aucun appareil trouvé. Utilisez le bouton Appairer pour en ajouter un.';

  @override
  String get dropOverlay => 'Déposez des fichiers ou dossiers à envoyer';

  @override
  String get dropZoneSemantics => 'Déposez des fichiers ou dossiers ici';

  @override
  String get dropZoneText => 'Glissez des fichiers ou dossiers ici';

  @override
  String get errorSemantics => 'Erreur';

  @override
  String dropReadError(Object error) {
    return 'Impossible de lire les éléments déposés : $error';
  }

  @override
  String folderReadError(Object error) {
    return 'Impossible de lire le dossier : $error';
  }

  @override
  String get pairedDevice => 'appareil appairé';

  @override
  String get nearbyDevice => 'appareil à proximité';

  @override
  String deviceAddress(String address) {
    return 'Adresse $address';
  }

  @override
  String get chooseFilesFirst =>
      'Choisissez d’abord des fichiers ou un dossier, puis touchez un appareil.';

  @override
  String get pairingCancelled => 'Demande d’appairage annulée';

  @override
  String get noVerifiedFingerprint =>
      'Aucune empreinte vérifiée pour cet appareil. Utilisez Appairer → scanner le code ou saisir ses informations manuellement.';

  @override
  String pairedWith(String name) {
    return 'Appairé avec $name';
  }

  @override
  String couldNotPair(Object error) {
    return 'Impossible d’appairer : $error';
  }

  @override
  String get phaseConnecting => 'Connexion';

  @override
  String get phaseWaitingReceiver => 'En attente du récepteur';

  @override
  String get phaseTransferring => 'Transfert en cours';

  @override
  String get phasePaused => 'En pause';

  @override
  String get pauseTransfer => 'Mettre le transfert en pause';

  @override
  String get resumeTransfer => 'Reprendre le transfert';

  @override
  String get phaseReceiving => 'Réception en cours';

  @override
  String transferFailed(String message) {
    return 'Transfert échoué : $message';
  }

  @override
  String get receiverDeclined => 'Le récepteur a refusé le transfert';

  @override
  String get receiverCancelled => 'Le récepteur a annulé le transfert';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String removeItem(String name) {
    return 'Retirer $name';
  }

  @override
  String moreItems(num count) {
    return '+ $count de plus';
  }

  @override
  String get nothingToReceive => 'Rien à recevoir pour l’instant';

  @override
  String get receiveEmptyMessage =>
      'Les transferts entrants des appareils appairés apparaîtront ici. Vous décidez d’accepter chacun d’eux.';

  @override
  String get pairADevice => 'Appairer un appareil';

  @override
  String get waitingApproval => 'En attente de votre approbation';

  @override
  String fromPeer(String peer) {
    return 'De $peer';
  }

  @override
  String get receivingNow => 'Réception en cours';

  @override
  String get cancelTransfer => 'Annuler le transfert';

  @override
  String receivingProgress(String peer) {
    return 'Réception depuis $peer';
  }

  @override
  String get transferProgress => 'Progression du transfert';

  @override
  String progressBytes(String transferred, String total) {
    return '$transferred sur $total';
  }

  @override
  String get etaPrefix => 'Fin estimée';

  @override
  String get etaSecondsUnit => 's';

  @override
  String get etaMinutesUnit => 'min';

  @override
  String get etaHoursUnit => 'h';

  @override
  String get filterAll => 'Tous';

  @override
  String get filterSent => 'Envoyés';

  @override
  String get filterReceived => 'Reçus';

  @override
  String get selectTransfer =>
      'Sélectionnez un transfert pour voir ses détails';

  @override
  String get searchHistory => 'Rechercher dans l’historique';

  @override
  String get noTransfersFound => 'Aucun transfert correspondant';

  @override
  String get sortHistory => 'Trier l’historique';

  @override
  String get sortNewest => 'Plus récents d’abord';

  @override
  String get sortOldest => 'Plus anciens d’abord';

  @override
  String get sortLargest => 'Plus volumineux d’abord';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get yesterday => 'Hier';

  @override
  String get sendAgain => 'Renvoyer';

  @override
  String get resendFilesMissing => 'Ces fichiers ne sont plus sur cet appareil';

  @override
  String get noTransfers => 'Aucun transfert pour l’instant';

  @override
  String get noSentTransfers => 'Aucun transfert envoyé';

  @override
  String get noReceivedTransfers => 'Aucun transfert reçu';

  @override
  String get statusDone => 'Terminé';

  @override
  String get statusFailed => 'Échoué';

  @override
  String get statusStopped => 'Arrêté';

  @override
  String get statusActive => 'Actif';

  @override
  String statusSemantics(String status) {
    return 'Statut : $status';
  }

  @override
  String historyItemSummary(num count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0 · $size';
  }

  @override
  String get cancelTransferQuestion => 'Annuler le transfert ?';

  @override
  String cancelTransferBody(String peer) {
    return 'Le transfert vers $peer sera arrêté et les fichiers partiellement reçus seront supprimés.';
  }

  @override
  String get keepGoing => 'Continuer';

  @override
  String get transferCancelled => 'Transfert annulé';

  @override
  String get transferDetails => 'Détails du transfert';

  @override
  String couldNotOpen(String path) {
    return 'Impossible d’ouvrir $path';
  }

  @override
  String get scanTitle => 'Scanner le code d’appairage';

  @override
  String get scanCodeTooltip => 'Scanner un code';

  @override
  String get enterDetailsManually => 'Saisir les informations manuellement';

  @override
  String get showMyCode => 'Afficher mon code';

  @override
  String get cameraUnavailable => 'Caméra indisponible';

  @override
  String get scanInstruction =>
      'Visez le code d’appairage affiché sur l’autre appareil.';

  @override
  String get enterPairingDetails => 'Saisir les informations d’appairage';

  @override
  String get manualIntro =>
      'Lisez le PIN et l’empreinte sur l’écran d’appairage de l’autre appareil.';

  @override
  String get noCameraIntro =>
      'La scan de caméra n’est pas disponible sur cette plateforme. Demandez à l’appareil récepteur d’afficher son code d’appairage, puis saisissez son adresse IP, son PIN et son empreinte ci-dessous.';

  @override
  String get ipAddress => 'Adresse IP';

  @override
  String get port => 'Port';

  @override
  String get pinLabel => 'PIN à 6 chiffres';

  @override
  String get fetchFingerprint => 'Récupérer l’empreinte depuis l’appareil';

  @override
  String get defaultDeviceName => 'Appareil Wishare';

  @override
  String get enterLanAddress =>
      'Saisissez l’adresse IPv4 LAN de l’autre appareil';

  @override
  String fetchFailed(Object error) {
    return 'Impossible de joindre l’appareil : $error';
  }

  @override
  String get validFingerprint =>
      'Saisissez une empreinte de certificat valide de 64 caractères';

  @override
  String get validPort => 'Saisissez un numéro de port valide';

  @override
  String get connectTitle => 'Se connecter à cet appareil ?';

  @override
  String nameField(String name) {
    return 'Nom : $name';
  }

  @override
  String addressField(String host, num port) {
    return 'Adresse : $host:$port';
  }

  @override
  String get confirmFingerprintWarning =>
      'Ne continuez que si cette empreinte correspond à celle affichée sur l’autre appareil.';

  @override
  String get connect => 'Connecter';

  @override
  String get pairedSuccessfully => 'Appareil appairé avec succès';

  @override
  String pairingFailed(Object error) {
    return 'Échec de l’appairage : $error';
  }

  @override
  String get showPairingCode => 'Afficher le code d’appairage';

  @override
  String get letOtherScan => 'Laissez l’autre appareil scanner ce code';

  @override
  String get pairingIntro =>
      'Générez ce code sur l’appareil qui recevra les fichiers, puis scannez-le depuis l’appareil expéditeur. Il contient l’adresse LAN et l’empreinte du certificat de cet appareil.';

  @override
  String get generatePairingCode => 'Générer le code d’appairage';

  @override
  String get orEnterPin => 'Ou saisissez ce PIN';

  @override
  String get newCode => 'Nouveau code';

  @override
  String get trayPair => 'Appairer un appareil';

  @override
  String get traySettings => 'Paramètres';

  @override
  String get trayShow => 'Afficher Wishare';

  @override
  String get trayExit => 'Quitter';

  @override
  String notificationIncoming(String sender) {
    return 'Entrant de $sender';
  }

  @override
  String notificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
    );
    return '$_temp0 en attente de votre approbation';
  }

  @override
  String get notificationChannelName => 'Transferts entrants';

  @override
  String get notificationChannelDescription =>
      'Quelqu’un souhaite vous envoyer des fichiers';

  @override
  String get downloadLabel => 'Télécharger';

  @override
  String get viewRelease => 'Voir la version';

  @override
  String get searchingDevices => 'Recherche d\'appareils…';

  @override
  String get undo => 'Annuler';

  @override
  String get selectionCleared => 'Sélection effacée';

  @override
  String get dropZoneBrowseHint => 'ou cliquez pour parcourir';
}
