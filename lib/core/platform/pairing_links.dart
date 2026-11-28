import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:go_router/go_router.dart';

import '../network/protocol.dart';

/// Handles `wishare://pair?...` links from QR codes, NFC tags or other apps.
///
/// The URI is parsed with the same [PairingPayload.fromUri] used by the camera
/// scanner, then its fields are routed to `/scan` where the user reviews them
/// and confirms the certificate fingerprint before pairing.
class PairingLinks {
  PairingLinks(this._router);

  final GoRouter _router;
  final AppLinks _links = AppLinks();

  Future<void> initialize() async {
    // app_links has no custom-scheme support on Linux or Windows desktop.
    if (!Platform.isAndroid && !Platform.isIOS) return;
    try {
      final initial = await _links.getInitialLink();
      if (initial != null) _open(initial, replace: true);
    } on Object {
      // A missing initial link is normal on a cold, non-deep-linked launch.
    }
    _links.uriLinkStream.listen(
      _open,
      onError: (_) {
        // Keep the app usable if the platform link channel fails.
      },
    );
  }

  void _open(Uri uri, {bool replace = false}) {
    try {
      final payload = PairingPayload.fromUri(uri);
      final target = Uri(
        path: '/scan',
        queryParameters: {
          'host': payload.host,
          'port': '${payload.port}',
          'name': payload.name,
          'pin': payload.pin,
          'fp': payload.fingerprint,
        },
      ).toString();
      if (replace) {
        _router.go(target);
      } else {
        _router.push(target);
      }
    } on FormatException {
      // Malformed or foreign links cannot pair; show the safe fallback page.
      _router.go('/error');
    }
  }
}
