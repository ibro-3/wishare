/// Compile-time release channel flags.
///
/// Store builds must not ship an in-app updater:
///
/// - **Google Play** policy only allows updates through Play's own mechanism;
///   an app distributed via Play must not download or install its own updates
///   from elsewhere (and `REQUEST_INSTALL_PACKAGES`/external APK downloads are
///   disallowed).
/// - **winget** owns the installed files; an in-app self-update would fight
///   `winget upgrade`.
///
/// Build store artifacts with:
///
/// ```sh
/// flutter build appbundle --release --dart-define=IN_APP_UPDATER=false
/// flutter build windows --release --dart-define=IN_APP_UPDATER=false
/// ```
///
/// The default (`true`) keeps the GitHub-Releases updater for sideloaded and
/// GitHub-distributed builds.
library;

/// Whether the app may check for updates outside the platform store and offer
/// to download/install them itself.
const bool kInAppUpdaterEnabled = bool.fromEnvironment(
  'IN_APP_UPDATER',
  defaultValue: true,
);

/// Suggested `winget upgrade` invocation surfaced when in-app updating is off.
const String kWingetUpgradeCommand = 'winget upgrade dev.ibro.Wishare';
