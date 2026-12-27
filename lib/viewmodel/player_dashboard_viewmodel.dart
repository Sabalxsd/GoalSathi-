import 'package:flutter/foundation.dart';

import '../model/team_models.dart';
import '../repository/team_repository.dart';

class PlayerDashboardViewModel extends ChangeNotifier {
  PlayerDashboardViewModel({TeamRepository? repository})
    : _repository = repository ?? TeamRepository();

  final TeamRepository _repository;
  String? _loadedUid;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _error;
  String? get error => _error;
  String _statsVisibility = 'team';
  String get statsVisibility => _statsVisibility;
  void initializeStatsVisibility(String visibility) {
    if (['private', 'team', 'public'].contains(visibility)) {
      _statsVisibility = visibility;
      notifyListeners();
    }
  }

  Future<bool> setStatsVisibility(String uid, String visibility) async {
    try {
      await _repository.updateStatsVisibility(uid, visibility);
      _statsVisibility = visibility;
      notifyListeners();
      return true;
    } catch (_) {
      _error = 'Privacy setting could not be saved. Please try again.';
      notifyListeners();
      return false;
    }
  }

  List<PlayerMatchStat> _matches = const [];
  List<PlayerMatchStat> get matches => _matches;

  int get goals => _matches.fold(0, (total, item) => total + item.goals);
  int get assists => _matches.fold(0, (total, item) => total + item.assists);
  int get minutes => _matches.fold(0, (total, item) => total + item.minutes);
  double get averageRating => _matches.isEmpty
      ? 0
      : _matches.fold<double>(0, (total, item) => total + item.rating) /
            _matches.length;
  List<String> get teamNames =>
      _matches.map((item) => item.teamName).toSet().toList();

  Future<void> load(String uid) async {
    if (_loadedUid == uid) return;
    _loadedUid = uid;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _matches = await _repository.getPlayerStats(uid);
    } catch (_) {
      _error =
          'Performance records could not be loaded. Check your connection.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    final uid = _loadedUid;
    _loadedUid = null;
    if (uid != null) await load(uid);
  }
}
