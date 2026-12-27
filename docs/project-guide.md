# Goal Sathi project guide

## 1. Product and current implementation

Goal Sathi is a football team and player app. Authentication uses Firebase Authentication, and the Firebase UID identifies each account. After authentication, the app loads `users/{uid}`, validates account status and role, then renders the matching dashboard.

Roles are:

- `player`
- `coach`
- `admin`

New self-registrations are always active players. Users do not select a role during login or signup.

Implemented workflows include:

- Player: profile summary, personal match statistics entered by a coach, and configurable statistics visibility (`private`, `team`, or `public`).
- Coach: owner-managed teams, roster add/remove, match scheduling/results, formations, lineups, player ratings, scouting watchlists, team summaries, team editing, soft archiving, and conflict-aware edits.
- Admin: platform counts, a user list (up to 100 results), local search, role changes, and account status changes through callable functions.

Some dashboard areas remain informational or unconnected. In particular, admin team moderation/reports, player profile editing and picture upload, notifications, and discovery of teams where a coach is an associate rather than owner are not implemented.

## 2. Architecture

The app follows the existing MVVM + Provider pattern; it does not use Riverpod.

```text
Flutter screen
    │ reads state / sends user actions
    ▼
Provider ChangeNotifier ViewModel
    │ calls domain operation
    ▼
Repository
    │
    ├── Firebase Auth
    ├── Cloud Firestore
    └── Callable Cloud Functions (privileged admin/team operations)
```

Key files:

- `lib/main.dart`: Firebase initialization, Provider registration, and `AuthWrapper`.
- `lib/view/authentication/widgets/sign_up.dart`: shared login, signup, and password reset UI.
- `lib/model/user_model.dart`: validated `UserRole`, `AccountStatus`, and private user profile.
- `lib/repository/auth_repository.dart`: email/password auth and server profile retrieval.
- `lib/viewmodel/auth_viewmodel.dart`: auth-state subscription, loading/profile/error states, and auth actions.
- `lib/repository/team_repository.dart`: team, roster, match, lineup, scouting, and player-stat access.
- `lib/viewmodel/coach_dashboard_viewmodel.dart`: coach-owned team streams and actions.
- `lib/viewmodel/player_dashboard_viewmodel.dart`: player statistics retrieval and aggregates.
- `lib/repository/admin_repository.dart` and `lib/viewmodel/admin_dashboard_viewmodel.dart`: callable admin operations and view state.
- `lib/view/dashboard/`: role-specific screens and shared styling components.
- `firestore.rules`: client-side database authorization.
- `functions/index.js`: trusted server operations using the Firebase Admin SDK.

## 3. Authentication and routing

1. `AuthViewModel` subscribes to Firebase `authStateChanges()` when the app starts.
2. For a signed-in Firebase user, `AuthRepository.getUserProfile` fetches `users/{uid}` from the server.
3. Missing, malformed, or suspended profiles do not open a dashboard. Firestore/network errors display a retry path.
4. `player` opens the player screen. `coach` and `admin` also require matching Firebase ID token claims; admin requires both `role=admin` and `admin=true`.
5. Logout calls Firebase Auth sign-out; the auth listener returns the app to login.

The auth form does not push a dashboard directly. The root auth wrapper controls the active screen, which also restores sessions after app restarts.

Password login and password reset use email. Phone is collected at signup as profile data; it is not used for login or reset because exposing a pre-auth email lookup would weaken privacy.

## 4. Firestore data contract

Timestamps written by clients use Firestore server timestamps. User documents are keyed by Firebase UID.

### `users/{uid}`

Fields:

| Field | Type | Notes |
| --- | --- | --- |
| `uid` | string | Must equal the document ID |
| `firstName`, `lastName` | string | Required profile name |
| `email`, `phone` | string | Private contact fields |
| `role` | string | `player`, `coach`, or `admin` |
| `status` | string | `active` or `suspended` |
| `statsVisibility` | string | Optional `private`, `team`, or `public`; older profiles default to `team` |
| `createdAt`, `updatedAt` | timestamp | Server timestamps |

A user may read their own profile and edit first name, last name, phone, and `statsVisibility`. The client cannot change email, role, status, UID, or creation time. Admin screens obtain other users' contact data through a callable function, not a broad Firestore read.

### `teams/{teamId}`

Fields: `name`, `ownerCoachUid`, `visibility` (`private` or `members`), optional `isArchived`/`archivedAt`, `createdAt`, and `updatedAt`.

Related subcollections:

