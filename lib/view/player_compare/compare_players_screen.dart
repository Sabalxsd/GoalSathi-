import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/player_model.dart';
import '../../viewmodel/player_compare_viewmodel.dart';

class ComparePlayersScreen extends StatelessWidget {
  const ComparePlayersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PlayerCompareViewModel(),
      child: const _ComparePlayersView(),
    );
  }
}

class _ComparePlayersView extends StatelessWidget {
  const _ComparePlayersView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<PlayerCompareViewModel>();
    final p1 = viewModel.player1;
    final p2 = viewModel.player2;

    const darkBg = Color(0xFF06130B);
    const cardBg = Color(0xFF14291D);
    const greenAccent = Color(0xFF1F5C3B);
    const coralAccent = Color(0xFFFF6B5E);
    const creamText = Color(0xFFF6F0E1);

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        foregroundColor: creamText,
        title: const Text(
          'Player Comparison',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Swap Players',
            icon: const Icon(Icons.swap_horiz, color: coralAccent),
            onPressed: () => viewModel.swapPlayers(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Player Selection Headers
              Row(
                children: [
                  Expanded(
                    child: _PlayerSelector(
                      label: 'Player 1',
                      selectedPlayer: p1,
                      availablePlayers: viewModel.players,
                      onSelect: (p) => viewModel.selectPlayer1(p),
                      cardBg: cardBg,
                      accent: greenAccent,
                      creamText: creamText,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      'VS',
                      style: TextStyle(
                        color: coralAccent,
                        fontWeight: FontWeight.black,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _PlayerSelector(
                      label: 'Player 2',
                      selectedPlayer: p2,
                      availablePlayers: viewModel.players,
                      onSelect: (p) => viewModel.selectPlayer2(p),
                      cardBg: cardBg,
                      accent: greenAccent,
                      creamText: creamText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (p1 == null || p2 == null)
                const Center(
                  child: Text(
                    'Select two players to compare their statistics.',
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else ...[
                // Overview comparison card
                Card(
                  color: cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _PlayerAvatarBadge(
                              player: p1,
                              isWinner: p1.overallRating >= p2.overallRating,
                            ),
                            Column(
                              children: [
                                const Text(
                                  'OVERALL RATING',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      '${p1.overallRating}',
                                      style: TextStyle(
                                        color: p1.overallRating >= p2.overallRating
                                            ? Colors.greenAccent
                                            : creamText,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      ' : ',
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 22,
                                      ),
                                    ),
                                    Text(
                                      '${p2.overallRating}',
                                      style: TextStyle(
                                        color: p2.overallRating >= p1.overallRating
                                            ? Colors.greenAccent
                                            : creamText,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            _PlayerAvatarBadge(
                              player: p2,
                              isWinner: p2.overallRating >= p1.overallRating,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text(
                  'ATTRIBUTE COMPARISON',
                  style: TextStyle(
                    color: coralAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),

                _StatComparisonRow(
                  label: 'Pace',
                  val1: p1.pace,
                  val2: p2.pace,
                  cardBg: cardBg,
                ),
                _StatComparisonRow(
                  label: 'Shooting',
                  val1: p1.shooting,
                  val2: p2.shooting,
                  cardBg: cardBg,
                ),
                _StatComparisonRow(
                  label: 'Passing',
                  val1: p1.passing,
                  val2: p2.passing,
                  cardBg: cardBg,
                ),
                _StatComparisonRow(
                  label: 'Dribbling',
                  val1: p1.dribbling,
                  val2: p2.dribbling,
                  cardBg: cardBg,
                ),
                _StatComparisonRow(
                  label: 'Defending',
                  val1: p1.defending,
                  val2: p2.defending,
                  cardBg: cardBg,
                ),
                _StatComparisonRow(
                  label: 'Physicality',
                  val1: p1.physical,
                  val2: p2.physical,
                  cardBg: cardBg,
                ),

                const SizedBox(height: 20),
                const Text(
                  'MATCH PERFORMANCE',
                  style: TextStyle(
                    color: coralAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),

                _StatComparisonRow(
                  label: 'Matches Played',
                  val1: p1.matches,
                  val2: p2.matches,
                  cardBg: cardBg,
                  maxVal: 50,
                ),
                _StatComparisonRow(
                  label: 'Goals Scored',
                  val1: p1.goals,
                  val2: p2.goals,
                  cardBg: cardBg,
                  maxVal: 50,
                ),
                _StatComparisonRow(
                  label: 'Assists',
                  val1: p1.assists,
                  val2: p2.assists,
                  cardBg: cardBg,
                  maxVal: 30,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerSelector extends StatelessWidget {
  final String label;
  final PlayerModel? selectedPlayer;
  final List<PlayerModel> availablePlayers;
  final ValueChanged<PlayerModel> onSelect;
  final Color cardBg;
  final Color accent;
  final Color creamText;

  const _PlayerSelector({
    required this.label,
    required this.selectedPlayer,
    required this.availablePlayers,
    required this.onSelect,
    required this.cardBg,
    required this.accent,
    required this.creamText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accent, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          DropdownButtonHideUnderline(
            child: DropdownButton<PlayerModel>(
              value: selectedPlayer,
              dropdownColor: cardBg,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: Color(0xFFFF6B5E)),
              style: TextStyle(color: creamText, fontSize: 14),
              items: availablePlayers.map((player) {
                return DropdownMenuItem<PlayerModel>(
                  value: player,
                  child: Text(
                    '${player.name} (${player.position})',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) onSelect(val);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerAvatarBadge extends StatelessWidget {
  final PlayerModel player;
  final bool isWinner;

  const _PlayerAvatarBadge({
    required this.player,
    required this.isWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.topRight,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: isWinner ? const Color(0xFF1F5C3B) : Colors.grey.shade800,
              child: Text(
                player.name.isNotEmpty ? player.name[0] : '?',
                style: const TextStyle(
                  color: Color(0xFFF6F0E1),
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
            ),
            if (isWinner)
              const CircleAvatar(
                radius: 10,
                backgroundColor: Colors.amber,
                child: Icon(Icons.star, size: 12, color: Colors.black),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          player.name,
          style: const TextStyle(
            color: Color(0xFFF6F0E1),
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
        Text(
          player.position,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _StatComparisonRow extends StatelessWidget {
  final String label;
  final int val1;
  final int val2;
  final Color cardBg;
  final int maxVal;

  const _StatComparisonRow({
    required this.label,
    required this.val1,
    required this.val2,
    required this.cardBg,
    this.maxVal = 99,
  });

  @override
  Widget build(BuildContext context) {
    final ratio1 = (val1 / maxVal).clamp(0.0, 1.0);
    final ratio2 = (val2 / maxVal).clamp(0.0, 1.0);
    final p1Wins = val1 >= val2;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$val1',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: p1Wins ? Colors.greenAccent : Colors.grey,
                  fontSize: 14,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFF6F0E1),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                '$val2',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: !p1Wins ? Colors.greenAccent : Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              // Player 1 Bar (right-aligned progress)
              Expanded(
                child: RotatedBox(
                  quarterTurns: 2,
                  child: LinearProgressIndicator(
                    value: ratio1,
                    backgroundColor: Colors.grey.shade900,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      p1Wins ? Colors.greenAccent : const Color(0xFF1F5C3B),
                    ),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Player 2 Bar (left-aligned progress)
              Expanded(
                child: LinearProgressIndicator(
                  value: ratio2,
                  backgroundColor: Colors.grey.shade900,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    !p1Wins ? Colors.greenAccent : const Color(0xFF1F5C3B),
                  ),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
