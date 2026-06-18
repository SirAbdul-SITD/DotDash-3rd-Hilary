// lib/screens/game_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../game/game_state.dart';
import '../game/board_painter.dart';
import '../utils/constants.dart';
import '../utils/preferences.dart';
import 'level_select_screen.dart';

class GameScreen extends StatefulWidget {
  final int levelIndex;
  const GameScreen({super.key, required this.levelIndex});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _vc;
  late final Animation<double> _va;
  int _lastPainted = -1;

  @override
  void initState() {
    super.initState();
    _vc = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _va = CurvedAnimation(parent: _vc, curve: Curves.elasticOut);
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<GameState>().loadLevel(widget.levelIndex));
  }

  @override
  void dispose() {
    _vc.dispose();
    super.dispose();
  }

  double get _clueArea {
    final s = context.read<GameState>().level.size;
    return s == 5 ? 0.26 : s == 10 ? 0.30 : 0.34;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Consumer<GameState>(builder: (ctx, st, _) {
        if (!st.initialized) {
          return const Center(child: CircularProgressIndicator(color: kAccent));
        }
        if (st.isComplete && !_vc.isCompleted) {
          _vc.forward();
          if (Preferences.instance.isVibrationEnabled()) {
            HapticFeedback.heavyImpact();
          }
        }
        return Stack(children: [
          SafeArea(
            child: Column(children: [
              _hud(st),
              const SizedBox(height: 4),
              Text('${st.filledCorrect} / ${st.totalFilled} CELLS',
                  style: techno(11, color: kTextDim, letterSpacing: 2)),
              Expanded(child: Center(child: _board(st))),
              _modeToggle(st),
              const SizedBox(height: 10),
              _bottomBar(st),
              const SizedBox(height: 12),
            ]),
          ),
          if (st.isComplete) _victory(st),
        ]);
      }),
    );
  }

  Widget _hud(GameState st) {
    final dc = st.level.difficulty == 'Easy'
        ? kEasyColor
        : st.level.difficulty == 'Medium'
            ? kMediumColor
            : kHardColor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kBorder)),
            child: const Icon(Icons.arrow_back_ios_new_rounded,
                color: kTextDim, size: 16),
          ),
        ),
        const Spacer(),
        Column(children: [
          Text('LEVEL ${st.level.index + 1}',
              style: techno(14, letterSpacing: 3)),
          Text(st.level.difficulty.toUpperCase(),
              style: techno(10, color: dc, letterSpacing: 2)),
        ]),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${st.moves}',
              style: techno(18, color: kAccent, weight: FontWeight.w900)),
          Text('MOVES', style: techno(8, color: kTextDim, letterSpacing: 1.5)),
        ]),
      ]),
    );
  }

  Widget _board(GameState st) {
    final size = MediaQuery.of(context).size;
    final boardSize = (size.width - 24).clamp(0.0, size.height * 0.56);
    final clue = boardSize * _clueArea;
    final gridSize = boardSize - clue;
    final cell = gridSize / st.level.size;

    int? cellAt(Offset p) {
      final gx = p.dx - clue, gy = p.dy - clue;
      if (gx < 0 || gy < 0) return null;
      final c = (gx / cell).floor();
      final r = (gy / cell).floor();
      if (r < 0 || c < 0 || r >= st.level.size || c >= st.level.size) {
        return null;
      }
      return r * st.level.size + c;
    }

    return Container(
      width: boardSize,
      height: boardSize,
      decoration: BoxDecoration(
        color: kSurface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder, width: 1.5),
      ),
      child: GestureDetector(
        onTapUp: (d) {
          final i = cellAt(d.localPosition);
          if (i != null) {
            if (Preferences.instance.isVibrationEnabled()) {
              HapticFeedback.selectionClick();
            }
            st.tapCell(i);
          }
        },
        onPanStart: (d) {
          final i = cellAt(d.localPosition);
          if (i != null) {
            _lastPainted = i;
            st.paintCell(i);
          }
        },
        onPanUpdate: (d) {
          final i = cellAt(d.localPosition);
          if (i != null && i != _lastPainted) {
            _lastPainted = i;
            st.paintCell(i);
          }
        },
        onPanEnd: (_) => _lastPainted = -1,
        child: CustomPaint(
          size: Size(boardSize, boardSize),
          painter: BoardPainter(st, _clueArea),
        ),
      ),
    );
  }

  Widget _modeToggle(GameState st) => GestureDetector(
        onTap: () {
          if (Preferences.instance.isVibrationEnabled()) {
            HapticFeedback.selectionClick();
          }
          st.toggleMode();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: st.fillMode
                ? kCellFill.withOpacity(0.15)
                : kCellX.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: st.fillMode ? kCellFill : kCellX, width: 1.5),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(st.fillMode ? Icons.square_rounded : Icons.close_rounded,
                color: st.fillMode ? kCellFill : kCellX, size: 18),
            const SizedBox(width: 8),
            Text(st.fillMode ? 'FILL MODE' : 'CROSS MODE',
                style: techno(11,
                    color: st.fillMode ? kCellFill : kClueText,
                    letterSpacing: 2)),
          ]),
        ),
      );

  Widget _bottomBar(GameState st) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _actionBtn(Icons.refresh_rounded, 'RESTART', () {
            _vc.reset();
            st.restartLevel();
          }),
          const SizedBox(width: 24),
          _actionBtn(Icons.grid_view_rounded, 'LEVELS', () {
            Navigator.of(context).pushReplacement(MaterialPageRoute(
                builder: (_) => const LevelSelectScreen()));
          }),
        ],
      );

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kBorder),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: kTextDim, size: 16),
            const SizedBox(width: 6),
            Text(label, style: techno(10, color: kTextDim, letterSpacing: 2)),
          ]),
        ),
      );

  Widget _victory(GameState st) => Container(
        color: Colors.black.withOpacity(0.78),
        child: Center(
          child: ScaleTransition(
            scale: _va,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: kAccent.withOpacity(0.5), width: 1.5),
                boxShadow: [
                  BoxShadow(
                      color: kAccent.withOpacity(0.2),
                      blurRadius: 40,
                      spreadRadius: 4)
                ],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: kAccent.withOpacity(0.12),
                    border: Border.all(color: kAccent, width: 2),
                  ),
                  child: const Icon(Icons.image_rounded,
                      color: kAccent, size: 28),
                ),
                const SizedBox(height: 16),
                Text('PICTURE REVEALED',
                    style: techno(15,
                        color: kAccent,
                        weight: FontWeight.w900,
                        letterSpacing: 3)),
                const SizedBox(height: 6),
                Text('${st.moves} MOVES',
                    style: techno(11, color: kTextDim, letterSpacing: 2)),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                      3,
                      (i) => Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              i < st.stars
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: i < st.stars ? kStarOn : kStarOff,
                              size: 36,
                            ),
                          )),
                ),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(
                      child: _vBtn('REPLAY', Icons.refresh_rounded, false, () {
                    _vc.reset();
                    st.restartLevel();
                  })),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _vBtn('NEXT', Icons.arrow_forward_rounded, true,
                          () {
                    _vc.reset();
                    if (st.currentLevelIndex < 149) {
                      st.nextLevel();
                    } else {
                      Navigator.of(context).pushReplacement(MaterialPageRoute(
                          builder: (_) => const LevelSelectScreen()));
                    }
                  })),
                ]),
              ]),
            ),
          ),
        ),
      );

  Widget _vBtn(String label, IconData icon, bool primary, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            gradient: primary
                ? const LinearGradient(
                    colors: [Color(0xFFC94545), Color(0xFFFF6B6B)])
                : null,
            color: primary ? null : kBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: primary ? kAccent.withOpacity(0.5) : kBorder),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(label, style: techno(12, letterSpacing: 2)),
          ]),
        ),
      );
}
