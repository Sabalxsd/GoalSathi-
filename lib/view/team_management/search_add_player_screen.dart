import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/player_model.dart';
import '../../viewmodel/team_management_viewmodel.dart';

class SearchAddPlayerScreen extends StatelessWidget {
  const SearchAddPlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TeamManagementViewModel(),
      child: const _SearchAddPlayerView(),
    );
  }
}

class _SearchAddPlayerView extends StatefulWidget {
  const _SearchAddPlayerView();

  @override
  State<_SearchAddPlayerView> createState() => _SearchAddPlayerViewState();
}

class _SearchAddPlayerViewState extends State<_SearchAddPlayerView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  static const darkBg = Color(0xFF06130B);
  static const cardBg = Color(0xFF14291D);
  static const greenAccent = Color(0xFF1F5C3B);
  static const coralAccent = Color(0xFFFF6B5E);
  static const creamText = Color(0xFFF6F0E1);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showAddCustomPlayerDialog(BuildContext context) {
    final nameController = TextEditingController();
    final posController = TextEditingController(text: 'ST');
    final ratingController = TextEditingController(text: '80');
    final teamController = TextEditingController(text: 'Goal Sathi FC');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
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
                  'Add Custom Player',
                  style: TextStyle(
                    color: creamText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: creamText),
                  decoration: const InputDecoration(
                    labelText: 'Player Name',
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
                        controller: posController,
                        style: const TextStyle(color: creamText),
                        decoration: const InputDecoration(
                          labelText: 'Position (e.g., ST, CM)',
                          labelStyle: TextStyle(color: Colors.grey),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: greenAccent),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: ratingController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: creamText),
                        decoration: const InputDecoration(
                          labelText: 'Overall Rating (1-99)',
                          labelStyle: TextStyle(color: Colors.grey),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: greenAccent),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: teamController,
                  style: const TextStyle(color: creamText),
                  decoration: const InputDecoration(
                    labelText: 'Team Name',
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final name = nameController.text.trim();
                    if (name.isNotEmpty) {
                      final rating = int.tryParse(ratingController.text) ?? 80;
                      final newPlayer = PlayerModel(
                        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
                        name: name,
                        position: posController.text.trim().toUpperCase(),
                        team: teamController.text.trim(),
                        age: 22,
                        overallRating: rating,
                        pace: rating,
                        shooting: rating,
                        passing: rating,
                        dribbling: rating,
                        defending: rating,
                        physical: rating,
                        matches: 1,
                        goals: 0,
                        assists: 0,
                      );
                      context.read<TeamManagementViewModel>().addNewPlayer(newPlayer);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$name created and added to Team!'),
                          backgroundColor: greenAccent,
                        ),
                      );
                    }
                  },
                  child: const Text('Add & Add to Team'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TeamManagementViewModel>();
    final roster = viewModel.teamRoster;
    final players = viewModel.filteredPlayers;

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: darkBg,
        foregroundColor: creamText,
        title: const Text(
          'Team Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: coralAccent,
          labelColor: coralAccent,
          unselectedLabelColor: Colors.grey,
          tabs: [
            Tab(
              icon: const Icon(Icons.search),
              text: 'Search & Add (${players.length})',
            ),
            Tab(
              icon: const Icon(Icons.groups),
              text: 'Team Roster (${roster.length})',
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: coralAccent,
        foregroundColor: darkBg,
        icon: const Icon(Icons.person_add),
        label: const Text('Custom Player'),
        onPressed: () => _showAddCustomPlayerDialog(context),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Search & Discover
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Search Input
                TextField(
                  controller: _searchController,
                  style: const TextStyle(color: creamText),
                  onChanged: (val) => viewModel.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search player by name, position or team...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, color: coralAccent),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              _searchController.clear();
                              viewModel.setSearchQuery('');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: cardBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Position Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ['All', 'ST', 'CAM', 'CM', 'CB', 'RW', 'LW', 'GK'].map((pos) {
                      final isSelected = viewModel.selectedPositionFilter == pos;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(pos),
                          selected: isSelected,
                          selectedColor: greenAccent,
                          backgroundColor: cardBg,
                          labelStyle: TextStyle(
                            color: isSelected ? creamText : Colors.grey,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (_) => viewModel.setPositionFilter(pos),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Player List
                Expanded(
                  child: players.isEmpty
                      ? const Center(
                          child: Text(
                            'No players found matching your query.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: players.length,
                          itemBuilder: (ctx, idx) {
                            final player = players[idx];
                            final isInTeam = viewModel.isPlayerInTeam(player.id);

                            return Card(
                              color: cardBg,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isInTeam ? greenAccent : Colors.grey.shade800,
                                  child: Text(
                                    player.name.isNotEmpty ? player.name[0] : '?',
                                    style: const TextStyle(
                                      color: creamText,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  player.name,
                                  style: const TextStyle(
                                    color: creamText,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  '${player.position} • OVR: ${player.overallRating} • ${player.team}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                                trailing: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isInTeam ? Colors.red.shade900 : greenAccent,
                                    foregroundColor: creamText,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: Icon(
                                    isInTeam ? Icons.check : Icons.add,
                                    size: 16,
                                  ),
                                  label: Text(
                                    isInTeam ? 'Added' : 'Add',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () {
                                    viewModel.togglePlayerTeamStatus(player);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isInTeam
                                              ? '${player.name} removed from team'
                                              : '${player.name} added to team!',
                                        ),
                                        duration: const Duration(seconds: 1),
                                        backgroundColor: isInTeam ? Colors.red.shade700 : greenAccent,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),

          // Tab 2: Team Roster
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Team Summary Header
                Card(
                  color: cardBg,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: greenAccent, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Text(
                              'TOTAL PLAYERS',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${roster.length}',
                              style: const TextStyle(
                                color: coralAccent,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          height: 36,
                          width: 1,
                          color: Colors.grey.shade800,
                        ),
                        Column(
                          children: [
                            const Text(
                              'AVG TEAM RATING',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              viewModel.teamAverageRating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Roster List
                Expanded(
                  child: roster.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.groups_outlined, size: 64, color: Colors.grey),
                              SizedBox(height: 12),
                              Text(
                                'Your team roster is currently empty.',
                                style: TextStyle(color: Colors.grey),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Use the "Search & Add" tab to build your squad!',
                                style: TextStyle(color: Colors.grey, fontSize: 12),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: roster.length,
                          itemBuilder: (ctx, idx) {
                            final player = roster[idx];

                            return Card(
                              color: cardBg,
                              margin: const EdgeInsets.only(bottom: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: greenAccent,
                                  child: Text(
                                    player.name.isNotEmpty ? player.name[0] : '?',
                                    style: const TextStyle(
                                      color: creamText,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  player.name,
                                  style: const TextStyle(
                                    color: creamText,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Pos: ${player.position} | Rating: ${player.overallRating} | Goals: ${player.goals}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                                  tooltip: 'Remove from team',
                                  onPressed: () {
                                    viewModel.removePlayerFromTeam(player.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${player.name} removed from squad'),
                                        duration: const Duration(seconds: 1),
                                        backgroundColor: Colors.red.shade700,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
