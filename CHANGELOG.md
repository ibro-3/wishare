# Changelog

## Unreleased — store readiness (Play Store + winget)

- **In-app updater gated by compile-time `IN_APP_UPDATER`.** Store builds
  (`flutter build appbundle|windows --release --dart-define=IN_APP_UPDATER=false`)
  disable the GitHub-releases update check, update dialog/badge, `AndroidDownloads`
  APK enqueue, and the "check on startup" toggle. **Google Play policy** requires
  updates only via Play; **winget** owns installed files (use `winget upgrade`).
  Default remains enabled for sideload/GitHub builds. Suggested winget command
  surfaced: `winget upgrade dev.ibro.Wishare`.
- **Release CI:** Android job no longer mints a throwaway keystore. Stable
  upload keystore from `WISHARE_KEYSTORE_B64` + `WISHARE_STORE_PASSWORD` +
  `WISHARE_KEY_ALIAS` + `WISHARE_KEY_PASSWORD` secrets; **adds
  `wishare-<version>-android.aab` (App Bundle)** for Play while keeping signed
  APKs. New **`winget` job** emits a versioned **portable-zip winget manifest**
  (`packaging/winget/*`, `InstallerSha256` from the built zip). Windows artifact
  built with `IN_APP_UPDATER=false`.
- **Packaging:** `packaging/winget/` manifests; `packaging/play/` store
  metadata + foreground-service declaration + App-Links `assetlinks.json`
  template; fixed stale `packaging/msix_config.yaml`; `packaging/README.md`.
- **Policy/docs:** added **`LICENSE` (MIT — confirm choice)** and
  **`PRIVACY.md`**; in-app **Privacy policy** link (`https://wishare.app/privacy`,
  host this file; `privacyPolicy` string in all 5 locales); privacy section in
  README; removed stale application-id TODO.
- **App Links:** `https://wishare.app/pair` `autoVerify` needs hosted
  `.well-known/assetlinks.json` (see `packaging/play/assetlinks/`).


## v0.7.0 — M3 Expressive polish and sender cancellation

- Android offer notifications now have Accept and Decline actions that call the
  same network paths as the in-app buttons. The notification payload carries the
  transfer id, so the action targets the exact offer.

M3 Expressive polish:

- Send: distinguishes peer-discovery loading from a genuinely empty list; a
  paired card shows a transferring state and is disabled while pairing/active;
  the Send drop zone is clickable as well as a drag target (and stays usable in
  tests without a Scaffold); on wide windows (≥840dp) Send uses a two-pane
  layout matching Receive/History/Settings; "Clear all" offers Undo.
- Senders can cancel an active transfer beside Pause; a server-side cancel is
  reported as cancelled, not a failed transfer, and is not shown as a false
  error. Pause/resume and reconnecting/resuming/paused phases now render a
  small semantic phase chip on the shared progress row.
- Receive: Accept/Decline are disabled with an inline indicator while the
  decision is in flight (no duplicate taps); error feedback on failure;
  pending offers use a tonal `surfaceContainerLow` container to signal a
  decision is needed (still no third hero moment).
- Navigation rail becomes labelled (extended) at ≥840dp.
- History status chip uses the `WiRadius.small` token instead of a hardcoded
  radius.
- `confirmCancel` now returns whether cancellation was confirmed and accepts
  an `onConfirmed` callback.
- Fix: outgoing `cancelTransfer` now forwards `peer.sessionKey`, so the HMAC
  proof required on `POST /cancel` for PAKE-paired sessions is sent (previously
  a 401). Verified against a real PAKE-paired `WishareServer`.
- Localization: added `searchingDevices`, `undo`, `selectionCleared`,
  `dropZoneBrowseHint` across all five locales.

## v0.6.0 — transfer controls and a larger UI

- Accessibility: added 200% text-scaling coverage for Send, Receive, History
  and Settings; date headings are suppressed under size sorting so they never
  repeat out of order.
- Notifications: pending offer notifications are cleared when the offer is
  accepted, declined, auto-accepted or cancelled, when the app returns to the
  foreground, and when the notification itself is tapped (which also opens the
  Receive tab).
- Auto-accept: an opt-in setting accepts incoming offers from already-paired
  devices without an approval prompt. Off by default; still gated on a valid
  pairing token and all offer validation.
