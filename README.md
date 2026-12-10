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
   and answers with its name and password. The sender joins with `WifiNetworkSpecifier`.
   Bluetooth never carries file data.
3. **Handshake**: X25519 ephemeral + identity keys, HKDF-SHA256, optional typed code mixed into
   the salt. Both screens show the same 4-digit code.
4. **Consent**: the receiver sees who, what and how big, and accepts or declines.
5. **Transfer**: 1 MiB encrypted chunks, per-file SHA-256 at the end. A dropped link reconnects
   for 60 s and continues from the bytes already on disk. Documents, shared files and folders
   are read straight from their content:// URIs through a file descriptor; nothing is copied
   to a temporary file first.

## Running

```
flutter pub get
flutter run                                   # Android device or emulator
cd packages/quickie_core && dart test         # engine tests
flutter test --exclude-tags design            # app tests
flutter test test/design --update-goldens     # renders all 17 designed screens to build/design/
```

Received files go to `Download/Quickie/{Photos,Videos,Music,Files}`; folders and Phone Clone
media keep their original paths (for example `DCIM/Camera/`).

## Not built yet

- Parallel TCP streams and small-file batching (single stream today).
- Moving the engine to a background isolate for very large transfers.
- Wi-Fi Aware and Wi-Fi Direct rungs of the transport ladder.
- Phone Clone for messages (needs the default-SMS-app role to restore).
- Tablet two-pane layout, translations other than English.
- Bluetooth uses the testing company id `0xFFFF`; replace with an assigned id before launch.
