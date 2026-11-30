// Draws Evolve's app icon with the design system's own strokes, and writes
// the master PNGs (tool/icon/). Run: flutter test tool/icon_test.dart, then
// python3 tool/make_icons.py to fan them out to every platform.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:base_core/base_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// [bg] null draws on transparent (Android adaptive foreground); [scale]
/// shrinks the drawing into the adaptive safe zone.
void paintIcon(Canvas canvas, double size, {Color? bg, Color ink = const Color(0xFF1A1A1A), double scale = 1}) {
  if (bg != null) canvas.drawRect(Rect.fromLTWH(0, 0, size, size), Paint()..color = bg);
  canvas.save();
  canvas.translate(size / 2, size / 2);
  canvas.scale(scale);
  canvas.translate(-size / 2, -size / 2);
  final u = size / 1024;
  final stroke = Paint()
    ..color = ink
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  // Three hand-drawn rings, below centre: the game's forcefield.
  final cx = 512 * u, cy = 610 * u;
  for (final (i, r) in [(0, 300.0), (1, 205.0), (2, 110.0)]) {
    final s = Size(r * 2 * u - 18 * u, r * 2 * u - 8 * u);
    canvas.save();
    canvas.translate(cx - s.width / 2, cy - s.height / 2);
    canvas.drawPath(handCirclePath(s, 1, 21 + i * 5), stroke..strokeWidth = 30 * u);
    canvas.restore();
  }
  // Where you start: a dot in the middle.
  canvas.drawCircle(Offset(cx, cy), 30 * u, Paint()..color = ink);
  // An arrow rising from it, out through the rings.
  final tip = Offset(cx + 4 * u, cy - 470 * u);
  final arrow = Path()
    ..moveTo(cx, cy - 10 * u)
    ..cubicTo(cx + 12 * u, cy - 140 * u, cx - 12 * u, cy - 300 * u, tip.dx, tip.dy);
  canvas.drawPath(arrow, stroke..strokeWidth = 36 * u);
  final head = Path()
    ..moveTo(tip.dx - 78 * u, tip.dy + 84 * u)
    ..quadraticBezierTo(tip.dx - 36 * u, tip.dy + 36 * u, tip.dx, tip.dy)
    ..quadraticBezierTo(tip.dx + 40 * u, tip.dy + 40 * u, tip.dx + 82 * u, tip.dy + 80 * u);
  canvas.drawPath(head, stroke..strokeWidth = 36 * u);
  // A small spark where it breaks out.
  final spark = doodlePath(Doodle.spark);
  canvas.save();
  canvas.translate(cx + 170 * u, cy - 450 * u);
  canvas.rotate(math.pi / 14);
  canvas.scale(6.0 * u);
  canvas.translate(-12, -12);
  canvas.drawPath(spark, Paint()..color = ink);
  canvas.restore();
  canvas.restore();
}

Future<void> write(String path, double size, void Function(Canvas) draw) async {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec));
  final img = await rec.endRecording().toImage(size.toInt(), size.toInt());
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  test('evolve icon', () async {
    final sage = MarkerTint.sage.light;
    await write('tool/icon/icon-1024.png', 1024, (c) => paintIcon(c, 1024, bg: sage));
    // Android adaptive: 108dp canvas, the art inside the 72dp safe zone (66%).
    await write('tool/icon/foreground-432.png', 432, (c) => paintIcon(c, 432, scale: 0.62));
    await write('tool/icon/maskable-512.png', 512, (c) => paintIcon(c, 512, bg: sage, scale: 0.78));
  });
}
