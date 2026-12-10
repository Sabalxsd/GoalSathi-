import 'package:flutter/material.dart';
import '../model/player_model.dart';

class TeamManagementViewModel extends ChangeNotifier {
  final List<PlayerModel> _allPlayers = List.from(PlayerModel.samplePlayers);
  final List<PlayerModel> _teamRoster = [];

  String _searchQuery = '';
  String _selectedPositionFilter = 'All';

  TeamManagementViewModel() {
    // Add default initial player to team roster for illustration
    if (_allPlayers.isNotEmpty) {
      _teamRoster.add(_allPlayers.first);
    }
  }

  List<PlayerModel> get allPlayers => List.unmodifiable(_allPlayers);
  List<PlayerModel> get teamRoster => List.unmodifiable(_teamRoster);
  String get searchQuery => _searchQuery;
  String get selectedPositionFilter => _selectedPositionFilter;

  List<PlayerModel> get filteredPlayers {
    return _allPlayers.where((player) {
      final matchesQuery = player.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          player.position.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          player.team.toLowerCase().contains(_searchQuery.toLowerCase());

      if (_selectedPositionFilter == 'All') {
        return matchesQuery;
      }
      return matchesQuery && player.position.contains(_selectedPositionFilter);
    }).toList();
  }

  bool isPlayerInTeam(String playerId) {
    return _teamRoster.any((p) => p.id == playerId);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setPositionFilter(String filter) {
    _selectedPositionFilter = filter;
    notifyListeners();
  }

  void togglePlayerTeamStatus(PlayerModel player) {
    if (isPlayerInTeam(player.id)) {
      _teamRoster.removeWhere((p) => p.id == player.id);
    } else {
      _teamRoster.add(player);
    }
    notifyListeners();
  }

  void addPlayerToTeam(PlayerModel player) {
    if (!isPlayerInTeam(player.id)) {
      _teamRoster.add(player);
      notifyListeners();
    }
  }

  void removePlayerFromTeam(String playerId) {
    _teamRoster.removeWhere((p) => p.id == playerId);
    notifyListeners();
  }

  void addNewPlayer(PlayerModel newPlayer) {
    _allPlayers.insert(0, newPlayer);
    _teamRoster.add(newPlayer);
    notifyListeners();
  }

  double get teamAverageRating {
    if (_teamRoster.isEmpty) return 0.0;
    final total = _teamRoster.fold<int>(0, (sum, p) => sum + p.overallRating);
    return total / _teamRoster.length;
  }
}
