import 'dart:math';
import 'package:flutter/material.dart';
import '../model/game_model.dart';

class GameProvider extends ChangeNotifier {
  static const int _max = 50;
  static const int _closeRange = 5;
  static const int _maxAttempts = 5;

  GameModel _state = GameModel(
    secret: Random().nextInt(_max) + 1,
    attempts: 0,
    result: GuessResult.none,
    won: false,
    lost: false,
  );

  GameModel get state => _state;

  void guess(int number) {
    if (_state.gameOver) return;

    final diff = (number - _state.secret).abs();
    final newAttempts = _state.attempts + 1;

    GuessResult result;
    if (diff == 0) {
      result = GuessResult.correct;
    } else if (diff <= _closeRange) {
      result = GuessResult.close;
    } else if (number < _state.secret) {
      result = GuessResult.tooLow;
    } else {
      result = GuessResult.tooHigh;
    }

    final noMoreAttempts = newAttempts >= _maxAttempts && result != GuessResult.correct;
    if (noMoreAttempts) result = GuessResult.lost;

    _state = GameModel(
      secret: _state.secret,
      attempts: newAttempts,
      result: result,
      won: result == GuessResult.correct,
      lost: result == GuessResult.lost,
    );

    notifyListeners();
  }

  void reset() {
    _state = GameModel(
      secret: Random().nextInt(_max) + 1,
      attempts: 0,
      result: GuessResult.none,
      won: false,
      lost: false,
    );
    notifyListeners();
  }
}
