# winget packaging

Templates for a **winget-pkgs** submission. `PackageIdentifier`
`dev.ibro.Wishare` and `Publisher` `dev.ibro` are proposed defaults — confirm
them against `microsoft/winget-pkgs` before your first submission; they must
then stay stable. Confirm the `ManifestVersion` schema number from winget-pkgs
(these say `1.10.0`).

## Packaging type

**Portable zip.** Reuses the release artifact
`wishare-<version>-windows-x64.zip` (`InstallerType: zip` +
`NestedInstallerType: portable`, `wishare.exe`, alias `wishare`, x64, Windows
10 1809+). No installer, no admin, no silent switches. In-app self-update is
disabled in winget builds (`--dart-define=IN_APP_UPDATER=false`); users update
with `winget upgrade dev.ibro.Wishare`.

A future **MSIX** variant would use `InstallerType: msix` with a signed package
(see `../msix_config.yaml`); note MSIX sandboxing needs `runFullTrust` +
`privateNetworkClientServer` for LAN/mDNS and can register the `wishare://`
protocol.

## CI

`.github/workflows/release.yml` (`winget` job) substitutes `__VERSION__`,
`__URL__`, `__SHA256__`, `__TAG__` (and `__REPO__` where present) into these
templates from the just-built Windows zip + its SHA-256, emitting
`winget-out/dev.ibro.Wishare/<version>/`.

## Manual

```pwsh
# from a release, or from a local `flutter build windows --release` +
# Compress-Archive, fill __URL__/__SHA256__, then:
winget validate --manifest <dir>
winget install --manifest <dir> --architecture x64
winget uninstall dev.ibro.Wishare
# or use wingetcreate / komac to generate + submit a PR to winget-pkgs
```
