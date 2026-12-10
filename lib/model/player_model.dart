class PlayerModel {
  final String id;
  final String name;
  final String position;
  final String team;
  final int age;
  final int overallRating;
  final int pace;
  final int shooting;
  final int passing;
  final int dribbling;
  final int defending;
  final int physical;
  final int matches;
  final int goals;
  final int assists;
  final String avatarUrl;

  const PlayerModel({
    required this.id,
    required this.name,
    required this.position,
    required this.team,
    required this.age,
    required this.overallRating,
    required this.pace,
    required this.shooting,
    required this.passing,
    required this.dribbling,
    required this.defending,
    required this.physical,
    required this.matches,
    required this.goals,
    required this.assists,
    this.avatarUrl = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'position': position,
      'team': team,
      'age': age,
      'overallRating': overallRating,
      'pace': pace,
      'shooting': shooting,
      'passing': passing,
      'dribbling': dribbling,
      'defending': defending,
      'physical': physical,
      'matches': matches,
      'goals': goals,
      'assists': assists,
      'avatarUrl': avatarUrl,
    };
  }

  factory PlayerModel.fromMap(Map<String, dynamic> map, String docId) {
    return PlayerModel(
      id: docId,
      name: map['name'] as String? ?? '',
      position: map['position'] as String? ?? 'CM',
      team: map['team'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 20,
      overallRating: (map['overallRating'] as num?)?.toInt() ?? 75,
      pace: (map['pace'] as num?)?.toInt() ?? 70,
      shooting: (map['shooting'] as num?)?.toInt() ?? 70,
      passing: (map['passing'] as num?)?.toInt() ?? 70,
      dribbling: (map['dribbling'] as num?)?.toInt() ?? 70,
      defending: (map['defending'] as num?)?.toInt() ?? 70,
      physical: (map['physical'] as num?)?.toInt() ?? 70,
      matches: (map['matches'] as num?)?.toInt() ?? 0,
      goals: (map['goals'] as num?)?.toInt() ?? 0,
      assists: (map['assists'] as num?)?.toInt() ?? 0,
      avatarUrl: map['avatarUrl'] as String? ?? '',
    );
  }

  // Pre-populated list of sample players for initial testing & comparison
  static List<PlayerModel> samplePlayers = const [
    PlayerModel(
      id: 'p1',
      name: 'Erling Haaland',
      position: 'ST',
      team: 'Goal Sathi FC',
      age: 24,
      overallRating: 91,
      pace: 89,
      shooting: 93,
      passing: 70,
      dribbling: 80,
      defending: 45,
      physical: 88,
      matches: 35,
      goals: 38,
      assists: 7,
    ),
    PlayerModel(
      id: 'p2',
      name: 'Kylian Mbappé',
      position: 'ST / LW',
      team: 'Goal Sathi FC',
      age: 25,
      overallRating: 92,
      pace: 97,
      shooting: 90,
      passing: 80,
      dribbling: 93,
      defending: 36,
      physical: 78,
      matches: 34,
      goals: 34,
      assists: 10,
    ),
    PlayerModel(
      id: 'p3',
      name: 'Jude Bellingham',
      position: 'CAM',
      team: 'Goal Sathi Strikers',
      age: 21,
      overallRating: 90,
      pace: 81,
      shooting: 86,
      passing: 85,
      dribbling: 88,
      defending: 78,
      physical: 85,
      matches: 38,
      goals: 23,
      assists: 12,
    ),
    PlayerModel(
      id: 'p4',
      name: 'Kevin De Bruyne',
      position: 'CM',
      team: 'Goal Sathi Strikers',
      age: 33,
      overallRating: 91,
      pace: 72,
      shooting: 88,
      passing: 94,
      dribbling: 87,
      defending: 65,
      physical: 74,
      matches: 28,
      goals: 10,
      assists: 18,
    ),
    PlayerModel(
      id: 'p5',
      name: 'Virgil van Dijk',
      position: 'CB',
      team: 'Goal Sathi Defenders',
      age: 33,
      overallRating: 89,
      pace: 78,
      shooting: 60,
      passing: 71,
      dribbling: 72,
      defending: 89,
      physical: 86,
      matches: 36,
      goals: 4,
      assists: 2,
    ),
    PlayerModel(
      id: 'p6',
      name: 'Bukayo Saka',
      position: 'RW',
      team: 'Goal Sathi FC',
      age: 23,
      overallRating: 87,
      pace: 86,
      shooting: 83,
      passing: 82,
      dribbling: 87,
      defending: 55,
      physical: 72,
      matches: 35,
      goals: 16,
      assists: 14,
    ),
  ];
}
