# Play Console: Foreground Service declaration

The app declares:

- `android.permission.FOREGROUND_SERVICE`
- `android.permission.FOREGROUND_SERVICE_DATA_SYNC`
- `<service android:foregroundServiceType="dataSync" .../>`
  (`com.pravera.flutter_foreground_task.service.ForegroundService`,
  `flutter_foreground_task` v11, `stopWithTask=true`)

Play requires a **Foreground Service** declaration in the console with a
use case. Proposed answers:

- **Foreground service type:** `dataSync`
- **Use case:** "Keep an active LAN file transfer running while the app is in
  the background; transfer user-selected files to/from a paired device on the
  local network; stop when the user cancels or the transfer completes."
- **User-visible notification:** shown via `flutter_local_notifications` with a
  stop/cancel action; not hidden.
- **No background location / camera / microphone.**

Android 14+ requires accurate type + permission (present). Android 15 limits
`dataSync` to ~6h/day and calls `onTimeout`; verify `flutter_foreground_task`
v11 stops gracefully on timeout and the service stops when idle. Keep a short
justification text ready; reviewers may request a screen recording.