- Transfer controls: either side can now pause an active transfer. The sender
  holds before the next chunk; the receiver holds its in-flight chunk request,
  so no protocol round-trip or polling is needed. Paused transfers keep their
  id and resume from the exact staged byte offset.
- History polish: keyword/localized search, newest/oldest/largest sorting,
  date-grouped rows, and "Send again" for completed incoming transfers (the
  Send branch picks up queued files even while already mounted).
- Localization: added French and German translations; the language picker is
  now a menu so it fits compact windows with six options.
- Navigation polish: Settings sections are deep-linkable (`?section=…`) with a
  working two-pane rail, the tray menu opens pairing/settings directly, and
  Ctrl/⌘+P opens pairing. The duplicate app-bar Settings button was removed.
- Reliability: Settings search matches localized keywords and no longer shows
  a false "no matches" state; dropped or picked duplicate files are ignored.

- Secure handshake: pairing now uses SRP-6a PAKE via pointycastle so the PIN
  never crosses the network. The issued token is bound to the session key with
  an HMAC proof header; legacy clients that still POST the raw PIN keep working.
  Pairing codes require a full 64-character fingerprint and pairing events carry
  an explicit `fingerprintVerified` signal.
- Browser sharing: the sender can host selected files on its HTTPS server behind
  a time-limited, rate-limited code; a QR/link opens a LAN download page in any
  browser. Added `BrowserShareDialog` and a "Share via browser" action.
- Resilience: `WishareClient` retries idempotent status/chunk requests with
  backoff, rebuilds TLS on failure, and tolerates transient accept-poll errors.
  The Send UI shows reconnecting/resuming phases and a Retry action that reuses
  the transfer id so the receiver resumes staged bytes (re-offers are now
  idempotent for the original sender); PAKE keys persist with peers across
  restarts.
- Haptics: new opt-out `hapticsEnabled` setting and subtle feedback on navigation,
  pairing decisions, transfer acceptance and completion.
- Settings UI: contained search with section filtering, larger grouped section
  containers using M3 region/shape roles (20dp outer / 12dp inner), emphasized
  headings, and tertiary/primary container accents on identity and updates.
- Discoverability: the Send empty device list now explains Wi-Fi requirements,
  offers Scan again and a Connection help shortcut; the pairing screen can copy
  its pairing link.
- Localization: added Spanish (`app_es.arb`) as a third language. The Appearance
  language picker now offers System / English / Español / العربية, and the
  locale-resolution helper covers all three languages for tray and notification
  strings. A Settings card now documents the keyboard shortcuts.
- Accessibility: keyboard shortcuts are discoverable in a localized Settings
  disclosure card (Send/Receive/History/Settings).
- Responsive: Settings gains a two-pane layout with an extended navigation rail
  at 840dp and up, the Receive tab shows pending offers and active transfers
  side-by-side, the pairing screen places the QR code beside the PIN and
  fingerprint details, and the manual-entry form pairs related fields into rows
  on wide windows. Fixed History's two-pane decision to follow the parent's
  allocated width via `LayoutBuilder` instead of the whole window, so the
  navigation rail no longer squeezes the detail pane.
- Deep linking: `usePathUrlStrategy()` removes the `#` from web URLs, and an
  Android App Links intent filter handles verified HTTPS pairing links alongside
  the existing `wishare://` scheme.
- M3 Expressive: the Send drop zone and Pair FAB menu now use the bold
  `largeIncreased` (20dp) corner step from the exact radius scale.
- Localization: English and Arabic (RTL) UI strings now come from generated
  `AppLocalizations` ARB files. A **Language** control in Appearance persists the
  chosen locale, and the same locale drives desktop tray menu text and incoming
  offer notifications. Plurals, placeholders and `intl` time formatting replace
  hand-built English sentences, including transfer-rate and ETA units. Screen
  goldens now include an Arabic RTL variant.
- Deep links: `wishare://pair?...` is registered on Android and parsed into a
  prefilled `/scan` form, where the fingerprint is still confirmed before
  pairing. Routes now have names, unknown paths show a recoverable error page,
  and navigation call sites use `goNamed`/`pushNamed`.
- Responsive: the shell's compact/medium decision now uses `LayoutBuilder`, so
  resizing a desktop window moves the bar/rail correctly. Long lists and forms
  are centred with a maximum width, and the Send device list becomes a lazy
  grid when the window is wide enough.
