# Firestore schema, access patterns, and rules review

Target: Firebase project goal-sathi, Standard (default) database.

## Collections and access

- users/{uid}: private profile with email and phone. Only that UID can read it. Client creates a player/active profile. User edits only first name, last name, and phone; role/status changes use trusted Cloud Functions.
- teams/{teamId}: coach owned team. A coach creates a team with their own UID; only authorized team coaches can read/manage it. Team members can read team details.
- teams/{teamId}/coaches/{uid}: coach association controlled by the team owner or trusted admin.
- teams/{teamId}/members/{uid}: denormalized team display name, position, and jersey number; no email/phone is copied into team rosters. Authorized team coaches manage roster records; members read their own record.
- teams/{teamId}/matches/{matchId}: team match summary and notes. Team members read; authorized coaches write.
- reports/{reportId}: authenticated users submit bounded reports; admins review.
- auditLogs/{entryId}: writes are Admin SDK only; admins read.
- Admin user searches, aggregate counts, role assignment, and account status actions use callable Cloud Functions and Admin SDK because users contains PII and is owner-readable only.

## Current client queries

- users/{uid}.get(source: server) after Firebase Auth state changes.
- No team, match, report, or admin queries are currently used by the Flutter UI.
- Callable backend queries aggregate counts on users by role/status and teams; admin user list is ordered by document ID with optional role filter.

## Devil's advocate review

1. Public unauthenticated list: denied; no public reads.
2. Read another user's profile: denied by UID-only user get; admin list uses callable backend with a custom claim check.
3. Self-update role/status/email/UID/createdAt: denied by changed-key and immutable-field checks.
4. Create an admin or coach profile: denied; self-created profiles must be player/active.
5. Arbitrary user fields and oversized profile strings: denied by exact field set and size/type validation.
6. Suspended account data access: denied by active-account checks; Auth account is disabled and refresh tokens revoked by backend.
7. Cross-team coach access: denied unless team owner or explicit coach association.
8. Player roster/match modification: denied; only authorized team coaches/admin can write.
9. Arbitrary team/member/match fields: denied by exact schemas and per-field bounds.
10. User-created audit entry: denied; Admin SDK is the only writer.
11. Client role/status mutation: denied directly; callable backend requires admin and role=admin custom claims.
12. Timestamp/ownership tampering: creation timestamps must equal request time; UID and team owner are immutable on client updates.

These are design checks rather than emulator attack tests. Validate rules with the Firestore Emulator before production use. Deploying rules/functions and bootstrapping the first admin remain Firebase project operations.
