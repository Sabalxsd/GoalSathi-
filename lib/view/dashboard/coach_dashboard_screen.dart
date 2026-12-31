import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/team_models.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../../viewmodel/coach_dashboard_viewmodel.dart';
import '../widgets/app_loading_indicator.dart';
import 'build_lineup_screen.dart';
import 'dashboard_components.dart';
import 'season_report_screen.dart';

class CoachDashboardScreen extends StatefulWidget {
  const CoachDashboardScreen({super.key});

  @override
  State<CoachDashboardScreen> createState() => _CoachDashboardScreenState();
}

class _CoachDashboardScreenState extends State<CoachDashboardScreen> {
  String? _activeMatchId;

  static const _positions = [
    'GK', 'LB', 'LCB', 'RCB', 'RB', 'LM', 'LCM', 'CM', 'RCM', 'RM',
    'LW', 'ST', 'RW', 'SUB',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = context.read<AuthViewModel>().currentUser?.uid;
      if (uid != null) context.read<CoachDashboardViewModel>().watchTeams(uid);
    });
  }

  MatchModel? _activeMatch(CoachDashboardViewModel vm) {
    for (final match in vm.matches) {
      if (match.id == _activeMatchId) return match;
    }
    return vm.matches.isEmpty ? null : vm.matches.first;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CoachDashboardViewModel>();
    final team = vm.selectedTeam;
    final match = _activeMatch(vm);
    final completed = vm.matches.where((item) => item.status == 'completed');
    final wins = completed.where((m) => m.goalsFor > m.goalsAgainst).length;
    final draws = completed.where((m) => m.goalsFor == m.goalsAgainst).length;
    final losses = completed.where((m) => m.goalsFor < m.goalsAgainst).length;
    if (match != null && _activeMatchId != match.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _activeMatchId = match.id);
          context.read<CoachDashboardViewModel>().watchLineup(match);
        }
      });
    }

    return DashboardScaffold(
      title: 'Coach',
      subtitle: 'Team performance and tactical planning',
      sections: [
        DashboardSection(
          title: 'Your teams',
          icon: Icons.groups_outlined,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: vm.teams.isEmpty
                    ? const EmptyDashboardMessage('No teams are assigned to your coach account yet.')
                    : DropdownButton<String>(
                        isExpanded: true,
                        value: team?.id,
                        items: vm.teams.map((item) => DropdownMenuItem(
                          value: item.id,
                          child: Text(item.name, overflow: TextOverflow.ellipsis),
                        )).toList(),
                        onChanged: (id) { if (id != null) vm.selectTeam(id); },
                      ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: vm.isWorking ? null : _createTeam,
                icon: const Icon(Icons.add),
                label: const Text('New team'),
              ),
            ]),
            if (team != null)
              Text('Visibility: ${team.visibility} · ${vm.members.length} players',
                  style: TextStyle(color: goalCream.withValues(alpha: .65))),
            if (vm.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: AppLoadingIndicator(width: 80, height: 80),
                ),
              ),
          ]),
        ),
        DashboardSection(
          title: 'Team results',
          icon: Icons.query_stats,
          child: Wrap(spacing: 10, runSpacing: 10, children: [
            DashboardMetric(label: 'Wins', value: '$wins'),
            DashboardMetric(label: 'Draws', value: '$draws'),
            DashboardMetric(label: 'Losses', value: '$losses'),
            DashboardMetric(
              label: 'Goal difference',
              value: '${completed.fold<int>(0, (sum, m) => sum + m.goalsFor - m.goalsAgainst) >= 0 ? '+' : ''}${completed.fold<int>(0, (sum, m) => sum + m.goalsFor - m.goalsAgainst)}',
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SeasonReportScreen(),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: goalCoralLight,
                  side: BorderSide(color: goalCream.withValues(alpha: .2)),
                ),
                icon: const Icon(Icons.assessment_outlined),
                label: const Text('Export Season Report (3.9)'),
              ),
            ),
          ]),
        ),
        DashboardSection(
          title: 'Team members',
          icon: Icons.people_outline,
          child: Column(children: [
            if (team != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: vm.isWorking ? null : _addMember,
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Add player'),
                ),
              ),
            if (vm.members.isEmpty)
              const EmptyDashboardMessage('Add active player accounts to build your roster.')
            else
              ...vm.members.map((member) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: goalGreen,
                  child: Text(member.jerseyNumber?.toString() ?? '⚽',
                      style: const TextStyle(color: goalCream)),
                ),
                title: Text(member.fullName, style: const TextStyle(color: goalCream)),
                subtitle: Text(member.position ?? 'Position not set',
                    style: TextStyle(color: goalCream.withValues(alpha: .65))),
                trailing: Wrap(spacing: 0, children: [
                  IconButton(
                    tooltip: 'Set lineup position',
                    onPressed: match == null ? null : () => _editLineup(member, match),
                    icon: const Icon(Icons.sports_soccer, color: goalCoralLight),
                  ),
                  IconButton(
                    tooltip: 'Remove player',
                    onPressed: vm.isWorking ? null : () => vm.removeMember(member),
                    icon: const Icon(Icons.person_remove_outlined, color: goalCoralLight),
                  ),
                ]),
              )),
          ]),
        ),
        DashboardSection(
          title: 'Tactical lineup',
          icon: Icons.schema_outlined,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (vm.matches.isNotEmpty)
              DropdownButton<String>(
                isExpanded: true,
                value: match?.id,
                items: vm.matches.map((item) => DropdownMenuItem(
                  value: item.id,
                  child: Text('${item.opponent} · ${item.formation}'),
                )).toList(),
                onChanged: (id) {
                  if (id == null) return;
                  final selected = vm.matches.firstWhere((item) => item.id == id);
                  setState(() => _activeMatchId = id);
                  vm.watchLineup(selected);
                },
              )
            else
              const EmptyDashboardMessage('Create a match to build its lineup.'),
            if (match != null) ...[
              const SizedBox(height: 8),
              _FootballPitch(
                formation: match.formation,
                lineup: vm.lineup,
                members: vm.members,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BuildLineupScreen(match: match),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: goalCoral,
                    foregroundColor: goalDeep,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.schema_outlined),
                  label: const Text(
                    'Build Lineup & Formations',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Select a player’s football icon in the roster or tap "Build Lineup" to configure tactical formations and starters.',
                  style: TextStyle(color: goalCream.withValues(alpha: .6), fontSize: 12)),
            ],
          ]),
        ),
        DashboardSection(
          title: 'Match history and statistics',
          icon: Icons.sports_score,
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: vm.isWorking || team == null ? null : _createMatch,
                icon: const Icon(Icons.add),
                label: const Text('Schedule match'),
              ),
            ),
            if (vm.matches.isEmpty)
              const EmptyDashboardMessage('Match results, goals and player ratings will appear here.')
            else
              ...vm.matches.map((item) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${item.status == 'completed' ? 'vs' : 'Upcoming'} ${item.opponent}',
                  style: const TextStyle(color: goalCream, fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${item.kickoffAt?.toLocal().toString().split(' ').first ?? 'Date pending'} · ${item.formation}',
                  style: TextStyle(color: goalCream.withValues(alpha: .65)),
                ),
                trailing: Wrap(spacing: 2, children: [
                  if (item.status == 'completed')
                    Text('${item.goalsFor}–${item.goalsAgainst}',
                        style: const TextStyle(color: goalCoralLight, fontWeight: FontWeight.w800)),
                  IconButton(
                    tooltip: 'Record result and ratings',
                    onPressed: vm.isWorking ? null : () => _editMatch(item),
                    icon: const Icon(Icons.edit_outlined, color: goalCoralLight),
                  ),
                ]),
              )),
          ]),
        ),
        DashboardSection(
          title: 'Scouting watchlist',
          icon: Icons.travel_explore,
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: team == null || vm.isWorking ? null : _addProspect,
                icon: const Icon(Icons.add),
                label: const Text('Add prospect'),
              ),
            ),
            if (vm.prospects.isEmpty)
              const EmptyDashboardMessage('Track prospects by age, position and scouting rating.')
            else
              ...vm.prospects.map((prospect) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(prospect.fullName, style: const TextStyle(color: goalCream)),
                subtitle: Text('${prospect.position} · age ${prospect.age} · rating ${prospect.rating.toStringAsFixed(1)}',
                    style: TextStyle(color: goalCream.withValues(alpha: .65))),
                trailing: IconButton(
                  tooltip: prospect.watchlisted ? 'Remove from watchlist' : 'Add to watchlist',
                  onPressed: () => vm.toggleWatchlist(prospect),
                  icon: Icon(
                    prospect.watchlisted ? Icons.bookmark : Icons.bookmark_border,
                    color: goalCoralLight,
                  ),
                ),
              )),
          ]),
        ),
        const DashboardSection(
          title: 'Safety and privacy',
          icon: Icons.lock_outline,
          child: EmptyDashboardMessage(
            'Team, roster and match records are scoped to teams assigned to your coach account. Tactical notes are private to coaches.',
          ),
        ),
        if (vm.error != null)
          DashboardSection(
            title: 'Could not complete that action',
            icon: Icons.error_outline,
            child: Text(vm.error!, style: const TextStyle(color: goalCoralLight)),
          ),
      ],
    );
  }

  Future<void> _createTeam() async {
    final name = TextEditingController();
    final confirmed = await _textDialog('Create team', 'Team name', name);
    if (confirmed != null && mounted) {
      await context.read<CoachDashboardViewModel>().createTeam(confirmed);
    }
    name.dispose();
  }

  Future<void> _addMember() async {
    final uid = TextEditingController();
    final position = TextEditingController();
    final number = TextEditingController(text: '7');
    final foot = TextEditingController(text: 'Right');
    final values = await _multiFieldDialog(
      'Add player (1.10)',
      [
        (uid, 'Player Firebase UID'),
        (position, 'Position (GK, CB, CM, ST...)'),
        (number, 'Jersey number (1–99)'),
        (foot, 'Preferred foot (Right/Left/Both)'),
      ],
    );
    if (values != null && mounted) {
      final jersey = int.tryParse(values[2]);
      if (jersey != null) {
        await context.read<CoachDashboardViewModel>().addMember(
          uid: values[0],
          position: values[1],
          jerseyNumber: jersey,
          preferredFoot: values[3],
        );
      }
    }
    uid.dispose(); position.dispose(); number.dispose(); foot.dispose();
  }

  Future<void> _createMatch() async {
    final opponent = TextEditingController();
    final tournament = TextEditingController(text: 'National League');
    final date = TextEditingController(
      text: DateTime.now().add(const Duration(days: 7)).toIso8601String().split('T').first,
    );
    final values = await _multiFieldDialog(
      'Schedule a match (2.15)',
      [
        (opponent, 'Opponent Team'),
        (tournament, 'Tournament Tag (2.15)'),
        (date, 'Date (YYYY-MM-DD)'),
      ],
    );
    final kickoff = values == null ? null : DateTime.tryParse(values[2]);
    if (values != null && kickoff != null && mounted) {
      await context.read<CoachDashboardViewModel>().createMatch(
        values[0],
        kickoff,
        tournamentName: values[1],
      );
    }
    opponent.dispose(); tournament.dispose(); date.dispose();
  }

  Future<void> _editMatch(MatchModel match) async {
    final goalsFor = TextEditingController(text: match.goalsFor.toString());
    final goalsAgainst = TextEditingController(text: match.goalsAgainst.toString());
    final notes = TextEditingController(text: match.notes ?? '');
    final tournament = TextEditingController(text: match.tournamentName ?? 'League Match');
    var status = match.status;
    var formation = match.formation;
    final result = await showDialog<(String, String, int, int, String, String)?>(context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, setDialogState) =>
        AlertDialog(
          title: Text('Match vs ${match.opponent}'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButton<String>(
              value: status,
              items: const [
                DropdownMenuItem(value: 'scheduled', child: Text('Scheduled')),
                DropdownMenuItem(value: 'completed', child: Text('Completed')),
                DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
              ],
              onChanged: (value) { if (value != null) setDialogState(() => status = value); },
            ),
            _dialogField(tournament, 'Tournament Tag (2.15)'),
            _dialogField(goalsFor, 'Goals for', number: true),
            _dialogField(goalsAgainst, 'Goals against', number: true),
            DropdownButton<String>(
              value: formation,
              items: const ['4-3-3', '4-4-2', '3-5-2', '4-2-3-1', '3-4-3'].map((value) =>
                DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => formation = value); },
            ),
            _dialogField(notes, 'Post-Match Tactical Notes (2.14)', maxLines: 3),
          ])),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final gf = int.tryParse(goalsFor.text);
                final ga = int.tryParse(goalsAgainst.text);
                if (gf != null && ga != null && gf >= 0 && gf <= 99 && ga >= 0 && ga <= 99) {
                  Navigator.pop(dialogContext, (status, formation, gf, ga, notes.text, tournament.text));
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) {
      await context.read<CoachDashboardViewModel>().saveMatch(
        match: match,
        status: result.$1,
        formation: result.$2,
        goalsFor: result.$3,
        goalsAgainst: result.$4,
        notes: result.$5,
        tournamentName: result.$6,
      );
      if (result.$1 == 'completed') {
        await _recordPlayerStats(match);
      }
    }
    goalsFor.dispose(); goalsAgainst.dispose(); notes.dispose(); tournament.dispose();
  }

  Future<void> _recordPlayerStats(MatchModel match) async {
    final vm = context.read<CoachDashboardViewModel>();
    if (vm.members.isEmpty) return;
    final player = await showDialog<TeamMemberModel>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Select player'),
        children: vm.members.map((member) => SimpleDialogOption(
          onPressed: () => Navigator.pop(dialogContext, member),
          child: Text(member.fullName),
        )).toList(),
      ),
    );
    if (player == null || !mounted) return;
    final rating = TextEditingController(text: '7.0');
    final goals = TextEditingController(text: '0');
    final assists = TextEditingController(text: '0');
    final minutes = TextEditingController(text: '90');
    final values = await _multiFieldDialog('Rate ${player.fullName}', [
      (rating, 'Rating (0–10)'),
      (goals, 'Goals'),
      (assists, 'Assists'),
      (minutes, 'Minutes (0–180)'),
    ]);
    if (values != null && mounted) {
      final r = double.tryParse(values[0]);
      final g = int.tryParse(values[1]);
      final a = int.tryParse(values[2]);
      final m = int.tryParse(values[3]);
      if (r != null && g != null && a != null && m != null &&
          r >= 0 && r <= 10 && g >= 0 && a >= 0 && m >= 0 && m <= 180) {
        await vm.setPlayerStats(
          match: match, player: player, rating: r, goals: g, assists: a, minutes: m,
        );
      }
    }
    rating.dispose(); goals.dispose(); assists.dispose(); minutes.dispose();
  }

  Future<void> _editLineup(TeamMemberModel player, MatchModel match) async {
    final vm = context.read<CoachDashboardViewModel>();
    final existing = vm.lineup.where((item) => item.uid == player.uid).firstOrNull;
    var position = existing?.position ?? 'SUB';
    var starter = existing?.starter ?? false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(builder: (context, setDialogState) =>
        AlertDialog(
          title: Text('Lineup · ${player.fullName}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DropdownButton<String>(
              value: position,
              isExpanded: true,
              items: _positions.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) { if (value != null) setDialogState(() => position = value); },
            ),
            SwitchListTile(
              value: starter,
              title: const Text('Starting player'),
              onChanged: (value) => setDialogState(() => starter = value),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Save')),
          ],
        ),
      ),
    );
    if (confirmed == true && mounted) {
      await vm.setLineupPlayer(
        match: match, player: player, position: position, starter: starter,
      );
    }
  }

  Future<void> _addProspect() async {
    final name = TextEditingController();
    final age = TextEditingController(text: '18');
    final position = TextEditingController();
    final rating = TextEditingController(text: '7.0');
    final notes = TextEditingController();
    final values = await _multiFieldDialog('Add scouting prospect', [
      (name, 'Full name'), (age, 'Age (12–60)'), (position, 'Position'),
      (rating, 'Rating (0–10)'), (notes, 'Notes'),
    ]);
    if (values != null && mounted) {
      final parsedAge = int.tryParse(values[1]);
      final parsedRating = double.tryParse(values[3]);
      if (parsedAge != null && parsedRating != null &&
          parsedAge >= 12 && parsedAge <= 60 && parsedRating >= 0 && parsedRating <= 10) {
        await context.read<CoachDashboardViewModel>().addProspect(
          fullName: values[0], age: parsedAge, position: values[2],
          rating: parsedRating, notes: values[4],
        );
      }
    }
    name.dispose(); age.dispose(); position.dispose(); rating.dispose(); notes.dispose();
  }

  Future<String?> _textDialog(
    String title,
    String label,
    TextEditingController controller,
  ) async {
    final value = await showDialog<String>(context: context, builder: (dialogContext) =>
      AlertDialog(
        title: Text(title),
        content: _dialogField(controller, label),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    return value?.isEmpty == true ? null : value;
  }

  Future<List<String>?> _multiFieldDialog(
    String title,
    List<(TextEditingController, String)> fields,
  ) => showDialog<List<String>>(context: context, builder: (dialogContext) =>
    AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: fields.map((item) => _dialogField(item.$1, item.$2,
          number: item.$2.toLowerCase().contains('number') || item.$2.contains('age'))).toList(),
      )),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(
            dialogContext, fields.map((item) => item.$1.text.trim()).toList(),
          ),
          child: const Text('Save'),
        ),
      ],
    ),
  );

  Widget _dialogField(
    TextEditingController controller,
    String label, {
    bool number = false,
    int maxLines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      controller: controller,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      decoration: InputDecoration(labelText: label),
    ),
  );
}

