// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get goToSend => 'الذهاب إلى الإرسال';

  @override
  String get appTitle => 'ويشير';

  @override
  String get navSend => 'إرسال';

  @override
  String get navReceive => 'استقبال';

  @override
  String get navHistory => 'السجل';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsTooltip => 'الإعدادات';

  @override
  String get settingsUpdateTooltip => 'الإعدادات، يوجد تحديث متاح';

  @override
  String get pair => 'اقتران';

  @override
  String get done => 'تم';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get decline => 'رفض';

  @override
  String get approve => 'موافقة';

  @override
  String get accept => 'قبول';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get later => 'لاحقًا';

  @override
  String get change => 'تغيير';

  @override
  String get openFolder => 'فتح المجلد';

  @override
  String get openFile => 'فتح الملف';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get certificateFingerprintLabel => 'بصمة الشهادة';

  @override
  String certificateFingerprintShort(String fingerprint) {
    return 'الشهادة $fingerprint';
  }

  @override
  String networkError(Object error) {
    return 'خطأ في الشبكة: $error';
  }

  @override
  String get pairRequestTitle => 'طلب اقتران';

  @override
  String pairRequestMessage(String name) {
    return 'يريد $name الاقتران بهذا الجهاز.';
  }

  @override
  String get pairRequestUnverified =>
      'تم تقديم هذه البصمة من الجهاز الآخر، وليست مأخوذة من شهادة TLS الخاصة به. تأكد منها بشكل خارجي قبل الموافقة.';

  @override
  String get pairRequestInstruction =>
      'وافق فقط إذا كانت هذه البصمة مطابقة لبصمة الشهادة الظاهرة في إعدادات الجهاز المرسل.';

  @override
  String get transferCompleteTitle => 'اكتمل النقل';

  @override
  String transferCompleteMessage(num count, String peer) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0 أُرسلت إلى $peer.';
  }

  @override
  String get sectionThisDevice => 'هذا الجهاز';

  @override
  String get sectionUpdates => 'التحديثات';

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get sectionSharing => 'المشاركة';

  @override
  String get sectionConnectionHelp => 'مساعدة الاتصال';

  @override
  String get sectionKeyboardShortcuts => 'اختصارات لوحة المفاتيح';

  @override
  String get shortcutsIntro => 'استخدم هذه الاختصارات للتنقل بين الأقسام:';

  @override
  String get noDevicesHint =>
      'يجب أن يكون الجهازان على شبكة Wi-Fi نفسها. إذا حُظر الاكتشاف، استخدم زر الاقتران لمسح رمز أو إدخال عنوان يدويًا.';

  @override
  String get openConnectionHelp => 'مساعدة الاتصال';

  @override
  String get searchSettings => 'ابحث في الإعدادات';

  @override
  String get noSettingsFound => 'لا توجد إعدادات مطابقة';

  @override
  String get searchKeywordsThisDevice =>
      'الاسم، الجهاز، البصمة، الهوية، إعادة التسمية';

  @override
  String get searchKeywordsUpdates =>
      'تحديث، تحديثات، إصدار، تنزيل، إصدار جديد، جيت هاب';

  @override
  String get searchKeywordsAppearance =>
      'سمة، مظهر، لغة، لون، ألوان، تباين، اهتزاز، داكن، فاتح';

  @override
  String get searchKeywordsSharing => 'مجلد، تنزيل، اكتشاف، بث، إشعارات، تصغير';

  @override
  String get searchKeywordsConnectionHelp =>
      'جدار حماية، اتصال، مساعدة، واي فاي، شبكة، منفذ، استكشاف الأخطاء';

  @override
  String get searchKeywordsKeyboardShortcuts =>
      'لوحة المفاتيح، اختصار، اختصارات، ctrl، مفاتيح';

  @override
  String get haptics => 'الملاحظات اللمسية';

  @override
  String get hapticsSubtitle => 'ملاحظات خفيفة عند الإجراءات والنقل';

  @override
  String get reconnecting => 'انقطع الاتصال — جارٍ إعادة الاتصال…';

  @override
  String get resuming => 'جارٍ الاستئناف من آخر بايت تم استلامه';

  @override
  String get retryTransfer => 'إعادة محاولة النقل';

  @override
  String get shareViaBrowser => 'المشاركة عبر المتصفح';

  @override
  String get browserShareTitle => 'افتح هذا الرابط على الجهاز الآخر';

  @override
  String get browserShareHint =>
      'يجب أن يكون الجهازان على شبكة Wi-Fi نفسها. قد يحذّر متصفحك من الشهادة الموقّعة ذاتيًا — قارن البصمة المعروضة على الجهاز المستلم قبل المتابعة.';

  @override
  String get browserShareExpiry => 'ينتهي صلاحية هذا الرابط بعد 30 دقيقة.';

  @override
  String get copyLink => 'نسخ الرابط';

  @override
  String get linkCopied => 'تم نسخ الرابط';

  @override
  String shortcutRow(String label, String keys) {
    return '$label — $keys';
  }

  @override
  String get deviceNameTitle => 'اسم الجهاز';

  @override
  String get deviceNameLabel => 'الاسم';

  @override
  String get softwareUpdate => 'تحديث البرنامج';

  @override
  String get updateChecking => 'جارٍ البحث عن تحديثات…';

  @override
  String updateAvailableShort(String version, String time) {
    return 'الإصدار $version متاح$time';
  }

  @override
  String updateUpToDate(String version, String time) {
    return 'محدّث · ويشير $version$time';
  }

  @override
  String updateCheckError(String error) {
    return 'تعذّر التحقق · $error';
  }

  @override
  String updateIdle(String version) {
    return 'ويشير $version';
  }

  @override
  String downloadTitle(String version) {
    return 'ويشير $version';
  }

  @override
  String downloadStarted(String version) {
    return 'جارٍ تنزيل $version · راجع مجلد التنزيلات';
  }

  @override
  String get downloadStartFailed => 'تعذّر بدء التنزيل';

  @override
  String get downloadLinkUnavailable => 'رابط التنزيل غير متاح';

  @override
  String get downloadOpenFailed => 'تعذّر فتح صفحة التنزيل';

  @override
  String updateDialogTitle(String version) {
    return 'تحديث متاح · $version';
  }

  @override
  String get releaseNotesFallback => 'إصدار جديد من ويشير جاهز للتنزيل.';

  @override
  String get latestVersion => 'أنت تستخدم أحدث إصدار';

  @override
  String get checkFailed => 'تعذّر البحث عن تحديثات';

  @override
  String get checkNow => 'تحقق الآن';

  @override
  String get checkOnStartup => 'التحقق عند التشغيل';

  @override
  String get contactsGithub => 'يتصل بـ GitHub للتحقق من الإصدارات الجديدة';

  @override
  String get theme => 'السمة';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get dynamicColor => 'الألوان الديناميكية';

  @override
  String get dynamicColorSubtitle => 'استخدم ألوان سمة النظام';

  @override
  String get contrast => 'التباين';

  @override
  String get contrastStandard => 'قياسي';

  @override
  String get contrastMedium => 'متوسط';

  @override
  String get contrastHigh => 'مرتفع';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'النظام';

  @override
  String get downloadFolder => 'مجلد التنزيل';

  @override
  String get notSet => 'غير محدد';

  @override
  String get deviceDiscovery => 'اكتشاف الأجهزة';

  @override
  String get deviceDiscoverySubtitle => 'ابحث عن الأجهزة القريبة واعرضها';

  @override
  String get broadcastPresence => 'بث الوجود';

  @override
  String get broadcastPresenceSubtitle =>
      'اسمح للأجهزة الأخرى بالعثور على هذا الجهاز';

  @override
  String get autoAccept => 'قبول تلقائي من الأجهزة المقترنة';

  @override
  String get autoAcceptSubtitle => 'تخطي طلب الموافقة للأجهزة المقترنة بالفعل';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get startMinimized => 'البدء مصغّرًا (سطح المكتب)';

  @override
  String get connectionHelpTitle => 'إذا لم تتمكن الأجهزة من رؤية بعضها';

  @override
  String get connectionAdviceWindows =>
      'اسمح لويشير عبر جدار حماية Windows Defender على الشبكات الخاصة. يجب السماح بـ TCP 45821 و UDP 45821/5353 للوصول الوارد. يجب أن يكون الجهازان على الشبكة نفسها.';

  @override
  String get connectionAdviceLinux =>
      'اسمح بـ UDP 45821 و5353 وTCP 45821 في جدار الحماية (مثلًا: sudo ufw allow 45821/udp). إذا حُظر البث المتعدد، استخدم رمز QR أو أدخل عنوان IP للجهاز الآخر يدويًا.';

  @override
  String get connectionAdviceMobile =>
      'أبقِ الجهازين على شبكة Wi-Fi نفسها وعطّل بيانات الجوال أثناء الإعداد. إذا حُظر الاكتشاف، امسح رمز الاقتران أو أدخل عنوان IP للجهاز الآخر يدويًا.';

  @override
  String appVersionFooter(String version) {
    return 'ويشير $version · الشبكة المحلية فقط';
  }

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get filesAndFolders => 'الملفات والمجلدات';

  @override
  String get files => 'ملفات';

  @override
  String get folder => 'مجلد';

  @override
  String totalSize(String size) {
    return 'الإجمالي: $size';
  }

  @override
  String get sendingProgress => 'تقدم الإرسال';

  @override
  String get tapDeviceHint => 'اضغط على جهاز أدناه لإرسال هذه العناصر';

  @override
  String get sendTo => 'إرسال إلى';

  @override
  String get scanAgain => 'إعادة المسح';

  @override
  String get scanningDevices => 'جارٍ مسح الأجهزة القريبة…';

  @override
  String get scanningDevicesSemantics => 'جارٍ مسح الأجهزة القريبة';

  @override
  String lastScan(String time) {
    return 'آخر مسح: $time';
  }

  @override
  String scanFailed(Object error) {
    return 'فشل المسح: $error';
  }

  @override
  String discoveryError(String error) {
    return 'الاكتشاف: $error';
  }

  @override
  String get noDevicesSemantics =>
      'لم يتم العثور على أجهزة. استخدم زر الاقتران لإضافة جهاز.';

  @override
  String get noDevices =>
      'لم يتم العثور على أجهزة بعد. استخدم زر الاقتران لإضافة جهاز.';

  @override
  String get dropOverlay => 'أفلت الملفات أو المجلدات للإرسال';

  @override
  String get dropZoneSemantics => 'أفلت الملفات أو المجلدات هنا';

  @override
  String get dropZoneText => 'اسحب الملفات أو المجلدات إلى هنا';

  @override
  String get errorSemantics => 'خطأ';

  @override
  String dropReadError(Object error) {
    return 'تعذّت قراءة العناصر المسقوطة: $error';
  }

  @override
  String folderReadError(Object error) {
    return 'تعذّت قراءة المجلد: $error';
  }

  @override
  String get pairedDevice => 'جهاز مقترن';

  @override
  String get nearbyDevice => 'جهاز قريب';

  @override
  String deviceAddress(String address) {
    return 'العنوان $address';
  }

  @override
  String get chooseFilesFirst =>
      'اختر ملفات أو مجلدًا أولًا، ثم اضغط على جهاز.';

  @override
  String get pairingCancelled => 'تم إلغاء طلب الاقتران';

  @override
  String get noVerifiedFingerprint =>
      'لا توجد بصمة موثّقة لهذا الجهاز. استخدم الاقتران ← مسح الرمز أو أدخل بياناته يدويًا.';

  @override
  String pairedWith(String name) {
    return 'تم الاقتران مع $name';
  }

  @override
  String couldNotPair(Object error) {
    return 'تعذّر الاقتران: $error';
  }

  @override
  String get phaseConnecting => 'جارٍ الاتصال';

  @override
  String get phaseWaitingReceiver => 'في انتظار المستلم';

  @override
  String get phaseTransferring => 'جارٍ النقل';

  @override
  String get phasePaused => 'متوقف مؤقتًا';

  @override
  String get pauseTransfer => 'إيقاف النقل مؤقتًا';

  @override
  String get resumeTransfer => 'استئناف النقل';

  @override
  String get phaseReceiving => 'جارٍ الاستقبال';

  @override
  String transferFailed(String message) {
    return 'فشل النقل: $message';
  }

  @override
  String get receiverDeclined => 'رفض المستلم النقل';

  @override
  String get receiverCancelled => 'ألغى المستلم النقل';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String removeItem(String name) {
    return 'إزالة $name';
  }

  @override
  String moreItems(num count) {
    return '+ $count إضافية';
  }

  @override
  String get nothingToReceive => 'لا يوجد شيء لاستقباله بعد';

  @override
  String get receiveEmptyMessage =>
      'ستظهر هنا عمليات النقل الواردة من الأجهزة المقترنة. أنت من يقرر قبول كل منها.';

  @override
  String get pairADevice => 'اقتران جهاز';

  @override
  String get waitingApproval => 'في انتظار موافقتك';

  @override
  String fromPeer(String peer) {
    return 'من $peer';
  }

  @override
  String get receivingNow => 'جارٍ الاستقبال';

  @override
  String get cancelTransfer => 'إلغاء النقل';

  @override
  String receivingProgress(String peer) {
    return 'جارٍ الاستقبال من $peer';
  }

  @override
  String get transferProgress => 'تقدم النقل';

  @override
  String progressBytes(String transferred, String total) {
    return '$transferred من $total';
  }

  @override
  String get etaPrefix => 'الوقت المتبقي';

  @override
  String get etaSecondsUnit => 'ث';

  @override
  String get etaMinutesUnit => 'د';

  @override
  String get etaHoursUnit => 'س';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterSent => 'المرسلة';

  @override
  String get filterReceived => 'المستلمة';

  @override
  String get selectTransfer => 'اختر عملية نقل لعرض تفاصيلها';

  @override
  String get searchHistory => 'ابحث في السجل';

  @override
  String get noTransfersFound => 'لا توجد عمليات نقل مطابقة';

  @override
  String get sortHistory => 'ترتيب السجل';

  @override
  String get sortNewest => 'الأحدث أولًا';

  @override
  String get sortOldest => 'الأقدم أولًا';

  @override
  String get sortLargest => 'الأكبر أولًا';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get sendAgain => 'إرسال مرة أخرى';

  @override
  String get resendFilesMissing => 'لم تعد هذه الملفات موجودة على هذا الجهاز';

  @override
  String get noTransfers => 'لا توجد عمليات نقل بعد';

  @override
  String get noSentTransfers => 'لا توجد عمليات إرسال بعد';

  @override
  String get noReceivedTransfers => 'لا توجد عمليات استقبال بعد';

  @override
  String get statusDone => 'تم';

  @override
  String get statusFailed => 'فشل';

  @override
  String get statusStopped => 'متوقف';

  @override
  String get statusActive => 'نشط';

  @override
  String statusSemantics(String status) {
    return 'الحالة: $status';
  }

  @override
  String historyItemSummary(num count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0 · $size';
  }

  @override
  String get cancelTransferQuestion => 'إلغاء النقل؟';

  @override
  String cancelTransferBody(String peer) {
    return 'سيتوقف النقل إلى $peer وسيتم تجاهل أي ملفات مستلمة جزئيًا.';
  }

  @override
  String get keepGoing => 'المتابعة';

  @override
  String get transferCancelled => 'تم إلغاء النقل';

  @override
  String get transferDetails => 'تفاصيل النقل';

  @override
  String couldNotOpen(String path) {
    return 'تعذّر فتح $path';
  }

  @override
  String get scanTitle => 'مسح رمز الاقتران';

  @override
  String get scanCodeTooltip => 'مسح رمز';

  @override
  String get enterDetailsManually => 'إدخال البيانات يدويًا';

  @override
  String get showMyCode => 'عرض رمزي';

  @override
  String get cameraUnavailable => 'الكاميرا غير متاحة';

  @override
  String get scanInstruction =>
      'وجّه الكاميرا نحو رمز الاقتران المعروض على الجهاز الآخر.';

  @override
  String get enterPairingDetails => 'أدخل بيانات الاقتران';

  @override
  String get manualIntro =>
      'اقرأ رقم PIN والبصمة من شاشة الاقتران على الجهاز الآخر.';

  @override
  String get noCameraIntro =>
      'مسح الكاميرا غير متاح على هذه المنصة. اطلب من الجهاز المستلم عرض رمز الاقتران، ثم أدخل عنوان IP ورقم PIN والبصمة أدناه.';

  @override
  String get ipAddress => 'عنوان IP';

  @override
  String get port => 'المنفذ';

  @override
  String get pinLabel => 'PIN مكون من 6 أرقام';

  @override
  String get fetchFingerprint => 'جلب البصمة من الجهاز';

  @override
  String get defaultDeviceName => 'جهاز ويشير';

  @override
  String get enterLanAddress =>
      'أدخل عنوان IPv4 للجهاز الآخر على الشبكة المحلية';

  @override
  String fetchFailed(Object error) {
    return 'تعذّر الوصول إلى الجهاز: $error';
  }

  @override
  String get validFingerprint => 'أدخل بصمة شهادة صحيحة مكونة من 64 حرفًا';

  @override
  String get validPort => 'أدخل رقم منفذ صالحًا';

  @override
  String get connectTitle => 'الاتصال بهذا الجهاز؟';

  @override
  String nameField(String name) {
    return 'الاسم: $name';
  }

  @override
  String addressField(String host, num port) {
    return 'العنوان: $host:$port';
  }

  @override
  String get confirmFingerprintWarning =>
      'تابع فقط إذا كانت هذه البصمة مطابقة لتلك المعروضة على الجهاز الآخر.';

  @override
  String get connect => 'اتصال';

  @override
  String get pairedSuccessfully => 'تم الاقتران مع الجهاز بنجاح';

  @override
  String pairingFailed(Object error) {
    return 'فشل الاقتران: $error';
  }

  @override
  String get showPairingCode => 'عرض رمز الاقتران';

  @override
  String get letOtherScan => 'دع الجهاز الآخر يمسح هذا الرمز';

  @override
  String get pairingIntro =>
      'أنشئ هذا الرمز على الجهاز الذي سيستقبل الملفات، ثم امسحه من الجهاز المرسل. يحتوي على عنوان الشبكة المحلية وبصمة شهادة هذا الجهاز.';

  @override
  String get generatePairingCode => 'إنشاء رمز اقتران';

  @override
  String get orEnterPin => 'أو أدخل رقم PIN هذا';

  @override
  String get newCode => 'رمز جديد';

  @override
  String get trayPair => 'اقتران جهاز';

  @override
  String get traySettings => 'الإعدادات';

  @override
  String get trayShow => 'إظهار ويشير';

  @override
  String get trayExit => 'خروج';

  @override
  String notificationIncoming(String sender) {
    return 'وارد من $sender';
  }

  @override
  String notificationBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0 في انتظار موافقتك';
  }

  @override
  String get notificationChannelName => 'العمليات الواردة';

  @override
  String get notificationChannelDescription =>
      'أحد الأجهزة يريد إرسال ملفات إليك';

  @override
  String get downloadLabel => 'تنزيل';

  @override
  String get viewRelease => 'عرض الإصدار';

  @override
  String get searchingDevices => 'جارٍ البحث عن الأجهزة…';

  @override
  String get undo => 'تراجع';

  @override
  String get selectionCleared => 'تم مسح التحديد';

  @override
  String get dropZoneBrowseHint => 'أو انقر للتصفح';
}
