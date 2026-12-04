# Wishare privacy policy

_Last updated: 2026-12-02_

Wishare is a **LAN-only, peer-to-peer** file and folder sharing app. It has no
cloud service, no accounts, no analytics, no advertising, no tracking, and no
telemetry.

## What stays on your device

Everything. Files you pick, folders, transfer history, pairing keys, settings,
and the local self-signed TLS certificate are stored on your own device(s).
Received files are written to a folder you control.

## What crosses the network

Wishare transfers data **only between devices you explicitly pair with on your
local network** (LAN). Transfers use HTTPS with a self-signed P-256 certificate
and trust-on-first-use fingerprint pinning; you confirm the certificate
fingerprint when pairing. Discovery uses mDNS (`_wishare._tcp.local`) and a UDP
broadcast heartbeat on your local network. Nothing is sent to the developer or
to any third-party server.

## Permissions

- **Internet / network state / Wi-Fi state / Wi-Fi multicast**: to talk to
  paired peers on your LAN and run discovery. No internet egress is required.
- **Camera** (Android): only to scan a pairing QR code. No images are stored.
- **Notifications** (Android): to show transfer offers/results. Contents stay
  on-device.
- **Foreground service / data sync** (Android): to keep an active transfer
  alive in the background.

## Updates

Depending on how you installed Wishare, update checks work differently:

- **GitHub / sideload builds**: the app checks the public GitHub Releases API
  (`https://api.github.com/repos/ibro-3/wishare/releases/latest`) once on
  startup (opt-out in Settings) and when you tap **Check now**. No personal
  data is sent; GitHub sees only an anonymous HTTPS request with a
  `wishare-update-checker` user agent. Downloads open in your browser or, on
  Android, are enqueued in the system DownloadManager.
- **Google Play builds**: the in-app updater is **disabled**; updates come
  only from Google Play.
- **winget builds**: the in-app updater is **disabled**; updates come only
  from `winget upgrade`.

## Children

Wishare is not directed at children and collects no data from anyone.

## Contact

Privacy questions: open an issue at
<https://github.com/ibro-3/wishare/issues>. The canonical online version of
this policy is hosted at <https://wishare.app/privacy> (this file is the
source of truth; keep both in sync).
