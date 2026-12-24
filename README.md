# Wallet Mobile

Android client for a digital wallet, built with Flutter. Users can create an account, check their balance, add funds, send money to other wallets and review their transaction history, in an interface built around a custom liquid glass effect.

| | |
|---|---|
| **Download (Android APK)** | [Google Drive](https://drive.google.com/file/d/1b3rQdH9Spz9n3rPeXaA8FVgsNI0V_sSn/view?usp=drive_link) |
| **Backend repository** | [wallet-backend](https://github.com/mohanedSalaheldin/wallet-backend) |
| **API documentation** | [Swagger UI](https://wallet-backend-otfy.onrender.com/swagger-ui/index.html) |

> The app connects to an API hosted on a free Render instance. If the server has been idle, the first request can take up to a minute.

## Screenshots

| Sign in | Home | Send money |
|:---:|:---:|:---:|
| <img src="docs/screenshots/login.png" width="250" alt="Sign in screen"> | <img src="docs/screenshots/home.png" width="250" alt="Home screen"> | <img src="docs/screenshots/send.png" width="250" alt="Send money screen"> |
| **Review transfer** | **Activity** | **Deposit** |
| <img src="docs/screenshots/review.png" width="250" alt="Review transfer screen"> | <img src="docs/screenshots/activity.png" width="250" alt="Activity screen"> | <img src="docs/screenshots/deposit.png" width="250" alt="Deposit screen"> |

## Contents

- [Features](#features)
- [Technology](#technology)
- [Project structure](#project-structure)
- [Getting started](#getting-started)
- [Configuration](#configuration)
- [Testing](#testing)
- [Building a release](#building-a-release)
- [Design notes](#design-notes)

## Features

- **Accounts.** Sign up and sign in with an email address or phone number. The session token is kept in encrypted storage, and an expired session returns the user to the sign-in screen.
- **Home.** Current balance, account number with a copy action, and the most recent activity. Pull to refresh.
- **Send money.** Only the ten digits of the account number are typed; the `WAL-` prefix is fixed. The recipient's name is fetched and shown on a review screen before the transfer is confirmed.
- **Deposit.** Add funds through the same review and receipt flow.
- **Safe retries.** Every payment carries an idempotency key that is kept across retries, so a payment that times out can be retried without being applied twice.
- **Activity.** Full history grouped by day, with filters for incoming and outgoing transactions.
- **Input validation.** Amounts are limited to two decimals and, for transfers, to the available balance. Transfers to one's own account are blocked.

## Technology

| Area | Choice |
|---|---|
| Framework | Flutter 3.41, Dart 3.11 |
| State management | `flutter_bloc` (Cubit) with `equatable` states |
| Networking | `dio` |
| Navigation | `go_router` |
| Secure storage | `flutter_secure_storage` |
| Rendering | Impeller, with a custom GLSL fragment shader for the glass surfaces |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |

## Project structure

The code is organised by feature. Each feature keeps its data access, state and screens together; shared building blocks live in `core`.

```
lib
├── core
│   ├── network       API client, error mapping
│   ├── router        Routes and authentication redirects
│   ├── storage       Secure token storage
│   ├── theme         Colours, spacing, typography, scroll behaviour
│   ├── utils         Money, dates, account numbers, validators
│   └── widgets       Reusable widgets, including the glass components
├── features
│   ├── auth          Sign in and sign up
│   ├── wallet        Home, balance and activity
│   └── payment       Deposit and transfer forms, review and receipt
├── app.dart
└── main.dart
shaders
└── liquid_glass.frag
```

Data flows in one direction: **Screen → Cubit → Repository → ApiClient**. Screens render Cubit states, Cubits hold the logic, and repositories translate between the API and the app's models.

## Getting started

Requirements: Flutter 3.41 or later and an Android device or emulator.

```bash
git clone <repository-url>
cd wallet-mobile
flutter pub get
flutter run
```

By default the app uses the hosted API, so no backend setup is needed.

## Configuration

The API address is set at build time with `API_BASE_URL`:

| Target | Command |
|---|---|
| Hosted API (default) | `flutter run` |
| Local backend from the Android emulator | `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080/api/v1` |
| Local backend from a USB-connected phone | `adb reverse tcp:8080 tcp:8080`, then `flutter run --dart-define=API_BASE_URL=http://localhost:8080/api/v1` |

To run the backend locally, see the [backend repository](https://github.com/mohanedSalaheldin/wallet-backend).

## Testing

```bash
flutter analyze
flutter test
```

The tests cover the API client and its error messages, every Cubit, and the main flows through the app: sign up, transfers with retries, input validation, unknown recipients, deposits, activity filters, copying the account number and the fixed header.

## Building a release

```bash
flutter build apk --release
```

This produces a single APK for all common Android devices (`arm64-v8a`, `armeabi-v7a`, `x86_64`) at `build/app/outputs/flutter-apk/app-release.apk`. For smaller per-device files, add `--split-per-abi`.

The release build is currently signed with the debug key. That is enough for direct installation, but not for publishing on Google Play.

## Design notes

**Liquid glass.** Cards, buttons and headers bend the background behind them like a thick piece of glass. A fragment shader (`shaders/liquid_glass.frag`) samples the backdrop, refracts it near the rounded edges, adds a light frost and a slight colour separation, and brightens the rim. Devices without shader support fall back to a standard blur. Long lists use a lighter variant without refraction to keep scrolling smooth.

**Fixed headers.** Screen titles and actions stay in place while the content scrolls underneath them.

**Payments and network failures.** When a payment request fails without a response, the app cannot know whether the server processed it. It keeps the same idempotency key for the retry, so the server either completes the payment once or returns the original result.
