import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Salted PBKDF2-HMAC-SHA256 password hashing for local accounts, so that
/// passwords are never stored in plain text on the device.
class PasswordHasher {
  PasswordHasher._();

  static const int iterations = 10000;
  static const int _saltBytes = 16;

  static String newSalt() {
    final rnd = Random.secure();
    final bytes = List<int>.generate(_saltBytes, (_) => rnd.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hash(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    // PBKDF2 with a single 32-byte block: U1 = HMAC(P, S || INT(1)),
    // Ui = HMAC(P, Ui-1), result = U1 xor U2 xor ... xor Un.
    final block = BytesBuilder()
      ..add(utf8.encode(salt))
      ..add(const [0, 0, 0, 1]);
    var u = hmac.convert(block.toBytes()).bytes;
    final result = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return base64Url.encode(result);
  }

  static bool verify(String password, String salt, String expectedHash) {
    final actual = hash(password, salt);
    if (actual.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
