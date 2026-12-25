import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import 'labels.dart';
import 'theme.dart';

/// Paints the Tessera mark: a scanner frame of tiles around a token.
/// [spread] pushes the corners outward; [token] fades the centre in.
void paintMark(
  Canvas canvas,
  Rect box, {
  required Color frame,
  required Color accent,
  double spread = 0,
  double token = 1,
  double tile = 13,
}) {
  final u = box.width / 96;
  final t = tile, step = tile * 15.5 / 13;
  const m = 8.0;
  final paint = Paint()..color = frame;
  for (final (sx, sy) in const [(0, 0), (1, 0), (0, 1), (1, 1)]) {
    final x0 = sx == 0 ? m : 96 - m - t, y0 = sy == 0 ? m : 96 - m - t;
    final dx = sx == 0 ? 1 : -1, dy = sy == 0 ? 1 : -1;
    for (final (ox, oy) in [(0.0, 0.0), (dx * step, 0.0), (0.0, dy * step)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            box.left + (x0 + ox - dx * spread) * u,
            box.top + (y0 + oy - dy * spread) * u,
            t * u,
            t * u,
          ),
          Radius.circular(1.6 * u),
        ),
        paint,
      );
    }
  }
  if (token <= 0) return;
  final s = tokenSide * u * (0.7 + 0.3 * token);
  final body = Path()
    ..fillType = PathFillType.evenOdd
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: box.center, width: s, height: s),
        Radius.circular(2.8 * u),
      ),
    );
  if (box.width < 41) {
    // The grout inside the T blurs at this size, so its tiles are fused.
    final c = box.center;
    body
      ..addRect(Rect.fromLTRB(c.dx - 13 * u, c.dy - 15.5 * u, c.dx + 13 * u, c.dy - 7.5 * u))
      ..addRect(Rect.fromLTRB(c.dx - 4 * u, c.dy - 7.5 * u, c.dx + 4 * u, c.dy + 15.5 * u));
  } else {
    for (final t in sevenTiles) {
      body.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            box.center.dx + t.left * u,
            box.center.dy + t.top * u,
            t.width * u,
            t.height * u,
          ),
          Radius.circular(0.6 * u),
        ),
      );
    }
  }
  canvas.drawPath(body, Paint()..color = accent.withValues(alpha: token.clamp(0, 1)));
}

const tokenSide = 46.0;

/// The T, around the centre of the token. Three tiles across check the place,
/// four down the stem check the device and the person, in [CheckKind] order.
const sevenTiles = [
  Rect.fromLTWH(-13, -15.5, 8, 8),
  Rect.fromLTWH(-4, -15.5, 8, 8),
  Rect.fromLTWH(5, -15.5, 8, 8),
  Rect.fromLTWH(-4, -6.5, 8, 4.75),
  Rect.fromLTWH(-4, -0.75, 8, 4.75),
  Rect.fromLTWH(-4, 5, 8, 4.75),
  Rect.fromLTWH(-4, 10.75, 8, 4.75),
];

/// The logo's token filled in by one attempt: an accepted one is the logo
/// itself, a rejected one shows which tile broke.
class Seal extends StatelessWidget {
  const Seal(this.checks, {super.key, this.size = 40, this.onDark = false, this.settled});
  final List<VerificationCheck> checks;
  final double size;
  final bool onDark;

  /// How far each tile has been laid, 0 to 1. Null means all of them.
  final double Function(CheckKind kind)? settled;

  @override
  Widget build(BuildContext context) => Semantics(
    label: checks.isEmpty
        ? 'Belum ada pemeriksaan'
        : '${checks.where((c) => c.result == CheckResult.pass).length} dari ${checks.length} pemeriksaan lulus',
    child: CustomPaint(
      size: Size.square(size),
      painter: _SealPainter(checks, onDark, [
        for (final k in CheckKind.values) settled?.call(k) ?? 1,
      ]),
    ),
  );
}

