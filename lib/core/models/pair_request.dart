import 'parse_helpers.dart';
import '../network/protocol.dart';

/// A nearby device asking to pair without a QR code. The receiver approves or
/// declines it; no PIN is typed on either device.
///
/// My design decision (not in M3): request/approve pairing, with the sender's
/// TLS-observed fingerprint shown on the receiver so TOFU stays meaningful.
class PairRequest {
  const PairRequest({
    required this.id,
    required this.name,
    required this.fingerprint,
    required this.createdAt,
    this.fingerprintVerified = true,
  });

  final String id;
  final String name;
  final String fingerprint;
  final DateTime createdAt;

  /// True only when the fingerprint came from the TLS client certificate.
  /// A self-reported header is displayed as unverified so a human can decide
  /// whether to confirm it out of band before approving.
  final bool fingerprintVerified;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'fingerprint': fingerprint,
    'createdAt': createdAt.toIso8601String(),
    'fingerprintVerified': fingerprintVerified,
  };

  factory PairRequest.fromJson(Map<String, dynamic> json) => PairRequest(
    id: text(json['id']) ?? '',
    name: text(json['name']) ?? 'Wishare device',
    fingerprint: normaliseFingerprint(text(json['fingerprint']) ?? ''),
    createdAt: dateTime(json['createdAt']) ?? DateTime.now(),
    fingerprintVerified: boolean(json['fingerprintVerified'], true),
  );

  bool get isValid => isValidTransferId(id) && isValidFingerprint(fingerprint);
}
