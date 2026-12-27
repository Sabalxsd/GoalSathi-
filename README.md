# Goal Sathi

Goal Sathi is a Flutter football app backed by Firebase Authentication, Cloud Firestore, and callable Cloud Functions. One email/password sign-in flow routes active users to a player, coach, or administrator dashboard according to their server-managed profile.

## Current capabilities

- Email/password signup, login, and password reset.
- New accounts receive the player role by default.
- Auth state restoration and profile validation before dashboard routing.
- Player dashboard with personal match ratings, goals, assists, minutes, and average rating when coaches have recorded match data.
- Coach dashboard for owner-managed teams, roster management, match schedules/results, formations, player ratings, scouting watchlists, team summaries, team editing, and soft archiving.
- Player statistics privacy controls: private (player and coaches), team (team members and coaches), or public to signed-in users.
- Admin overview and user search, role assignment, and account suspension/reactivation through callable backend operations.
- Firestore rules that scope access by UID, active account, role claims, team ownership, and team membership.
- Goal Sathi dark-green and coral visual style. The HTML mockup is a design reference; it is not loaded by the Flutter app.

See [docs/project-guide.md](docs/project-guide.md) for architecture, data schema, Firebase setup, deployment, and known limitations. See [docs/firestore-security-model.md](docs/firestore-security-model.md) for the Firestore access model.

## Stack

- Flutter / Dart
- Material 3 widgets via `material_ui`
- Provider `ChangeNotifier` with MVVM
- Firebase Authentication
- Cloud Firestore
- Firebase Callable Cloud Functions
- Firebase project: `goal-sathi`
- Firestore database: Standard edition, `(default)`

## Run locally

Prerequisites: Flutter SDK compatible with the Dart constraint in [pubspec.yaml](pubspec.yaml), Android Studio or Xcode, and access to Firebase project `goal-sathi`.

```sh
flutter pub get
flutter run
```

Useful checks:

```sh
flutter analyze
flutter test
```

## Firebase setup

Firebase client options are in [lib/firebase_options.dart](lib/firebase_options.dart); Android also uses [android/app/google-services.json](android/app/google-services.json).

Before testing role-based flows in a Firebase environment:

1. Enable Email/Password in Firebase Authentication.
2. Confirm the `goal-sathi` project has Firestore `(default)`.
3. Install the Cloud Functions dependencies: `npm --prefix functions install`.
4. Deploy Firestore rules and callable functions:
   ```sh
   npx -y firebase-tools@latest deploy --only firestore:rules,functions --project goal-sathi
   ```
5. Migrate existing profile documents to include a valid `role`, `status`, and Firestore timestamp fields.
6. Bootstrap the first admin using a trusted Admin SDK environment. The Flutter app cannot grant admin access.

Deploying rules/functions and provisioning the first admin are Firebase project operations. They are not performed by `flutter run`. See the project guide for the required claims and profile fields.

## Project layout

```text
lib/
  main.dart                         Firebase initialization and role router
  model/                            User, team, match, and admin summary models
  repository/                       Firebase Auth, Firestore, and Functions access
  viewmodel/                        Provider ChangeNotifiers and screen state
  view/authentication/widgets/      Shared login, signup, and reset-password UI
  view/dashboard/                   Player, coach, admin, and shared dashboard UI
functions/
  index.js                          Trusted callable backend operations
  package.json
firestore.rules                     Firestore authorization and schema checks
docs/
  project-guide.md                  Architecture and operational instructions
  firestore-security-model.md       Access patterns and security model
```

## Status and limits

- Admin user list/search currently returns at most the first 100 records. The dashboard filters that returned page locally.
- The admin dashboard has user role/status operations and overview counts. Team moderation and reported-content review screens are not connected yet.
- Coach team queries currently list teams owned by the signed-in coach. The rules and backend also recognize coach associations, but associated-team discovery is not wired into the list query.
- Player match statistics appear only after a coach records them. Profile picture upload, player profile editing, and notifications are not implemented.
- Existing widget tests are a smoke test; they do not exercise Firebase Authentication, Firestore rules, or callable functions end to end.
- Web, desktop, and release signing are not configured.

## License

Private app (`publish_to: 'none'`).
