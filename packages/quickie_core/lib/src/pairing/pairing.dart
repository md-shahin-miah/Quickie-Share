/// Pairing codes and the QR payload.
library;

import 'dart:convert';
import 'dart:math';

/// Characters used in pairing codes: no 0/O, 1/I/L, so nothing is ambiguous
/// when read aloud or typed.
const String kCodeAlphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

String newPairingCode({int length = 6}) {
  final r = Random.secure();
  return List.generate(
    length,
    (_) => kCodeAlphabet[r.nextInt(kCodeAlphabet.length)],
  ).join();
}

/// "K7P4XN" -> "K7P 4XN".
String formatCode(String code) => code.length == 6
    ? '${code.substring(0, 3)} ${code.substring(3)}'
    : code;

enum QrKind { receive, group }

/// Everything a scanner needs to reach and authenticate a device: its
/// identity key (pins the handshake), its addresses and port, its code, and
/// the local-only hotspot credentials when it is hosting one.
class QrPayload {
  const QrPayload({
    required this.kind,
    required this.identityKey,
    required this.name,
    required this.color,
    required this.addresses,
    required this.port,
    required this.code,
    this.ssid,
    this.passphrase,
    this.security,
  });

  final QrKind kind;
  final List<int> identityKey;
  final String name;
  final int color;
  final List<String> addresses;
  final int port;
  final String code;
  final String? ssid;
  final String? passphrase;

  /// Hotspot security: 'wpa2', 'wpa3' or 'wpa3-transition'.
  final String? security;

  static const String scheme = 'quickie';

  String encode() {
    final params = <String, String>{
      'v': '1',
      'k': base64Url.encode(identityKey).replaceAll('=', ''),
      'n': name,
      'c': '$color',
      'a': addresses.join(','),
      'p': '$port',
      'code': code,
      's': ?ssid,
      'w': ?passphrase,
      'x': ?security,
    };
    return Uri(scheme: scheme, host: kind.name, queryParameters: params)
        .toString();
  }

  static QrPayload? tryParse(String text) {
    try {
      final uri = Uri.parse(text.trim());
      if (uri.scheme != scheme) return null;
      final kind = QrKind.values.firstWhere((k) => k.name == uri.host);
      final q = uri.queryParameters;
      var k = q['k']!;
      while (k.length % 4 != 0) {
        k += '=';
      }
      final key = base64Url.decode(k);
      if (key.length != 32) return null;
      return QrPayload(
        kind: kind,
        identityKey: key,
        name: q['n'] ?? 'Phone',
        color: int.tryParse(q['c'] ?? '0') ?? 0,
        addresses: (q['a'] ?? '')
            .split(',')
            .where((s) => s.isNotEmpty)
            .toList(),
        port: int.parse(q['p']!),
        code: q['code'] ?? '',
        ssid: q['s'],
        passphrase: q['w'],
        security: q['x'],
      );
    } catch (_) {
      return null;
    }
  }
}
