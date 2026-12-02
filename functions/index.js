const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {initializeApp} = require("firebase-admin/app");
const {getAuth} = require("firebase-admin/auth");
const {getFirestore, FieldPath, FieldValue} = require("firebase-admin/firestore");

initializeApp();

const validRoles = new Set(["player", "coach", "admin"]);
const validStatuses = new Set(["active", "suspended"]);

async function requireAdmin(request) {
  if (!request.auth ||
      request.auth.token.admin !== true ||
      request.auth.token.role !== "admin") {
    throw new HttpsError("permission-denied", "Admin access is required.");
  }
  const profile = await getFirestore().collection("users")
    .doc(request.auth.uid).get();
  if (!profile.exists ||
      profile.data().role !== "admin" ||
      profile.data().status !== "active") {
    throw new HttpsError("permission-denied", "Active admin access is required.");
  }
}

async function appendAudit(db, action, actorUid, targetUid, details = {}) {
  await db.collection("auditLogs").add({
    action,
    actorUid,
    targetUid,
    ...details,
    createdAt: FieldValue.serverTimestamp(),
  });
}

exports.setUserRole = onCall(async (request) => {
  await requireAdmin(request);
  const {uid, role} = request.data || {};
  if (typeof uid !== "string" || !validRoles.has(role)) {
    throw new HttpsError("invalid-argument", "A valid UID and role are required.");
  }

  const auth = getAuth();
  const db = getFirestore();
  const target = await auth.getUser(uid);
  const profileRef = db.collection("users").doc(uid);
  const profile = await profileRef.get();
  if (!profile.exists) {
    throw new HttpsError("not-found", "The user profile does not exist.");
  }
  if (uid === request.auth.uid && role !== "admin") {
    throw new HttpsError("failed-precondition", "Use another active admin to change your own role.");
  }
  if (profile.data().role === "admin" && role !== "admin") {
    const admins = await db.collection("users").where("role", "==", "admin").count().get();
    if (admins.data().count <= 1) {
      throw new HttpsError("failed-precondition", "The last admin cannot be demoted.");
    }
  }

  await auth.setCustomUserClaims(uid, {
    ...target.customClaims,
    role,
    admin: role === "admin",
  });
  await profileRef.update({role, updatedAt: FieldValue.serverTimestamp()});
  await appendAudit(db, "role_changed", request.auth.uid, uid, {role});
  return {uid, role};
});

exports.setAccountStatus = onCall(async (request) => {
  await requireAdmin(request);
  const {uid, status} = request.data || {};
  if (typeof uid !== "string" || !validStatuses.has(status)) {
    throw new HttpsError("invalid-argument", "A valid UID and status are required.");
  }

  const auth = getAuth();
  const db = getFirestore();
  const profileRef = db.collection("users").doc(uid);
  const profile = await profileRef.get();
  if (!profile.exists) {
    throw new HttpsError("not-found", "The user profile does not exist.");
  }

  if (status === "suspended" && profile.data().role === "admin") {
    const admins = await db.collection("users")
      .where("role", "==", "admin")
      .where("status", "==", "active")
      .count().get();
    if (admins.data().count <= 1) {
      throw new HttpsError("failed-precondition", "The last active admin cannot be suspended.");
    }
  }

  if (status === "suspended") {
    await profileRef.update({status, updatedAt: FieldValue.serverTimestamp()});
    await auth.updateUser(uid, {disabled: true});
    await auth.revokeRefreshTokens(uid);
  } else {
    await auth.updateUser(uid, {disabled: false});
    await profileRef.update({status, updatedAt: FieldValue.serverTimestamp()});
  }
  await appendAudit(db, "account_status_changed", request.auth.uid, uid, {status});
  return {uid, status};
});

