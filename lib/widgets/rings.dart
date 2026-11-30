import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/protocol.dart';

/// The game as the letter draws it: concentric circles, "like a forcefield",
/// from the rules on the outside to what you win in the middle. A written
/// piece is drawn in ink, an empty one in pencil; the stake stays outside.
class ForcefieldRings extends StatelessWidget {
  const ForcefieldRings(this.game, {super.key, this.size = 300});
  final Game game;
  final double size;

  static const order = [Piece.rules, Piece.quests, Piece.boss, Piece.mission, Piece.vision];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final band = size / 2 / (order.length + 0.6);
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: context.motion(MotionTokens.circle),
        builder: (context, progress, _) => SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RingsPainter(
                    progress: progress,
                    band: band,
                    filled: [for (final p in order) game.text(p).trim().isNotEmpty],
                    ink: c.ink,
                    pencil: c.pencil,
                  ),
                ),
              ),
              for (var i = 0; i < order.length; i++)
                Positioned(
                  left: 0,
                  right: 0,
                  top: i == order.length - 1 ? size / 2 - 12 : band * i + band * 0.3,
                  child: Text(
                    order[i].word,
                    textAlign: TextAlign.center,
                    style: context.type.tag.copyWith(color: game.text(order[i]).trim().isNotEmpty ? c.ink : c.pencil),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.progress, required this.band, required this.filled, required this.ink, required this.pencil});
  final double progress;
  final double band;
  final List<bool> filled;
  final Color ink;
  final Color pencil;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < filled.length; i++) {
      // handCirclePath overshoots its box a little (it is a hand circle), so
      // each ring is drawn in a box inset to leave room for it.
      final inset = band * i + 9;
      final s = Size(size.width - inset * 2, size.height - inset * 2 + 10);
      if (s.width <= 0) continue;
      canvas.save();
      canvas.translate(inset, inset - 5);
      canvas.drawPath(
        handCirclePath(s, progress, 11 + i * 3),
        Paint()
          ..color = filled[i] ? ink : pencil
          ..style = PaintingStyle.stroke
          ..strokeWidth = filled[i] ? StrokeTokens.circle : StrokeTokens.hairline
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.progress != progress || old.filled.toString() != filled.toString() || old.ink != ink;
}
