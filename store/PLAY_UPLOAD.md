# Quickie: Google Play release notes

Everything needed to put Quickie (`com.okkodex.quickieshare`) on Google Play. Answers follow the
Remote-for-android-tv project's `store/PLAY_POLICY_RULES.md` and `store/PLAY_UPLOAD.md`, which
hold the account addresses and the Play Console page list. Read the policy rules before any listing,
graphic or upload.

## Status (11 Dec 2026)

| Item | State |
|---|---|
| Upload key | Done: `release/keys/upload-keystore.jks`, details in `release/keys/KEYS_AND_PASSWORDS.txt`. **Not in git** (the GitHub repo is public). Back it up. |
| Release signing | Done: `android/app/build.gradle.kts` signs release builds with it via `android/key.properties`. |
| App icon | Done: the owner's 3D Q design (ring, two spheres, capsule tail, swooshes), drawn in `lib/core/widgets/quickie_logo.dart` and rendered by `tool/app_icon/make_icons_test.dart`. Play icon: `store/graphics/icon_512.png`. |
| Location promise | Done: About and the permissions screen now say Quickie never *tracks* location (Android 12 and older ask for it only to open a direct link) and never collects data. |
| Location permissions declaration (precise location, due 28 Jan 2027) | Sent to Google 19 Dec 2026, in review. Feature **Nearby devices**. Reason: Quickie sends files directly between two nearby phones over Wi-Fi and Bluetooth. It never reads, stores or sends the user's location. ACCESS_FINE_LOCATION is limited to Android 12 and older (maxSdkVersion 32). There, Android requires it to open a local-only Wi-Fi hotspot and to scan for nearby phones over Bluetooth LE. Approximate location is not accepted for these calls. It is asked only to open a direct link. The location button is not available on these Android versions. |
| Privacy policy | `store/privacy_policy.html` (developer okkodex, okkodex.ai@gmail.com, +8801307044600), published on Google Sites from okkodex.ai at the URL in `lib/core/config/links.dart`. The app links it from Settings → Privacy policy. |
| Feature graphic, screenshots | Done: `store/graphics/feature_graphic.png` (1024 x 500) and phone screenshots `01`–`05` (1080 x 1920, 9:16 as Play requires, phone frame with status bar), drawn by `tool/store_assets_test.dart`. No landscape screenshot: it made the listing look like a tablet app. |
| Title check | **Open.** Search Play for the title; no other app may have it. |
| Foreground service video | Done: `store/video/quickie_foreground_service.mp4`, unlisted on the okkodex YouTube channel: https://youtube.com/shorts/Kz_wjw5a2WM |

## Play Console progress (okkodex, 11 Dec 2026)

App created: **Quickie: Offline File Share**, `com.okkodex.quickieshare`, app id `4972973280540083054`
(console address: `developers/6848304742413930485/app/4972973280540083054/<page>`).

| Step | State |
|---|---|
| Create app (App, Free, en-US; policy and US export declarations agreed by the owner) | Done |
| Closed testing - Alpha (`tracks/4699454441443958714`): 178 countries; email lists Test 2 (26) + Tester list (33); feedback okkodex.ai@gmail.com | Done |
| Release 1 (1.0.0), bundle signed with the okkodex upload key (SHA-1 `7F:F5:81:…:2D:84`), notes "First release." | Saved |
| App content: privacy policy, sign-in (No), ads (No), target audience 13+, data safety (no data), government (No), financial (none), health (none), advertising ID (No), trader status (Yes, no ToS) | Done |
| Content rating (IARC terms agreed by the owner) | Done |
| Store settings: Tools; tags Tools, Productivity; okkodex.ai@gmail.com, +8801307044600 | Done |
| Default store listing: texts, icon, feature graphic, screenshots `01`–`05` from `store/graphics/screenshots/` (uploaded as `quickie_phone_1..5.png`); AI asset declaration: don't label (drawn by code) | Done |
| Foreground service declaration: Data sync → Network processing → Other, video link above (the release Preview raised no photo/video declaration) | Done |
| Send for review (Publishing overview): 16 changes sent 11 Dec 2026 | **In review** |

