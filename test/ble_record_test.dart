import 'package:flutter_test/flutter_test.dart';
import 'package:quickie_share/features/transfer/data/datasources/ble_data_source.dart';

void main() {
  test('advertisement record fits in 27 bytes and round-trips', () {
    final bytes = BleDataSource.encodeRecord(
      deviceId: '0123456789abcdef',
      name: 'Rafi Hasan from Dhaka',
      color: 4,
      port: 47820,
      receiving: true,
    );
    expect(bytes.length, lessThanOrEqualTo(27));
    final peer = BleDataSource.decodeRecord('AA:BB', bytes)!;
    expect(peer.id, '0123456789abcdef');
    expect(peer.port, 47820);
    expect(peer.color, 4);
    expect(peer.receiving, isTrue);
    expect('Rafi Hasan from Dhaka'.startsWith(peer.name), isTrue);
  });

  test('non-ASCII names are cut on a character boundary', () {
    final bytes = BleDataSource.encodeRecord(
      deviceId: '0123456789abcdef',
      name: 'রফিক হাসান ঢাকা',
      color: 0,
      port: 1,
      receiving: true,
    );
    expect(bytes.length, lessThanOrEqualTo(27));
    final peer = BleDataSource.decodeRecord('x', bytes)!;
    expect(peer.name.contains('�'), isFalse);
  });

  test('garbage records are ignored', () {
    expect(BleDataSource.decodeRecord('x', BleDataSource.encodeRecord(deviceId: 'ab', name: '', color: 0, port: 0, receiving: false).sublist(0, 5)), isNull);
  });

  test('link offers round-trip and refusals decode to null', () {
    const offer = LinkOffer(ssid: 'AndroidShare_4821', passphrase: 'p@ss w0rd', security: 'wpa2', port: 47820);
    final back = LinkOffer.decode(offer.encode())!;
    expect(back.ssid, offer.ssid);
    expect(back.passphrase, offer.passphrase);
    expect(back.security, 'wpa2');
    expect(back.port, 47820);
    expect(LinkOffer.decode(LinkOffer.refusal()), isNull);
    expect(LinkOffer.decode(null), isNull);
  });
}