- Navigation: each destination now owns its stack via `StatefulShellRoute`;
  transfer details are a `/history/:id` route with working Back, while the
  wide-screen two-pane layout still selects inline. Routes are named and
  unknown paths show a recoverable error page.
- M3 polish: the Pair FAB opens an expressive menu (Scan / Show my code /
  Enter manually), empty states gain a decorative abstract shape, and the app
  bar shows a device-identity shortcut alongside the update-badged Settings
  action. No third hero moment was added.
- Update checks are startup-only: the 15-minute passive cache is gone, so each
  app start performs one check, and the Settings toggle still disables it.
  There are no daily or weekly timers.

- Send and Receive now share one progress row with the measured rate, ETA and
  semantics, so both tabs describe a transfer the same way.
- The Send tab shows a persistent drop area and a file list with per-item
  removal and **Clear all**; validation errors use the M3 error-container role
  pair. A completed send stays on Send and leaves selection ready for the next
  transfer.
- The Receive tab's empty state offers a **Pair a device** shortcut, pending
  offers list the actual file names, and active transfers expose rate/ETA.
- Fixed a chunking bug that prevented files larger than 256 KiB from being
  sent, and made in-flight offset mismatches resume instead of failing.
- Hardened the receiver: bounded request bodies and declared transfer sizes,
  rate-limited PIN attempts, restricted chunk writes to manifest paths, and
  bound the HTTPS listener to the same LAN address used for discovery.
- Pairing requests now flag fingerprints supplied by the sender's header as
  unverified in the approval prompt instead of presenting them as TLS-observed.
- Reused one HTTPS connection per peer instead of a TLS handshake per chunk,
  moved folder scanning off the UI isolate, and applied the emphasized type
  style to the extended FAB label.
- Refined contrast levels so medium/high never reduce a role pair's readability
  and added measured WCAG ratio tests across several seed colors.
- Release CI now derives the version from the tag and `pubspec.yaml`, runs the
  format/analyze/test gates before any build, and generates throwaway Android
  signing credentials per run instead of committing them. CI uploads a coverage
  report.
- Replaced the Settings `ExpansionTile`: material_ui 1.11.1's implementation is
  incompatible with Flutter 3.50's Expansible and threw when the connection-help
  section was scrolled into view.
- Added real-screen goldens (Send, Receive, History in light/dark/high contrast
  and RTL) plus interaction tests for accepting/declining offers and changing
  appearance settings.

## v0.5.0 — everyday sharing

- Desktop drag-and-drop on the Send tab: files and folders can be dropped
  anywhere on the page and are expanded with the same depth/file limits as the
  pickers. A translucent primary-container overlay confirms the drop target.
- Completed incoming transfers now offer **Open folder** and, for a single
  file, **Open file**. Android opens files through a FileProvider-backed
  ACTION_VIEW intent; Linux and Windows use xdg-open and explorer.
- Transfer progress shows the measured rate and an estimated time remaining in
  the Send tab, the Receive tab and History details.