Graphics are drawn by `tool/store_assets_test.dart` (run `flutter test test/design --update-goldens` first).
Privacy policy: Google Site "quickie_share" in okkodex.ai, published at the URL in `lib/core/config/links.dart`.

## 1. Build

```
flutter test
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`. Bump `version:` in `pubspec.yaml`
(`1.0.0+1` = versionName 1.0.0, versionCode 1) for every upload after the first.

If Gradle fails with "Unable to establish loopback connection", the user folder's space breaks
Java's local socket. Run first: `$env:JAVA_TOOL_OPTIONS='-Djdk.net.unixdomain.tmpdir=C:\Users\Public\jtmp'`.

## 2. Create the app

- Account: **okkodex** (`6848304742413930485`), Chrome profile "okkodex ai". The owner chose okkodex for Quickie on 11 Dec 2026,
  an exception to that console's no-new-apps rule (universal_ac_remote `store/OKKODEX_UPLOAD.md` K1). Personal account:
  production needs a closed test with 12 testers opted in for 14 days in a row, then Apply for production.
- App name: **Quickie: Offline File Share** (27 characters). No "free", "best", "#1", "no ads" in the title.
- Default language: English (United States). App, not game. Free.
- Play App Signing: let Google manage the app signing key; our keystore is only the upload key.

## 3. Store listing

**Short description** (max 80):
> Send photos, videos and big files to phones nearby. No internet or account.

**Full description:**
> Quickie sends photos, videos, music, documents and whole folders from phone to phone, fast, with no
> internet and no mobile data.
>
> - Works without internet. Phones connect over the same Wi‑Fi, or Quickie opens a direct link between
>   them on its own.
> - Private by design. Files go straight from one phone to the other: no upload, no relay, no server.
>   Every transfer is end-to-end encrypted, and both screens show the same 4-digit code so you can check
>   nobody is in between.
> - Checked on arrival. Each file is verified, and a dropped link picks up where it stopped.
> - Everything in one place. Photos, videos, music, apps, contacts, documents, eBooks and ZIP files, each
>   in its own tab.
> - Send to many. Share with a group of nearby phones at once.
> - Send to a computer. Open a page in any browser on the same Wi‑Fi to send or receive files.
> - Move to a new phone. Copy photos, videos, contacts and your app list to your new phone.
> - No account, no sign-up, no ads.
>
> Quickie only asks for a permission when you use the feature that needs it.

