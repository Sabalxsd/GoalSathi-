import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/team_models.dart';
import '../repository/team_repository.dart';

class CoachDashboardViewModel extends ChangeNotifier {
  CoachDashboardViewModel({TeamRepository? repository})
    : _repository = repository ?? TeamRepository();

  final TeamRepository _repository;
  String? _coachUid;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  bool _isWorking = false;
  bool get isWorking => _isWorking;
  String? _error;
  String? get error => _error;
  TeamModel? _teamEditConflict;
  TeamModel? get teamEditConflict => _teamEditConflict;
  void clearTeamEditConflict() => _teamEditConflict = null;
  List<TeamModel> _teams = const [];
  List<TeamModel> get teams => _teams;
  TeamModel? _selectedTeam;
  TeamModel? get selectedTeam => _selectedTeam;
  List<TeamMemberModel> _members = const [];
  List<TeamMemberModel> get members => _members;
  List<MatchModel> _matches = const [];
  List<MatchModel> get matches => _matches;
  List<ScoutingProspect> _prospects = const [];
  List<ScoutingProspect> get prospects => _prospects;
  List<LineupPlayerModel> _lineup = const [];
  List<LineupPlayerModel> get lineup => _lineup;
  String? _lineupMatchId;
  StreamSubscription<List<LineupPlayerModel>>? _lineupSubscription;

  StreamSubscription<List<TeamModel>>? _teamsSubscription;
  StreamSubscription<List<TeamMemberModel>>? _membersSubscription;
  StreamSubscription<List<MatchModel>>? _matchesSubscription;
  StreamSubscription<List<ScoutingProspect>>? _prospectsSubscription;

