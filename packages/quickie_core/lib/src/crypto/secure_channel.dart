/// Authenticated, encrypted channel between two Quickie devices.
///
/// Handshake, in order:
///  1. The initiator sends HELLO (plaintext): version, role, identity public
///     key, a fresh ephemeral public key, display name, model and colour.
///  2. The responder answers with its own HELLO.
///  3. Both derive keys with HKDF-SHA256 over two X25519 results: ephemeral to
///     ephemeral (forward secrecy) and identity to identity (proves each side
///     holds the private key behind the identity it claims). The salt mixes in
///     the six-character pairing code when one was typed, so a wrong code
///     yields different keys.
///  4. Each side sends an encrypted FINISHED frame. If either fails to
///     decrypt, the keys differ and the connection is dropped.
///
/// Frames after the handshake are ChaCha20-Poly1305 boxes with a separate key
/// per direction and a counter nonce, so a nonce is never reused.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as hash;
import 'package:cryptography/cryptography.dart';

import '../protocol/frames.dart';
import 'identity.dart';

/// What a device says about itself in HELLO.
class PeerInfo {
  const PeerInfo({
    required this.name,
    required this.model,
    required this.color,
    this.role = 'send',
  });

  final String name;
  final String model;

  /// Index into the app's avatar palette.
  final int color;

  /// 'send', 'receive' or 'join' (joining someone's group).
  final String role;

  PeerInfo withRole(String role) =>
      PeerInfo(name: name, model: model, color: color, role: role);
}

/// The verified identity and self-description of the device on the other end.
class RemotePeer {
  const RemotePeer({
    required this.id,
    required this.publicKey,
    required this.info,
    required this.address,
  });

  final String id;
  final Uint8List publicKey;
  final PeerInfo info;
  final InternetAddress address;
}

class HandshakeException implements Exception {
  HandshakeException(this.message);
  final String message;
  @override
  String toString() => 'HandshakeException: $message';
}

/// A decrypted message: type byte plus payload.
class Message {
  Message(this.type, this.payload);
  final int type;
  final Uint8List payload;

  String get text => utf8.decode(payload);
  Map<String, dynamic> get json =>
      jsonDecode(text) as Map<String, dynamic>;
}

class SecureChannel {
  SecureChannel._({
    required this.socket,
    required this.reader,
    required this.writer,
    required this.peer,
    required this.verificationCode,
    required SecretKey sendKey,
    required SecretKey recvKey,
  }) : _sendKey = sendKey, // ignore: prefer_initializing_formals
       _recvKey = recvKey; // ignore: prefer_initializing_formals

  final Socket socket;
  final FrameReader reader;
  final FrameWriter writer;
  final RemotePeer peer;

  /// Four digits both screens show so the users can compare them.
  final String verificationCode;

  final SecretKey _sendKey;
  final SecretKey _recvKey;
  final Cipher _aead = Chacha20.poly1305Aead();
  int _sendCounter = 0;
  int _recvCounter = 0;
  bool _closed = false;

  bool get isClosed => _closed;

  static List<int> _nonce(int counter) {
    final d = ByteData(12);
    d.setUint64(4, counter);
    return d.buffer.asUint8List();
  }

  /// Encrypts and writes one message. Writes are kept in counter order.
  Future<void> send(int type, [List<int>? payload]) {
    return writer.serial(() async {
      final clear = Uint8List(1 + (payload?.length ?? 0));
      clear[0] = type;
      if (payload != null) clear.setRange(1, clear.length, payload);
      final box = await _aead.encrypt(
        clear,
        secretKey: _sendKey,
        nonce: _nonce(_sendCounter++),
      );
      await writer.writeNow(box.concatenation(nonce: false));
    });
  }

  Future<void> sendJson(int type, Map<String, dynamic> json) =>
      send(type, utf8.encode(jsonEncode(json)));

