// lib/game/game_state.dart
import 'package:flutter/material.dart';
import 'nonogram_level.dart';
import '../utils/preferences.dart';
import '../utils/audio_manager.dart';

enum CellMark { empty, filled, crossed }

class GameState extends ChangeNotifier {
  late NonogramLevel level;
  late List<CellMark> marks;
  int moves = 0;
  bool isComplete = false;
  int stars = 0;
  int mistakes = 0;
  int currentLevelIndex = 0;
  bool initialized = false;
  bool fillMode = true; // true = fill, false = cross-out

  void loadLevel(int index) {
    currentLevelIndex = index;
    level = LevelGenerator.generate(index);
    marks = List.filled(level.size * level.size, CellMark.empty);
    moves = 0;
    isComplete = false;
    stars = 0;
    mistakes = 0;
    initialized = true;
    fillMode = true;
    notifyListeners();
  }

  void toggleMode() {
    fillMode = !fillMode;
    notifyListeners();
  }

  void tapCell(int i) {
    if (isComplete) return;
    final want = fillMode ? CellMark.filled : CellMark.crossed;
    marks[i] = marks[i] == want ? CellMark.empty : want;
    moves++;
    AudioManager.instance.playMark();
    _check();
    notifyListeners();
  }

  /// row r, with line drag we set all dragged cells to current mode
  void paintCell(int i) {
    if (isComplete) return;
    final want = fillMode ? CellMark.filled : CellMark.crossed;
    if (marks[i] == want) return;
    marks[i] = want;
    AudioManager.instance.playMark();
    _check();
    notifyListeners();
  }

  bool rowSolved(int r) {
    for (int c = 0; c < level.size; c++) {
      final idx = r * level.size + c;
      final filled = marks[idx] == CellMark.filled;
      if (filled != level.solution[idx]) return false;
    }
    return true;
  }

  bool colSolved(int c) {
    for (int r = 0; r < level.size; r++) {
      final idx = r * level.size + c;
      final filled = marks[idx] == CellMark.filled;
      if (filled != level.solution[idx]) return false;
    }
    return true;
  }

  void _check() {
    for (int i = 0; i < marks.length; i++) {
      final filled = marks[i] == CellMark.filled;
      if (filled != level.solution[i]) return;
    }
    isComplete = true;
    stars = _calcStars();
    AudioManager.instance.playComplete();
    Preferences.instance.saveLevelResult(currentLevelIndex, stars);
  }

  int get filledCorrect {
    int n = 0;
    for (int i = 0; i < marks.length; i++) {
      if (level.solution[i] && marks[i] == CellMark.filled) n++;
    }
    return n;
  }

  int get totalFilled => level.solution.where((x) => x).length;

  int _calcStars() {
    // par based on minimal moves = total cells that need a mark.
    final par = level.size * level.size;
    if (moves <= par * 1.1) return 3;
    if (moves <= par * 1.6) return 2;
    return 1;
  }

  void restartLevel() => loadLevel(currentLevelIndex);

  void nextLevel() {
    if (currentLevelIndex < 149) loadLevel(currentLevelIndex + 1);
  }
}
