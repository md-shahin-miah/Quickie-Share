import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickie_share/core/l10n/l10n.dart';
import 'package:quickie_share/features/transfer/data/datasources/ble_data_source.dart';
import 'package:quickie_share/features/transfer/data/mappers/engine_errors.dart';

void main() {
  tearDown(() => setStrings(lookupAppLocalizations(const Locale('en'))));

  group('Bluetooth link reply', () {
    test('a direct link round-trips', () {
      const offer = LinkOffer(ssid: 'DIRECT-ab', passphrase: 'mango42x', security: 'wpa2', port: 47820);
      final back = LinkOffer.decode(offer.encode())!;
      expect(back.phoneHotspot, isFalse);
      expect((back.ssid, back.passphrase, back.security, back.port), ('DIRECT-ab', 'mango42x', 'wpa2', 47820));
    });

    test('"my hotspot is on" round-trips and carries no credentials', () {
      final back = LinkOffer.decode(const LinkOffer.phoneHotspot(47820).encode())!;
      expect(back.phoneHotspot, isTrue);
      expect(back.port, 47820);
      expect(back.ssid, isEmpty);
    });

    test('a refusal is no offer', () {
      expect(LinkOffer.decode(LinkOffer.refusal()), isNull);
    });
  });

  group('engine errors', () {
    test('known messages are translated', () {
      setStrings(lookupAppLocalizations(const Locale('pt')));
      expect(localizeEngineError('The other phone declined'), 'O outro celular recusou');
      expect(localizeEngineError('2 file(s) could not be verified'), '2 arquivos não puderam ser verificados');
      expect(localizeEngineError('Connection problem: Network is down'), 'Problema na conexão: Network is down');
    });

    test('unknown messages and null pass through', () {
      expect(localizeEngineError('Something new'), 'Something new');
      expect(localizeEngineError(null), isNull);
    });

    test('English stays English', () {
      expect(localizeEngineError('Connection lost'), 'Connection lost');
    });
  });
}
