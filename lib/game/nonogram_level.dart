// lib/game/nonogram_level.dart
import 'dart:math';

/// Picross / Nonogram. A hidden binary picture is generated, then row and
/// column run-length clues are derived from it. Because the clues come
/// directly from a real picture, the puzzle is always solvable; we don't
/// require uniqueness (forgiving: any grid matching the target wins).
class NonogramLevel {
  final int index;
  final int size;
  final String difficulty;
  final List<bool> solution;        // size*size filled cells
  final List<List<int>> rowClues;
  final List<List<int>> colClues;

  NonogramLevel({
    required this.index,
    required this.size,
    required this.difficulty,
    required this.solution,
    required this.rowClues,
    required this.colClues,
  });
}

class LevelGenerator {
  static NonogramLevel generate(int levelIndex) {
    int size;
    String difficulty;
    double fill;
    if (levelIndex < 50) {
      size = 5;
      difficulty = 'Easy';
      fill = 0.55;
    } else if (levelIndex < 100) {
      size = 10;
      difficulty = 'Medium';
      fill = 0.52;
    } else {
      size = 15;
      difficulty = 'Hard';
      fill = 0.50;
    }

    final rng = Random(levelIndex * 9311 + levelIndex * 37 + 7);
    List<bool> sol;
    int guard = 0;
    do {
      sol = _genPicture(size, fill, rng);
      guard++;
    } while (!_hasContent(sol) && guard < 10);

    final rowClues = <List<int>>[];
    final colClues = <List<int>>[];
    for (int r = 0; r < size; r++) {
      rowClues.add(_runs([for (int c = 0; c < size; c++) sol[r * size + c]]));
    }
    for (int c = 0; c < size; c++) {
      colClues.add(_runs([for (int r = 0; r < size; r++) sol[r * size + c]]));
    }

    return NonogramLevel(
      index: levelIndex,
      size: size,
      difficulty: difficulty,
      solution: sol,
      rowClues: rowClues,
      colClues: colClues,
    );
  }

  /// Generate a vaguely-pleasing picture: random blobs + horizontal symmetry
  /// (gives it a recognizable, less-noisy feel).
  static List<bool> _genPicture(int s, double fill, Random rng) {
    final g = List<bool>.filled(s * s, false);
    // seed a few blobs
    final blobs = 2 + rng.nextInt(3);
    for (int b = 0; b < blobs; b++) {
      final cr = rng.nextInt(s), cc = rng.nextInt(s);
      final rad = 1 + rng.nextInt(s ~/ 3 + 1);
      for (int r = 0; r < s; r++) {
        for (int c = 0; c < s; c++) {
          final d = (r - cr).abs() + (c - cc).abs();
          if (d <= rad && rng.nextDouble() < fill + 0.2) {
            g[r * s + c] = true;
          }
        }
      }
    }
    // mirror left->right for symmetry on ~half the levels
    if (rng.nextBool()) {
      for (int r = 0; r < s; r++) {
        for (int c = 0; c < s ~/ 2; c++) {
          g[r * s + (s - 1 - c)] = g[r * s + c];
        }
      }
    }
    // ensure no fully-empty rows are TOO common: lightly sprinkle
    for (int i = 0; i < s * s; i++) {
      if (!g[i] && rng.nextDouble() < 0.06) g[i] = true;
    }
    return g;
  }

  static bool _hasContent(List<bool> g) {
    final filled = g.where((x) => x).length;
    return filled > g.length * 0.25 && filled < g.length * 0.80;
  }

  static List<int> _runs(List<bool> line) {
    final out = <int>[];
    int run = 0;
    for (final v in line) {
      if (v) {
        run++;
      } else if (run > 0) {
        out.add(run);
        run = 0;
      }
    }
    if (run > 0) out.add(run);
    return out.isEmpty ? [0] : out;
  }
}
