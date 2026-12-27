# Firestore security model

Target: Firebase project `goal-sathi`, Standard `(default)` database. The rules in [../firestore.rules](../firestore.rules) are a prototype and should be tested in the Firestore Emulator and reviewed before production deployment.

## Collections and access

- `users/{uid}`: private profile containing email and phone. The user can read their own document and update first name, last name, phone, and `statsVisibility` (`private`, `team`, or `public`). Client-created profiles must be active players. Role/status changes are performed by Admin SDK callable functions.
- `teams/{teamId}`: name, owner coach UID, visibility, timestamps, and optional archive fields. Owners create/manage the team, edit details with optimistic concurrency, and soft-archive it without deleting match history. Team members and authorized coaches can read it.
- `teams/{teamId}/coaches/{uid}`: coach association documents. Only the team owner or admin can change associations. An association document does not grant a coach claim by itself.
- `teams/{teamId}/members/{uid}`: roster data contains UID, team ID/name, display name, position, jersey number, and timestamps, but no email or phone. Coaches manage roster records; a player can read their own roster record. The `addTeamPlayer` callable validates player role/status and derives the display name.
- `teams/{teamId}/matches/{matchId}`: match score, status, formation, opponent, and kickoff time. Team members can read; authorized coaches can write.
- Match `playerStats/{uid}`: bounded match rating/goals/assists/minutes. Players always retain access to their own stats; coaches for the team can manage records; other team members can read when the player chooses `team`; all signed-in users can read when the player chooses `public`. `private` restricts stats to the player and authorized coaches.
- Match `lineupPlayers/{uid}`: position and starting-player flag. Players can read their own lineup record; coaches can read/manage the team lineup.
- Match `coachNotes/{noteId}`: private tactical notes readable and writable only by authorized coaches/admins.
- `teams/{teamId}/scouting/{prospectId}`: prospect data accessible to authorized coaches/admins.
- `reports/{reportId}`: authenticated users can create bounded reports; admin claims are required to review.
- `auditLogs/{entryId}`: no client writes. Admin SDK functions append administrative and team actions; active admins can read.

## Trusted custom claims

- Admin access requires both token claims `role == 'admin'` and `admin == true`, plus an active admin profile.
- Coach writes require the token claim `role == 'coach'`, an active profile, and ownership or a coach association for that team.
- A role string in Firestore alone cannot grant privileged access.
- The first admin must be provisioned through a trusted Admin SDK process. Functions validate the caller's claims and active profile.

## Current access patterns

Flutter code:

- Reads `users/{uid}` from the server when Firebase Auth state changes.
- Streams teams where `ownerCoachUid == currentCoachUid`.
- Streams roster, matches, and scouting records under the selected owner team.
- Reads match player stats with a collection-group query filtered by the current UID.
- Uses callable Functions for admin summaries, user list/actions, and roster addition.

Callable backend queries use Admin SDK privileges after checking claims and profile status. Admin user summaries include email, so they are not exposed via a broad Firestore user-list rule. The user list is limited to 100 records.

## Security review and verification limits

The rules use default-deny behavior, owner UID checks, custom-claim authorization, exact document key sets, field type/length/range checks, and immutable identity/timestamp checks for client updates. They deny direct client role/status updates, cross-team coach writes, player roster/match writes, arbitrary audit log writes, and reads of other users' private profiles.

Firebase CLI dry-run confirmed the rules compile. That is a syntax check, not an emulator penetration test. Verify authorization and query behavior with the Firestore Emulator, especially role changes, suspended accounts, member queries, and collection-group player-stat queries. Deploying the rules/functions and bootstrapping/migrating accounts are separate Firebase operations.
