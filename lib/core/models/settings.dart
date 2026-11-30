import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:path_provider/path_provider.dart';

import '../theme/wishare_theme.dart';
import 'parse_helpers.dart';

class _UnsetLocale {
  const _UnsetLocale();
}

const _unsetLocale = _UnsetLocale();

class AppSettings {
  const AppSettings({
    required this.deviceName,
    this.locale,
    required this.themeMode,
    required this.dynamicColor,
    required this.contrast,
    required this.downloadDirectory,
    required this.discoveryEnabled,
    required this.broadcastEnabled,
    required this.notificationsEnabled,
    this.autoAcceptPaired = false,
    required this.hapticsEnabled,
    required this.startMinimized,
    required this.autoUpdateCheck,
    required this.maxFolderDepth,
    required this.maxFiles,
    required this.maxTransferBytes,
  });

  final String deviceName;

  /// Nullable so a null value means "follow the system locale". A sentinel is
  /// used in [copyWith] so callers can also clear a previously chosen locale.
  final String? locale;
  final ThemeMode themeMode;
  final bool dynamicColor;
  final WiContrast contrast;
  final String? downloadDirectory;
  final bool discoveryEnabled;
  final bool broadcastEnabled;
  final bool notificationsEnabled;

  /// Auto-accept incoming offers from already-paired devices only. Off by
  /// default: accepting a file from a nearby device is a user decision.
  final bool autoAcceptPaired;

  /// My design decision: subtle haptic feedback is on by default and can be
  /// turned off for users who prefer a silent, still experience.
  final bool hapticsEnabled;
  final bool startMinimized;

  /// My design decision (not in M3): the one outbound internet call gets an
  /// explicit opt-out, since the rest of Wishare is LAN-only.
  final bool autoUpdateCheck;
  final int maxFolderDepth;
  final int maxFiles;
  final int maxTransferBytes;

  /// My design decision: safe defaults for folder traversal limits.
  static AppSettings initial(String fallbackDirectory) => AppSettings(
    deviceName: 'Wishare device',
    locale: null,
    themeMode: ThemeMode.system,
    dynamicColor: true,
    contrast: WiContrast.standard,
    downloadDirectory: fallbackDirectory,
    discoveryEnabled: true,
    broadcastEnabled: true,
    notificationsEnabled: true,
    autoAcceptPaired: false,
    hapticsEnabled: true,
    startMinimized: false,
    autoUpdateCheck: true,
    maxFolderDepth: 32,
    maxFiles: 10000,
    maxTransferBytes: 20 * 1024 * 1024 * 1024,
  );

  static Future<String> defaultDownloadDirectory() async {
    final dir =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    return '${dir.path}${Platform.pathSeparator}wishare';
  }

  AppSettings copyWith({
    String? deviceName,
    Object? locale = _unsetLocale,
    ThemeMode? themeMode,
    bool? dynamicColor,
    WiContrast? contrast,
    String? downloadDirectory,
    bool? discoveryEnabled,
    bool? broadcastEnabled,
    bool? notificationsEnabled,
    bool? autoAcceptPaired,
    bool? hapticsEnabled,
    bool? startMinimized,
    bool? autoUpdateCheck,
    int? maxFolderDepth,
    int? maxFiles,
    int? maxTransferBytes,
  }) {
    return AppSettings(
      deviceName: deviceName ?? this.deviceName,
      locale: identical(locale, _unsetLocale) ? this.locale : locale as String?,
      themeMode: themeMode ?? this.themeMode,
      dynamicColor: dynamicColor ?? this.dynamicColor,
      contrast: contrast ?? this.contrast,
      downloadDirectory: downloadDirectory ?? this.downloadDirectory,
      discoveryEnabled: discoveryEnabled ?? this.discoveryEnabled,
      broadcastEnabled: broadcastEnabled ?? this.broadcastEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoAcceptPaired: autoAcceptPaired ?? this.autoAcceptPaired,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      startMinimized: startMinimized ?? this.startMinimized,
      autoUpdateCheck: autoUpdateCheck ?? this.autoUpdateCheck,
      maxFolderDepth: maxFolderDepth ?? this.maxFolderDepth,
      maxFiles: maxFiles ?? this.maxFiles,
      maxTransferBytes: maxTransferBytes ?? this.maxTransferBytes,
    );
  }

  Map<String, dynamic> toJson() => {
    'deviceName': deviceName,
    'locale': locale,
    'themeMode': themeMode.name,
    'dynamicColor': dynamicColor,
    'contrast': contrast.name,
    'downloadDirectory': downloadDirectory,
    'discoveryEnabled': discoveryEnabled,
    'broadcastEnabled': broadcastEnabled,
    'notificationsEnabled': notificationsEnabled,
    'autoAcceptPaired': autoAcceptPaired,
    'hapticsEnabled': hapticsEnabled,
    'startMinimized': startMinimized,
    'autoUpdateCheck': autoUpdateCheck,
    'maxFolderDepth': maxFolderDepth,
    'maxFiles': maxFiles,
    'maxTransferBytes': maxTransferBytes,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json, String fallback) {
    final depth = integer(json['maxFolderDepth'], 32);
    final files = integer(json['maxFiles'], 10000);
    final bytes = integer(json['maxTransferBytes'], 20 * 1024 * 1024 * 1024);
    return AppSettings(
      deviceName: text(json['deviceName']) ?? 'Wishare device',
      locale: text(json['locale']),
      themeMode:
          enumByName(ThemeMode.values, json['themeMode']) ?? ThemeMode.system,
      dynamicColor: boolean(json['dynamicColor'], true),
      contrast:
          enumByName(WiContrast.values, json['contrast']) ??
          WiContrast.standard,
      downloadDirectory: text(json['downloadDirectory']) ?? fallback,
      discoveryEnabled: boolean(json['discoveryEnabled'], true),
      broadcastEnabled: boolean(json['broadcastEnabled'], true),
      notificationsEnabled: boolean(json['notificationsEnabled'], true),
      autoAcceptPaired: boolean(json['autoAcceptPaired'], false),
      hapticsEnabled: boolean(json['hapticsEnabled'], true),
      startMinimized: boolean(json['startMinimized'], false),
      // Preferences written by 0.2.x have no key: keep checking by default.
      autoUpdateCheck: boolean(json['autoUpdateCheck'], true),
      maxFolderDepth: depth < 1 ? 32 : (depth > 128 ? 128 : depth),
      maxFiles: files < 1 ? 10000 : (files > 100000 ? 100000 : files),
      maxTransferBytes: bytes < 1 ? 20 * 1024 * 1024 * 1024 : bytes,
    );
  }
}
