// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get pageNotFound => 'Página no encontrada';

  @override
  String get goToSend => 'Ir a Enviar';

  @override
  String get appTitle => 'Wishare';

  @override
  String get navSend => 'Enviar';

  @override
  String get navReceive => 'Recibir';

  @override
  String get navHistory => 'Historial';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get settingsUpdateTooltip => 'Ajustes, actualización disponible';

  @override
  String get pair => 'Vincular';

  @override
  String get done => 'Hecho';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get decline => 'Rechazar';

  @override
  String get approve => 'Aprobar';

  @override
  String get accept => 'Aceptar';

  @override
  String get retry => 'Reintentar';

  @override
  String get later => 'Después';

  @override
  String get change => 'Cambiar';

  @override
  String get openFolder => 'Abrir carpeta';

  @override
  String get openFile => 'Abrir archivo';

  @override
  String get loading => 'Cargando';

  @override
  String get certificateFingerprintLabel => 'Huella del certificado';

  @override
  String certificateFingerprintShort(String fingerprint) {
    return 'Certificado $fingerprint';
  }

  @override
  String networkError(Object error) {
    return 'Error de red: $error';
  }

  @override
  String get pairRequestTitle => 'Solicitud de vinculación';

  @override
  String pairRequestMessage(String name) {
    return '$name quiere vincularse con este dispositivo.';
  }

  @override
  String get pairRequestUnverified =>
      'Esta huella fue proporcionada por el otro dispositivo, no observada en su certificado TLS. Confírmala por otro canal antes de aprobar.';

  @override
  String get pairRequestInstruction =>
      'Aprueba solo si coincide con la huella del certificado en los Ajustes del remitente.';

  @override
  String get transferCompleteTitle => 'Transferencia completada';

  @override
  String transferCompleteMessage(num count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0 enviados a $peer.';
  }

  @override
  String get sectionThisDevice => 'Este dispositivo';

  @override
  String get sectionUpdates => 'Actualizaciones';

  @override
  String get sectionAppearance => 'Apariencia';

  @override
  String get sectionSharing => 'Compartir';

  @override
  String get sectionConnectionHelp => 'Ayuda de conexión';

  @override
  String get sectionKeyboardShortcuts => 'Atajos de teclado';

  @override
  String get shortcutsIntro =>
      'Usa estos atajos para moverte entre las secciones:';

  @override
  String get noDevicesHint =>
      'Ambos dispositivos deben estar en la misma Wi-Fi. Si el descubrimiento está bloqueado, usa Vincular para escanear un código o introducir una dirección manualmente.';

  @override
  String get openConnectionHelp => 'Ayuda de conexión';

  @override
  String get searchSettings => 'Buscar ajustes';

  @override
  String get noSettingsFound => 'No hay ajustes coincidentes';

  @override
  String get searchKeywordsThisDevice =>
      'nombre, dispositivo, huella, identidad, renombrar';

  @override
  String get searchKeywordsUpdates =>
      'actualización, actualizaciones, versión, descargar, lanzamiento, github';

  @override
  String get searchKeywordsAppearance =>
      'tema, idioma, color, colores, contraste, hápticos, vibración, oscuro, claro';

  @override
  String get searchKeywordsSharing =>
      'carpeta, descarga, descargas, descubrimiento, difusión, notificaciones, minimizado';

  @override
  String get searchKeywordsConnectionHelp =>
      'cortafuegos, conexión, ayuda, wifi, red, puerto, solución de problemas';

  @override
  String get searchKeywordsKeyboardShortcuts =>
      'teclado, atajo, atajos, ctrl, teclas';

  @override
  String get haptics => 'Respuesta háptica';

  @override
  String get hapticsSubtitle => 'Respuesta sutil en acciones y transferencias';

  @override
  String get reconnecting => 'Conexión perdida: reconectando…';

  @override
  String get resuming => 'Reanudando desde el último byte recibido';

  @override
  String get retryTransfer => 'Reintentar transferencia';

  @override
  String get shareViaBrowser => 'Compartir en el navegador';

  @override
  String get browserShareTitle => 'Abre este enlace en el otro dispositivo';

  @override
  String get browserShareHint =>
      'Ambos dispositivos deben estar en la misma Wi-Fi. El navegador puede avisar sobre el certificado autofirmado: compara la huella mostrada en el dispositivo receptor antes de continuar.';

  @override
  String get browserShareExpiry => 'Este enlace caduca en 30 minutos.';

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get linkCopied => 'Enlace copiado';

  @override
  String shortcutRow(String label, String keys) {
    return '$label — $keys';
  }

  @override
  String get deviceNameTitle => 'Nombre del dispositivo';

  @override
  String get deviceNameLabel => 'Nombre';

  @override
  String get softwareUpdate => 'Actualización de software';

  @override
  String get updateChecking => 'Buscando actualizaciones…';

  @override
  String updateAvailableShort(String version, String time) {
    return 'Versión $version disponible$time';
  }

  @override
  String updateUpToDate(String version, String time) {
    return 'Actualizado · Wishare $version$time';
  }

  @override
  String updateCheckError(String error) {
    return 'No se pudo verificar · $error';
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
    return 'Descargando $version · consulta tus Descargas';
  }

  @override
  String get downloadStartFailed => 'No se pudo iniciar la descarga';

  @override
  String get downloadLinkUnavailable =>
      'El enlace de descarga no está disponible';

  @override
  String get downloadOpenFailed => 'No se pudo abrir la página de descarga';

  @override
  String updateDialogTitle(String version) {
    return 'Actualización disponible · $version';
  }

  @override
  String get releaseNotesFallback =>
      'Hay una nueva versión de Wishare lista para descargar.';

  @override
  String get latestVersion => 'Tienes la última versión';

  @override
  String get checkFailed => 'No se pudo buscar actualizaciones';

  @override
  String get checkNow => 'Buscar ahora';

  @override
  String get checkOnStartup => 'Buscar al iniciar';

  @override
  String get contactsGithub => 'Consulta GitHub para nuevas versiones';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get dynamicColor => 'Color dinámico';

  @override
  String get dynamicColorSubtitle => 'Usar colores del tema del sistema';

  @override
  String get contrast => 'Contraste';

  @override
  String get contrastStandard => 'Estándar';

  @override
  String get contrastMedium => 'Medio';

  @override
  String get contrastHigh => 'Alto';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get downloadFolder => 'Carpeta de descargas';

  @override
  String get notSet => 'Sin configurar';

  @override
  String get deviceDiscovery => 'Descubrimiento de dispositivos';

  @override
  String get deviceDiscoverySubtitle =>
      'Buscar y mostrar dispositivos cercanos';

  @override
  String get broadcastPresence => 'Transmitir presencia';

  @override
  String get broadcastPresenceSubtitle =>
      'Permitir que otros dispositivos encuentren este';

  @override
  String get autoAccept => 'Aceptar automáticamente de dispositivos vinculados';

  @override
  String get autoAcceptSubtitle =>
      'Omitir la confirmación para dispositivos ya vinculados';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get startMinimized => 'Iniciar minimizado (escritorio)';

  @override
  String get connectionHelpTitle => 'Si los dispositivos no se ven entre sí';

  @override
  String get connectionAdviceWindows =>
      'Permite Wishare a través del Firewall de Windows Defender en redes privadas. Se debe permitir TCP 45821 y UDP 45821/5353 entrantes. Ambos dispositivos deben estar en la misma red.';

  @override
  String get connectionAdviceLinux =>
      'Permite UDP 45821 y 5353 y TCP 45821 en tu firewall (por ejemplo: sudo ufw allow 45821/udp). Si se filtra la multidifusión, usa el código QR o introduce la dirección IP del otro dispositivo manualmente.';

  @override
  String get connectionAdviceMobile =>
      'Mantén ambos dispositivos en la misma red Wi-Fi y desactiva los datos móviles durante la configuración. Si se filtra el descubrimiento, escanea el código de vinculación o introduce la dirección IP del otro dispositivo manualmente.';

  @override
  String appVersionFooter(String version) {
    return 'Wishare $version · solo red local';
  }

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get filesAndFolders => 'Archivos y carpetas';

  @override
  String get files => 'Archivos';

  @override
  String get folder => 'Carpeta';

  @override
  String totalSize(String size) {
    return 'Total: $size';
  }

  @override
  String get sendingProgress => 'Progreso del envío';

  @override
  String get tapDeviceHint =>
      'Toca un dispositivo abajo para enviar estos elementos';

  @override
  String get sendTo => 'Enviar a';

  @override
  String get scanAgain => 'Buscar de nuevo';

  @override
  String get scanningDevices => 'Buscando dispositivos cercanos…';

  @override
  String get scanningDevicesSemantics => 'Buscando dispositivos cercanos';

  @override
  String lastScan(String time) {
    return 'Última búsqueda: $time';
  }

  @override
  String scanFailed(Object error) {
    return 'Falló la búsqueda: $error';
  }

  @override
  String discoveryError(String error) {
    return 'Descubrimiento: $error';
  }

  @override
  String get noDevicesSemantics =>
      'No se encontraron dispositivos. Usa el botón Vincular para añadir uno.';

  @override
  String get noDevices =>
      'Aún no se encontraron dispositivos. Usa el botón Vincular para añadir uno.';

  @override
  String get dropOverlay => 'Suelta archivos o carpetas para enviar';

  @override
  String get dropZoneSemantics => 'Suelta archivos o carpetas aquí';

  @override
  String get dropZoneText => 'Arrastra archivos o carpetas aquí';

  @override
  String get errorSemantics => 'Error';

  @override
  String dropReadError(Object error) {
    return 'No se pudieron leer los elementos soltados: $error';
  }

  @override
  String folderReadError(Object error) {
    return 'No se pudo leer la carpeta: $error';
  }

  @override
  String get pairedDevice => 'dispositivo vinculado';

  @override
  String get nearbyDevice => 'dispositivo cercano';

  @override
  String deviceAddress(String address) {
    return 'Dirección $address';
  }

  @override
  String get chooseFilesFirst =>
      'Elige archivos o una carpeta primero, luego toca un dispositivo.';

  @override
  String get pairingCancelled => 'Solicitud de vinculación cancelada';

  @override
  String get noVerifiedFingerprint =>
      'No hay huella verificada para este dispositivo. Usa Vincular → escanear código o introduce sus datos manualmente.';

  @override
  String pairedWith(String name) {
    return 'Vinculado con $name';
  }

  @override
  String couldNotPair(Object error) {
    return 'No se pudo vincular: $error';
  }

  @override
  String get phaseConnecting => 'Conectando';

  @override
  String get phaseWaitingReceiver => 'Esperando al receptor';

  @override
  String get phaseTransferring => 'Transfiriendo';

  @override
  String get phasePaused => 'En pausa';

  @override
  String get pauseTransfer => 'Pausar transferencia';

  @override
  String get resumeTransfer => 'Reanudar transferencia';

  @override
  String get phaseReceiving => 'Recibiendo';

  @override
  String transferFailed(String message) {
    return 'Falló la transferencia: $message';
  }

  @override
  String get receiverDeclined => 'El receptor rechazó la transferencia';

  @override
  String get receiverCancelled => 'El receptor canceló la transferencia';

  @override
  String get clearAll => 'Borrar todo';

  @override
  String removeItem(String name) {
    return 'Eliminar $name';
  }

  @override
  String moreItems(num count) {
    return '+ $count más';
  }

  @override
  String get nothingToReceive => 'Nada que recibir aún';

  @override
  String get receiveEmptyMessage =>
      'Las transferencias entrantes de dispositivos vinculados aparecerán aquí. Tú decides si aceptas cada una.';

  @override
  String get pairADevice => 'Vincular un dispositivo';

  @override
  String get waitingApproval => 'Esperando tu aprobación';

  @override
  String fromPeer(String peer) {
    return 'De $peer';
  }

  @override
  String get receivingNow => 'Recibiendo ahora';

  @override
  String get cancelTransfer => 'Cancelar transferencia';

  @override
  String receivingProgress(String peer) {
    return 'Recibiendo de $peer';
  }

  @override
  String get transferProgress => 'Progreso de la transferencia';

  @override
  String progressBytes(String transferred, String total) {
    return '$transferred de $total';
  }

  @override
  String get etaPrefix => 'Tiempo restante';

  @override
  String get etaSecondsUnit => 's';

  @override
  String get etaMinutesUnit => 'min';

  @override
  String get etaHoursUnit => 'h';

  @override
  String get filterAll => 'Todo';

  @override
  String get filterSent => 'Enviado';

  @override
  String get filterReceived => 'Recibido';

  @override
  String get selectTransfer =>
      'Selecciona una transferencia para ver sus detalles';

  @override
  String get searchHistory => 'Buscar historial';

  @override
  String get noTransfersFound => 'No hay transferencias coincidentes';

  @override
  String get sortHistory => 'Ordenar historial';

  @override
  String get sortNewest => 'Más recientes primero';

  @override
  String get sortOldest => 'Más antiguos primero';

  @override
  String get sortLargest => 'Más grandes primero';

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get sendAgain => 'Enviar de nuevo';

  @override
  String get resendFilesMissing =>
      'Esos archivos ya no están en este dispositivo';

  @override
  String get noTransfers => 'Aún no hay transferencias';

  @override
  String get noSentTransfers => 'Aún no hay transferencias enviadas';

  @override
  String get noReceivedTransfers => 'Aún no hay transferencias recibidas';

  @override
  String get statusDone => 'Completado';

  @override
  String get statusFailed => 'Fallido';

  @override
  String get statusStopped => 'Detenido';

  @override
  String get statusActive => 'Activo';

  @override
  String statusSemantics(String status) {
    return 'Estado: $status';
  }

  @override
  String historyItemSummary(num count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0 · $size';
  }

  @override
  String get cancelTransferQuestion => '¿Cancelar transferencia?';

  @override
  String cancelTransferBody(String peer) {
    return 'La transferencia a $peer se detendrá y se descartarán los archivos parcialmente recibidos.';
  }

  @override
  String get keepGoing => 'Continuar';

  @override
  String get transferCancelled => 'Transferencia cancelada';

  @override
  String get transferDetails => 'Detalles de la transferencia';

  @override
  String couldNotOpen(String path) {
    return 'No se pudo abrir $path';
  }

  @override
  String get scanTitle => 'Escanear código de vinculación';

  @override
  String get scanCodeTooltip => 'Escanear un código';

  @override
  String get enterDetailsManually => 'Introducir datos manualmente';

  @override
  String get showMyCode => 'Mostrar mi código';

  @override
  String get cameraUnavailable => 'Cámara no disponible';

  @override
  String get scanInstruction =>
      'Apunta la cámara al código de vinculación mostrado en el otro dispositivo.';

  @override
  String get enterPairingDetails => 'Introducir datos de vinculación';

  @override
  String get manualIntro =>
      'Lee el PIN y la huella en la pantalla de vinculación del otro dispositivo.';

  @override
  String get noCameraIntro =>
      'El escaneo con cámara no está disponible en esta plataforma. Pide al dispositivo receptor que muestre su código de vinculación y introduce su dirección IP, PIN y huella abajo.';

  @override
  String get ipAddress => 'Dirección IP';

  @override
  String get port => 'Puerto';

  @override
  String get pinLabel => 'PIN de 6 dígitos';

  @override
  String get fetchFingerprint => 'Obtener huella del dispositivo';

  @override
  String get defaultDeviceName => 'Dispositivo Wishare';

  @override
  String get enterLanAddress =>
      'Introduce la dirección IPv4 de LAN del otro dispositivo';

  @override
  String fetchFailed(Object error) {
    return 'No se pudo contactar con el dispositivo: $error';
  }

  @override
  String get validFingerprint =>
      'Introduce una huella de certificado válida de 64 caracteres';

  @override
  String get validPort => 'Introduce un número de puerto válido';

  @override
  String get connectTitle => '¿Conectar con este dispositivo?';

  @override
  String nameField(String name) {
    return 'Nombre: $name';
  }

  @override
  String addressField(String host, num port) {
    return 'Dirección: $host:$port';
  }

  @override
  String get confirmFingerprintWarning =>
      'Continúa solo si esta huella coincide con la mostrada en el otro dispositivo.';

  @override
  String get connect => 'Conectar';

  @override
  String get pairedSuccessfully => 'Dispositivo vinculado correctamente';

  @override
  String pairingFailed(Object error) {
    return 'Falló la vinculación: $error';
  }

  @override
  String get showPairingCode => 'Mostrar código de vinculación';

  @override
  String get letOtherScan => 'Deja que el otro dispositivo escanee este código';

  @override
  String get pairingIntro =>
      'Genera este código en el dispositivo que recibirá los archivos y escanealo desde el dispositivo emisor. Contiene la dirección LAN y la huella del certificado de este dispositivo.';

  @override
  String get generatePairingCode => 'Generar código de vinculación';

  @override
  String get orEnterPin => 'O introduce este PIN';

  @override
  String get newCode => 'Nuevo código';

  @override
  String get trayPair => 'Vincular un dispositivo';

  @override
  String get traySettings => 'Ajustes';

  @override
  String get trayShow => 'Mostrar Wishare';

  @override
  String get trayExit => 'Salir';

  @override
  String notificationIncoming(String sender) {
    return 'Entrante de $sender';
  }

  @override
  String notificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementos',
      one: '1 elemento',
    );
    return '$_temp0 esperando tu aprobación';
  }

  @override
  String get notificationChannelName => 'Transferencias entrantes';

  @override
  String get notificationChannelDescription =>
      'Alguien quiere enviarte archivos';

  @override
  String get downloadLabel => 'Descargar';

  @override
  String get viewRelease => 'Ver versión';

  @override
  String get searchingDevices => 'Buscando dispositivos…';

  @override
  String get undo => 'Deshacer';

  @override
  String get selectionCleared => 'Selección borrada';

  @override
  String get dropZoneBrowseHint => 'o haz clic para explorar';
}