async function requireTeamCoach(request, teamId) {
  if (!request.auth || request.auth.token.role !== "coach") {
    throw new HttpsError("permission-denied", "An active coach account is required.");
  }
  const db = getFirestore();
  const coach = await db.collection("users").doc(request.auth.uid).get();
  if (!coach.exists || coach.data().role !== "coach" ||
      coach.data().status !== "active") {
    throw new HttpsError("permission-denied", "An active coach account is required.");
  }

  const teamRef = db.collection("teams").doc(teamId);
  const team = await teamRef.get();
  if (!team.exists) throw new HttpsError("not-found", "Team not found.");
  const isOwner = team.data().ownerCoachUid === request.auth.uid;
  const coachLink = await teamRef.collection("coaches")
    .doc(request.auth.uid).get();
  if (!isOwner && !coachLink.exists) {
    throw new HttpsError("permission-denied", "You are not assigned to this team.");
  }
  return {db, teamRef, team};
}

exports.addTeamPlayer = onCall(async (request) => {
  const {teamId, uid, position, jerseyNumber} = request.data || {};
  if (typeof teamId !== "string" || typeof uid !== "string" ||
      typeof position !== "string" || position.length > 32 ||
      !Number.isInteger(jerseyNumber) || jerseyNumber < 0 || jerseyNumber > 99) {
    throw new HttpsError("invalid-argument", "Enter a valid player UID, position, and number.");
  }

  const {db, teamRef, team} = await requireTeamCoach(request, teamId);
  const profile = await db.collection("users").doc(uid).get();
  if (!profile.exists || profile.data().role !== "player" ||
      profile.data().status !== "active") {
    throw new HttpsError("failed-precondition", "The UID must belong to an active player.");
  }
  const fullName = [profile.data().firstName, profile.data().lastName]
    .filter(Boolean).join(" ").trim();
  if (!fullName || fullName.length > 100) {
    throw new HttpsError("failed-precondition", "The player profile has no valid name.");
  }

  const memberRef = teamRef.collection("members").doc(uid);
  if ((await memberRef.get()).exists) {
    throw new HttpsError("already-exists", "This player is already on the roster.");
  }
  await memberRef.set({
    uid,
    teamId,
    teamName: team.data().name,
    fullName,
    position: position.trim(),
    jerseyNumber,
    createdAt: FieldValue.serverTimestamp(),
    updatedAt: FieldValue.serverTimestamp(),
  });
  await appendAudit(db, "player_added_to_team", request.auth.uid, uid, {teamId});
  return {uid, teamId, fullName};
});

exports.getAdminOverview = onCall(async (request) => {
  await requireAdmin(request);
  const db = getFirestore();
  const users = db.collection("users");
  const [allUsers, players, coaches, admins, active, suspended, teams] =
    await Promise.all([
      users.count().get(),
      users.where("role", "==", "player").count().get(),
      users.where("role", "==", "coach").count().get(),
      users.where("role", "==", "admin").count().get(),
      users.where("status", "==", "active").count().get(),
      users.where("status", "==", "suspended").count().get(),
      db.collection("teams").count().get(),
    ]);
  return {
    users: allUsers.data().count,
    players: players.data().count,
    coaches: coaches.data().count,
    admins: admins.data().count,
    active: active.data().count,
    suspended: suspended.data().count,
    teams: teams.data().count,
  };
});

exports.getAdminUsers = onCall(async (request) => {
  await requireAdmin(request);
  const limit = Math.min(Math.max(Number(request.data?.limit) || 25, 1), 100);
  const role = request.data?.role;
  if (role != null && !validRoles.has(role)) {
    throw new HttpsError("invalid-argument", "Invalid role filter.");
  }

  const db = getFirestore();
  let query = db.collection("users").orderBy(FieldPath.documentId()).limit(limit);
  if (role) {
    query = db.collection("users").where("role", "==", role)
      .orderBy(FieldPath.documentId()).limit(limit);
  }
  const snapshot = await query.get();
  return {
    users: snapshot.docs.map((doc) => {
      const data = doc.data();
      return {
        uid: doc.id,
        fullName: [data.firstName, data.lastName].filter(Boolean).join(" "),
        email: data.email || "",
        role: data.role || "invalid",
        status: data.status || "invalid",
      };
    }),
  };
});
