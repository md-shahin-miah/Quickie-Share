# Quickie: Google Play release notes

Everything needed to put Quickie (`com.okkodex.quickieshare`) on Google Play. Answers follow the
Remote-for-android-tv project's `store/PLAY_POLICY_RULES.md` and `store/PLAY_UPLOAD.md`, which
hold the account addresses and the Play Console page list. Read the policy rules before any listing,
graphic or upload.

## Status (10 Dec 2026)

| Item | State |
|---|---|
| Upload key | Done: `release/keys/upload-keystore.jks`, details in `release/keys/KEYS_AND_PASSWORDS.txt`. **Not in git** (the GitHub repo is public). Back it up. |
| Release signing | Done: `android/app/build.gradle.kts` signs release builds with it via `android/key.properties`. |
| App icon | Done: the owner's 3D Q design (ring, two spheres, capsule tail, swooshes), drawn in `lib/core/widgets/quickie_logo.dart` and rendered by `tool/app_icon/make_icons_test.dart`. Play icon: `store/graphics/icon_512.png`. |
| Location promise | **Open.** About says "We will never request location permission" and the permissions screen says "We never use your location, contacts or personal data", but the manifest asks for location on Android 12 and older, and the Contacts tab reads contacts. Reword them before upload. |
| Privacy policy | **Open.** Draft in `store/privacy_policy.html`; publish it (e.g. a Google Sites page) and paste the link below. |
| Feature graphic, screenshots | **Open.** 1024 x 500 feature graphic and at least 2 phone screenshots from a real build. |
| Title check | **Open.** Search Play for the title; no other app may have it. |
| Foreground service video | **Open.** Record a short video of a large transfer continuing with the screen locked. |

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

- Account: Threadpool Kodex (`8338642567536078847`), the organization account for every new app.
  Organization accounts need no 12-tester closed test before production.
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
> - Phone Clone. Move photos, videos, contacts and your app list to a new phone.
> - No account, no sign-up, no ads.
>
> Quickie only asks for a permission when you use the feature that needs it.

Category: **Tools**. Tags: file transfer, file sharing. Contact email: `okkodex.tech@gmail.com`.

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
  the user switches apps. A notification shows the progress and lets the user cancel. The service
  stops as soon as the transfer ends."
- Video: screen recording of starting a large transfer, locking the screen, the progress
  notification, and the finished transfer (unlisted YouTube link).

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
APK files to the phone the user picked; split apps go as one folder. Quickie can't install them
(`REQUEST_INSTALL_PACKAGES` is removed on purpose); the other phone installs single APKs from its Files app.
The app list never leaves the phone, so Data safety stays "no data collected".

**All files access:** never. The Files tab opens the system picker filtered to Documents, eBooks,
Archives or APKs instead of listing the phone's storage itself.

## 5. Release

New apps in Threadpool Kodex start in open testing, then production (see the TV project's
`store/PLAY_UPLOAD.md` for the track pages). Release name `1.0.0 (1)`. Release notes: "First release."

## Before every upload

1. Header says Threadpool Kodex.
2. `flutter analyze` and `flutter test` pass.
3. Look at the icon, feature graphic and every screenshot: no other company's logo, no price or rank words.
4. Nothing in this release sends data off the phone that Data safety doesn't declare.
5. The About screen's commitments match the manifest's permissions.