- `coaches/{uid}`: coach association with UID and added timestamp.
- `members/{uid}`: roster record with UID, team ID/name, profile full name, position, jersey number, and timestamps. The trusted `addTeamPlayer` function verifies the target is an active player and copies their name.
- `matches/{matchId}`: team ID, opponent, kickoff timestamp, status, score, formation, and timestamps.
  - `playerStats/{uid}`: rating (0–10), goals, assists, minutes, match/team references, and timestamps.
  - `lineupPlayers/{uid}`: UID, position, starting-player flag, and timestamps.
  - `coachNotes/{noteId}`: private tactical notes readable by authorized coaches.
- `scouting/{prospectId}`: prospect name, age, position, rating, watchlist flag, notes, and timestamps.

Players can read only their own roster/stat/lineup records under teams they belong to. Coaches can manage data for teams authorized to them. The app's current coach team stream queries owner teams only.

### Other collections

- `reports/{reportId}`: bounded user-submitted report fields. Admin review screen is not yet implemented.
- `auditLogs/{entryId}`: written by trusted Cloud Functions for supported admin/team actions; clients cannot write audit records.

The exact field allowlists and constraints are defined in [../firestore.rules](../firestore.rules).

## 5. Cloud Functions

The functions are callable endpoints in `functions/index.js`:

| Function | Purpose |
| --- | --- |
| `setUserRole` | Admin-only role assignment; updates the profile and Auth custom claims |
| `setAccountStatus` | Admin-only suspend/reactivate; updates profile status and Auth disabled state |
| `addTeamPlayer` | Verifies coach team access and active player UID before adding a roster record |
| `getAdminOverview` | Returns user-role/status and team counts |
| `getAdminUsers` | Returns up to 100 user summaries with optional role filter |

Admin operations require an active profile and Firebase token claims `role=admin`, `admin=true`. Role and account status are not granted by Flutter-side controls.

## 6. Firebase setup and deployment

Firebase project: `goal-sathi`. The configured database is the Standard `(default)` Firestore database.

1. In Firebase Console, enable Email/Password Authentication.
2. Confirm Firestore `(default)` is provisioned. Do not create a second database unless the app is reconfigured for it.
3. Confirm Android Firebase app registration matches `com.goalsathi.goalsathi` and the checked-in Google Services file.
4. Install Flutter dependencies:
   ```sh
   flutter pub get
   ```
5. Install Functions dependencies:
   ```sh
   npm --prefix functions install
   ```
6. Deploy rules and Functions:
   ```sh
   npx -y firebase-tools@latest deploy --only firestore:rules,functions --project goal-sathi
   ```

The rules have been syntax-checked in Firebase CLI dry-run mode. A dry run does not deploy them.

### Bootstrap the first admin

No client can create an administrator. Before an admin can use the dashboard, a trusted operator must use the Firebase Admin SDK in a secured environment to:

1. Choose the existing user's Firebase UID.
2. Ensure `users/{uid}` exists and set `role: admin`, `status: active`, and a server `updatedAt`.
3. Set Auth custom claims `{ role: 'admin', admin: true }`.
4. Have that user sign out and back in to refresh the ID token.

Do not put service-account keys in the Flutter app or commit them to this repository. After bootstrap, admins can grant coach/admin roles through the callable operation.

### Migrate existing accounts

Older profiles may have no `role`/`status` fields and may store `createdAt` as an ISO string. Such profiles will be rejected by role routing or fail current rules validation. Run a one-time Admin SDK migration before rollout:

- Add role `player` and status `active` to ordinary existing accounts.
- Convert creation/update fields to Firestore timestamps.
- Assign coach/admin profile roles and custom claims only through a trusted operator/admin process.
- Keep each document ID and `uid` equal to the Firebase Auth UID.

Review the data and take a backup before running a production migration.

## 7. Local checks

From the repository root:

```sh
flutter analyze
flutter test
```

The current Flutter test suite is a smoke/widget test. It does not validate real Firebase credentials, callable deployment, Firestore rules behavior, suspended-session revocation, or all 12 requested login scenarios. Use Firebase Emulator Suite/auth test accounts to verify those integration paths before release.

## 8. Known implementation gaps

- Admin search is limited to the first 100 results; pagination is not implemented.
- Admin team management, report moderation, and audit-log viewing are not connected to screens.
- Coach's live team list includes teams where the account is the owner; associated-coach discovery needs a query/workflow.
- Player profile picture, position editing, and alerts are not implemented. Team settings, archive, edit-conflict handling, and statistics visibility are implemented in the coach/player dashboards.
- Some settings and empty states are explanatory placeholders.
- Web/desktop Firebase options and release signing are not configured.
- Review Firestore rules and run emulator tests before production launch.

## 9. Visual reference

The Flutter UI uses Goal Sathi's deep background `#06130B`, forest green `#1F5C3B`, secondary green `#2F7D52`, cream `#F6F0E1`, and coral `#FF6B5E` / `#FF9A8B`. The root file `goal-sathi-auth (2).html` is a standalone coach dashboard design reference and is not loaded at runtime.
