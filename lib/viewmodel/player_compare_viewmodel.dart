import 'package:flutter/material.dart';
import '../model/player_model.dart';

class PlayerCompareViewModel extends ChangeNotifier {
  final List<PlayerModel> _players = List.from(PlayerModel.samplePlayers);

  PlayerModel? _player1;
  PlayerModel? _player2;

  PlayerCompareViewModel() {
    if (_players.length >= 2) {
      _player1 = _players[0];
      _player2 = _players[1];
    }
  }

  List<PlayerModel> get players => List.unmodifiable(_players);
  PlayerModel? get player1 => _player1;
  PlayerModel? get player2 => _player2;

  void selectPlayer1(PlayerModel player) {
    _player1 = player;
    notifyListeners();
  }

  void selectPlayer2(PlayerModel player) {
    _player2 = player;
    notifyListeners();
  }

  void swapPlayers() {
    final temp = _player1;
    _player1 = _player2;
    _player2 = temp;
    notifyListeners();
  }

  void addPlayer(PlayerModel newPlayer) {
    _players.add(newPlayer);
    notifyListeners();
  }
}
