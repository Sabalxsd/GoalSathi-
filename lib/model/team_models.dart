import 'package:cloud_firestore/cloud_firestore.dart';

DateTime? _asDate(Object? value) =>
    value is Timestamp ? value.toDate() : value is DateTime ? value : null;

class TeamModel {
  const TeamModel({
    required this.id,
    required this.name,
    required this.ownerCoachUid,
    required this.visibility,
    required this.inviteCode,
  });

  final String id;
  final String name;
  final String ownerCoachUid;
  final String visibility;
  final String inviteCode;

  factory TeamModel.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return TeamModel(
      id: snapshot.id,
      name: data['name'] as String? ?? '',
      ownerCoachUid: data['ownerCoachUid'] as String? ?? '',
      visibility: data['visibility'] as String? ?? 'private',
      inviteCode: data['inviteCode'] as String? ?? '',
    );
  }
}

class TeamMemberModel {
  const TeamMemberModel({
    required this.uid,
    required this.teamId,
    required this.teamName,
    required this.fullName,
    this.position,
    this.jerseyNumber,
  });

  final String uid;
  final String teamId;
  final String teamName;
  final String fullName;
  final String? position;
  final int? jerseyNumber;

  factory TeamMemberModel.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return TeamMemberModel(
      uid: data['uid'] as String? ?? snapshot.id,
      teamId: data['teamId'] as String? ?? '',
      teamName: data['teamName'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      position: data['position'] as String?,
      jerseyNumber: data['jerseyNumber'] as int?,
    );
  }
}

class MatchModel {
  const MatchModel({
    required this.id,
    required this.teamId,
    required this.opponent,
    required this.kickoffAt,
    required this.status,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.formation,
  });

  final String id;
  final String teamId;
  final String opponent;
  final DateTime? kickoffAt;
  final String status;
  final int goalsFor;
  final int goalsAgainst;
  final String formation;

  factory MatchModel.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return MatchModel(
      id: snapshot.id,
      teamId: data['teamId'] as String? ?? '',
      opponent: data['opponent'] as String? ?? '',
      kickoffAt: _asDate(data['kickoffAt']),
      status: data['status'] as String? ?? 'scheduled',
      goalsFor: data['goalsFor'] as int? ?? 0,
      goalsAgainst: data['goalsAgainst'] as int? ?? 0,
      formation: data['formation'] as String? ?? '4-3-3',
    );
  }
}

class LineupPlayerModel {
  const LineupPlayerModel({
    required this.uid,
    required this.position,
    required this.starter,
  });

  final String uid;
  final String position;
  final bool starter;

  factory LineupPlayerModel.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return LineupPlayerModel(
      uid: data['uid'] as String? ?? snapshot.id,
      position: data['position'] as String? ?? '',
      starter: data['starter'] as bool? ?? false,
    );
  }
}

class PlayerMatchStat {
  const PlayerMatchStat({
    required this.uid,
    required this.teamId,
    required this.teamName,
    required this.matchId,
    required this.matchDate,
    required this.rating,
    required this.goals,
    required this.assists,
    required this.minutes,
    required this.yellowCards,
    required this.redCards,
  });

  final String uid;
  final String teamId;
  final String teamName;
  final String matchId;
  final DateTime? matchDate;
  final double rating;
  final int goals;
  final int assists;
  final int minutes;
  final int yellowCards;
  final int redCards;

  factory PlayerMatchStat.fromMap(Map<String, dynamic> data) {
    return PlayerMatchStat(
      uid: data['uid'] as String? ?? '',
      teamId: data['teamId'] as String? ?? '',
      teamName: data['teamName'] as String? ?? '',
      matchId: data['matchId'] as String? ?? '',
      matchDate: _asDate(data['matchDate']),
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      goals: (data['goals'] as num?)?.toInt() ?? 0,
      assists: (data['assists'] as num?)?.toInt() ?? 0,
      minutes: (data['minutes'] as num?)?.toInt() ?? 0,
      yellowCards: (data['yellowCards'] as num?)?.toInt() ?? 0,
      redCards: (data['redCards'] as num?)?.toInt() ?? 0,
    );
  }
}

class ScoutingProspect {
  const ScoutingProspect({
    required this.id,
    required this.fullName,
    required this.age,
    required this.position,
    required this.rating,
    required this.watchlisted,
    required this.notes,
  });

  final String id;
  final String fullName;
  final int age;
  final String position;
  final double rating;
  final bool watchlisted;
  final String notes;

  factory ScoutingProspect.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return ScoutingProspect(
      id: snapshot.id,
      fullName: data['fullName'] as String? ?? '',
      age: data['age'] as int? ?? 0,
      position: data['position'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      watchlisted: data['watchlisted'] as bool? ?? false,
      notes: data['notes'] as String? ?? '',
    );
  }
}