Category: **Tools**. Tags: file transfer, file sharing. Contact email: `okkodex.ai@gmail.com`. Phone: `+8801307044600`. Never okkodex.tech or the 01788 number (those are Threadpool Kodex's).

Graphics: icon `store/graphics/icon_512.png`; feature graphic 1024 x 500 (to make); 2–8 phone
screenshots from a release build.

## 4. App content answers

**Privacy policy:** the published URL of `store/privacy_policy.html` (to publish).

**Ads:** No ads.

**App access:** All functionality is available without special access (no login).

**Content rating** (IARC questionnaire): category "All other app types". Answer No to violence,
sexuality, language, drugs, gambling. Users can share files with each other: Yes, only with phones
the user picks nearby, with no public sharing, chat or user profiles. Expected: Everyone / PEGI 3.

**Target audience:** 13–15, 16–17 and 18+. Never under 13 (that brings in the Families policy).

**Data safety:**
- Does the app collect or share any of the required user data types? **No.**
- Why this is true: Quickie has no server, analytics, crash reporting, ads or account. Files and
  contacts move only when the user starts a transfer, directly to a nearby device the user picked,
  end-to-end encrypted. Google's Data safety rules don't count user-initiated, end-to-end encrypted
  transfers to another user as collection or sharing.
- If any SDK or server is ever added, update this and the privacy policy before the upload.

**Government apps / Financial features / Health / News:** No / none / none / not a news app.

**Advertising ID:** No (no ads SDK; check the merged manifest has no `AD_ID` permission).

**Foreground service permissions** (`FOREGROUND_SERVICE_DATA_SYNC`):
- Type: **Data sync**.
- Description: "Quickie runs a data sync foreground service only while a file transfer the user
  started is in progress, so a large transfer between two phones finishes when the screen locks or
  the user switches apps. While it runs, an ongoing notification ("Quickie - Transferring files")
  is shown; tapping it opens the transfer screen, where the user can pause or cancel. The service
  stops as soon as the transfer ends."
- Video: `store/video/quickie_foreground_service.mp4` (27 s): sending 3 videos (2.5 GB), locking
  the screen with the notification shown, unlocking to the transfer still running, then complete.
  Built from the app's real screens with no device: `QUICKIE_VIDEO=1 flutter test test/design
  --update-goldens --plain-name video`, then `python tool/fgs_video.py`. Upload it as an unlisted
  YouTube video on okkodex.ai and paste the link.

**Photo and video permissions** (`READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`):
- Google allows these only when broad access is the app's core purpose. Declare:
  "Quickie is a file-transfer and phone-migration app. Its core function is showing all of the user's
  photos and videos so they can pick many at once to send to another phone, and Phone Clone copies
  the whole photo and video library to a new phone. The Android photo picker can't select a whole
  library or folders, or keep the gallery view the transfer screen needs."
- If Google rejects it: drop both permissions and use the photo picker for sending; Phone Clone then
  copies only what the user picks.

**Contacts** (`READ_CONTACTS`): no Console form, but the app must explain it before asking (it does:
the Send screen's Contacts tab and Phone Clone each explain it before the system prompt) and the privacy
policy must cover it (it does).

**Apps tab:** lists installed apps (launcher `<queries>` only, no `QUERY_ALL_PACKAGES`) and sends an app's
APK files to the phone the user picked; split apps go as one folder. The app list never leaves the phone, so
Data safety stays "no data collected".

**Install unknown apps** (`REQUEST_INSTALL_PACKAGES`): App content → Sensitive app permissions → Request
install packages. Core purpose: **File sharing / transfer**. Description: "Quickie sends and receives files
between nearby phones, including apps the user chooses to share. After an app arrives, the user can tap
Install; Quickie hands the received APK files (one APK or a split app's files) to Android's installer, which
asks the user to confirm. Quickie never downloads apps from the internet and never installs anything the
user did not receive and tap." Video: receive an app, tap Install, Android's confirm screen.

**All files access** (`MANAGE_EXTERNAL_STORAGE`): App content → Sensitive app permissions → All files access.
Core purpose: **Device-to-device data migration / file transfer** (pick the closest option offered, e.g.
"File management"). Description: "Quickie's Files tab has a Phone storage browser so users can send any
file or whole folder on the phone or SD card to another phone, the same way a file manager does. The system
file picker can't show folders like WhatsApp media or Android's shared storage in full. Access is asked for
only when the user opens Phone storage, and only the files the user ticks are read and sent." Video: open
Files → Phone storage → allow → tick a folder → send it.

## 5. Release

Closed testing first, with the same tester list as the okkodex AC apps. After 12 testers have been opted in for 14 days,
Dashboard → Apply for production. Release name `1.0.0 (1)`. Release notes: "First release."

## Before every upload

1. The address bar shows `developers/6848304742413930485` (okkodex).
2. `flutter analyze` and `flutter test` pass.
3. Look at the icon, feature graphic and every screenshot: no other company's logo, no price or rank words.
4. Nothing in this release sends data off the phone that Data safety doesn't declare.
5. The About screen's commitments match the manifest's permissions.
