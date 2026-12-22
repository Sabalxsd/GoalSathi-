class PlayerMatchRating {
  final String playerName;
  final String position;
  final double rating;
  final int goals;
  final int assists;
  final bool isMvp;

  const PlayerMatchRating({
    required this.playerName,
    required this.position,
    required this.rating,
    this.goals = 0,
    this.assists = 0,
    this.isMvp = false,
  });
}

class MatchRatingModel {
  final String matchId;
  final String opponent;
  final DateTime matchDate;
  final String score;
  final String result; // "WIN", "DRAW", "LOSS"
  final String venue; // "Home", "Away"
  final List<PlayerMatchRating> playerRatings;
  final String notes;

  const MatchRatingModel({
    required this.matchId,
    required this.opponent,
    required this.matchDate,
    required this.score,
    required this.result,
    required this.venue,
    required this.playerRatings,
    this.notes = '',
  });

  double get teamAverageRating {
    if (playerRatings.isEmpty) return 0.0;
    final total = playerRatings.fold<double>(0.0, (sum, p) => sum + p.rating);
    return total / playerRatings.length;
  }

  PlayerMatchRating? get mvp {
    if (playerRatings.isEmpty) return null;
    return playerRatings.reduce((curr, next) => curr.rating > next.rating ? curr : next);
  }

  static List<MatchRatingModel> sampleMatches = [
    MatchRatingModel(
      matchId: 'm1',
      opponent: 'Real Madrid',
      matchDate: DateTime.now().subtract(const Duration(days: 2)),
      score: '3 - 1',
      result: 'WIN',
      venue: 'Home',
      notes: 'Dominant midfield performance and clinical finishing.',
      playerRatings: const [
        PlayerMatchRating(playerName: 'Erling Haaland', position: 'ST', rating: 9.2, goals: 2, isMvp: true),
        PlayerMatchRating(playerName: 'Kylian Mbappé', position: 'LW', rating: 8.8, goals: 1, assists: 1),
        PlayerMatchRating(playerName: 'Jude Bellingham', position: 'CAM', rating: 8.5, assists: 1),
        PlayerMatchRating(playerName: 'Kevin De Bruyne', position: 'CM', rating: 8.7, assists: 1),
        PlayerMatchRating(playerName: 'Virgil van Dijk', position: 'CB', rating: 8.1),
        PlayerMatchRating(playerName: 'Bukayo Saka', position: 'RW', rating: 8.0),
      ],
    ),
    MatchRatingModel(
      matchId: 'm2',
      opponent: 'FC Barcelona',
      matchDate: DateTime.now().subtract(const Duration(days: 7)),
      score: '2 - 2',
      result: 'DRAW',
      venue: 'Away',
      notes: 'Thrilling match with end-to-end action in the second half.',
      playerRatings: const [
        PlayerMatchRating(playerName: 'Kylian Mbappé', position: 'ST', rating: 8.9, goals: 2, isMvp: true),
        PlayerMatchRating(playerName: 'Jude Bellingham', position: 'CAM', rating: 7.8),
        PlayerMatchRating(playerName: 'Kevin De Bruyne', position: 'CM', rating: 7.9, assists: 1),
        PlayerMatchRating(playerName: 'Bukayo Saka', position: 'RW', rating: 7.5),
        PlayerMatchRating(playerName: 'Virgil van Dijk', position: 'CB', rating: 7.2),
      ],
    ),
    MatchRatingModel(
      matchId: 'm3',
      opponent: 'Bayern Munich',
      matchDate: DateTime.now().subtract(const Duration(days: 14)),
      score: '2 - 0',
      result: 'WIN',
      venue: 'Home',
      notes: 'Clean sheet with solid defensive structure.',
      playerRatings: const [
        PlayerMatchRating(playerName: 'Virgil van Dijk', position: 'CB', rating: 9.0, isMvp: true),
        PlayerMatchRating(playerName: 'Erling Haaland', position: 'ST', rating: 8.4, goals: 1),
        PlayerMatchRating(playerName: 'Bukayo Saka', position: 'RW', rating: 8.2, goals: 1),
        PlayerMatchRating(playerName: 'Kevin De Bruyne', position: 'CM', rating: 8.5, assists: 2),
      ],
    ),
    MatchRatingModel(
      matchId: 'm4',
      opponent: 'Arsenal FC',
      matchDate: DateTime.now().subtract(const Duration(days: 21)),
      score: '1 - 2',
      result: 'LOSS',
      venue: 'Away',
      notes: 'Narrow defeat due to late set-piece goal.',
      playerRatings: const [
        PlayerMatchRating(playerName: 'Jude Bellingham', position: 'CAM', rating: 7.8, goals: 1),
        PlayerMatchRating(playerName: 'Erling Haaland', position: 'ST', rating: 6.9),
        PlayerMatchRating(playerName: 'Kylian Mbappé', position: 'LW', rating: 7.1),
        PlayerMatchRating(playerName: 'Virgil van Dijk', position: 'CB', rating: 6.8),
      ],
    ),
  ];
}