class _FootballPitch extends StatelessWidget {
  const _FootballPitch({
    required this.formation,
    required this.lineup,
    required this.members,
  });

  final String formation;
  final List<LineupPlayerModel> lineup;
  final List<TeamMemberModel> members;

  static const Map<String, (double, double)> _spots = {
    'GK': (.88, .5), 'LB': (.72, .16), 'LCB': (.72, .39),
    'RCB': (.72, .61), 'RB': (.72, .84), 'LM': (.51, .16),
    'LCM': (.51, .36), 'CM': (.51, .5), 'RCM': (.51, .64),
    'RM': (.51, .84), 'LW': (.27, .2), 'ST': (.23, .5),
    'RW': (.27, .8),
  };

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
    final width = box.maxWidth;
    return Container(
      height: 315,
      decoration: BoxDecoration(
        color: const Color(0xFF246B42),
        border: Border.all(color: goalCream.withValues(alpha: .65), width: 2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(children: [
        Positioned.fill(
          child: Align(
            alignment: Alignment.center,
            child: Container(
              height: 1, color: goalCream.withValues(alpha: .4),
            ),
          ),
        ),
        Center(child: Container(
          width: 65, height: 65,
          decoration: BoxDecoration(
            border: Border.all(color: goalCream.withValues(alpha: .45)),
            shape: BoxShape.circle,
          ),
        )),
        for (final item in lineup)
          if (_spots.containsKey(item.position))
            Positioned(
              left: width * _spots[item.position]!.$2 - 22,
              top: 315 * _spots[item.position]!.$1 - 22,
              child: Tooltip(
                message: members.where((member) => member.uid == item.uid)
                    .map((member) => member.fullName).firstOrNull ?? item.position,
                child: CircleAvatar(
                  radius: 21,
                  backgroundColor: item.starter ? goalCoral : goalCream,
                  child: Text(item.position,
                    style: const TextStyle(color: goalDeep, fontSize: 10,
                        fontWeight: FontWeight.w800)),
                ),
              ),
            ),
        Positioned(
          left: 10, top: 8,
          child: Text('$formation · ${lineup.where((item) => item.starter).length} starters',
            style: const TextStyle(color: goalCream, fontWeight: FontWeight.w800)),
        ),
      ]),
    );
  });
}
