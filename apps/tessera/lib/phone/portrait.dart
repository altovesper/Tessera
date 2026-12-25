import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Who or what stands in front of the simulated camera.
enum Subject { dewi, photo, stranger }

/// A synthetic face laid in tiles. No photograph of anyone is used, and the
/// coarse grid says what the product does: it keeps numbers, not pictures.
class PortraitPainter extends CustomPainter {
  const PortraitPainter({required this.subject, this.turn = 0, this.blink = 0});
  final Subject subject;

  /// -1 looks to the viewer's left, 1 to the right.
  final double turn;
  final double blink;

  static const cols = 46;

  /// Height of the face centre, as a fraction of the view.
  static const eyeLine = 0.43;

  static bool _ellipse(double x, double y, double cx, double cy, double rx, double ry) {
    final dx = (x - cx) / rx, dy = (y - cy) / ry;
    return dx * dx + dy * dy <= 1;
  }

  Color? _cell(double x, double y) {
    // Normalized space with the face centred on (0, 0).
    final fx = turn * 0.13;
    if (_ellipse(x, y, fx * 0.4, 0, 0.42, 0.57)) return _face(x, y, fx);
    if (subject == Subject.stranger) {
      if (_ellipse(x, y, 0, -0.26, 0.48, 0.48) && y < 0.05) {
        return x > 0.2 ? const Color(0xFF3B302E) : const Color(0xFF54453F);
      }
      for (final side in const [-1, 1]) {
        if (_ellipse(x, y, side * 0.44, 0.04, 0.07, 0.13)) return const Color(0xFF7E533A);
      }
      if (x.abs() < 0.2 && y > 0.4 && y < 0.8) return const Color(0xFF7E533A);
      if (_ellipse(x, y, 0, 1.62, 1.1, 0.95)) {
        return x.abs() < 0.03 || (x.abs() - 0.2).abs() < 0.03
            ? const Color(0xFF5F6F8C)
            : const Color(0xFF7D8DA9);
      }
      return null;
    }
    // Headscarf: the hood, then the drape across the shoulders.
    final hood = _ellipse(x, y, 0, -0.05, 0.6, 0.76);
    final drape = y > 0.3 && _ellipse(x, y, 0.04, 0.55, 0.66, 0.6);
    if (hood || drape) {
      final fold =
          _ellipse(x, y, fx * 0.4, 0.02, 0.48, 0.65) ||
          (drape && (((x + y * 0.9) * 7).floor() % 3 == 0)) ||
          (!drape && x > 0.47);
      return fold ? const Color(0xFFBCC8E0) : const Color(0xFFE6EBF5);
    }
    if (_ellipse(x, y, 0, 1.68, 1.12, 0.98)) {
      return x > 0.5 ? const Color(0xFF1D3FA8) : const Color(0xFF2B55D4);
    }
    return null;
  }

  Color _face(double x, double y, double fx) {
    final stranger = subject == Subject.stranger;
    final skin = stranger ? const Color(0xFFA47252) : const Color(0xFFDDAA85);
    final shade = stranger ? const Color(0xFF875B40) : const Color(0xFFC68F6B);
    final light = stranger ? const Color(0xFFB9886A) : const Color(0xFFE9BF9F);
    final brow = stranger ? const Color(0xFF3B2B26) : const Color(0xFF7A5442);
    for (final side in const [-1, 1]) {
      final ex = fx * 1.5 + side * 0.185;
      if ((x - ex).abs() < 0.1 && (y + 0.2 - (x - ex).abs() * 0.25).abs() < 0.024) return brow;
      if ((x - ex).abs() < 0.085 && (y + 0.07).abs() < 0.05) {
        // A closed eye is one dark row of lashes.
        if (blink > 0.5) return y > -0.06 ? brow : skin;
        return (x - ex - fx * 0.25).abs() < 0.043
            ? const Color(0xFF2A1F1E)
            : const Color(0xFFFAF7F3);
      }
    }
    final nx = fx * 1.8;
    if ((x - nx - 0.035).abs() < 0.022 && y > -0.02 && y < 0.15) return shade;
    if ((x - nx).abs() < 0.065 && (y - 0.15).abs() < 0.022) return shade;
    final mx = (x - fx * 1.4).abs();
    if (mx < 0.125 && (y - 0.32 + mx * mx * 2).abs() < 0.026) {
      return stranger ? const Color(0xFF7D4238) : const Color(0xFFB65C58);
    }
    if (stranger && y > 0.4 && mx < 0.2) return const Color(0xFF6B4A3A);
    if (x > 0.27 + fx * 0.5 || y > 0.47) return shade;
    if (_ellipse(x, y, -0.2 + fx, 0.13, 0.1, 0.07)) return light;
    return skin;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (subject == Subject.photo) {
      // The same face, but on a phone held in front of the lens.
      final phone = Rect.fromCenter(
        center: size.center(Offset(0, size.height * 0.02)),
        width: size.width * 0.74,
        height: size.height * 0.86,
      );
      canvas.save();
      canvas.translate(phone.center.dx, phone.center.dy);
      canvas.rotate(-0.07);
      canvas.translate(-phone.center.dx, -phone.center.dy);
      canvas.drawRRect(
        RRect.fromRectAndRadius(phone.inflate(9), const Radius.circular(24)),
        Paint()..color = const Color(0xFF05080E),
      );
      canvas.clipRRect(RRect.fromRectAndRadius(phone, const Radius.circular(16)));
      canvas.drawRect(phone, Paint()..color = const Color(0xFF8E9BB0));
      canvas.translate(phone.left, phone.top);
      _lay(canvas, phone.size, dim: true);
      final scan = Paint()..color = const Color(0x24FFFFFF);
      for (var y = 0.0; y < phone.height; y += 7) {
        canvas.drawRect(Rect.fromLTWH(0, y, phone.width, 2), scan);
      }
      canvas.drawPath(
        Path()
          ..moveTo(phone.width * 0.55, 0)
          ..lineTo(phone.width * 0.8, 0)
          ..lineTo(phone.width * 0.35, phone.height)
          ..lineTo(phone.width * 0.1, phone.height)
          ..close(),
        Paint()..color = const Color(0x2EFFFFFF),
      );
      canvas.restore();
      return;
    }
    _lay(canvas, size);
  }

