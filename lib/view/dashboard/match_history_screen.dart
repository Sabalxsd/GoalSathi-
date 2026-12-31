import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/team_models.dart';
import '../../viewmodel/coach_dashboard_viewmodel.dart';
import '../../viewmodel/player_dashboard_viewmodel.dart';
import '../widgets/app_loading_indicator.dart';
import 'dashboard_components.dart';

/// Feature 2.11: View Match History
/// Feature 2.14: Post-match notes
/// Feature 2.15: Tournament tagging
class MatchHistoryScreen extends StatefulWidget {
  final String? teamId;

  const MatchHistoryScreen({
    super.key,
    this.teamId,
  });

  @override
  State<MatchHistoryScreen> createState() => _MatchHistoryScreenState();
}

class _MatchHistoryScreenState extends State<MatchHistoryScreen> {
  static const Color _deep = Color(0xFF06130B);
  static const Color _cream = Color(0xFFF6F0E1);
  static const Color _coral = Color(0xFFFF6B5E);
  static const Color _coralLight = Color(0xFFFF9A8B);
  static const Color _winGreen = Color(0xFF2E7D32);
  static const Color _drawGrey = Color(0xFF757575);
  static const Color _lossRed = Color(0xFFC62828);

  String _filterStatus = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getResultColor(MatchModel m) {
    if (m.status != 'completed') return Colors.blue;
    if (m.goalsFor > m.goalsAgainst) return _winGreen;
    if (m.goalsFor == m.goalsAgainst) return _drawGrey;
    return _lossRed;
  }

  String _getResultLabel(MatchModel m) {
    if (m.status != 'completed') return 'UPCOMING';
    if (m.goalsFor > m.goalsAgainst) return 'WIN';
    if (m.goalsFor == m.goalsAgainst) return 'DRAW';
    return 'LOSS';
  }

  @override
  Widget build(BuildContext context) {
    final coachVM = context.watch<CoachDashboardViewModel>();
    final playerVM = context.watch<PlayerDashboardViewModel>();

    List<MatchModel> rawMatches = [];
    if (coachVM.matches.isNotEmpty) {
      rawMatches = coachVM.matches;
    } else if (playerVM.matches.isNotEmpty) {
      rawMatches = playerVM.matches
          .map((stat) => MatchModel(
                id: stat.matchId,
                teamId: stat.teamId,
                opponent: stat.teamName,
                kickoffAt: stat.matchDate,
                status: 'completed',
                goalsFor: stat.goals,
                goalsAgainst: 0,
                formation: '4-3-3',
                tournamentName: 'League Match',
              ))
          .toList();
    }

    final filteredMatches = rawMatches.where((m) {
      final matchesStatus = _filterStatus == 'All' ||
          (_filterStatus == 'Completed' && m.status == 'completed') ||
          (_filterStatus == 'Upcoming' && m.status != 'completed');

      final matchesSearch = _searchQuery.isEmpty ||
          m.opponent.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (m.tournamentName?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      return matchesStatus && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: _deep,
      appBar: AppBar(
        title: const Text(
          'Match History',
          style: TextStyle(fontWeight: FontWeight.bold, color: _cream),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: _cream),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _searchController,
                style: const TextStyle(color: _cream),
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search match by opponent or tournament...',
                  hintStyle: TextStyle(color: _cream.withValues(alpha: .5)),
                  prefixIcon: const Icon(Icons.search, color: _coralLight),
                  filled: true,
                  fillColor: _cream.withValues(alpha: .08),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: _cream.withValues(alpha: .2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: _coral),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Row(
                children: ['All', 'Completed', 'Upcoming'].map((status) {
                  final isSelected = _filterStatus == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      selectedColor: _coral,
                      backgroundColor: _cream.withValues(alpha: .08),
                      labelStyle: TextStyle(
                        color: isSelected ? _deep : _cream,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _filterStatus = status);
                        }
                      },
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Matches (${filteredMatches.length})',
                    style: const TextStyle(
                      color: _cream,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (rawMatches.isNotEmpty)
                    Text(
                      'Wins: ${rawMatches.where((m) => m.goalsFor > m.goalsAgainst && m.status == "completed").length} • Losses: ${rawMatches.where((m) => m.goalsFor < m.goalsAgainst && m.status == "completed").length}',
                      style: TextStyle(
                        color: _cream.withValues(alpha: .7),
                        fontSize: 12,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              Expanded(
                child: coachVM.isLoading || playerVM.isLoading
                    ? const Center(child: AppLoadingIndicator(width: 80, height: 80))
                    : filteredMatches.isEmpty
                        ? const EmptyDashboardMessage(
                            'No match records found matching your filters.',
                          )
                        : ListView.separated(
                            itemCount: filteredMatches.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 12),
                            itemBuilder: (context, i) {
                              final match = filteredMatches[i];
                              final resultColor = _getResultColor(match);
                              final resultLabel = _getResultLabel(match);

                              return Card(
                                color: _cream.withValues(alpha: .07),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: _cream.withValues(alpha: .15),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: resultColor,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          resultLabel,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 14),

                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'vs ${match.opponent}',
                                                    style: const TextStyle(
                                                      color: _cream,
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                                if (match.tournamentName != null &&
                                                    match.tournamentName!.isNotEmpty)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: _coral.withValues(alpha: .2),
                                                      borderRadius: BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      '🏆 ${match.tournamentName}',
                                                      style: const TextStyle(
                                                        color: _coralLight,
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${match.kickoffAt?.toLocal().toString().split(" ").first ?? "Pending"} • ${match.formation}',
                                              style: TextStyle(
                                                color: _cream.withValues(alpha: .6),
                                                fontSize: 13,
                                              ),
                                            ),
                                            if (match.notes != null && match.notes!.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                '📝 Notes: ${match.notes}',
                                                style: TextStyle(
                                                  color: _cream.withValues(alpha: .8),
                                                  fontSize: 12,
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),

                                      if (match.status == 'completed') ...[
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _deep,
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(
                                              color: _cream.withValues(alpha: .2),
                                            ),
                                          ),
                                          child: Text(
                                            '${match.goalsFor} – ${match.goalsAgainst}',
                                            style: const TextStyle(
                                              color: _coralLight,
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