- History is now a top-level destination beside Send and Receive (three
  destinations, inside M3's guidance), with All / Sent / Received filters. The
  selected filter uses emphasized type.
- At widths of 600dp and above the bottom bar becomes a navigation rail; the
  color roles and destinations are unchanged. The Pair FAB stays available.
- Accessibility: device rows expose pairing state and address, progress is a
  live region with byte counts, and automated tap-target/contrast guideline
  tests cover Send, Receive and History. The full screen-reader audit remains
  outstanding.

## v0.4.1 — nearby scan and pairing reliability

- Discovery now binds its UDP heartbeat, mDNS querier and mDNS responder to the
  same LAN address used for QR pairing. On machines with a VPN or several
  adapters, heartbeats and mDNS queries no longer leave through the default
  route, which was a common reason nearby devices never appeared.
- Added a **Scan again** action to the Send tab with a scanning indicator and
  last-scan time. Discovery start/stop is now idempotent and settings toggles
  restart it cleanly without leaking sockets or the Android multicast lock.
- The mDNS responder now publishes an A record for its SRV target as well as
  the instance name, so standard DNS-SD browsers can resolve Wishare services.
  Cached mDNS records can no longer keep a device that left the network in the
  nearby list.
- Pairing polls survive transient network errors (including a not-yet-created
  request) and can be cancelled from the Send tab while waiting for approval.
  Devices discovered without a verifiable fingerprint now explain how to pair
  by QR or manual entry instead of failing with a cryptic error. Manual entry
  rejects loopback, link-local and non-LAN addresses before connecting.

## v0.4.0 — discovery and pairing fixes

- Enabled IPv4 broadcast on the discovery socket and send heartbeats to each
  interface's broadcast address. Previously Dart's default disabled broadcast
  and the resulting socket error was swallowed, so nearby devices never saw
  each other and request/approve pairing could not start.
- Added an mDNS querier alongside the existing responder, with an Android Wi-Fi
  multicast lock, so discovery has a second path on networks that block UDP
  broadcast. Fixed a malformed SRV record (missing weight field) that prevented
  standards-based mDNS browsers from resolving Wishare services.
- Desktop pairing no longer opens a camera page that has no plugin: Linux and
  Windows go straight to manual IP/PIN/fingerprint entry, while **Show my code**
  remains available. Camera failures on supported platforms now offer the same
  fallback.
- Pairing QR codes use a real LAN address instead of the first non-loopback
  interface, which could be a Docker or VPN address. Discovery failures are
  now shown on the Send tab instead of being silent.

## v0.3.2 — Android update downloads

- On Android, update APKs are enqueued in the system DownloadManager instead of
  opening a browser. The download continues in the background, posts a
  completion notification and appears in the Downloads app. A snackbar confirms
  the download started. Desktop keeps the browser path; release-page fallbacks
  are unchanged.
- File names passed to DownloadManager are reduced to a safe basename so query
  strings and path segments cannot escape the Downloads directory.

## v0.3.1 — pairing without a QR code

- Fixed the pairing dead end: the screen that generates the QR code had no
  UI entry point. The scanner now has a "Show my code" action that opens it,
  and the two screens are titled "Scan pairing code" and "Show pairing code"
  so it is clear which device does which.
- Added request/approve pairing for nearby devices: tap **Pair** on a nearby
  device in Send and the receiver gets a dialog with the observed certificate
  fingerprint plus **Approve** / **Decline**. No QR code and no PIN are typed
  anywhere. A session token is issued only on approval; requests expire after
  two minutes and are bounded to eight pending entries.
- Manual IP/PIN/fingerprint entry remains available from the scanner's keyboard
  button as a fallback.

## v0.3.0 — update manager

- Added an update manager backed by the GitHub Releases API. A passive check
  runs once on startup (cached for 15 minutes) and only raises a small badge
  on the Settings icon — it never interrupts the user. Settings has a new
  "Updates" card with a manual "Check now" action, release notes and a
  platform-aware Download button; when no matching build exists it opens the
  release page instead.
- "Check on startup" is a Settings toggle, default on, so the app's single
  outbound internet call can be disabled. Manual checks always work.
- Manual check results use an M3 snackbar: "up to date" auto-dismisses, a
  failure offers Retry. An available update opens a 28dp dialog with the
  release notes and a filled Download action beside a text "Later" action.
  No new hero moments or hand-authored springs were added.
- Version `0.3.0` is now a single Dart constant used by the Settings footer
  and the update comparison; a test asserts it matches `pubspec.yaml`.

## v0.2.0 — navigation and motion

- History and Settings are now pushed above the shell instead of replacing it;
  the system/AppBar back button returns to the Send or Receive tab you came
  from. Pairing and scanning use the same push/pop flow, including the inline
  Pair action on a nearby device.
- History now has its own app bar (it had none), Settings owns its scaffold,
  and both tabs keep their scroll position when switching destinations.
- Top-level tab changes use the M3 quick-fade tokens: 400ms emphasized
  decelerate on enter, 200ms emphasized accelerate on exit, with the incoming
  screen fading in only after the outgoing one has gone (no cross-fade).
  Pushed pages use the platform's forward/backward default transition.
- Reduced motion now uses a subtle 100ms fade instead of a hard cut; spring
  reveals and the morphing loading indicator stay disabled.
- Added the second hero moment: the first peer appearing in the Send device
  list, animated once per session with the fast spatial/effects springs.
- Full-page loading states consistently use the M3 loading indicator.
- Keyboard shortcut `Ctrl/⌘+4` opens Settings; `3` opens History.

## v0.1.3 — single device list

- Send to is now the single device list: paired devices stay on top and send
  on tap, while nearby devices appear in the same list with an inline Pair
  button. The separate Nearby devices section was removed.

## v0.1.2 — navigation and reachability

- History and Settings moved to the app bar's trailing edge; pairing moved
  out of the app bar into an extended FAB labelled "Pair" at the bottom
  trailing corner.
- Send and Receive moved from the top tab bar to a bottom navigation bar so
  both destinations stay within thumb reach.
- Fixed an inherited-widget error on first mount: Send and Scan now receive
  their route parameters through constructors instead of calling
  `GoRouterState.of(context)` from `initState`.
- The Send tab no longer has a separate Send button: paired devices are listed
  and tapping one sends the selected files or folders.

## v0.1.1 — bug fixes and cleanup

Interface

- Two primary tabs, Send and Receive, replace the bottom navigation bar and
  desktop rail on all screen sizes.
- History sits immediately left of Settings in the app-bar leading area;
  pair/QR remains the single trailing action.
- Incoming offers are handled only inside the Receive tab, with a pending
  badge on the tab; the automatic bottom sheet was removed.
- Nearby/unpaired devices are listed in the Send tab with a Pair action.
- Dark theme now uses the correct text colour roles, so body text stays
  legible; reduced-motion is read from the platform setting and honoured by
  page transitions, spring reveals and the loading indicator.
- RTL directional icons are mirrored horizontally rather than rotated.
- Progress indicators and the pairing QR code carry semantics labels.

Fixes

- A device paired from the Send side is now correctly treated as paired, so
  the Send button becomes available.
- Receiver pairing stores the sender's certificate fingerprint instead of
  pinning the receiver's own identity.
- Settings changes no longer tear down the HTTPS server and discovery service
  mid-transfer.
- `POST /cancel` now requires a paired token and verifies the sender identity.
- Transfer IDs are validated before being used as filesystem paths; malformed
  pairing QR codes and short fingerprints no longer crash the UI.
- Chunk writes are serialized per transfer, so concurrent chunks cannot corrupt
  a file or double-count progress.
- Finalizing a transfer falls back to copy-then-delete across filesystems and
  keeps partially received files out of the download folder on failure.
- Declined and cancelled transfers are reported explicitly to the sender, and
  failed outgoing transfers are recorded in History instead of staying Active.
- Corrupt preferences, stale enum values and hostile UDP announcements no
  longer break startup or discovery.
- Notifications use a unique ID per transfer; multiple queued share intents
  are no longer overwritten.

Release workflow

- Builds and attaches split APKs for `arm64-v8a`, `armeabi-v7a` and `x86_64`,
  alongside the universal APK.

## v0.1.0 — first local-network release

Features

- LAN-only peer-to-peer sending of multiple files and recursive folders.
- Discovery via mDNS (`_wishare._tcp.local`), UDP broadcast heartbeat, manual
  IP entry and QR pairing.
- Self-signed P-256 TLS certificates with TOFU fingerprint pinning; single-use
  PIN pairing with a manual fallback.
- Chunked, resumable transfers with SHA-256 verification and safe folder
  extraction.
- Explicit accept/decline for incoming transfers, cancellation, progress,
  speed, history and detail views.
- Transfer notifications when the app is backgrounded.
- Android "Share to Wishare" intake and foreground receiver service.
- Desktop tray with close-to-tray, window-size persistence, keyboard shortcuts
  and single-instance handling on Windows.
- Material 3 Expressive theming: exact type/shape/colour tokens, opt-in
  emphasized type, spring-driven hero moments, loading indicator, RTL mirroring
  and contrast levels.
- Android share-intent intake and platform launcher icons.

Assets published by the release workflow

- `wishare-0.1.0-windows-x64.zip` — Windows release bundle (executable + data)
- `wishare-0.1.0-linux-x64.zip` — Linux release bundle
- `wishare-0.1.0-android.apk` — universal Android release APK
- `wishare-0.1.0-android-arm64-v8a.apk`, `-armeabi-v7a.apk`, `-x86_64.apk` —
  per-ABI Android release APKs
- `SHA256SUMS.txt` — checksums for all assets

Notes

- Android local release builds use the debug key unless the
  `WISHARE_KEYSTORE_*` environment variables are supplied.
- Windows assets are produced by CI on a Windows runner.