  void _lay(Canvas canvas, Size size, {bool dim = false}) {
    final cell = size.width / cols;
    final rows = (size.height / cell).ceil();
    final scale = math.min(size.width / 1.75, size.height / 2.9);
    final center = Offset(size.width / 2, size.height * eyeLine);
    final paint = Paint();
    for (var j = 0; j < rows; j++) {
      for (var i = 0; i < cols; i++) {
        final c = _cell(
          ((i + 0.5) * cell - center.dx) / scale,
          ((j + 0.5) * cell - center.dy) / scale,
        );
        if (c == null) continue;
        final jitter = ((i * 31 + j * 17) % 7 - 3) / 90;
        var color = jitter >= 0
            ? Color.lerp(c, Colors.white, jitter)!
            : Color.lerp(c, Colors.black, -jitter * 1.6)!;
        if (dim) color = Color.lerp(color, const Color(0xFF9FB4D8), 0.28)!;
        paint.color = color;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(i * cell + 0.5, j * cell + 0.5, cell - 1, cell - 1),
            const Radius.circular(1.2),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(PortraitPainter old) =>
      old.subject != subject || old.turn != turn || old.blink != blink;
}

/// Backdrop of the simulated camera: a dim warehouse wall in large tiles.
class RoomPainter extends CustomPainter {
  const RoomPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF17243A));
    const cell = 38.0;
    final p = Paint();
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = 0; x * cell < size.width; x++) {
        final h = (x * 92821 ^ y * 68917) & 31;
        p.color = Color.lerp(const Color(0xFF1A2942), C.inkLine, h / 31 * 0.4)!;
        canvas.drawRect(Rect.fromLTWH(x * cell + 1, y * cell + 1, cell - 2, cell - 2), p);
      }
    }
  }

  @override
  bool shouldRepaint(RoomPainter old) => false;
}

/// The visitor's own camera, laid in the same coarse tiles as the sample face.
class LensPainter extends CustomPainter {
  const LensPainter(this.picture);
  final ui.Image? picture;

  static const cols = 60;
  static const rows = 130;

  @override
  void paint(Canvas canvas, Size size) {
    final image = picture;
    if (image == null) return;
    // Square tiles that cover the view, with the face kept near the eye line.
    final cell = math.max(size.width / cols, size.height / rows);
    final origin = Offset((size.width - cols * cell) / 2, 0);
    canvas
      ..clipRect(Offset.zero & size)
      ..drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        origin & Size(cols * cell, rows * cell),
        Paint()..filterQuality = FilterQuality.none,
      );
    final gap = Paint()
      ..color = const Color(0x66101C2E)
      ..strokeWidth = 1;
    for (var i = 0; i <= cols; i++) {
      final x = origin.dx + i * cell;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gap);
    }
    for (var j = 0; j * cell <= size.height; j++) {
      canvas.drawLine(Offset(0, j * cell), Offset(size.width, j * cell), gap);
    }
  }

  @override
  bool shouldRepaint(LensPainter old) => old.picture != picture;
}
