# MindSprint Build, APK Generation & Deployment Guide

This guide walks through setting up the build environment, running verification checks, generating Android APKs / App Bundles, installing on physical devices (Wi-Fi or USB), signing for Google Play, and building for iOS.

---

## 1. Prerequisites

- **Flutter SDK**: 3.50+ (Dart `^3.14.4`)
- **Android SDK**: Platform 35 & 36, Build-Tools 36.1.0, NDK 28, CMake 3.22.1, Android Platform-Tools (`adb`)
- **Java (JDK)**: JDK 17+ (Android Studio bundled JBR works out of the box)

Verify your environment at any time:
```bash
flutter doctor -v
```

> **Note (this workspace)**: If `flutter` or `adb` is not on your shell `PATH`, use the full paths:
> - Flutter: `/home/laks/development/flutter/bin/flutter`
> - ADB: `/home/laks/Android/Sdk/platform-tools/adb`

---

## 2. Pre-Build Verification

Always run static analysis and the test suite before building a release package:

```bash
flutter pub get
flutter analyze
flutter test
```

All 6 unit/widget tests in `test/widget_test.dart` should pass with 0 analyzer issues.

---

## 3. Generating Android APKs

### Option A: Universal Release APK (Easiest for sharing/sideloading)
Includes all CPU architectures (`armeabi-v7a`, `arm64-v8a`, `x86_64`) in a single file (~50 MB):

```bash
flutter build apk --release
```

Output:
```text
build/app/outputs/flutter-apk/app-release.apk
```

### Option B: Smaller Per-Architecture APKs (~18–20 MB each)
Produces separate APKs per CPU architecture (modern Android phones use `arm64-v8a`):

```bash
flutter build apk --release --split-per-abi
```

Outputs:
```text
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
```

### Option C: Android App Bundle (`.aab`) for Google Play Store
Google Play requires `.aab` format for store uploads:

```bash
flutter build appbundle --release
```

Output:
```text
build/app/outputs/bundle/release/app-release.aab
```

---

## 4. Installing on a Physical Android Device

### Method 1: Wireless Debugging over Wi-Fi (Android 11+, No Cable)
Make sure your phone and PC are on the **same Wi-Fi network**.

1. On your phone: **Settings → About phone** → tap **Build number** 7 times to enable Developer Options.
2. Go to **Settings → System → Developer options → Wireless debugging** and enable it.
3. **One-time pairing**:
   - Tap **Pair device with pairing code** (keep the popup open).
   - Run:
     ```bash
     adb pair <PHONE_IP>:<PAIRING_PORT> <6_DIGIT_CODE>
     ```
4. **Connect** using the main IP & port shown on the Wireless debugging screen:
   ```bash
   adb connect <PHONE_IP>:<CONNECT_PORT>
   adb devices
   ```
   *(Tip: `adb mdns services` lists active wireless debugging IPs and ports on your Wi-Fi network.)*
5. **Install & launch the APK**:
   ```bash
   adb -s <PHONE_IP>:<CONNECT_PORT> install -r build/app/outputs/flutter-apk/app-release.apk
   adb -s <PHONE_IP>:<CONNECT_PORT> shell am start -n com.example.mindsprint/.MainActivity
   ```
   Or run with hot-reload during development:
   ```bash
   flutter run -d <PHONE_IP>:<CONNECT_PORT>
   ```

### Method 2: USB Cable
1. Enable **USB debugging** under Developer Options and connect via USB.
2. Run:
   ```bash
   adb install -r build/app/outputs/flutter-apk/app-release.apk
   ```

### Method 3: Direct File Transfer
Copy `build/app/outputs/flutter-apk/app-release.apk` to your phone (USB, Drive, Nearby Share) and tap the APK file on your phone to install (allow "Install unknown apps" if prompted).

---

## 5. Production Release Signing (Before Publishing to Google Play)

Currently, `android/app/build.gradle.kts` signs release builds with the default debug key (`signingConfigs.getByName("debug")`) and uses the placeholder application ID `com.example.mindsprint`. Before publishing publicly:

1. **Choose a unique Application ID** in `android/app/build.gradle.kts`:
   - Update `namespace` and `applicationId` (e.g., `com.yourname.mindsprint`).
2. **Generate an upload keystore** (keep this file and password safe and **never commit it to Git**):
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. **Create `android/key.properties`** (add `android/key.properties` to `.gitignore`):
   ```properties
   storePassword=<YOUR_STORE_PASSWORD>
   keyPassword=<YOUR_KEY_PASSWORD>
   keyAlias=upload
   storeFile=/home/<USER>/upload-keystore.jks
   ```
4. **Configure `signingConfigs.create("release")`** in `android/app/build.gradle.kts` following the official Flutter signing docs: https://docs.flutter.dev/deployment/android#signing-the-app
5. **Update version** in `pubspec.yaml` (`version: 1.0.0+1` → increment both semantic version and `+buildNumber` for every Play Store upload).

---

## 6. iOS Build Notes

The entire Flutter codebase (`lib/` and `shared_preferences`) is iOS-compatible out of the box, and the `ios/` scaffold is included in this repository.

- **Requirement**: Compiling `.ipa` files or deploying to an iPhone/iPad requires **macOS + Xcode** (either locally on a Mac or via CI/CD such as GitHub Actions `macos-latest` or Codemagic).
- **Commands on macOS**:
  ```bash
  flutter pub get
  flutter run                 # Run on connected iPhone or Simulator
  flutter build ipa --release # Build signed App Store / TestFlight archive
  ```
- **Quick iPhone preview without a Mac**:
  ```bash
  flutter build web
  ```
  Serve `build/web` over local Wi-Fi and open it in Safari on iPhone → **Share → Add to Home Screen**.

---

## 7. Common Build Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| Gradle download timeout / NDK archive closed mid-download | Transient network reset on first build | Re-run `flutter build apk --release`; cached Gradle/SDK components resume cleanly |
| `adb connect` says `failed to connect` | Device not yet paired on this Wi-Fi network or port changed | Run `adb mdns services` to verify current port, then `adb pair` before `adb connect` |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Existing install signed with a different keystore | Uninstall the old MindSprint app from the phone and re-run `adb install` |
| Stale build cache after dependency upgrades | Cached Gradle or Flutter intermediates | Run `flutter clean && flutter pub get && flutter build apk --release` |
