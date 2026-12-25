import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import '../scope.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

class VerificationBody extends StatefulWidget {
  const VerificationBody({super.key});

  @override
  State<VerificationBody> createState() => _VerificationBodyState();
}

class _VerificationBodyState extends State<VerificationBody> {
  double? _draft;

  /// Scores this far below the threshold go to a person.
  static const _band = 0.063;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final threshold = _draft ?? store.policy.faceMatchThreshold;
    final next = store.policy.copyWith(
      faceMatchThreshold: threshold,
      faceReviewFloor: math.max(0, threshold - _band),
    );
    final impact = store.previewPolicy(next);
    final scores = store.recentFaceScores;
    return SplitView(
      main: Panel(
        title: 'Ambang kecocokan wajah',
        note: '${count(scores.length)} pencocokan sejak Senin lalu, satu ubin per percobaan',
        trailing: Text(
          score(threshold),
          style: T.display.copyWith(
            fontFamily: 'IBM Plex Mono',
            fontWeight: FontWeight.w500,
            fontSize: 30,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 300,
              child: Semantics(
                label: 'Sebaran skor kecocokan dari 0 sampai 0,8 dengan ambang ${score(threshold)}',
                child: CustomPaint(painter: _ScorePainter(scores, threshold, next.faceReviewFloor)),
              ),
            ),
            SliderTheme(
              data: const SliderThemeData(
                padding: EdgeInsets.symmetric(vertical: 8),
                trackHeight: 3,
              ),
              child: Slider(
                value: threshold,
                max: _ScorePainter.maxScore,
                divisions: 160,
                semanticFormatterCallback: score,
                onChanged: (v) => setState(() => _draft = v.clamp(0.2, 0.7)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 74,
              child: Text(
                impact.changed == 0
                    ? _draft == null
                          ? 'Geser untuk melihat apa yang berubah sebelum disimpan. Skor sedikit di bawah ambang tidak langsung ditolak, tetapi ditinjau supervisor.'
                          : 'Dengan ambang ${score(threshold)}, tidak ada keputusan minggu lalu yang berubah.'
                    : 'Dengan ambang ${score(threshold)}, ${impact.changed} keputusan minggu lalu berubah: '
                          '${[if (impact.newlyAccepted > 0) '${impact.newlyAccepted} menjadi diterima', if (impact.newlyReview > 0) '${impact.newlyReview} perlu tinjau', if (impact.newlyRejected > 0) '${impact.newlyRejected} ditolak'].join(', ')}.',
                style: T.body.copyWith(fontSize: 16),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton(
                  onPressed: _draft == null ? null : () => setState(() => _draft = null),
                  child: const Text('Batalkan'),
                ),
                FilledButton(
                  onPressed: _draft == null
                      ? null
                      : () {
                          store.savePolicy(next, actor: consoleUser);
                          setState(() => _draft = null);
                          toast(
                            context,
                            'Ambang ${score(threshold)} berlaku untuk absen berikutnya.',
                          );
                        },
                  child: const Text('Simpan ambang'),
                ),
              ],
            ),
          ],
        ),
      ),
      side: Panel(
        title: 'Wajib absen dengan wajah',
        note: 'Divisi lain boleh memakai tombol',
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          children: [
            for (final d in divisions)
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                activeTrackColor: C.lapis,
                inactiveTrackColor: C.sheet,
                inactiveThumbColor: C.muted,
                trackOutlineColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? C.lapis : C.muted,
                ),
                title: Text(d, style: T.strong),
                subtitle: Text(
                  '${store.employees.where((e) => e.division == d).length} pegawai',
                  style: T.small,
                ),
                value: store.faceRequired(d),
                onChanged: (v) => store.setFaceRequired(d, v, actor: consoleUser),
              ),
          ],
        ),
      ),
    );
  }
}

/// A dot plot of scores in tiles; the threshold and review band move over it.
class _ScorePainter extends CustomPainter {
  const _ScorePainter(this.scores, this.threshold, this.floor);
  final List<double> scores;
  final double threshold;
  final double floor;

  static const maxScore = 0.8;
  static const _bins = 64;

  @override
  void paint(Canvas canvas, Size size) {
    const axis = 24.0;
    final h = size.height - axis;
    final bins = List.filled(_bins, 0);
    for (final s in scores) {
      bins[(s / maxScore * _bins).floor().clamp(0, _bins - 1)]++;
    }
    final w = size.width / _bins;
    final cellH = math.min(w, h / (bins.reduce(math.max) + 1));
    double x(double s) => s / maxScore * size.width;
    canvas.drawRect(
      Rect.fromLTRB(x(floor), 0, x(threshold), h),
      Paint()..color = const Color(0x1FC98A1B),
    );
    for (var i = 0; i < _bins; i++) {
      final mid = (i + 0.5) / _bins * maxScore;
      final p = Paint()
        ..color = mid >= threshold
            ? C.lapis
            : mid >= floor
            ? const Color(0xFFC98A1B)
            : C.fail;
      for (var j = 0; j < bins[i]; j++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(i * w + 0.75, h - (j + 1) * cellH + 0.75, w - 1.5, cellH - 1.5),
            const Radius.circular(1.5),
          ),
          p,
        );
      }
    }
    canvas.drawLine(Offset(0, h), Offset(size.width, h), Paint()..color = C.rule);
    canvas.drawLine(
      Offset(x(threshold), 0),
      Offset(x(threshold), h),
      Paint()
        ..color = C.ink
        ..strokeWidth = 2,
    );
    void label(String s, double at, {double y = 0, Color color = C.muted, bool left = false}) {
      final t = TextPainter(
        text: TextSpan(
          text: s,
          style: T.small.copyWith(color: color),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dx = (left ? at - t.width - 8 : at).clamp(0.0, size.width - t.width);
      t.paint(canvas, Offset(dx, y));
    }

    for (final v in const [0.0, 0.2, 0.4, 0.6]) {
      label(score(v), x(v), y: h + 5);
    }
    label('Lebih mirip', size.width, y: h + 5);
    label('Diterima', x(threshold) + 8, color: C.lapis);
    label('Tinjau', x(threshold), color: C.warn, left: true);
  }

  @override
  bool shouldRepaint(_ScorePainter old) =>
      old.threshold != threshold || old.floor != floor || old.scores.length != scores.length;
}
