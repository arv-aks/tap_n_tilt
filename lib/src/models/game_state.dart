import 'package:flutter/foundation.dart';

enum GameStatus { menu, playing, paused, gameOver }

class GameState extends ChangeNotifier {
  int _score = 0;
  int _bestScore = 0;
  int _lives = 3;
  GameStatus _status = GameStatus.menu;
  double _speed = 1.0;

  int get score => _score;
  int get bestScore => _bestScore;
  int get lives => _lives;
  GameStatus get status => _status;
  double get speed => _speed;

  void incrementScore() {
    _score++;
    // Increase speed every 5 points
    if (_score % 5 == 0) {
      _speed = (_speed + 0.15).clamp(1.0, 3.0);
    }
    notifyListeners();
  }

  void loseLife() {
    _lives--;
    if (_lives <= 0) {
      _status = GameStatus.gameOver;
      if (_score > _bestScore) {
        _bestScore = _score;
      }
    }
    notifyListeners();
  }

  void startGame() {
    _score = 0;
    _lives = 3;
    _speed = 1.0;
    _status = GameStatus.playing;
    notifyListeners();
  }

  void pauseGame() {
    _status = GameStatus.paused;
    notifyListeners();
  }

  void resumeGame() {
    _status = GameStatus.playing;
    notifyListeners();
  }

  void returnToMenu() {
    _status = GameStatus.menu;
    notifyListeners();
  }
}

