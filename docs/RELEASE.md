# Release (Google Play)

How to build and sign the Android release for Google Play (ROADMAP → release target, ADR-035; signing decisions in ADR-067). Store texts and form answers are in `STORE_LISTING.md`; the privacy policy is `PRIVACY_POLICY.md`.

## What is set in the project

| Item | Value | Where |
| --- | --- | --- |
| Application ID | `com.chowdhuryelab.smart_kids_doodle` | `android/app/build.gradle.kts`. **Permanent once the first build is uploaded.** Change it before then if it is not the one you want. |
| Version | `1.0.0+1` (versionName 1.0.0, versionCode 1) | `pubspec.yaml` `version:`. Raise the number after `+` for every upload; Play rejects a versionCode it has seen. |
| minSdk | 24 (Android 7.0) | Flutter 3.50 default (`flutter.minSdkVersion`) |
| targetSdk / compileSdk | 36 (Android 16) | Flutter 3.50 default. Play requires new apps and updates to target API 35 since 31 Aug 2025 and, on Google's yearly schedule, API 36 from 31 Aug 2026; 36 meets both. Check the current rule in Play Console → Policy → Target API level before submitting, and expect API 37 to be required for updates from about Aug 2027. |
| App name on the device | Smart Kids Doodle | `android/app/src/main/AndroidManifest.xml` `android:label` |
| Launcher icon | Adaptive icon (crayon trio) | `android/app/src/main/res/mipmap-*`, made by `tool/gen_app_icon.dart` |
| Permissions (release) | None declared by the app; libraries add `ACCESS_NETWORK_STATE` and one app-private permission, never `INTERNET` (see "Permissions") | merged manifest |

## Release signing

Google Play uses **Play App Signing**: Google keeps the key that signs what users install (the app signing key), and you sign each upload with your own **upload key**. If the upload key is lost or leaked, Google can reset it; the app signing key is never at risk. The project never contains the key or its passwords.

### 1. Create the upload key (once, by the owner)

**Done 2026-12-11** for this project: `android/app/kids_doodle.jks` (JKS, RSA 2048, valid 10000 days, alias `kids_doodle`), with `android/key.properties` in the owner's checkout. Neither is in git. Upload certificate SHA-256: `B2:58:27:A1:90:61:2C:5C:18:6C:7C:6B:6C:F2:7F:E9:38:64:41:D3:A4:FC:57:93:BD:B8:8F:F9:52:9B:05:9A`. Back up the `.jks` and its passwords outside the repository now: a lost upload key can be reset through Play support, but that takes days. The steps below are for recreating the key or setting up another machine.

Run from the repository root (the key lands in `android/app/`, which git ignores). `keytool` comes with the JDK (Android Studio bundles one in `jbr/bin`).

Windows:

```
keytool -genkey -v -keystore android\app\kids_doodle.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias kids_doodle
```

macOS / Linux:

```
keytool -genkey -v -keystore android/app/kids_doodle.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias kids_doodle
```

It asks for a keystore password, a key password (pressing Enter makes it the same) and a name/organisation for the certificate. Keep the `.jks` file and both passwords in a password manager and a second safe place. **Never commit them**: `.gitignore` and `android/.gitignore` ignore `key.properties`, `*.jks` and `*.keystore`.

### 2. Point the build at it

Create `android/key.properties` (ignored by git):

```
storePassword=<keystore password>
keyPassword=<key password>
keyAlias=kids_doodle
storeFile=kids_doodle.jks
```

`storeFile` is relative to `android/app` (here the key sits at `android/app/kids_doodle.jks`), or an absolute path. Use forward slashes on Windows. A missing entry stops the build with a message naming it.

Without `android/key.properties` the release build is signed with the **debug** key and Gradle prints `WARNING: android/key.properties not found ...`. That keeps CI and local release builds working, but Play refuses a debug-signed upload.

### 3. Build

```
flutter build appbundle --release
```

The bundle is `build/app/outputs/bundle/release/app-release.aab`. Check that it is signed with the upload key:

```
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

The owner should be `CN=Smart Kids Doodle` and the SHA-256 the one in step 1, not `CN=Android Debug`.

### 4. First upload and Play App Signing

1. In Play Console, create the app (default language English, App, Free). Free cannot be changed to paid later.
2. Go to Test and release → Testing → Closed testing (or Internal testing for a first try), create a release and upload `app-release.aab`. On the first upload, accept **Play App Signing** with a Google-generated app signing key (the default). Your upload key is registered from this first bundle.
3. Download the **upload certificate** and **app signing certificate** fingerprints from Test and release → App integrity and keep them with the key.
4. Every later release: raise the build number in `pubspec.yaml`, build, upload.

Personal developer accounts created after 13 Nov 2023 must run a closed test with at least 12 testers for 14 days in a row before they can apply for production access. The ROADMAP's closed test (2027-01-17) to submission (2027-02-14) leaves room for that, but only if the testers join in the first days.

## Permissions

The app's own manifest (`android/app/src/main/AndroidManifest.xml`) declares no permissions. `INTERNET` appears only in `src/debug` and `src/profile` manifests, which Flutter needs for hot reload and DevTools; they are not part of a release build.

The release build's merged manifest (`build/app/intermediates/packaged_manifests/release/processReleaseManifestForPackage/AndroidManifest.xml` after `flutter build appbundle --release`, 2026-12-11; who added what is in `build/app/outputs/logs/manifest-merger-release-report.txt`) has no `INTERNET` permission and only these two:

- `android.permission.ACCESS_NETWORK_STATE`, added by `androidx.media3:media3-common` / `media3-exoplayer` 1.4.1, the player behind `just_audio`. ExoPlayer reads the network type to tune streaming; the app only plays bundled asset files. It is a "normal" permission (granted at install, no prompt), reveals only whether the device is online, and cannot send anything without `INTERNET`. It is **kept** (ADR-067): removing it with `tools:node="remove"` is only safe if every ExoPlayer code path that queries connectivity handles the `SecurityException`, which cannot be checked without the library sources and a device run. Play shows it in the listing's permission details; it does not affect the Data safety answers.
- `com.chowdhuryelab.smart_kids_doodle.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, a signature-level permission that AndroidX core (1.18.0) defines and uses for the app's own unexported broadcast receivers on Android 13+. Only this app holds it; it gives no access to anything.

Plugins checked: `share_plus` adds a non-exported `FileProvider` and receiver (no permission); `file_picker` uses the system document picker (it adds `<queries>` for `GET_CONTENT`/`OPEN_DOCUMENT`/`CREATE_DOCUMENT`, no storage permission); `wakelock_plus` uses `FLAG_KEEP_SCREEN_ON` (no `WAKE_LOCK`); `flutter_tts`, `audio_session` and `path_provider` add none. If a plugin upgrade adds a permission, check it here before the next release. Remove one with `tools:node="remove"` only when the code path that needs it is never used.

The manifest also has a `<queries>` entry for `android.intent.action.TTS_SERVICE`, which `flutter_tts` needs to find the device's speech engine on Android 11+ (package visibility). It is not a permission.

## Privacy policy URL

Play requires a public privacy-policy URL for an app aimed at children. The policy is `docs/PRIVACY_POLICY.md` (GitHub-flavoured Markdown; keep it at that path). The `privacy-policy` workflow (`.github/workflows/privacy-policy.yml`) renders it with pandoc and deploys it to GitHub Pages on every push to `master` that changes it (or when run by hand), at:

https://macdipu.github.io/kids_doodle/privacy-policy/

One-time setup by the owner: repo Settings → Pages → Build and deployment → Source: **GitHub Actions**, then run the workflow (Actions → privacy-policy → Run workflow) and open the URL. The workflow warns while `[...]` placeholders remain. The same file is bundled into the app and shown in Parent Zone → Privacy policy, so a policy change reaches the app only with the next release.

## What the owner must do

- [x] Create the upload key and `android/key.properties` (done 2026-12-11; a release bundle built with them carries the SHA-256 above)
- [ ] Back up `android/app/kids_doodle.jks` and its passwords outside the repository
- [ ] Fill `[DEVELOPER NAME]`, `[CONTACT EMAIL]` and `[EFFECTIVE DATE]` in `docs/PRIVACY_POLICY.md` and have it reviewed
- [ ] Set GitHub Pages Source to "GitHub Actions" once and check the policy is live at the URL above
- [ ] Create the app in Play Console, accept Play App Signing on the first upload
- [ ] Fill the store listing, target audience, content rating and Data safety forms from `STORE_LISTING.md`, with the policy URL above
- [ ] Recruit closed testers if the account needs the 12-tester, 14-day test

## Before each upload

- [ ] `flutter analyze`, `flutter test`, `dart run tool/validate_content.dart` pass
- [ ] Build number raised in `pubspec.yaml`
- [ ] `android/key.properties` present; `keytool -printcert -jarfile` shows the upload key
- [ ] Merged manifest still has no permission beyond the two above (and no `INTERNET`)
- [ ] `docs/PRIVACY_POLICY.md` has no `[...]` placeholders left (it is bundled into the app and shown in the Parent Zone)
- [ ] Data safety form still matches the code (`STORE_LISTING.md`)
