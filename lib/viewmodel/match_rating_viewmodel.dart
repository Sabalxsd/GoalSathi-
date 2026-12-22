import 'package:flutter/material.dart';
import '../model/match_rating_model.dart';

class MatchRatingViewModel extends ChangeNotifier {
  final List<MatchRatingModel> _matches = List.from(MatchRatingModel.sampleMatches);
  String _resultFilter = 'All'; // 'All', 'WIN', 'DRAW', 'LOSS'

  List<MatchRatingModel> get matches => List.unmodifiable(_matches);
  String get resultFilter => _resultFilter;

  List<MatchRatingModel> get filteredMatches {
    if (_resultFilter == 'All') return _matches;
    return _matches.where((m) => m.result == _resultFilter).toList();
  }

  void setResultFilter(String filter) {
    _resultFilter = filter;
    notifyListeners();
  }

  double get seasonAverageRating {
    if (_matches.isEmpty) return 0.0;
    final total = _matches.fold<double>(0.0, (sum, m) => sum + m.teamAverageRating);
    return total / _matches.length;
  }

  int get winsCount => _matches.where((m) => m.result == 'WIN').length;
  int get drawsCount => _matches.where((m) => m.result == 'DRAW').length;
  int get lossesCount => _matches.where((m) => m.result == 'LOSS').length;

  MatchRatingModel? get highestRatedMatch {
    if (_matches.isEmpty) return null;
    return _matches.reduce((curr, next) =>
        curr.teamAverageRating > next.teamAverageRating ? curr : next);
  }

  void addMatch(MatchRatingModel match) {
    _matches.insert(0, match);
    notifyListeners();
  }
}
