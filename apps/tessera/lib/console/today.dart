import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import '../labels.dart';
import '../scope.dart';
import '../theme.dart';
import '../tiles.dart';
import '../widgets.dart';
import 'shell.dart';

/// Today's header: the whole workforce as a mosaic that fills as people arrive.
class TodayBand extends StatelessWidget {
  const TodayBand({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final now = store.now;
    final attempts = store.todayAttempts;
    final states = {for (final e in store.employees) e: store.stateOf(e, attempts)};
    int n(TodayState s) => states.values.where((v) => v == s).length;
    final arrived = n(TodayState.present) + n(TodayState.late) + n(TodayState.review);
    final expected = states.length - n(TodayState.onLeave) - n(TodayState.upcoming);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      '${greeting(now)}, ${consoleUser.split(' ').first}.',
                      style: T.display.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$arrived dari $expected orang yang bertugas pagi ini sudah absen. '
                    '${n(TodayState.waiting) + n(TodayState.rejected)} belum tercatat masuk.',
                    style: T.body.copyWith(color: C.onInk, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Text(
              '${dayDate(now)}\n${hms(now)} WIB',
              textAlign: TextAlign.right,
              style: T.small.copyWith(color: C.onInk),
            ),
          ],
        ),
        const SizedBox(height: 24),
        LayoutBuilder(
          builder: (context, box) {
            // 23 columns and three gaps when all four sites sit on one line.
            final tile = ((box.maxWidth - 102) / 23 - 4).floorToDouble().clamp(23.0, 46.0);
            return Wrap(
              spacing: 34,
              runSpacing: 20,
              children: [
                for (final ws in store.sites)
                  _SiteMosaic(
                    site: ws,
                    tile: tile,
                    people: [
                      for (final MapEntry(key: e, value: s) in states.entries)
                        if (e.siteId == ws.id) (e, s),
                    ],
                    attempts: attempts,
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            for (final s in const [
              TodayState.present,
              TodayState.late,
              TodayState.review,
              TodayState.rejected,
              TodayState.waiting,
              TodayState.onLeave,
              TodayState.upcoming,
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StateTile(s, size: 13),
                  const SizedBox(width: 7),
                  Text('${s.label} ${n(s)}', style: T.small.copyWith(color: C.onInk)),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _SiteMosaic extends StatelessWidget {
  const _SiteMosaic({
    required this.site,
    required this.tile,
    required this.people,
    required this.attempts,
  });
  final WorkSite site;
  final double tile;
  final List<(Employee, TodayState)> people;
  final List<AttemptRecord> attempts;

  @override
  Widget build(BuildContext context) {
    const rows = 3;
    final cols = (people.length / rows).ceil();
    final counted = people
        .where((p) => const {TodayState.present, TodayState.late, TodayState.review}.contains(p.$2))
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(site.shortName, style: T.strong.copyWith(color: Colors.white)),
        Text('$counted dari ${people.length}', style: T.small.copyWith(color: C.onInkMuted)),
        const SizedBox(height: 9),
        SizedBox(
          width: (cols * (tile + 4)).clamp(tile, double.infinity),
          child: Wrap(
            children: [
              for (final (e, s) in people)
                Tooltip(
                  message: '${e.name}\n${s.label}',
                  excludeFromSemantics: true,
                  child: Semantics(
                    button: true,
                    label: '${e.name}, ${s.label}',
                    child: InkWell(
                      hoverColor: const Color(0x337D97FF),
                      focusColor: const Color(0x667D97FF),
                      onTap: () {
                        final last = attempts.where((a) => a.employeeCode == e.code).firstOrNull;
                        last == null
                            ? toast(context, '${e.name}: ${s.label.toLowerCase()}.')
                            : showReceipt(context, last);
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 0, 4, 4),
                        child: StateTile(s, size: tile),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class TodayBody extends StatelessWidget {
  const TodayBody({super.key, required this.onNavigate});
  final ValueChanged<Section> onNavigate;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final attempts = store.todayAttempts;
    final attention = <(Employee, TodayState, AttemptRecord?)>[
      for (final e in store.employees)
        if (store.stateOf(e, attempts) case final s
            when s == TodayState.rejected || s == TodayState.review || s == TodayState.late)
          (e, s, attempts.where((a) => a.employeeCode == e.code).firstOrNull),
    ]..sort((a, b) => a.$2.index.compareTo(b.$2.index));
    return SplitView(
      main: Panel(
        title: 'Absen terbaru',
        note: 'Klik satu baris untuk membuka tanda terimanya',
        padding: EdgeInsets.zero,
        child: PagedRows(
          items: attempts,
          empty: 'Belum ada absen hari ini.',
          row: (context, a) {
            final e = store.employee(a.employeeCode);
            final ws = store.site(a.siteId);
            return RowButton(
              onTap: () => showReceipt(context, a),
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  children: [
                    SizedBox(
                      width: 82,
                      child: Text(hms(ws.localTime(a.at)), style: T.mono.copyWith(fontSize: 14)),
                    ),
                    Expanded(flex: 3, child: TwoLine(e.name, '${ws.shortName}, ${e.division}')),
                    if (box.maxWidth > 620)
                      Expanded(
                        flex: 3,
                        child: Text(
                          a.verdict.headline,
                          style: T.small,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    const SizedBox(width: 12),
                    if (box.maxWidth > 480) ...[
                      CheckStrip(a.verdict.checks),
                      const SizedBox(width: 16),
                    ],
                    SizedBox(
                      width: 92,
                      child: Text(
                        a.verdict.decision.label,
                        textAlign: TextAlign.right,
                        style: T.strong.copyWith(color: a.verdict.decision.color),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      side: Panel(
        title: 'Perlu perhatian',
        note: 'Ditolak, perlu tinjau, dan terlambat',
        trailing: IconButton(
          tooltip: 'Buka koreksi',
          onPressed: () => onNavigate(Section.corrections),
          icon: const Icon(LucideIcons.clipboardPen, size: 19),
        ),
        padding: EdgeInsets.zero,
        child: PagedRows(
          items: attention,
          empty: 'Semua yang sudah absen tercatat tepat waktu.',
          row: (context, item) {
            final (e, s, a) = item;
            return RowButton(
              onTap: a == null ? null : () => showReceipt(context, a),
              child: Row(
                children: [
                  StateTile(s, size: 22, onDark: false),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TwoLine(
                      e.name,
                      s == TodayState.late
                          ? 'Masuk ${hm(store.site(e.siteId).localTime(a!.at))}, sif ${minuteOfDay(e.shift.startMinute)}'
                          : a!.verdict.headline,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    s == TodayState.late ? '${store.lateMinutes(e, a.at)} menit' : s.label,
                    style: T.strong.copyWith(color: s.color),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Seven small tiles summarizing one receipt.
class CheckStrip extends StatelessWidget {
  const CheckStrip(this.checks, {super.key});
  final List<VerificationCheck> checks;

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '${checks.where((c) => c.result == CheckResult.pass).length} dari ${checks.length} pemeriksaan lulus',
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in checks)
          Container(
            width: 11,
            height: 11,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: switch (c.result) {
                CheckResult.pass => C.lapis,
                CheckResult.fail => C.fail,
                CheckResult.review => const Color(0xFFC98A1B),
                CheckResult.skipped => const Color(0xFFDDE1E8),
              },
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
      ],
    ),
  );
}
