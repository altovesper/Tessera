import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import '../labels.dart';
import '../platform/lens.dart';
import '../scope.dart';
import '../theme.dart';
import '../tiles.dart';
import 'portrait.dart';
import 'scenario.dart';

/// Runs one face check-in and pops with the record. With [live] the picture
/// comes from the visitor's camera; the face scores stay those of the scenario
/// until the on-device models are in place.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key, required this.scenario, this.live = false});
  final Scenario scenario;
  final bool live;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 6000);

  /// Fraction of the run at which each planned check is settled.
  static const _settled = {
    CheckKind.gpsAccuracy: 0.05,
    CheckKind.mockLocation: 0.09,
    CheckKind.geofence: 0.14,
    CheckKind.deviceIntegrity: 0.18,
    CheckKind.livenessActive: 0.74,
    CheckKind.livenessPassive: 0.86,
    CheckKind.faceMatch: 0.97,
  };

  late final _run = AnimationController(vsync: this, duration: _length);
  late var _live = widget.live;
  late final Scenario _scenario = widget.live ? Scenario.own : widget.scenario;
  Lens? _lens;
  Timer? _frames;
  ui.Image? _picture;
  String? _blocked;

  late final AttemptInput _input;
  late final Verdict _verdict;
  late final double _end;
  var _done = false;

  @override
  void initState() {
    super.initState();
    final store = StoreScope.read(context);
    final e = store.employee(demoEmployeeCode);
    _input = _scenario.input(store);
    _verdict = evaluate(
      input: _input,
      site: store.site(e.siteId).site,
      policy: store.policy.copyWith(requireFace: store.faceRequired(e.division)),
    );
    final failed = _verdict.checks.where((c) => c.result == CheckResult.fail).firstOrNull;
    _end = failed == null ? 1 : _settled[failed.kind]! + 0.03;
    if (_live) {
      _openLens();
    } else {
      _start();
    }
  }

  void _start() => _run.animateTo(_end, duration: _length * _end).whenComplete(_finish);

  Future<void> _openLens() async {
    setState(() => _blocked = null);
    final lens = _lens = Lens();
    try {
      await lens.open();
      if (!mounted) return;
      _frames = Timer.periodic(const Duration(milliseconds: 66), (_) => _grab(lens));
      await Future<void>.delayed(const Duration(milliseconds: 1400));
      if (mounted) _start();
    } on LensException catch (e) {
      if (mounted) setState(() => _blocked = e.message);
    }
  }

  void _grab(Lens lens) {
    final pixels = lens.grab(LensPainter.cols, LensPainter.rows);
    if (pixels == null) return;
    ui.decodeImageFromPixels(pixels, LensPainter.cols, LensPainter.rows, ui.PixelFormat.rgba8888, (
      image,
    ) {
      if (!mounted) return image.dispose();
      setState(() {
        _picture?.dispose();
        _picture = image;
      });
    });
  }

  void _simulate() {
    _lens?.close();
    setState(() {
      _live = false;
      _blocked = null;
    });
    _start();
  }

  Future<void> _finish() async {
    if (!mounted || _done) return;
    _done = true;
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    final record = StoreScope.read(
      context,
    ).submit(demoEmployeeCode, _input, device: _live ? 'Browser, kamera' : 'Browser demo');
    Navigator.of(context).pop(record);
  }

  @override
  void dispose() {
    _frames?.cancel();
    _lens?.close();
    _picture?.dispose();
    _run.dispose();
    super.dispose();
  }

  // A bump that rises, holds and falls between two moments of the run.
  static double _pulse(double t, double from, double to) {
    if (t <= from || t >= to) return 0;
    final p = (t - from) / (to - from);
    return math.min(1, math.min(p, 1 - p) * 4);
  }

  String _prompt(double t) {
    if (_run.value >= _end && _verdict.decision == Decision.rejected) return _verdict.headline;
    if (_blocked != null) return 'Kamera belum menyala';
    if (_live && t == 0) {
      return _picture == null ? 'Izinkan kamera di browser' : 'Kameramu menyala';
    }
    if (t < 0.18) return 'Memeriksa lokasi';
    if (t < 0.24) return 'Posisikan wajah di dalam bingkai';
    if (t < 0.46) return LivenessChallenge.blink.prompt;
    if (t < 0.74) return LivenessChallenge.turnLeft.prompt;
    if (t < 0.97) return 'Tahan sebentar';
    return 'Selesai';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.ink,
      body: AnimatedBuilder(
        animation: _run,
        builder: (context, _) {
          final t = _run.value;
          final over = t >= _end;
          final rejected = over && _verdict.decision == Decision.rejected;
          final review = over && _verdict.decision == Decision.needsReview;
          final still = MediaQuery.disableAnimationsOf(context);
          final lock = still ? 1.0 : lockCurve(((t - 0.16) / 0.14).clamp(0, 1));
          final accent = rejected
              ? C.failOnInk
              : review
              ? C.warnOnInk
              : C.lapisLight;
          return Stack(
            fit: StackFit.expand,
            children: [
              const RepaintBoundary(child: CustomPaint(painter: RoomPainter())),
              if (_live)
                RepaintBoundary(child: CustomPaint(painter: LensPainter(_picture)))
              else
                RepaintBoundary(
                  child: CustomPaint(
                    painter: PortraitPainter(
                      subject: _scenario.subject,
                      blink: math.max(_pulse(t, 0.30, 0.36), _pulse(t, 0.39, 0.44)),
                      turn: -_pulse(t, 0.50, 0.70),
                    ),
                  ),
                ),
              if (_scenario == Scenario.unsure) const ColoredBox(color: Color(0x8A060B14)),
              CustomPaint(
                painter: _FramePainter(
                  lock: lock,
                  color: over ? accent : Color.lerp(C.onInk, C.lapisLight, lock.clamp(0, 1))!,
                ),
              ),
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Batal absen',
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(LucideIcons.x, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: const Color(0xB30F1B2D),
                              minimumSize: const Size.square(44),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            color: const Color(0xB30F1B2D),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            child: Text(
                              _live ? 'Kameramu' : 'Kamera simulasi',
                              style: T.small.copyWith(color: C.onInk),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      color: C.ink,
                      padding: EdgeInsets.fromLTRB(
                        24,
                        20,
                        24,
                        24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Seal(
                                _verdict.checks,
                                size: 96,
                                onDark: true,
                                settled: (k) {
                                  final at = _settled[k];
                                  if (at == null || t <= 0) return 0;
                                  return still
                                      ? (t >= at ? 1 : 0)
                                      : ((t - at) / 0.04).clamp(0, 1).toDouble();
                                },
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _prompt(t),
                                    style: T.display.copyWith(
                                      fontSize: 23,
                                      letterSpacing: -0.3,
                                      color: rejected ? accent : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _blocked ??
                                (_live
                                    ? 'Gambarmu diperkecil jadi ubin, tidak dikirim dan tidak disimpan. '
                                          'Penilaian wajahnya masih simulasi.'
                                    : 'Gambar kamera hanya ada di memori perangkat dan tidak disimpan.'),
                            style: T.small.copyWith(color: C.onInkMuted),
                          ),
                          if (_blocked != null) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: C.lapisLight,
                                      foregroundColor: C.ink,
                                    ),
                                    onPressed: _openLens,
                                    child: const Text('Coba lagi'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextButton(
                                    style: TextButton.styleFrom(foregroundColor: C.onInk),
                                    onPressed: _simulate,
                                    child: const Text('Pakai simulasi'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The logo's scanner frame, closing in on the face.
class _FramePainter extends CustomPainter {
  const _FramePainter({required this.lock, required this.color});
  final double lock;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = math.min(size.width * 1.02, size.height * 0.56);
    paintMark(
      canvas,
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height * PortraitPainter.eyeLine),
        width: w,
        height: w,
      ),
      frame: color,
      accent: color,
      spread: 7 * (1 - lock),
      token: 0,
      tile: 8,
    );
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.lock != lock || old.color != color;
}
