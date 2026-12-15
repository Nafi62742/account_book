<p align="center">
  <img src="assets/appicon/logo.png" alt="Account Book logo" width="160">
</p>

<h1 align="center">Account Book</h1>

<p align="center">
  A personal finance app for tracking income, spending and your balance, built with Flutter and Firebase.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black">
  <img alt="Platforms" src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-3D63DD">
</p>

## Features

- **Sign up and sign in** with email and password (Firebase Authentication).
- **Log entries** as Income, Spending or Assets, with a category (Food, Transport, Medicine, Movie, Travel expenses), an amount and a date.
- **Balance overview** on the home screen, with the list of your entries.
- **Category breakdown** as a pie chart.
- **Profile** stored in Cloud Firestore.
- **English and Japanese** interface, following the device language.

## Tech stack

| Area | Packages |
| --- | --- |
| UI | Flutter (Material), `pie_chart`, `flutter_spinkit`, `page_transition` |
| State and navigation | `get`, `provider` |
| Backend | `firebase_core`, `firebase_auth`, `cloud_firestore`, `http` |
| Localization | `flutter_localizations`, `intl` (ARB files in `lib/l10n`) |

## Getting started

Requirements: the [Flutter SDK](https://docs.flutter.dev/get-started/install) and an Android or iOS device or emulator.

```bash
git clone https://github.com/Nafi62742/account_book.git
cd account_book
flutter pub get
flutter run
```

The app uses Firebase. To run it against your own Firebase project, replace `android/app/google-services.json` (and add `ios/Runner/GoogleService-Info.plist` for iOS) with the files from your project, and enable Email/Password sign-in in Firebase Authentication.

## Project structure

```
lib/
├── Controllers/     profile and user controllers
├── Model/           user model and repository
├── l10n/            English and Japanese strings
├── res/             categories, constants and API URLs
├── routes/          named routes
├── theme/           app themes
├── view/            screens (auth, splash, home, details, chart, profile)
└── main.dart
```
