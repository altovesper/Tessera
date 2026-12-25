import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import 'labels.dart';
import 'theme.dart';

/// How long a check-in takes to cross from the phone to the console.
const flightTime = Duration(milliseconds: 1050);

/// How long the landing spot stays marked, flight included.
const flightAndMark = Duration(milliseconds: 6400);

/// Marks the demo employee's tile in the console mosaic. Only the side by side
/// demo provides one; elsewhere the mosaic has no landing spot.
class DemoSpot extends InheritedWidget {
  const DemoSpot({super.key, required this.spot, required super.child});
  final GlobalKey spot;

  static GlobalKey? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoSpot>()?.spot;

  @override
  bool updateShouldNotify(DemoSpot old) => old.spot != spot;
}

Color resultOnInk(Decision? decision) => switch (decision) {
  Decision.rejected => C.failOnInk,
  Decision.needsReview => C.warnOnInk,
  _ => C.lapisLight,
};

double _noise(int i, int j) {
  final v = math.sin(i * 127.1 + j * 311.7) * 43758.5453;
  return v - v.floorToDouble();
}

/// Corners cut in steps of one tile, in place of a radius.
class StepClipper extends CustomClipper<Path> {
  const StepClipper([this.cell = 9]);
  final double cell;

  static Path path(Rect r, double c) {
    final p = Path()..moveTo(r.left + 2 * c, r.top);
    void corner(double sx, double sy, {required bool down}) {
      // Walks two steps around one corner, clockwise.
      for (var i = 0; i < 2; i++) {
        if (down) {
          p
            ..relativeLineTo(0, sy * c)
            ..relativeLineTo(sx * c, 0);
        } else {
          p
            ..relativeLineTo(sx * c, 0)
            ..relativeLineTo(0, sy * c);
        }
      }
    }

    p.lineTo(r.right - 2 * c, r.top);
    corner(1, 1, down: true);
    p.lineTo(r.right, r.bottom - 2 * c);
    corner(-1, 1, down: false);
    p.lineTo(r.left + 2 * c, r.bottom);
    corner(-1, -1, down: true);
    p.lineTo(r.left, r.top + 2 * c);
    corner(1, -1, down: false);
    return p..close();
  }

  @override
  Path getClip(Size size) => path(Offset.zero & size, cell);

  @override
  bool shouldReclip(StepClipper old) => old.cell != cell;
}

/// Loose tiles around the console, thickest on the side that faces the phone.
class RimPainter extends CustomPainter {
  const RimPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const c = 9.0;
    final columns = (size.width / c).floor(), rows = (size.height / c).floor();
    final p = Paint();
    void tile(double x, double y, double n) {
      p.color = n > 0.8
          ? C.lapisLight
          : n > 0.55
          ? C.onInk
          : const Color(0xFF3A4D6D);
      canvas.drawRect(Rect.fromLTWH(x + 0.5, y + 0.5, c - 1, c - 1), p);
    }

    for (var j = -1; j <= rows; j++) {
      // Two passages open wider, where the check-ins come in.
      final gate =
          math.exp(-math.pow((j / rows - 0.2) * 7, 2)) +
          math.exp(-math.pow((j / rows - 0.8) * 9, 2));
      for (var d = 1; d <= 3; d++) {
        if (_noise(j, d) < (0.1 + 0.5 * gate) / d) tile(-d * c, j * c, _noise(d + 9, j));
      }
    }
    for (var i = 2; i < columns; i++) {
      if (_noise(i, 77) < 0.1) tile(i * c, size.height, _noise(i, 5));
      if (_noise(i, 41) < 0.07) tile(i * c, -c, _noise(i, 6));
    }
  }

  @override
  bool shouldRepaint(RimPainter old) => false;
}

/// The twelve frame tiles of the logo, set around the phone. They take the
/// colour of the last result.
class FramePainter extends CustomPainter {
  const FramePainter(this.color);
  final Color color;

  /// How far the tiles stand out from behind the phone.
  static const reach = 15.0;