class _SealPainter extends CustomPainter {
  const _SealPainter(this.checks, this.onDark, this.laid);
  final List<VerificationCheck> checks;
  final bool onDark;
  final List<double> laid;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / tokenSide;
    // Skipped tiles stay faint: a browser cannot vouch for the device, for one.
    final whole =
        checks.isNotEmpty &&
        laid.every((v) => v >= 1) &&
        checks.every((c) => c.result == CheckResult.pass || c.result == CheckResult.skipped);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(2.8 * u)),
      Paint()..color = whole ? (onDark ? C.lapisLight : C.lapis) : (onDark ? C.inkRaised : C.ink),
    );
    for (final (i, kind) in CheckKind.values.indexed) {
      final result = checks.where((c) => c.kind == kind).firstOrNull?.result;
      final v = laid[i].clamp(0.0, 1.0);
      final t = sevenTiles[i];
      final center = size.center(Offset.zero) + t.center * u;
      void tile(Color color, double scale) => canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: t.width * u * scale, height: t.height * u * scale),
          Radius.circular(0.6 * u),
        ),
        Paint()..color = color,
      );
      final empty = whole
          ? (onDark ? const Color(0xFF6A84EE) : const Color(0xFF4A69D4))
          : C.inkLine;
      tile(empty, 1);
      if (v <= 0 || result == null || result == CheckResult.skipped) continue;
      tile(switch (result) {
        CheckResult.fail => C.failOnInk,
        CheckResult.review => C.warnOnInk,
        _ => whole ? (onDark ? C.ink : Colors.white) : C.onInk,
      }, 0.5 + 0.5 * v);
    }
  }

  @override
  bool shouldRepaint(_SealPainter old) =>
      old.checks != checks || old.onDark != onDark || !listEquals(old.laid, laid);
}

class TesseraMark extends StatelessWidget {
  const TesseraMark({super.key, this.size = 32, this.onDark = false});
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _MarkPainter(onDark: onDark)),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter({required this.onDark});
  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) => paintMark(
    canvas,
    Offset.zero & size,
    frame: onDark ? C.onInk : C.ink,
    accent: onDark ? C.lapisLight : C.lapis,
  );

  @override
  bool shouldRepaint(_MarkPainter old) => old.onDark != onDark;
}

class Lockup extends StatelessWidget {
  const Lockup({super.key, this.size = 30, this.onDark = false});
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Tessera',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TesseraMark(size: size, onDark: onDark),
        SizedBox(width: size * 0.32),
        Text(
          'Tessera',
          style: T.title.copyWith(
            fontSize: size * 0.72,
            letterSpacing: -size * 0.02,
            color: onDark ? Colors.white : C.ink,
          ),
        ),
      ],
    ),
  );
}

/// Faint tile field with a stepped lower edge that flows into the page.
class TileBandPainter extends CustomPainter {
  const TileBandPainter({this.cell = 22, this.steps = true});
  final double cell;
  final bool steps;

  @override
  void paint(Canvas canvas, Size size) {
    final columns = (size.width / cell).ceil();
    final floor = steps ? size.height - cell * 2 : size.height;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, floor), Paint()..color = C.ink);
    final field = Paint();
    for (var x = 0; x < columns; x++) {
      if (steps) {
        // Hash-based heights keep the edge irregular but identical every frame.
        final drop = const [2, 1, 1, 2, 0, 1, 2, 1, 0, 1, 1, 2, 2, 0][(x * 5 + x ~/ 7) % 14];
        for (var i = 0; i < drop; i++) {
          canvas.drawRect(
            // The first course overlaps the field so no seam shows.
            i == 0
                ? Rect.fromLTWH(x * cell - 0.5, floor - 1, cell + 1, cell + 1)
                : Rect.fromLTWH(x * cell + 1, floor + cell + 2, cell - 2, cell - 2),
            Paint()..color = i == 0 ? C.ink : const Color(0xFF22344F),
          );
        }
      }
      for (var y = 0; y * cell < floor; y++) {
        final h = (x * 73856093 ^ y * 19349663) & 0xFF;
        if (h > 46) continue;
        field.color = Color.fromRGBO(125, 151, 255, 0.025 + h / 46 * 0.045);
        canvas.drawRect(Rect.fromLTWH(x * cell + 1, y * cell + 1, cell - 2, cell - 2), field);
      }
    }
  }

  @override
  bool shouldRepaint(TileBandPainter old) => old.cell != cell || old.steps != steps;
}

/// One employee today. Shape as well as colour carries the state.
class StateTile extends StatelessWidget {
  const StateTile(
    this.state, {
    super.key,
    this.size = 24,
    this.onDark = true,
    this.delay = Duration.zero,
  });
  final TodayState state;
  final double size;
  final bool onDark;

