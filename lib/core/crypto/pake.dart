import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:pointycastle/random/fortuna_random.dart';
import 'package:pointycastle/srp/srp6_client.dart';
import 'package:pointycastle/srp/srp6_server.dart';
import 'package:pointycastle/srp/srp6_standard_groups.dart';
import 'package:pointycastle/srp/srp6_verifier_generator.dart';

/// SRP-6a password-authenticated key agreement for the short pairing PIN.
///
/// From pointycastle's vetted SRP-6a implementation (RFC 5054 2048-bit group,
/// SHA-256). My design decision: the PIN is used only as the SRP password on
/// the sender, so it never crosses the network. The resulting session key
/// binds the issued pairing token, and a proof header stops a stolen token
/// from being useful on its own.
abstract final class WiPake {
  static final SRP6GroupParameters group = SRP6StandardGroups.rfc5054_2048;

  /// Fixed on both peers. The device id is exchanged in the pairing body, not
  /// in the SRP identity, so both sides derive the same verifier.
  static final Uint8List identity = utf8.encode('wishare-pair');

  static SecureRandom _random() {
    final rng = FortunaRandom()
      ..seed(
        KeyParameter(
          Uint8List.fromList(
            List<int>.generate(32, (_) => Random.secure().nextInt(256)),
          ),
        ),
      );
    return rng;
  }

  /// Receiver side: salt + verifier derived from a freshly generated PIN.
  static ({Uint8List salt, BigInt verifier}) createVerifier(String pin) {
    final salt = Uint8List.fromList(
      List<int>.generate(16, (_) => Random.secure().nextInt(256)),
    );
    final generator = SRP6VerifierGenerator(
      group: group,
      digest: SHA256Digest(),
    );
    final verifier = generator.generateVerifier(
      salt,
      identity,
      utf8.encode(pin),
    );
    return (salt: salt, verifier: verifier);
  }

  /// A fresh, stateful server for one challenge/response exchange.
  static SRP6Server newServer(BigInt verifier) => SRP6Server(
    group: group,
    v: verifier,
    digest: SHA256Digest(),
    random: _random(),
  );

  /// A fresh, stateful client for one pairing attempt.
  static SRP6Client newClient() =>
      SRP6Client(group: group, digest: SHA256Digest(), random: _random());

  /// Hex encoding for SRP public values (2048-bit N -> 512 hex characters).
  static String encodePublic(BigInt value) =>
      value.toRadixString(16).padLeft(512, '0');

  static BigInt parsePublic(String hex) {
    final value = BigInt.tryParse(hex, radix: 16);
    if (value == null || value.sign <= 0 || value >= group.N) {
      throw const FormatException('Invalid SRP public value');
    }
    return value;
  }

  /// Stable 32-byte symmetric key from the SRP session key.
  static Uint8List sessionKey(BigInt key) =>
      Uint8List.fromList(sha256.convert(_bigIntBytes(key)).bytes);

  /// HMAC proof binding a session token to the PAKE-derived key.
  static String encodeHex(List<int> bytes) =>
      bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();

  static Uint8List decodeHex(String value) {
    if (value.length.isOdd || RegExp(r'[^0-9A-Fa-f]').hasMatch(value)) {
      throw const FormatException('Invalid hex');
    }
    final bytes = Uint8List(value.length ~/ 2);
    for (var i = 0; i < bytes.length; i++) {
      bytes[i] = int.parse(value.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return bytes;
  }

  static String proof(List<int> key, String token) =>
      encodeHex(Hmac(sha256, key).convert(utf8.encode(token)).bytes);

  /// Constant-time comparison so a wrong proof leaks no prefix information.
  static bool proofMatches(String expected, String actual) {
    final a = utf8.encode(expected);
    final b = utf8.encode(actual);
    var diff = a.length ^ b.length;
    for (var i = 0; i < a.length && i < b.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static List<int> _bigIntBytes(BigInt value) {
    if (value.sign == 0) return const [0];
    final length = (value.bitLength + 7) ~/ 8;
    final bytes = Uint8List(length);
    var v = value;
    for (var i = length - 1; i >= 0; i--) {
      bytes[i] = (v & BigInt.from(0xFF)).toInt();
      v >>= 8;
    }
    return bytes;
  }
}
