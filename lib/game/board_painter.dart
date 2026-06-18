// lib/game/board_painter.dart
import 'package:flutter/material.dart';
import 'game_state.dart';
import '../utils/constants.dart';

class BoardPainter extends CustomPainter {
  final GameState st;
  final double clueArea; // fraction of board reserved for clues (top+left)
  BoardPainter(this.st, this.clueArea);

  @override
  void paint(Canvas canvas, Size size) {
    final s = st.level.size;
    final clue = size.width * clueArea;
    final gridSize = size.width - clue;
    final cell = gridSize / s;

    // clue backgrounds
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, clue),
        Paint()..color = kSurface.withOpacity(0.5));
    canvas.drawRect(Rect.fromLTWH(0, 0, clue, size.height),
        Paint()..color = kSurface.withOpacity(0.5));

    // cells
    for (int r = 0; r < s; r++) {
      for (int c = 0; c < s; c++) {
        final i = r * s + c;
        final x = clue + c * cell, y = clue + r * cell;
        final rect = Rect.fromLTWH(x + 1, y + 1, cell - 2, cell - 2);
        final m = st.marks[i];
        canvas.drawRect(
            rect,
            Paint()
              ..color = m == CellMark.filled ? kCellFill : kCellEmpty);
        if (m == CellMark.crossed) {
          final p = Paint()
            ..color = kCellX
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round;
          final pad = cell * 0.28;
          canvas.drawLine(Offset(x + pad, y + pad),
              Offset(x + cell - pad, y + cell - pad), p);
          canvas.drawLine(Offset(x + cell - pad, y + pad),
              Offset(x + pad, y + cell - pad), p);
        }
      }
    }

    // grid lines (thicker every 5)
    for (int i = 0; i <= s; i++) {
      final thick = i % 5 == 0;
      final p = Paint()
        ..color = thick ? kThickLine : kBorder.withOpacity(0.6)
        ..strokeWidth = thick ? 2 : 1;
      canvas.drawLine(Offset(clue + i * cell, clue),
          Offset(clue + i * cell, size.height), p);
      canvas.drawLine(Offset(clue, clue + i * cell),
          Offset(size.width, clue + i * cell), p);
    }

    // clues
    final fontSize = (clue / (s == 5 ? 3 : s == 10 ? 4 : 5)).clamp(8.0, 18.0);
    for (int r = 0; r < s; r++) {
      final clues = st.level.rowClues[r];
      final done = st.rowSolved(r);
      final text = clues.where((x) => x > 0).join(' ');
      _text(canvas, text.isEmpty ? '0' : text,
          Offset(clue - 4, clue + r * cell + cell / 2),
          fontSize, done, right: true);
    }
    for (int c = 0; c < s; c++) {
      final clues = st.level.colClues[c];
      final done = st.colSolved(c);
      final text = clues.where((x) => x > 0).map((x) => '$x').join('\n');
      _textVert(canvas, text.isEmpty ? '0' : text,
          Offset(clue + c * cell + cell / 2, clue - 4),
          fontSize, done);
    }
  }

  void _text(Canvas canvas, String s, Offset anchor, double fs, bool done,
      {bool right = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              color: done ? kClueDone : kClueText,
              fontSize: fs,
              fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
    )..layout();
    final dx = right ? anchor.dx - tp.width : anchor.dx;
    tp.paint(canvas, Offset(dx, anchor.dy - tp.height / 2));
  }

  void _textVert(Canvas canvas, String s, Offset anchor, double fs, bool done) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              color: done ? kClueDone : kClueText,
              fontSize: fs,
              height: 1.05,
              fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(
        canvas, Offset(anchor.dx - tp.width / 2, anchor.dy - tp.height));
  }

  @override
  bool shouldRepaint(BoardPainter old) => true;
}
