# Building an Android APK for VaultQuest

This guide explains how to build, locate, and install Android APKs for **VaultQuest**.

---

## Prerequisites

- **Flutter:** `>=3.50.0` (`flutter --version`)
- **Java:** JDK 17 (configured in `android/app/build.gradle.kts`)
- **Android SDK:** Installed and verified via `flutter doctor`
- **Disk Space:** Ensure at least a few GB of free space are available before building

---

## Step 1: Install Dependencies

From the project root directory, run:

```bash
flutter pub get
```

If you are switching branches or want a fresh build, optionally clear previous build outputs first:

```bash
flutter clean
flutter pub get
```

---

## Step 2: Build the APK

Choose the build type that fits your use case:

| Build Type | Command | Output File | Best For |
| --- | --- | --- | --- |
| **Debug APK** | `flutter build apk --debug` | `build/app/outputs/flutter-apk/app-debug.apk` | Fast local testing and debugging |
| **Release APK (Universal)** | `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` | Sideloading on any Android device |
| **Release Split APKs** | `flutter build apk --release --split-per-abi` | `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | Smallest file size for modern phones (`arm64-v8a`) |

---

## Step 3: Install on an Android Device

### Option A: Direct USB Install

1. Enable **USB Debugging** on your Android phone and connect it via USB.
2. Verify your device is detected:

```bash
flutter devices
```

3. Install directly from Flutter:

```bash
flutter install
```

Or install a specific APK with `adb`:

```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Option B: Manual Sideload

1. Copy `build/app/outputs/flutter-apk/app-release.apk` (or `app-arm64-v8a-release.apk`) to your phone.
2. Open the file on your phone and allow installing from unknown sources if prompted.

---

## Publishing to Google Play (Future)

The current `release` build in `android/app/build.gradle.kts` uses the debug signing key for convenient local testing. Before publishing to the Google Play Store:

1. Generate an upload keystore (`keytool`) and configure `signingConfigs` in `android/app/build.gradle.kts`.
2. Build an Android App Bundle instead of an APK:

```bash
flutter build appbundle --release
```
