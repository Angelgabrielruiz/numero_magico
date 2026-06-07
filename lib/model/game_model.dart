import 'package:flutter/material.dart';

enum GuessResult { none, tooLow, tooHigh, close, correct, lost }

class GameModel {
  final int secret;
  final int attempts;
  final GuessResult result;
  final bool won;
  final bool lost;

  const GameModel({
    required this.secret,
    required this.attempts,
    required this.result,
    required this.won,
    required this.lost,
  });

  bool get gameOver => won || lost;

  String get feedbackMessage {
    switch (result) {
      case GuessResult.none:
        return 'Adivina un número del 1 al 50';
      case GuessResult.tooLow:
        return 'Te falta, sube más';
      case GuessResult.tooHigh:
        return 'Te pasaste, baja un poco';
      case GuessResult.close:
        return 'Cerca... ¡casi lo tienes!';
      case GuessResult.correct:
        return '¡Correcto! Lo lograste en $attempts intentos';
      case GuessResult.lost:
        return 'Sin intentos. El número era $secret';
    }
  }

  Color get feedbackColor {
    switch (result) {
      case GuessResult.none:
        return Colors.white70;
      case GuessResult.tooLow:
        return const Color(0xFF64B5F6);
      case GuessResult.tooHigh:
        return const Color(0xFFEF9A9A);
      case GuessResult.close:
        return const Color(0xFFFFD54F);
      case GuessResult.correct:
        return const Color(0xFFA5D6A7);
      case GuessResult.lost:
        return const Color(0xFFEF9A9A);
    }
  }
}
