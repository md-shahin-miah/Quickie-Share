# Quickie

Offline file sharing that is fast, clean and safe. No ads, no account, no internet needed.

The product plan and the screen designs are in [docs/](docs/).

## Layout

```
packages/quickie_core/      The transfer engine. Pure Dart, no Flutter, open-source candidate.
  lib/src/protocol/           Length-prefixed framing, message types
  lib/src/crypto/             Device identity (X25519), handshake, ChaCha20-Poly1305 channel
  lib/src/transfer/           Send / receive sessions, resume, SHA-256 checks, group send
  lib/src/discovery/          UDP multicast + broadcast beacons
  lib/src/pairing/            6-character codes, QR payload
  lib/src/web/                Browser transfer (HTTP server + page)
  test/                       Engine tests over loopback, including resume and tampering

lib/
  core/                       Shared app plumbing
    di/injection.dart           get_it registrations (data sources, repositories, use cases)
    router/app_router.dart      go_router routes and onboarding redirect
    theme/                      Colours and type from the design
    platform/                   Method channel to Android (hotspot, Wi-Fi join, media scan, FGS)
    widgets/                    Avatar, pill buttons, radar, QR view, cards
    entities/                   Shared kernel (PickedFile)
  features/<feature>/
    domain/                     Entities, repository interfaces, use cases (no Flutter, no plugins)
    data/                       Repository implementations, data sources (plugins, quickie_core)
    presentation/               Riverpod providers, screens, widgets
```

Features: `onboarding`, `home`, `files`, `transfer`, `connectivity`, `history`, `friends`,
`profile`, `web_share`, `group_share`, `phone_clone`.

Dependency direction: presentation → domain ← data. Riverpod providers read use cases from
get_it; widgets never touch repositories or plugins directly.

## How a transfer works

1. **Find**: every open Quickie announces itself over UDP (multicast `239.255.77.81:47821`,
   broadcast and directed broadcast). The Receive screen makes a phone visible to everyone for
   10 minutes; otherwise only saved friends see it. A receiving phone also advertises a small
   Bluetooth LE record, so phones that are not on the same Wi-Fi still appear ("Direct link").
2. **Connect** (fallback ladder): shared network first; otherwise the local-only hotspot in a
   scanned QR code; otherwise the sender asks over Bluetooth and the receiver opens its hotspot
   and answers with its name and password. The sender joins with `WifiNetworkSpecifier`
   (Android 7 to 9: a temporary saved network, removed afterwards). Bluetooth never carries
   file data. Receive opens its hotspot straight away and shows it; on Android 8 to 12 that
   needs the Location switch on, which the turn-on sheet before Send and Receive asks for.
   Phones whose Wi-Fi chip cannot run a hotspot beside Wi-Fi (the Moto g45, for one) open a
   Wi-Fi Direct group on the Wi-Fi's own channel instead, which senders join the same way, and
   stay on their Wi-Fi. If neither opens, Receive asks to turn Wi-Fi off.
3. **Handshake**: X25519 ephemeral + identity keys, HKDF-SHA256, optional typed code mixed into
   the salt. Both screens show the same 4-digit code.
4. **Consent**: the receiver sees who, what and how big, and accepts or declines.
5. **Transfer**: 1 MiB encrypted chunks, per-file SHA-256 at the end. A dropped link reconnects
   for 60 s and continues from the bytes already on disk. Documents, shared files and folders
   are read straight from their content:// URIs through a file descriptor; nothing is copied
   to a temporary file first. The sender keeps up to four chunks in flight and the receiver
   reads the next one while writing this one; SHA-256 runs in background isolates
   (encryption is native on phones), so the UI isolate only moves bytes around.
   `dart compile exe benchmark/transfer_bench.dart` in `packages/quickie_core` measures it.

## Running

```
flutter pub get
flutter run                                   # Android device or emulator
cd packages/quickie_core && dart test         # engine tests
flutter test --exclude-tags design            # app tests
flutter test test/design --update-goldens     # renders the designed screens to build/design/
```

Received files go to `Download/Quickie/{Photos,Videos,Music,Files}`; folders and Phone Clone
media keep their original paths (for example `DCIM/Camera/`).

## Languages

English, Bengali, Hindi, Indonesian, Urdu (right to left) and Portuguese. The app starts in the
phone's language when it is one of these; Settings → Language changes it.

- `lib/l10n/app_en.arb` is the English source. A new string goes there (with `@key` placeholder
  metadata when it has `{placeholders}`), and code reads it as `tr.key` (`lib/core/l10n/l10n.dart`),
  in widgets and anywhere else.
- Translations live in `lib/l10n/source/<lang>.txt`, one `key = "text"` per line. Then:

  ```
  python tool/l10n_build.py    # writes app_<lang>.arb; stops on missing keys or placeholders
  flutter gen-l10n
  ```

- Plurals use ICU (`{count, plural, =1{…} other{…}}`); counts are formatted per language.
- Received-file folder names stay English on every language, so files always land in the same place.
- Check a language visually: `QUICKIE_LANG=1 flutter test test/design --update-goldens --plain-name lang`
  renders key screens for every language into `build/lang/`.
- The translations were written without a native-speaker review; have one before a wide launch.

## Not built yet

- Several TCP connections per transfer and packing small files into one frame. Measured on
  loopback, the per-file time was waiting (ACKs, state saves, file opens), now removed without
  changing the wire format; revisit only if phone-to-phone tests still show small files slow.
- Wi-Fi Aware and Wi-Fi Direct rungs of the transport ladder.
- Phone Clone for messages (needs the default-SMS-app role to restore).
- Bluetooth uses the testing company id `0xFFFF`; replace with an assigned id before launch.
