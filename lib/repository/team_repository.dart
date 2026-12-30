import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../model/team_models.dart';
import '../model/user_model.dart';

class TeamRepository {
  TeamRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final rnd = Random();
    return List.generate(6, (index) => chars[rnd.nextInt(chars.length)]).join();
  }

  Stream<List<TeamModel>> watchCoachTeams(String coachUid) {
    return _firestore.collection('teams')
        .where('ownerCoachUid', isEqualTo: coachUid)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TeamModel.fromSnapshot).toList());
  }

  Future<String> createTeam(String coachUid, String name) async {
    final inviteCode = _generateInviteCode();
    final ref = await _firestore.collection('teams').add({
      'name': name.trim(),
      'ownerCoachUid': coachUid,
      'visibility': 'private',
      'inviteCode': inviteCode,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Future<void> joinTeamWithInviteCode({
    required String inviteCode,
    required UserModel user,
  }) async {
    final normalizedCode = inviteCode.trim().toUpperCase();
    final querySnapshot = await _firestore
        .collection('teams')
        .where('inviteCode', isEqualTo: normalizedCode)
        .limit(1)
        .get();

    if (querySnapshot.docs.isEmpty) {
      throw Exception('Invalid invite code. Please check and try again.');
    }

    final teamDoc = querySnapshot.docs.first;
    final teamId = teamDoc.id;
    final teamName = teamDoc.data()['name'] as String? ?? 'Team';

    await _firestore
        .collection('teams')
        .doc(teamId)
        .collection('members')
        .doc(user.uid)
        .set({
      'uid': user.uid,
      'teamId': teamId,
      'teamName': teamName,
      'fullName': user.fullName,
      'position': 'Player',
      'joinedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<TeamMemberModel>> watchMembers(String teamId) {
    return _firestore.collection('teams').doc(teamId).collection('members')
        .orderBy('fullName')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(TeamMemberModel.fromSnapshot).toList());
  }

  Future<void> addMember({
    required TeamModel team,
    required String uid,
    required String position,
    required int jerseyNumber,
  }) async {
    await _functions.httpsCallable('addTeamPlayer').call({
      'teamId': team.id,
      'uid': uid.trim(),
      'position': position.trim(),
      'jerseyNumber': jerseyNumber,
    });
  }

  Future<void> removeMember(TeamMemberModel member) {
    return _firestore.collection('teams').doc(member.teamId)
        .collection('members').doc(member.uid).delete();
  }

  Stream<List<MatchModel>> watchMatches(String teamId) {
    return _firestore.collection('teams').doc(teamId).collection('matches')
        .orderBy('kickoffAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(MatchModel.fromSnapshot).toList());
  }

  Future<void> createMatch({
    required TeamModel team,
    required String opponent,
    required DateTime kickoffAt,
  }) async {
    await _firestore.collection('teams').doc(team.id).collection('matches').add({
      'teamId': team.id,
      'opponent': opponent.trim(),
      'kickoffAt': Timestamp.fromDate(kickoffAt),
      'status': 'scheduled',
      'goalsFor': 0,
      'goalsAgainst': 0,
      'formation': '4-3-3',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateMatch(MatchModel match, {
    required String status,
    required int goalsFor,
    required int goalsAgainst,
    required String formation,
  }) {
    return _firestore.collection('teams').doc(match.teamId)
        .collection('matches').doc(match.id).update({
      'status': status,
      'goalsFor': goalsFor,
      'goalsAgainst': goalsAgainst,
      'formation': formation,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> saveCoachNotes({
    required TeamModel team,
    required MatchModel match,
    required String coachUid,
    required String body,
  }) async {
    final ref = _firestore.collection('teams').doc(team.id)
        .collection('matches').doc(match.id)
        .collection('coachNotes').doc('tactical');
    final old = await ref.get();
    await ref.set({
      'createdByUid': old.data()?['createdByUid'] ?? coachUid,
      'title': 'Tactical notes',
      'body': body,
      'createdAt': old.data()?['createdAt'] ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<LineupPlayerModel>> watchLineup(String teamId, String matchId) {
    return _firestore.collection('teams').doc(teamId)
        .collection('matches').doc(matchId)
        .collection('lineupPlayers').snapshots()
        .map((snapshot) => snapshot.docs
            .map(LineupPlayerModel.fromSnapshot).toList());
  }

  Future<void> setLineupPlayer({
    required TeamModel team,
    required MatchModel match,
    required TeamMemberModel player,
    required String position,
    required bool starter,
  }) async {
    final ref = _firestore.collection('teams').doc(team.id)
        .collection('matches').doc(match.id)
        .collection('lineupPlayers').doc(player.uid);
    final old = await ref.get();
    await ref.set({
      'uid': player.uid,
      'position': position,
      'starter': starter,
      'createdAt': old.data()?['createdAt'] ?? FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ScoutingProspect>> watchScouting(String teamId) {
    return _firestore.collection('teams').doc(teamId).collection('scouting')
        .orderBy('fullName')
        .snapshots()
        .map((snapshot) => snapshot.docs.map(ScoutingProspect.fromSnapshot).toList());
  }

  Future<void> addProspect({
    required String teamId,
    required String fullName,
    required int age,
    required String position,
    required double rating,
    required String notes,
  }) async {
    await _firestore.collection('teams').doc(teamId).collection('scouting').add({
      'fullName': fullName.trim(),
      'age': age,
      'position': position.trim(),
      'rating': rating,
      'watchlisted': true,
      'notes': notes.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProspectWatchlist(String teamId, ScoutingProspect prospect) {
    return _firestore.collection('teams').doc(teamId).collection('scouting')
        .doc(prospect.id).update({
      'watchlisted': !prospect.watchlisted,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeProspect(String teamId, String prospectId) {
    return _firestore.collection('teams').doc(teamId).collection('scouting')
        .doc(prospectId).delete();
  }

  Future<void> removeLineupPlayer(String teamId, String matchId, String uid) {
    return _firestore.collection('teams').doc(teamId)
        .collection('matches').doc(matchId)
        .collection('lineupPlayers').doc(uid).delete();
  }

  Future<void> deletePlayerStat({
    required String teamId,
    required String matchId,
    required String uid,
  }) async {
    await _firestore
        .collection('teams')
        .doc(teamId)
        .collection('matches')
        .doc(matchId)
        .collection('playerStats')
        .doc(uid)
        .delete();
  }

  Future<List<PlayerMatchStat>> getPlayerStats(String uid) async {
    final snapshot = await _firestore.collectionGroup('playerStats')
        .where('uid', isEqualTo: uid)
        .get(const GetOptions(source: Source.server));
    return snapshot.docs
        .map((doc) => PlayerMatchStat.fromMap(doc.data()))
        .toList()
      ..sort((a, b) => (b.matchDate ?? DateTime(0))
          .compareTo(a.matchDate ?? DateTime(0)));
  }

  Future<void> setPlayerStats({
    required TeamModel team,
    required MatchModel match,
    required TeamMemberModel player,
    required double rating,
    required int goals,
    required int assists,
    required int minutes,
    int yellowCards = 0,
    int redCards = 0,
  }) async {
    final ref = _firestore.collection('teams').doc(team.id)
        .collection('matches').doc(match.id)
        .collection('playerStats').doc(player.uid);
    final old = await ref.get();
    final data = <String, Object?>{
      'uid': player.uid,
      'teamId': team.id,
      'teamName': team.name,
      'matchId': match.id,
      'matchDate': Timestamp.fromDate(match.kickoffAt ?? DateTime.now()),
      'rating': rating,
      'goals': goals,
      'assists': assists,
      'minutes': minutes,
      'yellowCards': yellowCards,
      'redCards': redCards,
      'createdAt': old.exists ? old.data()!['createdAt'] : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    await ref.set(data);
  }
}