  void watchTeams(String coachUid) {
    if (_coachUid == coachUid) return;
    _coachUid = coachUid;
    _isLoading = true;
    notifyListeners();
    _teamsSubscription?.cancel();
    _teamsSubscription = _repository
        .watchCoachTeams(coachUid)
        .listen(
          (teams) {
            _teams = teams;
            _isLoading = false;
            if (_selectedTeam == null ||
                !teams.any((team) => team.id == _selectedTeam!.id)) {
              _selectTeam(teams.isEmpty ? null : teams.first);
            } else {
              _selectedTeam = teams.firstWhere(
                (team) => team.id == _selectedTeam!.id,
              );
              notifyListeners();
            }
          },
          onError: (_) {
            _error =
                'Could not load your teams. Check your role and connection.';
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  void _selectTeam(TeamModel? team) {
    _selectedTeam = team;
    _members = const [];
    _matches = const [];
    _prospects = const [];
    _lineup = const [];
    _lineupMatchId = null;
    _lineupSubscription?.cancel();
    _membersSubscription?.cancel();
    _matchesSubscription?.cancel();
    _prospectsSubscription?.cancel();
    if (team != null) {
      _membersSubscription = _repository.watchMembers(team.id).listen((value) {
        _members = value;
        notifyListeners();
      }, onError: (_) => _setError('Could not load team members.'));
      _matchesSubscription = _repository.watchMatches(team.id).listen((value) {
        _matches = value;
        notifyListeners();
      }, onError: (_) => _setError('Could not load match history.'));
      _prospectsSubscription = _repository.watchScouting(team.id).listen((
        value,
      ) {
        _prospects = value;
        notifyListeners();
      }, onError: (_) => _setError('Could not load the scouting list.'));
    }
    notifyListeners();
  }

  void selectTeam(String teamId) {
    final team = _teams.where((item) => item.id == teamId).firstOrNull;
    if (team != null && team.id != _selectedTeam?.id) _selectTeam(team);
  }

  Future<bool> createTeam(String name) async {
    final uid = _coachUid;
    if (uid == null || name.trim().isEmpty) return false;
    return _run(() async {
      await _repository.createTeam(uid, name);
    });
  }

  Future<bool> updateTeam({
    required TeamModel team,
    required String name,
    required String visibility,
    bool overwriteConflict = false,
  }) async {
    return _run(
      () => _repository.updateTeam(
        team: team,
        name: name,
        visibility: visibility,
        expectedUpdatedAt: team.updatedAt,
        overwriteConflict: overwriteConflict,
      ),
    );
  }

  Future<bool> archiveTeam(TeamModel team) =>
      _run(() => _repository.archiveTeam(team));

  Future<bool> addMember({
    required String uid,
    required String position,
    required int jerseyNumber,
  }) async {
    final team = _selectedTeam;
    if (team == null) return false;
    return _run(
      () => _repository.addMember(
        team: team,
        uid: uid,
        position: position,
        jerseyNumber: jerseyNumber,
      ),
    );
  }

  Future<bool> removeMember(TeamMemberModel member) =>
      _run(() => _repository.removeMember(member));

  Future<bool> createMatch(String opponent, DateTime kickoffAt) async {
    final team = _selectedTeam;
    if (team == null) return false;
    return _run(
      () => _repository.createMatch(
        team: team,
        opponent: opponent,
        kickoffAt: kickoffAt,
      ),
    );
  }

  Future<bool> saveMatch({
    required MatchModel match,
    required String status,
    required int goalsFor,
    required int goalsAgainst,
    required String formation,
    required String notes,
  }) async {
    final team = _selectedTeam;
    final coachUid = _coachUid;
    if (team == null || coachUid == null) return false;
    return _run(() async {
      await _repository.updateMatch(
        match,
        status: status,
        goalsFor: goalsFor,
        goalsAgainst: goalsAgainst,
        formation: formation,
      );
      await _repository.saveCoachNotes(
        team: team,
        match: match,
        coachUid: coachUid,
        body: notes,
      );
    });
  }

  Future<bool> addProspect({
    required String fullName,
    required int age,
    required String position,
    required double rating,
    required String notes,
  }) async {
    final team = _selectedTeam;
    if (team == null) return false;
    return _run(
      () => _repository.addProspect(
        teamId: team.id,
        fullName: fullName,
        age: age,
        position: position,
        rating: rating,
        notes: notes,
      ),
    );
  }

  Future<bool> toggleWatchlist(ScoutingProspect prospect) => _run(
    () => _repository.updateProspectWatchlist(_selectedTeam!.id, prospect),
  );

  Future<bool> removeProspect(String prospectId) =>
      _run(() => _repository.removeProspect(_selectedTeam!.id, prospectId));

  void watchLineup(MatchModel match) {
    final team = _selectedTeam;
    if (team == null || _lineupMatchId == match.id) return;
    _lineupMatchId = match.id;
    _lineup = const [];
    _lineupSubscription?.cancel();
    _lineupSubscription = _repository.watchLineup(team.id, match.id).listen((
      value,
    ) {
      _lineup = value;
      notifyListeners();
    }, onError: (_) => _setError('Could not load the tactical lineup.'));
    notifyListeners();
  }

  Future<bool> setLineupPlayer({
    required MatchModel match,
    required TeamMemberModel player,
    required String position,
    required bool starter,
  }) async {
    final team = _selectedTeam;
    if (team == null) return false;
    return _run(
      () => _repository.setLineupPlayer(
        team: team,
        match: match,
        player: player,
        position: position,
        starter: starter,
      ),
    );
  }

  Future<bool> removeLineupPlayer(String matchId, String uid) async {
    final team = _selectedTeam;
    if (team == null) return false;
    return _run(() => _repository.removeLineupPlayer(team.id, matchId, uid));
  }

  Future<bool> setPlayerStats({
    required MatchModel match,
    required TeamMemberModel player,
    required double rating,
    required int goals,
    required int assists,
    required int minutes,
  }) async {
    final team = _selectedTeam;
    if (team == null) return false;
    return _run(
      () => _repository.setPlayerStats(
        team: team,
        match: match,
        player: player,
        rating: rating,
        goals: goals,
        assists: assists,
        minutes: minutes,
      ),
    );
  }

  Future<bool> _run(Future<void> Function() operation) async {
    _isWorking = true;
    _error = null;
    notifyListeners();
    try {
      await operation();
      _teamEditConflict = null;
      return true;
    } catch (error) {
      if (error is TeamEditConflictException) {
        _teamEditConflict = TeamModel(
          id: _selectedTeam?.id ?? '',
          name: error.latestName,
          ownerCoachUid: _selectedTeam?.ownerCoachUid ?? _coachUid ?? '',
          visibility: error.latestVisibility,
          updatedAt: error.latestUpdatedAt,
          isArchived: _selectedTeam?.isArchived ?? false,
        );
      }
      _error = error is TeamEditConflictException
          ? 'Another coach changed this team while you were editing.'
          : 'That change could not be saved. Check the account’s team access and try again.';
      return false;
    } finally {
      _isWorking = false;
      notifyListeners();
    }
  }

  void _setError(String message) {
    _error = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _teamsSubscription?.cancel();
    _membersSubscription?.cancel();
    _matchesSubscription?.cancel();
    _prospectsSubscription?.cancel();
    _lineupSubscription?.cancel();
    super.dispose();
  }
}