  /// The next message, or null when the peer closed the connection.
  Future<Message?> receive({Duration? timeout}) async {
    final frame = await reader.next(timeout: timeout);
    if (frame == null) return null;
    if (frame.length < 17) throw ProtocolException('Short frame');
    final box = SecretBox(
      Uint8List.sublistView(frame, 0, frame.length - 16),
      nonce: _nonce(_recvCounter++),
      mac: Mac(Uint8List.sublistView(frame, frame.length - 16)),
    );
    final List<int> clear;
    try {
      clear = await _aead.decrypt(box, secretKey: _recvKey);
    } on SecretBoxAuthenticationError {
      throw ProtocolException('A frame failed authentication');
    }
    final bytes = clear is Uint8List ? clear : Uint8List.fromList(clear);
    if (bytes.isEmpty) throw ProtocolException('Empty message');
    return Message(bytes[0], Uint8List.sublistView(bytes, 1));
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    try {
      await reader.cancel();
    } catch (_) {}
    try {
      await socket.close();
    } catch (_) {}
    socket.destroy();
  }

  // ---------------------------------------------------------------------------
  // Handshake

  /// Runs the handshake as the side that opened the connection.
  ///
  /// [expectedPeerId] pins the responder's identity (from a QR code or a
  /// saved friend). [pairingCode] is the six-character code the user typed.
  static Future<SecureChannel> initiate(
    Socket socket, {
    required DeviceIdentity identity,
    required PeerInfo info,
    String? expectedPeerId,
    String? pairingCode,
  }) async {
    final reader = FrameReader(socket);
    final writer = FrameWriter(socket);
    try {
      final eph = await X25519().newKeyPair();
      final myHello = await _helloBytes(
        identity,
        eph,
        info,
        hasCode: pairingCode != null,
      );
      await writer.write(myHello);
      final theirHello = await reader.next(
        timeout: const Duration(seconds: 10),
      );
      if (theirHello == null) {
        throw HandshakeException('The other phone closed the connection');
      }
      final parsed = _parseHello(theirHello);
      if (expectedPeerId != null &&
          DeviceIdentity.deviceIdFor(parsed.identityKey) != expectedPeerId) {
        throw HandshakeException('This is not the phone you picked');
      }
      return await _finish(
        socket: socket,
        reader: reader,
        writer: writer,
        identity: identity,
        eph: eph,
        theirHello: parsed,
        transcript: [...myHello, ...theirHello],
        initiator: true,
        pairingCode: pairingCode,
      );
    } catch (_) {
      await reader.cancel();
      socket.destroy();
      rethrow;
    }
  }

  /// Runs the handshake as the side that accepted the connection.
  ///
  /// [pairingCode] is this device's currently displayed code, used only when
  /// the initiator says it typed one.
  static Future<SecureChannel> respond(
    Socket socket, {
    required DeviceIdentity identity,
    required PeerInfo info,
    String? pairingCode,
  }) async {
    final reader = FrameReader(socket);
    final writer = FrameWriter(socket);
    try {
      final theirHello = await reader.next(
        timeout: const Duration(seconds: 10),
      );
      if (theirHello == null) {
        throw HandshakeException('The other phone closed the connection');
      }
      final parsed = _parseHello(theirHello);
      if (parsed.hasCode && pairingCode == null) {
        throw HandshakeException('A pairing code was used but none is active');
      }
      final eph = await X25519().newKeyPair();
      final myHello = await _helloBytes(
        identity,
        eph,
        info,
        hasCode: parsed.hasCode,
      );
      await writer.write(myHello);
      return await _finish(
        socket: socket,
        reader: reader,
        writer: writer,
        identity: identity,
        eph: eph,
        theirHello: parsed,
        transcript: [...theirHello, ...myHello],
        initiator: false,
        pairingCode: parsed.hasCode ? pairingCode : null,
      );
    } catch (_) {
      await reader.cancel();
      socket.destroy();
      rethrow;
    }
  }

  static Future<Uint8List> _helloBytes(
    DeviceIdentity identity,
    SimpleKeyPair eph,
    PeerInfo info, {
    required bool hasCode,
  }) async {
    final ephPub = await eph.extractPublicKey();
    final json = jsonEncode({
      'app': 'quickie',
      'v': kProtocolVersion,
      'role': info.role,
      'id': base64Encode(identity.publicKey),
      'eph': base64Encode(ephPub.bytes),
      'name': info.name,
      'model': info.model,
      'color': info.color,
      'pc': hasCode,
    });
    return Uint8List.fromList([MsgType.hello, ...utf8.encode(json)]);
  }

