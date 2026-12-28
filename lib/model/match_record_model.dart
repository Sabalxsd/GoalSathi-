class MatchRecordModel {
  final String matchId;
  final String homeTeam;
  final String awayTeam;
  final int homeScore;
  final int awayScore;
  final String result; // "WIN", "LOSS", "DRAW"
  final DateTime matchDate;
  final String competition;
  final bool isPendingUpload;
  final DateTime? uploadedAt;

  const MatchRecordModel({
    required this.matchId,
    required this.homeTeam,
    required this.awayTeam,
    required this.homeScore,
    required this.awayScore,
    required this.result,
    required this.matchDate,
    required this.competition,
    this.isPendingUpload = true,
    this.uploadedAt,
  });

  MatchRecordModel copyWith({
    String? matchId,
    String? homeTeam,
    String? awayTeam,
    int? homeScore,
    int? awayScore,
    String? result,
    DateTime? matchDate,
    String? competition,
    bool? isPendingUpload,
    DateTime? uploadedAt,
  }) {
    return MatchRecordModel(
      matchId: matchId ?? this.matchId,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      result: result ?? this.result,
      matchDate: matchDate ?? this.matchDate,
      competition: competition ?? this.competition,
      isPendingUpload: isPendingUpload ?? this.isPendingUpload,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'matchId': matchId,
      'homeTeam': homeTeam,
      'awayTeam': awayTeam,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'result': result,
      'matchDate': matchDate.toIso8601String(),
      'competition': competition,
      'isPendingUpload': isPendingUpload,
      'uploadedAt': uploadedAt?.toIso8601String(),
    };
  }

  static List<MatchRecordModel> initialRecords = [
    MatchRecordModel(
      matchId: 'mr_1',
      homeTeam: 'Goal Sathi FC',
      awayTeam: 'Kathmandu Strikers',
      homeScore: 3,
      awayScore: 1,
      result: 'WIN',
      matchDate: DateTime.now().subtract(const Duration(hours: 4)),
      competition: 'Nepal Super League',
      isPendingUpload: true,
    ),
    MatchRecordModel(
      matchId: 'mr_2',
      homeTeam: 'Patan United',
      awayTeam: 'Goal Sathi FC',
      homeScore: 2,
      awayScore: 2,
      result: 'DRAW',
      matchDate: DateTime.now().subtract(const Duration(days: 1)),
      competition: 'Nepal Super League',
      isPendingUpload: true,
    ),
    MatchRecordModel(
      matchId: 'mr_3',
      homeTeam: 'Goal Sathi FC',
      awayTeam: 'Pokhara Heroes',
      homeScore: 4,
      awayScore: 0,
      result: 'WIN',
      matchDate: DateTime.now().subtract(const Duration(days: 3)),
      competition: 'National Cup',
      isPendingUpload: false,
      uploadedAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];
}
