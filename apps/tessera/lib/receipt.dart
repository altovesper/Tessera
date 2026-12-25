import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import 'labels.dart';
import 'theme.dart';
import 'tiles.dart';

/// The verification receipt: one tile per check, laid into a single column.
class Receipt extends StatefulWidget {
  const Receipt({
    super.key,
    required this.record,
    required this.employee,
    required this.site,
    this.animate = false,
  });
  final AttemptRecord record;
  final Employee employee;
  final WorkSite site;
  final bool animate;

  @override
  State<Receipt> createState() => _ReceiptState();
}

class _ReceiptState extends State<Receipt> with SingleTickerProviderStateMixin {
  late final _lay = AnimationController(vsync: this, duration: const Duration(milliseconds: 620));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || MediaQuery.disableAnimationsOf(context)) {
      _lay.value = 1;
    } else if (_lay.isDismissed) {
      _lay.forward();
    }
  }

  @override
  void dispose() {
    _lay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final v = r.verdict;
    final at = widget.site.localTime(r.at);
    final passed = v.checks.where((c) => c.result == CheckResult.pass).length;
    return Container(
      decoration: BoxDecoration(
        color: C.sheet,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: C.rule),
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (v.decision != Decision.accepted)
                      Text(v.decision.label, style: T.strong.copyWith(color: v.decision.color)),
                    Text(
                      v.headline,
                      style: T.title.copyWith(
                        fontSize: 21,
                        color: v.decision == Decision.accepted ? C.pass : C.text,
                      ),
                    ),
                    if (v.nextStep != null) ...[
                      const SizedBox(height: 6),
                      Text(v.nextStep!, style: T.body.copyWith(color: C.muted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              AnimatedBuilder(
                animation: _lay,
                builder: (context, _) => Seal(
                  v.checks,
                  size: 84,
                  settled: (k) => ((_lay.value * 620 - k.index * 40) / 240).clamp(0, 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                hm(at),
                style: T.display.copyWith(
                  fontFamily: 'IBM Plex Mono',
                  fontWeight: FontWeight.w500,
                  letterSpacing: -1.5,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '${widget.site.zone}, ${dayDate(at)}\nAbsen ${r.input.direction == Direction.checkIn ? 'masuk' : 'pulang'}, ${widget.employee.name}',
                    style: T.small,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _lay,
            builder: (context, _) => Column(
              children: [
                for (final (i, c) in v.checks.indexed)
                  _CheckRow(c, progress: ((_lay.value * 620 - i * 40) / 240).clamp(0, 1)),
              ],
            ),
          ),
          const Divider(height: 24),
          _pair('Keyakinan', v.confidence.label),
          _pair('Pemeriksaan lulus', '$passed dari ${v.checks.length}'),
          _pair('Perangkat', r.device),
          _pair('Nomor', r.id),
        ],
      ),
    );
  }

  Widget _pair(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Expanded(child: Text(k, style: T.small)),
        Text(v, style: T.mono),
      ],
    ),
  );
}

class _CheckRow extends StatelessWidget {
  const _CheckRow(this.check, {required this.progress});
  final VerificationCheck check;
  final double progress;

  static (String, String)? _reading(VerificationCheck c) {
    if (c.result == CheckResult.skipped || c.score == null) return null;
    final s = c.score!, t = c.threshold!;
    return switch (c.kind) {
      CheckKind.gpsAccuracy => (meters(s), 'maks. ${meters(t)}'),
      CheckKind.geofence => (meters(s), s <= 0 ? 'dari tepi' : 'di luar'),
      CheckKind.livenessActive => ('${s.round()}/${t.round()}', 'gerakan'),
      _ => (score(s), 'min. ${score(t)}'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final skipped = check.result == CheckResult.skipped;
    final color = switch (check.result) {
      CheckResult.pass => C.lapis,
      CheckResult.fail => C.fail,
      CheckResult.review => C.warn,
      CheckResult.skipped => const Color(0xFFB9C1CE),
    };
    final solid = check.result == CheckResult.pass;
    final reading = _reading(check);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tiles stretch to their row so the column reads as one laid strip.
          SizedBox(
            width: 34,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Transform.scale(
                scale: 0.6 + 0.4 * Curves.easeOutCubic.transform(progress),
                child: Opacity(
                  opacity: progress,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: solid ? color : (skipped ? C.porcelain : C.sheet),
                      borderRadius: BorderRadius.circular(3),
                      border: solid || skipped ? null : Border.all(color: color, width: 2),
                    ),
                    child: Icon(
                      check.result.icon,
                      size: 17,
                      color: solid ? Colors.white : (skipped ? C.muted : color),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          check.kind.label,
                          style: T.strong.copyWith(
                            color: skipped
                                ? C.muted
                                : solid
                                ? C.text
                                : color,
                          ),
                        ),
                      ),
                      if (reading != null) ...[
                        Text(
                          reading.$1,
                          style: T.mono.copyWith(fontWeight: FontWeight.w500, fontSize: 14),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 74,
                          child: Text(reading.$2, style: T.small.copyWith(fontSize: 13)),
                        ),
                      ],
                    ],
                  ),
                  // A pass with a reading needs no sentence; the numbers say it.
                  if (!solid || reading == null)
                    Text(
                      skipped && check.explanation.startsWith('Tidak diperiksa')
                          ? 'Tidak diperiksa'
                          : check.explanation,
                      style: T.small,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
