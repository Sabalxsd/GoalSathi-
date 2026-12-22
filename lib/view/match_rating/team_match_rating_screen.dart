import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/match_rating_model.dart';
import '../../viewmodel/match_rating_viewmodel.dart';

class TeamMatchRatingScreen extends StatelessWidget {
  const TeamMatchRatingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MatchRatingViewModel(),
      child: const _TeamMatchRatingView(),
    );
  }
}

class _TeamMatchRatingView extends StatelessWidget {
  const _TeamMatchRatingView();

  static const darkBg = Color(0xFF06130B);
  static const cardBg = Color(0xFF14291D);
  static const greenAccent = Color(0xFF1F5C3B);
  static const coralAccent = Color(0xFFFF6B5E);
  static const creamText = Color(0xFFF6F0E1);

  void _showAddMatchSheet(BuildContext context) {
    final opponentController = TextEditingController();
    final scoreController = TextEditingController(text: '2 - 1');
    final notesController = TextEditingController();
    String result = 'WIN';
    String venue = 'Home';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Log Match Performance',
                      style: TextStyle(
                        color: creamText,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: opponentController,
                      style: const TextStyle(color: creamText),
                      decoration: const InputDecoration(
                        labelText: 'Opponent Team Name',
                        labelStyle: TextStyle(color: Colors.grey),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: greenAccent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: scoreController,
                            style: const TextStyle(color: creamText),
                            decoration: const InputDecoration(
                              labelText: 'Final Score (e.g. 2 - 1)',
                              labelStyle: TextStyle(color: Colors.grey),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: greenAccent),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: result,
                            dropdownColor: cardBg,
                            style: const TextStyle(color: creamText),
                            decoration: const InputDecoration(
                              labelText: 'Result',
                              labelStyle: TextStyle(color: Colors.grey),
                              enabledBorder: UnderlineInputBorder(
                                borderSide: BorderSide(color: greenAccent),
                              ),
                            ),
                            items: ['WIN', 'DRAW', 'LOSS']
                                .map((res) => DropdownMenuItem(
                                      value: res,
                                      child: Text(res),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) setSheetState(() => result = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: venue,
                      dropdownColor: cardBg,
                      style: const TextStyle(color: creamText),
                      decoration: const InputDecoration(
                        labelText: 'Venue',
                        labelStyle: TextStyle(color: Colors.grey),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: greenAccent),
                        ),
                      ),
                      items: ['Home', 'Away', 'Neutral']
                          .map((v) => DropdownMenuItem(
                                value: v,
                                child: Text(v),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setSheetState(() => venue = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: notesController,
                      style: const TextStyle(color: creamText),
                      decoration: const InputDecoration(
                        labelText: 'Match Notes / Summary',
                        labelStyle: TextStyle(color: Colors.grey),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: greenAccent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: greenAccent,
                        foregroundColor: creamText,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final opp = opponentController.text.trim();
                        if (opp.isNotEmpty) {
                          final newMatch = MatchRatingModel(
                            matchId: 'm_${DateTime.now().millisecondsSinceEpoch}',
                            opponent: opp,
                            matchDate: DateTime.now(),
                            score: scoreController.text.trim(),
                            result: result,
                            venue: venue,
                            notes: notesController.text.trim(),
                            playerRatings: const [
                              PlayerMatchRating(playerName: 'Erling Haaland', position: 'ST', rating: 8.7, goals: 1, isMvp: true),
                              PlayerMatchRating(playerName: 'Kylian Mbappé', position: 'LW', rating: 8.3, assists: 1),
                              PlayerMatchRating(playerName: 'Jude Bellingham', position: 'CAM', rating: 8.0),
                              PlayerMatchRating(playerName: 'Virgil van Dijk', position: 'CB', rating: 7.9),
                            ],
                          );
                          context.read<MatchRatingViewModel>().addMatch(newMatch);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Match vs $opp logged! Avg Rating: ${newMatch.teamAverageRating.toStringAsFixed(1)}'),
                              backgroundColor: greenAccent,
                            ),
                          );
                        }
                      },
                      child: const Text('Save & Calculate Team Average'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MatchRatingViewModel>();
    final matches = viewModel.filteredMatches;

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        foregroundColor: creamText,
        title: const Text(
          'Team Rating per Match',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: coralAccent,
        foregroundColor: darkBg,
        icon: const Icon(Icons.add_chart),
        label: const Text('Log Match'),
        onPressed: () => _showAddMatchSheet(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Season Rating Card
              Card(
                color: cardBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: greenAccent, width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'SEASON AVG RATING',
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    viewModel.seasonAverageRating.toStringAsFixed(1),
                                    style: const TextStyle(
                                      color: Colors.greenAccent,
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    ' / 10.0',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: greenAccent.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.star_rate,
                              color: Colors.amber,
                              size: 32,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: Colors.grey, height: 1),
                      const SizedBox(height: 16),

                      // Match Record Badges
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatBadge(
                            label: 'MATCHES',
                            value: '${viewModel.matches.length}',
                            color: creamText,
                          ),
                          _StatBadge(
                            label: 'WINS',
                            value: '${viewModel.winsCount}',
                            color: Colors.greenAccent,
                          ),
                          _StatBadge(
                            label: 'DRAWS',
                            value: '${viewModel.drawsCount}',
                            color: Colors.amber,
                          ),
                          _StatBadge(
                            label: 'LOSSES',
                            value: '${viewModel.lossesCount}',
                            color: coralAccent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Filter Chips
              Row(
                children: ['All', 'WIN', 'DRAW', 'LOSS'].map((filter) {
                  final isSelected = viewModel.resultFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      selectedColor: greenAccent,
                      backgroundColor: cardBg,
                      labelStyle: TextStyle(
                        color: isSelected ? creamText : Colors.grey,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) => viewModel.setResultFilter(filter),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              const Text(
                'MATCH HISTORY & RATINGS',
                style: TextStyle(
                  color: coralAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              // Match List
              if (matches.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'No matches found for selected filter.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: matches.length,
                  itemBuilder: (ctx, idx) {
                    final m = matches[idx];
                    final avg = m.teamAverageRating;

                    Color resultColor;
                    if (m.result == 'WIN') {
                      resultColor = Colors.greenAccent;
                    } else if (m.result == 'DRAW') {
                      resultColor = Colors.amber;
                    } else {
                      resultColor = coralAccent;
                    }

                    return Card(
                      color: cardBg,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ExpansionTile(
                        iconColor: coralAccent,
                        collapsedIconColor: Colors.grey,
                        leading: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: resultColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: resultColor, width: 1),
                          ),
                          child: Text(
                            m.result,
                            style: TextStyle(
                              color: resultColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              'vs ${m.opponent}',
                              style: const TextStyle(
                                color: creamText,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade900,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                m.score,
                                style: const TextStyle(
                                  color: creamText,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          '${m.venue} • ${_formatDate(m.matchDate)}',
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'TEAM AVG',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              avg.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Divider(color: Colors.grey, height: 1),
                                const SizedBox(height: 12),

                                if (m.notes.isNotEmpty) ...[
                                  Text(
                                    'Notes: ${m.notes}',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontStyle: FontStyle.italic,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],

                                const Text(
                                  'PLAYER PERFORMANCE RATINGS',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 8),

                                ...m.playerRatings.map((p) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 12,
                                            backgroundColor: p.isMvp
                                                ? Colors.amber
                                                : greenAccent,
                                            child: Text(
                                              p.playerName[0],
                                              style: TextStyle(
                                                color: p.isMvp
                                                    ? darkBg
                                                    : creamText,
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Row(
                                              children: [
                                                Text(
                                                  p.playerName,
                                                  style: const TextStyle(
                                                    color: creamText,
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                if (p.isMvp) ...[
                                                  const SizedBox(width: 6),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                    decoration: BoxDecoration(
                                                      color: Colors.amber,
                                                      borderRadius: BorderRadius.circular(4),
                                                    ),
                                                    child: const Text(
                                                      'MVP',
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 9,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                          Text(
                                            '${p.position} | ',
                                            style: const TextStyle(
                                              color: Colors.grey,
                                              fontSize: 11,
                                            ),
                                          ),
                                          Text(
                                            '${p.rating} ★',
                                            style: TextStyle(
                                              color: p.rating >= 8.5
                                                  ? Colors.greenAccent
                                                  : creamText,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    )),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