  @override
  void paint(Canvas canvas, Size size) {
    const t = 58.0, step = t + 10;
    final box = (Offset.zero & size).inflate(reach);
    final p = Paint()..color = color;
    for (final (dx, dy) in const [(1, 1), (-1, 1), (1, -1), (-1, -1)]) {
      for (final (ox, oy) in const [(0, 0), (1, 0), (0, 1)]) {
        final x = dx > 0 ? box.left + ox * step : box.right - t - ox * step;
        final y = dy > 0 ? box.top + oy * step : box.bottom - t - oy * step;
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x, y, t, t), const Radius.circular(7)),
          p,
        );
      }
    }
  }

  @override
  bool shouldRepaint(FramePainter old) => old.color != color;
}

/// Carries one check-in across the page: tiles leave the phone, lay Dewi's
/// tile in the mosaic, and the spot stays marked for a few seconds.
class FlightPainter extends CustomPainter {
  FlightPainter({
    required this.progress,
    required this.record,
    required this.from,
    required this.to,
    required this.still,
  }) : super(repaint: progress);
  final Animation<double> progress;
  final AttemptRecord? record;

  /// Read while painting, so a scrolled console keeps the mark on its tile.
  final Rect? Function() from;
  final (Rect, bool)? Function() to;

  /// Reduced motion: no flight, only the mark.
  final bool still;

  static const _count = 46;

  @override
  void paint(Canvas canvas, Size size) {
    final r = record;
    if (r == null || !progress.isAnimating) return;
    final a = from(), b = to();
    if (a == null || b == null) return;
    final (target, exact) = b;
    final s = progress.value * flightAndMark.inMilliseconds / 1000;
    final flight = flightTime.inMilliseconds / 1000;
    final color = resultOnInk(r.verdict.decision);
    final p = Paint();
    if (!still && s < flight + 0.35) {
      for (var i = 0; i < _count; i++) {
        final n = _noise(i, 3), m = _noise(i, 8);
        final t = ((s - n * 0.4) / (flight - 0.4)).clamp(0.0, 1.0);
        if (t <= 0 || t >= 1) continue;
        final e = Curves.easeInOutCubic.transform(t);
        final start = Offset(a.right - 6 - m * 26, a.top + a.height * (0.12 + 0.5 * _noise(i, 5)));
        final end = target.center;
        // Each tile bows upward on its own arc and is pulled onto the grid.
        final lift = math.sin(e * math.pi) * (20 + 90 * m);
        final at = Offset.lerp(start, end, e)! - Offset(0, lift);
        final side = 8 + 7 * m;
        p.color = i % 5 == 0 ? C.onInk : color;
        canvas.drawRect(Rect.fromCenter(center: at, width: side, height: side), p);
      }
    }
    if (!exact) return;
    final shown = still ? s : s - flight;
    if (shown <= 0) return;
    final left = flightAndMark.inMilliseconds / 1000 - s;
    final alpha = (math.min(shown / 0.2, left / 0.4)).clamp(0.0, 1.0);
    final ring = target.inflate(
      still ? 4 : 4 + 14 * math.pow(1 - math.min(1, shown / 0.35), 2).toDouble(),
    );
    canvas.drawRect(
      ring,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final text = TextPainter(
      text: TextSpan(
        text: 'Dewi, ${r.verdict.decision.label.toLowerCase()}',
        style: T.strong.copyWith(color: C.ink.withValues(alpha: alpha)),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = text.width + 20, h = text.height + 10;
    // The label sits beside the site's name, on a line drawn from the tile.
    final x = math.min(target.left + 88, size.width - w - 8);
    final label = Rect.fromLTWH(x, target.top - h - 5, w, h);
    p.color = Colors.white.withValues(alpha: alpha);
    canvas.drawRect(Rect.fromLTRB(target.left - 5, target.top - 5, x, target.top - 3), p);
    canvas.drawRect(label, p..color = color.withValues(alpha: alpha));
    text
      ..paint(canvas, label.topLeft + const Offset(10, 5))
      ..dispose();
  }

  @override
  bool shouldRepaint(FlightPainter old) => old.record != record || old.still != still;
}
