# Packaging templates

These are starting points, not verified builds in this environment.

## Release channels

- **GitHub Releases** (default): release CI builds a **signed Android App
  Bundle** + APKs, Windows zip, Linux zip; in-app updater enabled.
- **Google Play** (`flutter build appbundle --release
  --dart-define=IN_APP_UPDATER=false`): in-app self-update **disabled** (Play
  policy); updates via Play. See `packaging/play/`.
- **winget** (`flutter build windows --release
  --dart-define=IN_APP_UPDATER=false`): portable zip; in-app self-update
  **disabled**; `winget upgrade`. See `packaging/winget/`.

Store listing/legal assets: root `LICENSE` (MIT — confirm), `PRIVACY.md`
(+ hosted `https://wishare.app/privacy`), `CHANGELOG.md`.

## Linux (.desktop / Flatpak)

`wishare.desktop` installs the launcher entry; the hicolor icon is already
copied into the release bundle by `linux/CMakeLists.txt`.

```bash
flutter build linux --release
cp packaging/wishare.desktop ~/.local/share/applications/
flatpak-builder --user --install build-dir packaging/flatpak/wishare.yml
```

The Flatpak manifest assumes a prebuilt release bundle. A fully sandboxed
Flutter build needs the Flutter SDK as an additional module.

## Debian (.deb)

Use `fpm` (or equivalent) over `build/linux/x64/release/bundle`:

```bash
fpm -s dir -t deb -n wishare -v 0.7.0 \
  --prefix /opt/wishare \
  -C build/linux/x64/release/bundle . \
  --desktop-entry packaging/wishare.desktop
```

## Windows (MSIX)

`msix_config.yaml` is a template for the `msix` package. Add it as a dev
dependency, set `publisher` (`CN=...`) to match your signing certificate,
supply a signing certificate, then:

```bash
flutter build windows --release
dart run msix:create --config packaging/msix_config.yaml
```

MSIX sandboxing requires `runFullTrust` + `privateNetworkClientServer` for LAN
and mDNS. Currently release CI ships a **portable Windows zip**, which is the
winget path; MSIX is optional.

## Android (Play)

Release signing reads `WISHARE_KEYSTORE_PATH`, `WISHARE_STORE_PASSWORD`,
`WISHARE_KEY_ALIAS` and `WISHARE_KEY_PASSWORD`. Without them, local release
builds use the debug key. **CI requires a stable keystore** (see
`.github/workflows/release.yml`, `WISHARE_KEYSTORE_B64` + `WISHARE_*`
secrets); never commit it. Upload `.aab`, not APK, to Play. Keep
`versionCode` strictly increasing and in sync with pubspec `+N`.