  static _Hello _parseHello(Uint8List frame) {
    if (frame.isEmpty || frame[0] != MsgType.hello) {
      throw HandshakeException('Not a Quickie device');
    }
    try {
      final json =
          jsonDecode(utf8.decode(frame.sublist(1))) as Map<String, dynamic>;
      if (json['app'] != 'quickie') throw HandshakeException('Not Quickie');
      final version = json['v'] as int;
      if (version < 1) throw HandshakeException('Unsupported version');
      final idPub = base64Decode(json['id'] as String);
      final ephPub = base64Decode(json['eph'] as String);
      if (idPub.length != 32 || ephPub.length != 32) {
        throw HandshakeException('Bad key length');
      }
      return _Hello(
        identityKey: idPub,
        ephemeralKey: ephPub,
        info: PeerInfo(
          name: _clean(json['name'] as String? ?? 'Phone', 40),
          model: _clean(json['model'] as String? ?? '', 40),
          color: (json['color'] as int? ?? 0).clamp(0, 31),
          role: json['role'] as String? ?? 'send',
        ),
        hasCode: json['pc'] == true,
      );
    } on HandshakeException {
      rethrow;
    } catch (e) {
      throw HandshakeException('Malformed HELLO');
    }
  }

  static String _clean(String s, int max) {
    final t = s.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
    return t.length > max ? t.substring(0, max) : t;
  }

  static Future<SecureChannel> _finish({
    required Socket socket,
    required FrameReader reader,
    required FrameWriter writer,
    required DeviceIdentity identity,
    required SimpleKeyPair eph,
    required _Hello theirHello,
    required List<int> transcript,
    required bool initiator,
    required String? pairingCode,
  }) async {
    final theirId = DeviceIdentity.deviceIdFor(theirHello.identityKey);
    if (theirId == identity.id) {
      throw HandshakeException('Connected to itself');
    }
    final x = X25519();
    final dhE = await (await x.sharedSecretKey(
      keyPair: eph,
      remotePublicKey: SimplePublicKey(
        theirHello.ephemeralKey,
        type: KeyPairType.x25519,
      ),
    )).extractBytes();
    final dhS = await (await x.sharedSecretKey(
      keyPair: identity.keyPair,
      remotePublicKey: SimplePublicKey(
        theirHello.identityKey,
        type: KeyPairType.x25519,
      ),
    )).extractBytes();

    final salt = hash.sha256
        .convert(utf8.encode('quickie/v1/salt|${normalizeCode(pairingCode)}'))
        .bytes;
    final info = [
      ...utf8.encode('quickie/v1/keys|'),
      ...hash.sha256.convert(transcript).bytes,
    ];
    final okm = await (await Hkdf(
      hmac: Hmac.sha256(),
      outputLength: 68,
    ).deriveKey(
      secretKey: SecretKey([...dhE, ...dhS]),
      nonce: salt,
      info: info,
    )).extractBytes();

    final i2r = SecretKey(okm.sublist(0, 32));
    final r2i = SecretKey(okm.sublist(32, 64));
    final code =
        ByteData.sublistView(Uint8List.fromList(okm.sublist(64, 68)))
            .getUint32(0) %
        10000;

    final channel = SecureChannel._(
      socket: socket,
      reader: reader,
      writer: writer,
      peer: RemotePeer(
        id: theirId,
        publicKey: Uint8List.fromList(theirHello.identityKey),
        info: theirHello.info,
        address: socket.remoteAddress,
      ),
      verificationCode: code.toString().padLeft(4, '0'),
      sendKey: initiator ? i2r : r2i,
      recvKey: initiator ? r2i : i2r,
    );

    await channel.send(MsgType.finished, utf8.encode('quickie-ok'));
    final Message? fin;
    try {
      fin = await channel.receive(timeout: const Duration(seconds: 10));
    } on ProtocolException {
      throw HandshakeException(
        pairingCode != null
            ? 'The code did not match'
            : 'Could not verify the other phone',
      );
    }
    if (fin == null || fin.type != MsgType.finished) {
      throw HandshakeException('Handshake did not finish');
    }
    return channel;
  }

  /// Upper-cases a typed code and drops spaces and dashes.
  static String normalizeCode(String? code) =>
      (code ?? '').toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
}

class _Hello {
  _Hello({
    required this.identityKey,
    required this.ephemeralKey,
    required this.info,
    required this.hasCode,
  });
  final List<int> identityKey;
  final List<int> ephemeralKey;
  final PeerInfo info;
  final bool hasCode;
}
