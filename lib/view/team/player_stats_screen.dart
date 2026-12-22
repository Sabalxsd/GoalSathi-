import 'package:flutter/material.dart';
import '../../model/team_models.dart';
import '../../repository/team_repository.dart';

class PlayerStatsAndFormScreen extends StatefulWidget {
  const PlayerStatsAndFormScreen({
    super.key,
    required this.playerUid,
    required this.playerName,
  });

  final String playerUid;
  final String playerName;

  @override
  State<PlayerStatsAndFormScreen> createState() => _PlayerStatsAndFormScreenState();
}

class _PlayerStatsAndFormScreenState extends State<PlayerStatsAndFormScreen> {
  late Future<List<PlayerMatchStat>> _statsFuture;
  final TeamRepository _teamRepository = TeamRepository();

  static const Color _deep = Color(0xFF06130B);
  static const Color _forestLight = Color(0xFF2F7D52);
  static const Color _cream = Color(0xFFF6F0E1);
  static const Color _coral = Color(0xFFFF6B5E);
  static const Color _coralLight = Color(0xFFFF9A8B);

  @override
  void initState() {
    super.initState();
    _statsFuture = _teamRepository.getPlayerStats(widget.playerUid);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _deep,
      appBar: AppBar(
        backgroundColor: _deep,
        elevation: 0,
        title: Text(
          '${widget.playerName} · Season Stats & Form',
          style: const TextStyle(color: _cream, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        iconTheme: const IconThemeData(color: _cream),
      ),
      body: FutureBuilder<List<PlayerMatchStat>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _coral));
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Failed to load stats: ${snapshot.error}',
                style: const TextStyle(color: _coralLight),
              ),
            );
          }

          final stats = snapshot.data ?? [];
          if (stats.isEmpty) {
            return Center(
              child: Text(
                'No match statistics recorded for this season yet.',
                style: TextStyle(color: _cream.withValues(alpha: 0.6)),
              ),
            );
          }

          // Calculate Season & Per-90 Stats
          int totalMinutes = 0;
          int totalGoals = 0;
          int totalAssists = 0;
          double totalRating = 0;

          for (final s in stats) {
            totalMinutes += s.minutes;
            totalGoals += s.goals;
            totalAssists += s.assists;
            totalRating += s.rating;
          }

          final double goalsPer90 = totalMinutes > 0 ? (totalGoals / totalMinutes) * 90 : 0;
          final double assistsPer90 = totalMinutes > 0 ? (totalAssists / totalMinutes) * 90 : 0;
          final double seasonAvgRating = stats.isNotEmpty ? totalRating / stats.length : 0;
          final int appearances = stats.length;

          // Recent form (last 5 matches)
          final recentMatches = stats.take(5).toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _buildSeasonRatingCard(seasonAvgRating, appearances, totalGoals, totalAssists),
              const SizedBox(height: 24),
              _buildSectionTitle('Per-90 Performance Metrics'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Goals / 90',
                      value: goalsPer90.toStringAsFixed(2),
                      icon: Icons.sports_soccer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Assists / 90',
                      value: assistsPer90.toStringAsFixed(2),
                      icon: Icons.flash_on,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Avg Rating',
                      value: seasonAvgRating.toStringAsFixed(1),
                      icon: Icons.star_rate_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      label: 'Mins Played',
                      value: '$totalMinutes\'',
                      icon: Icons.timer_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              _buildSectionTitle('Recent Form (Last ${recentMatches.length} Matches)'),
              const SizedBox(height: 12),
              ...recentMatches.map(_buildMatchStatCard),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSeasonRatingCard(double avgRating, int appearances, int goals, int assists) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1F5C3B), const Color(0xFF102319)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _coral.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Season Average Rating',
                style: TextStyle(
                  color: _cream,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _coral.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  '2025/26 Season',
                  style: TextStyle(color: _coralLight, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                avgRating.toStringAsFixed(2),
                style: const TextStyle(
                  color: _cream,
                  fontSize: 42,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '/ 10',
                style: TextStyle(
                  color: _coralLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: _cream.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildSeasonStatItem('Appearances', '$appearances'),
              _buildSeasonStatItem('Goals', '$goals'),
              _buildSeasonStatItem('Assists', '$assists'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSeasonStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: _cream,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: _cream.withValues(alpha: 0.6),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _cream,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    );
  }

  Widget _buildMetricCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF102319),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _cream.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: _cream.withValues(alpha: 0.65),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, color: _coralLight, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: _cream,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchStatCard(PlayerMatchStat stat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF102319).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cream.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                stat.teamName,
                style: const TextStyle(
                  color: _cream,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                stat.matchDate != null
                    ? stat.matchDate!.toLocal().toIso8601String().split('T').first
                    : 'Recent Match',
                style: TextStyle(
                  color: _cream.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          Row(
            children: [
              _badge('${stat.goals}G', _coral),
              const SizedBox(width: 6),
              _badge('${stat.assists}A', _forestLight),
              const SizedBox(width: 6),
              _badge('${stat.rating.toStringAsFixed(1)} ★', Colors.amber.shade700),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
