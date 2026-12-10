/// A device's long-term identity: an X25519 key pair generated on the device.
///
/// There is no account. The identity is never sent anywhere except to a peer
/// during a handshake, and the user can reset it in settings.
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

class DeviceIdentity {
  DeviceIdentity._(this.seed, this.keyPair, this.publicKey)
    : id = deviceIdFor(publicKey);

  /// 32-byte private seed. Store it locally; never transmit it.
  final Uint8List seed;
  final SimpleKeyPair keyPair;
  final Uint8List publicKey;

  /// Short, stable identifier derived from the public key.
  final String id;

  static Future<DeviceIdentity> generate() {
    final random = Random.secure();
    final seed = Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
    return fromSeed(seed);
  }

  static Future<DeviceIdentity> fromSeed(List<int> seed) async {
    final keyPair = await X25519().newKeyPairFromSeed(seed);
    final pub = await keyPair.extractPublicKey();
    return DeviceIdentity._(
      Uint8List.fromList(seed),
      keyPair,
      Uint8List.fromList(pub.bytes),
    );
  }

  String get seedBase64 => base64Encode(seed);

  static String deviceIdFor(List<int> publicKey) =>
      hash.sha256.convert(publicKey).toString().substring(0, 16);
}
