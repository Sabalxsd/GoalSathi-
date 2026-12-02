# Goal Sathi

Flutter mobile app for Goal Sathi — a football companion experience with Firebase-backed authentication. Users can sign up, sign in (email or phone), reset passwords, and land on a personalized dashboard after login.

**Package:** `goalsathi`  
**Version:** `1.0.0+1`  
**Platforms:** Android, iOS  
**Application ID:** `com.goalsathi.goalsathi`  
**Firebase project:** `goal-sathi`

---

## Features

| Feature | Status | Description |
| --- | --- | --- |
| Email / password sign-up | Done | Creates Firebase Auth user + Firestore profile |
| Sign-in with email or phone | Done | Phone looks up email via Firestore, then signs in |
| Password reset | Done | Sends reset email (phone → email lookup supported) |
| Auth state routing | Done | `AuthWrapper` shows dashboard or sign-in |
| Dashboard | Done | Shows user name, email, phone; sign-out |
| Light / dark auth UI | Done | Toggle on the auth screen |
| Profile / cards | Placeholder | Empty stubs under `lib/view/profile/` |

---

## Tech stack

| Layer | Choice |
| --- | --- |
| UI | Flutter (Material 3), `material_ui` |
| State management | Provider (`ChangeNotifier`) |
| Auth | Firebase Authentication |
| Database | Cloud Firestore (`users` collection) |
| Architecture | MVVM |
| Language | Dart SDK `^3.13.4` |

### Main dependencies

- `firebase_core`, `firebase_auth`, `cloud_firestore`
- `provider`
- `cupertino_icons`, `material_ui`
- Dev: `flutter_lints`, `flutter_test`

---

## Architecture (MVVM)

```
┌─────────────────┐     ┌──────────────────┐     ┌──────────────────┐
│     View        │────▶│    ViewModel     │────▶│   Repository     │
│  (Widgets / UI) │◀────│ AuthViewModel    │◀────│ AuthRepository   │
└─────────────────┘     └──────────────────┘     └────────┬─────────┘
                                                          │
                                                          ▼
                                                 Firebase Auth +
                                                 Cloud Firestore
```

- **View** — UI only; calls ViewModel methods and reacts to state.
- **ViewModel** — loading / error / success messages; exposes auth actions.
- **Repository** — Firebase Auth + Firestore; maps errors to user-friendly text.
- **Model** — `UserModel` for profile data stored in Firestore.

Auth session is observed via `authStateChanges`. When a user is present, the profile is loaded from Firestore; when absent, the app shows the sign-in flow.

---

## Project structure

```
GoalSathi-rijwan-development/
├── lib/
│   ├── main.dart                 # Firebase init, Provider, AuthWrapper
│   ├── firebase_options.dart     # FlutterFire platform config
│   ├── model/
│   │   └── user_model.dart       # User profile model (Firestore map)
│   ├── repository/
│   │   └── auth_repository.dart  # Firebase Auth + Firestore users API
│   ├── viewmodel/
│   │   └── auth_viewmodel.dart   # Auth UI state & actions
│   ├── view/
│   │   ├── authentication/
│   │   │   └── widgets/
│   │   │       ├── sign_up.dart      # Sign-in / sign-up / forgot UI
│   │   │       └── login_screen.dart # Stub
│   │   ├── dashboard/
│   │   │   └── dashboard_screen.dart
│   │   └── profile/                  # Placeholders
│   └── constants/                    # Placeholders (colors, images)
├── assets/images/
│   └── goal_sathi_logo.png
├── android/                      # Android host (Google Services plugin)
├── ios/                          # iOS host
├── pubspec.yaml
└── analysis_options.yaml
```

---

## Getting started

### Prerequisites

