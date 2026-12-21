import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/team_models.dart';
import '../../viewmodel/coach_dashboard_viewmodel.dart';
import 'dashboard_components.dart';

/// Feature 5.3: Build a Lineup
class BuildLineupScreen extends StatefulWidget {
  final MatchModel match;

  const BuildLineupScreen({
    super.key,
    required this.match,
  });

  @override
  State<BuildLineupScreen> createState() => _BuildLineupScreenState();
}

class _BuildLineupScreenState extends State<BuildLineupScreen> {
  static const Color _deep = Color(0xFF06130B);
  static const Color _pitchGreen = Color(0xFF1E5C38);
  static const Color _pitchLine = Color(0x99F6F0E1);
  static const Color _cream = Color(0xFFF6F0E1);
  static const Color _coral = Color(0xFFFF6B5E);
  static const Color _coralLight = Color(0xFFFF9A8B);

  late String _selectedFormation;
  bool _isSaving = false;

  static const List<String> _availableFormations = [
    '4-3-3',
    '4-4-2',
    '4-2-3-1',
    '3-5-2',
    '5-3-2',
    '4-1-4-1',
    '3-4-3',
  ];

  /// Standard formation spot layouts normalized: (topRatio, leftRatio)
  static const Map<String, List<(String, double, double)>> _formationLayouts = {
    '4-3-3': [
      ('GK', 0.88, 0.50),
      ('LB', 0.72, 0.15),
      ('LCB', 0.72, 0.38),
      ('RCB', 0.72, 0.62),
      ('RB', 0.72, 0.85),
      ('LCM', 0.48, 0.25),
      ('CM', 0.52, 0.50),
      ('RCM', 0.48, 0.75),
      ('LW', 0.25, 0.20),
      ('ST', 0.20, 0.50),
      ('RW', 0.25, 0.80),
    ],
    '4-4-2': [
      ('GK', 0.88, 0.50),
      ('LB', 0.72, 0.15),
      ('LCB', 0.72, 0.38),
      ('RCB', 0.72, 0.62),
      ('RB', 0.72, 0.85),
      ('LM', 0.48, 0.15),
      ('LCM', 0.50, 0.38),
      ('RCM', 0.50, 0.62),
      ('RM', 0.48, 0.85),
      ('LST', 0.22, 0.38),
      ('RST', 0.22, 0.62),
    ],
    '4-2-3-1': [
      ('GK', 0.88, 0.50),
      ('LB', 0.72, 0.15),
      ('LCB', 0.72, 0.38),
      ('RCB', 0.72, 0.62),
      ('RB', 0.72, 0.85),
      ('LDM', 0.56, 0.35),
      ('RDM', 0.56, 0.65),
      ('LAM', 0.38, 0.20),
      ('CAM', 0.38, 0.50),
      ('RAM', 0.38, 0.80),
      ('ST', 0.20, 0.50),
    ],
    '3-5-2': [
      ('GK', 0.88, 0.50),
      ('LCB', 0.74, 0.25),
      ('CB', 0.74, 0.50),
      ('RCB', 0.74, 0.75),
      ('LWB', 0.52, 0.12),
      ('LCM', 0.52, 0.36),
      ('CM', 0.54, 0.50),
      ('RCM', 0.52, 0.64),
      ('RWB', 0.52, 0.88),
      ('LST', 0.22, 0.38),
      ('RST', 0.22, 0.62),
    ],
    '5-3-2': [
      ('GK', 0.88, 0.50),
      ('LWB', 0.72, 0.10),
      ('LCB', 0.74, 0.30),
      ('CB', 0.74, 0.50),
      ('RCB', 0.74, 0.70),
      ('RWB', 0.72, 0.90),
      ('LCM', 0.48, 0.28),
      ('CM', 0.50, 0.50),
      ('RCM', 0.48, 0.72),
      ('LST', 0.22, 0.38),
      ('RST', 0.22, 0.62),
    ],
    '4-1-4-1': [
      ('GK', 0.88, 0.50),
      ('LB', 0.72, 0.15),
      ('LCB', 0.72, 0.38),
      ('RCB', 0.72, 0.62),
      ('RB', 0.72, 0.85),
      ('CDM', 0.58, 0.50),
      ('LM', 0.42, 0.15),
      ('LCM', 0.42, 0.38),
      ('RCM', 0.42, 0.62),
      ('RM', 0.42, 0.85),
      ('ST', 0.20, 0.50),
    ],
    '3-4-3': [
      ('GK', 0.88, 0.50),
      ('LCB', 0.74, 0.25),
      ('CB', 0.74, 0.50),
      ('RCB', 0.74, 0.75),
      ('LM', 0.50, 0.15),
      ('LCM', 0.50, 0.38),
      ('RCM', 0.50, 0.62),
      ('RM', 0.50, 0.85),
      ('LW', 0.25, 0.20),
      ('ST', 0.20, 0.50),
      ('RW', 0.25, 0.80),
    ],
  };