  /// Wait before the tile is laid, so a field of them arrives as one wave.
  final Duration delay;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(state),
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context)
          ? 1
          : delay == Duration.zero
          ? 0.4
          : 0,
      end: 1,
    ),
    duration: delay + const Duration(milliseconds: 240),
    curve: Interval(
      delay.inMilliseconds / (delay.inMilliseconds + 240),
      1,
      curve: Curves.easeOutCubic,
    ),
    builder: (context, v, _) =>
        CustomPaint(size: Size.square(size), painter: _StatePainter(state, onDark, v)),
  );
}

class _StatePainter extends CustomPainter {
  const _StatePainter(this.state, this.onDark, this.grow);
  final TodayState state;
  final bool onDark;
  final double grow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final box = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: s * grow,
      height: s * grow,
    );
    final r = Radius.circular(s * 0.1);
    void fill(Color c) => canvas.drawRRect(RRect.fromRectAndRadius(box, r), Paint()..color = c);
    void line(Color c, [double w = 1.5]) => canvas.drawRRect(
      RRect.fromRectAndRadius(box.deflate(w / 2), r),
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = w,
    );
    final warn = onDark ? C.warnOnInk : const Color(0xFFC98A1B);
    final fail = onDark ? C.failOnInk : C.fail;
    switch (state) {
      case TodayState.present:
        fill(onDark ? C.lapisLight : C.lapis);
      case TodayState.late:
        // A missing corner: arrived, but the tile is not whole.
        final p = Path()
          ..moveTo(box.left, box.top)
          ..lineTo(box.right - s * 0.42, box.top)
          ..lineTo(box.right, box.top + s * 0.42)
          ..lineTo(box.right, box.bottom)
          ..lineTo(box.left, box.bottom)
          ..close();
        canvas.drawPath(p, Paint()..color = warn);
      case TodayState.review:
        line(warn, 2);
        canvas.drawRect(
          Rect.fromCenter(center: box.center, width: s * 0.34, height: s * 0.34),
          Paint()..color = warn,
        );
      case TodayState.rejected:
        line(fail, 2);
        final p = Paint()
          ..color = fail
          ..strokeWidth = 2;
        final i = box.deflate(s * 0.3);
        canvas.drawLine(i.topLeft, i.bottomRight, p);
        canvas.drawLine(i.topRight, i.bottomLeft, p);
      case TodayState.waiting:
        line(onDark ? const Color(0xFF6B7C98) : const Color(0xFF8E99AB));
      case TodayState.upcoming:
        fill(onDark ? const Color(0xFF22324A) : const Color(0xFFE4E8EE));
      case TodayState.onLeave:
        fill(onDark ? const Color(0xFF22324A) : const Color(0xFFE4E8EE));
        canvas.drawRect(
          Rect.fromLTWH(box.left + s * 0.22, box.center.dy - 1, s * 0.56, 2),
          Paint()..color = onDark ? C.onInkMuted : C.muted,
        );
    }
  }

  @override
  bool shouldRepaint(_StatePainter old) =>
      old.state != state || old.grow != grow || old.onDark != onDark;
}

TodayState tileFor(DayStatus s) => switch (s) {
  DayStatus.present => TodayState.present,
  DayStatus.late => TodayState.late,
  DayStatus.onLeave => TodayState.onLeave,
  DayStatus.absent => TodayState.rejected,
  DayStatus.holiday => TodayState.upcoming,
};

/// Recent working days as a strip of tiles, oldest on the left.
class DayStrip extends StatelessWidget {
  const DayStrip(this.days, {super.key, this.size = 12, this.gap = 3});
  final List<WorkDay> days;
  final double size;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final summary = DayStatus.values
        .map((s) => (s, days.where((d) => d.outcome.status == s).length))
        .where((e) => e.$2 > 0)
        .map((e) => '${e.$1.label} ${e.$2}')
        .join(', ');
    return Semantics(
      label: summary,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final d in days.reversed)
            Padding(
              padding: EdgeInsets.only(right: gap),
              child: Tooltip(
                message: '${shortDate(d.date)}: ${d.outcome.status.label}',
                excludeFromSemantics: true,
                child: StateTile(tileFor(d.outcome.status), size: size, onDark: false),
              ),
            ),
        ],
      ),
    );
  }
}

/// Springy settle used when the scanner frame locks on a face.
double lockCurve(double t) => t >= 1 ? 1 : 1 - math.exp(-6 * t) * math.cos(9 * t);