- Flutter SDK compatible with Dart `^3.13.4`
- Android Studio / Xcode for device or emulator builds
- Firebase project access for `goal-sathi`
- `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) already wired via FlutterFire

### Install & run

```bash
# From project root
flutter pub get
flutter run
```

### Useful commands

```bash
flutter analyze
flutter test
flutter build apk
flutter build ios
```

---

## Firebase setup

Configured via FlutterFire (`lib/firebase_options.dart`).

| Platform | Support |
| --- | --- |
| Android | Configured |
| iOS | Configured (`iosBundleId`: `com.goalsathi.goalsathi`) |
| Web / macOS / Windows / Linux | Not configured |

Android uses the Google Services Gradle plugin (`com.google.gms.google-services`).

### Firestore data model — `users`

Documents are keyed by Firebase Auth UID.

| Field | Type | Notes |
| --- | --- | --- |
| `uid` | `string` | Same as document ID |
| `firstName` | `string` | |
| `lastName` | `string` | |
| `email` | `string` | Used for Auth |
| `phone` | `string` | Used for phone → email lookup |
| `createdAt` | `string` (ISO-8601) | Set on sign-up |

Phone-based sign-in and password reset query:

```text
users where phone == <input> limit 1 → read email → Firebase Auth
```

Ensure Firestore security rules allow authenticated users to read/write their own `users/{uid}` document, and that phone lookup queries are permitted for your chosen auth flow.

---

## Authentication flows

### Sign up

1. User enters first name, last name, email, phone, password (min 6 chars).
2. `AuthViewModel.signUp` → `AuthRepository.signUp`.
3. Firebase Auth account created; display name set to full name.
4. Profile written to `users/{uid}`.
5. App navigates to the dashboard.

### Sign in

1. User enters **email or phone** + password.
2. If the identifier has no `@`, repository finds email by phone in Firestore.
3. `signInWithEmailAndPassword`, then load Firestore profile.
4. `AuthWrapper` / navigation shows the dashboard.

### Forgot password

1. User enters email or phone.
2. Resolve to email if needed; call `sendPasswordResetEmail`.
3. UI shows a generic success message (does not confirm whether the account exists).

### Sign out

Dashboard logout calls `AuthViewModel.signOut`, clears local user state, and returns to sign-in.

---

## UI & branding

Auth and dashboard use a football-inspired dark theme with optional light mode on the auth screen.

| Token | Hex | Usage |
| --- | --- | --- |
| Cream | `#F6F0E1` | Light bg / dark text |
| Deep | `#06130B` | Dark background |
| Forest | `#1F5C3B` | Primary / cards |
| Forest 2 | `#2F7D52` | Accent |
| Coral | `#FF6B5E` | Focus / highlights |

App seed color in `ThemeData`: `#1F5C3B` (dark Material 3 scheme).

Logo asset: `assets/images/goal_sathi_logo.png`

---

## Key entry points

| File | Role |
| --- | --- |
| [`lib/main.dart`](lib/main.dart) | App bootstrap, providers, `AuthWrapper` |
| [`lib/view/authentication/widgets/sign_up.dart`](lib/view/authentication/widgets/sign_up.dart) | Auth UI (sign-in / sign-up / forgot) |
| [`lib/view/dashboard/dashboard_screen.dart`](lib/view/dashboard/dashboard_screen.dart) | Post-login home |
| [`lib/viewmodel/auth_viewmodel.dart`](lib/viewmodel/auth_viewmodel.dart) | Auth state for UI |
| [`lib/repository/auth_repository.dart`](lib/repository/auth_repository.dart) | Firebase / Firestore integration |
| [`lib/model/user_model.dart`](lib/model/user_model.dart) | User profile model |

---

## Current limitations / next steps

- Profile and card screens are empty placeholders.
- `constants/` color and image helpers are stubs (colors are hardcoded in widgets today).
- `login_screen.dart` is a stub; real auth UI lives in `sign_up.dart` (`SignInPage`).
- Web and desktop Firebase options are not configured.
- Release Android signing still uses the debug keystore (see `android/app/build.gradle.kts`).
- Matches / tactics content on the dashboard is placeholder copy only.

Suggested follow-ups: flesh out profile, add goal/match features, move shared colors into `constants/`, tighten Firestore rules, and configure release signing.

---

## License

Private project (`publish_to: 'none'` in `pubspec.yaml`). Not published on pub.dev.