  @override
  void initState() {
    super.initState();
    _selectedFormation = widget.match.formation;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CoachDashboardViewModel>().watchLineup(widget.match);
    });
  }

  List<(String, double, double)> get _currentPitchSpots =>
      _formationLayouts[_selectedFormation] ?? _formationLayouts['4-3-3']!;

  TeamMemberModel? _getPlayerForUid(List<TeamMemberModel> members, String uid) {
    return members.where((m) => m.uid == uid).firstOrNull;
  }

  LineupPlayerModel? _getLineupItemForPos(
    List<LineupPlayerModel> lineup,
    String pos,
  ) {
    return lineup.where((item) => item.position == pos && item.starter).firstOrNull;
  }

  Future<void> _pickPlayerForPosition({
    required String position,
    required bool starter,
  }) async {
    final vm = context.read<CoachDashboardViewModel>();
    final members = vm.members;

    if (members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No team members available. Add players to team roster first.'),
          backgroundColor: _coral,
        ),
      );
      return;
    }

    final selectedPlayer = await showModalBottomSheet<TeamMemberModel>(
      context: context,
      backgroundColor: _deep,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Assign $position (${starter ? "Starter" : "Bench"})',
                    style: const TextStyle(
                      color: _cream,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: _cream),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: members.length,
                  itemBuilder: (context, i) {
                    final member = members[i];
                    final assignedItem = vm.lineup
                        .where((item) => item.uid == member.uid)
                        .firstOrNull;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _pitchGreen,
                        child: Text(
                          member.jerseyNumber?.toString() ?? '⚽',
                          style: const TextStyle(color: _cream),
                        ),
                      ),
                      title: Text(
                        member.fullName,
                        style: const TextStyle(color: _cream, fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Default: ${member.position ?? "N/A"}${assignedItem != null ? " • Currently: ${assignedItem.position}" : ""}',
                        style: TextStyle(color: _cream.withValues(alpha: .6)),
                      ),
                      trailing: assignedItem != null
                          ? const Icon(Icons.check_circle, color: _coralLight)
                          : const Icon(Icons.add_circle_outline, color: _cream),
                      onTap: () => Navigator.pop(ctx, member),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (selectedPlayer != null && mounted) {
      await vm.setLineupPlayer(
        match: widget.match,
        player: selectedPlayer,
        position: position,
        starter: starter,
      );
    }
  }

  Future<void> _autoFillLineup() async {
    final vm = context.read<CoachDashboardViewModel>();
    final members = vm.members;
    if (members.isEmpty) return;

    final spots = _currentPitchSpots;
    for (int i = 0; i < spots.length && i < members.length; i++) {
      final spotPos = spots[i].$1;
      final player = members[i];
      await vm.setLineupPlayer(
        match: widget.match,
        player: player,
        position: spotPos,
        starter: true,
      );
    }

    // Remaining members to bench
    for (int i = spots.length; i < members.length; i++) {
      final player = members[i];
      await vm.setLineupPlayer(
        match: widget.match,
        player: player,
        position: 'SUB',
        starter: false,
      );
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lineup auto-generated from available roster!'),
          backgroundColor: _pitchGreen,
        ),
      );
    }
  }

  Future<void> _saveLineup() async {
    setState(() => _isSaving = true);
    try {
      final vm = context.read<CoachDashboardViewModel>();
      final ok = await vm.saveMatch(
        match: widget.match,
        status: widget.match.status,
        goalsFor: widget.match.goalsFor,
        goalsAgainst: widget.match.goalsAgainst,
        formation: _selectedFormation,
        notes: 'Tactical lineup updated',
      );

      if (!mounted) return;

      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lineup and tactical formation saved!'),
            backgroundColor: _pitchGreen,
          ),
        );
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(vm.error ?? 'Could not save lineup. Try again.'),
            backgroundColor: _coral,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CoachDashboardViewModel>();
    final lineup = vm.lineup;
    final members = vm.members;
    final startersCount = lineup.where((item) => item.starter).length;
    final subsList = lineup.where((item) => !item.starter).toList();

    return Scaffold(
      backgroundColor: _deep,
      appBar: AppBar(
        title: Text(
          'Lineup Builder vs ${widget.match.opponent}',
          style: const TextStyle(fontWeight: FontWeight.bold, color: _cream),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: _cream),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Auto-fill Lineup',
            icon: const Icon(Icons.auto_awesome, color: _coralLight),
            onPressed: _autoFillLineup,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Formation selector row
              Card(
                color: _cream.withValues(alpha: .06),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: _cream.withValues(alpha: .15)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.schema_outlined, color: _coralLight),
                      const SizedBox(width: 12),
                      const Text(
                        'Formation: ',
                        style: TextStyle(color: _cream, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButton<String>(
                          value: _selectedFormation,
                          dropdownColor: _deep,
                          isExpanded: true,
                          style: const TextStyle(
                            color: _coralLight,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          items: _availableFormations
                              .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedFormation = val);
                            }
                          },
                        ),
                      ),
                      Chip(
                        backgroundColor: startersCount == 11
                            ? _pitchGreen
                            : _coral.withValues(alpha: .3),
                        label: Text(
                          '$startersCount / 11 Starters',
                          style: const TextStyle(
                            color: _cream,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Interactive Tactical Pitch Visualizer
              LayoutBuilder(builder: (context, box) {
                final pitchWidth = box.maxWidth;
                const pitchHeight = 360.0;
                final spots = _currentPitchSpots;

                return Container(
                  width: pitchWidth,
                  height: pitchHeight,
                  decoration: BoxDecoration(
                    color: _pitchGreen,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _pitchLine, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .3),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      // Center pitch line
                      Positioned.fill(
                        child: Align(
                          alignment: Alignment.center,
                          child: Container(
                            height: 2,
                            color: _pitchLine,
                          ),
                        ),
                      ),
                      // Center circle
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _pitchLine, width: 2),
                          ),
                        ),
                      ),
                      // Top penalty box (Goal Area)
                      Positioned(
                        top: 0,
                        left: pitchWidth * 0.25,
                        child: Container(
                          width: pitchWidth * 0.5,
                          height: 55,
                          decoration: BoxDecoration(
                            border: Border.all(color: _pitchLine, width: 2),
                          ),
                        ),
                      ),
                      // Bottom penalty box
                      Positioned(
                        bottom: 0,
                        left: pitchWidth * 0.25,
                        child: Container(
                          width: pitchWidth * 0.5,
                          height: 55,
                          decoration: BoxDecoration(
                            border: Border.all(color: _pitchLine, width: 2),
                          ),
                        ),
                      ),

                      // Pitch Position Nodes
                      for (final spot in spots) ...[
                        Builder(builder: (context) {
                          final posName = spot.$1;
                          final topRatio = spot.$2;
                          final leftRatio = spot.$3;

                          final lineupItem = _getLineupItemForPos(lineup, posName);
                          final assignedPlayer = lineupItem != null
                              ? _getPlayerForUid(members, lineupItem.uid)
                              : null;

                          return Positioned(
                            left: pitchWidth * leftRatio - 28,
                            top: pitchHeight * topRatio - 28,
                            child: GestureDetector(
                              onTap: () => _pickPlayerForPosition(
                                position: posName,
                                starter: true,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: assignedPlayer != null
                                        ? _coral
                                        : _cream.withValues(alpha: .2),
                                    child: CircleAvatar(
                                      radius: 20,
                                      backgroundColor: assignedPlayer != null
                                          ? _coral
                                          : _deep.withValues(alpha: .8),
                                      child: Text(
                                        assignedPlayer != null
                                            ? (assignedPlayer.jerseyNumber?.toString() ?? posName)
                                            : posName,
                                        style: const TextStyle(
                                          color: _cream,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      assignedPlayer?.fullName.split(' ').first ?? posName,
                                      style: const TextStyle(
                                        color: _cream,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                );
              }),

              const SizedBox(height: 24),

              // Substitutes & Bench Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Substitutes / Bench',
                    style: TextStyle(
                      color: _cream,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickPlayerForPosition(
                      position: 'SUB',
                      starter: false,
                    ),
                    icon: const Icon(Icons.add, color: _coralLight),
                    label: const Text(
                      'Add Bench Player',
                      style: TextStyle(color: _coralLight),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              if (subsList.isEmpty)
                const EmptyDashboardMessage('No substitutes assigned yet. Tap "Add Bench Player" to add reserves.')
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: subsList.map((subItem) {
                    final player = _getPlayerForUid(members, subItem.uid);
                    return Chip(
                      backgroundColor: _cream.withValues(alpha: .1),
                      avatar: CircleAvatar(
                        backgroundColor: _pitchGreen,
                        child: Text(
                          player?.jerseyNumber?.toString() ?? 'S',
                          style: const TextStyle(color: _cream, fontSize: 10),
                        ),
                      ),
                      label: Text(
                        player?.fullName ?? subItem.uid,
                        style: const TextStyle(color: _cream),
                      ),
                      deleteIcon: const Icon(Icons.close, size: 16, color: _coral),
                      onDeleted: () {
                        vm.removeLineupPlayer(widget.match.id, subItem.uid);
                      },
                    );
                  }).toList(),
                ),

              const SizedBox(height: 32),

              // Save Lineup Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveLineup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _coral,
                    foregroundColor: _deep,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 5,
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: _deep)
                      : const Text(
                          'Save Lineup & Tactical Formation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
