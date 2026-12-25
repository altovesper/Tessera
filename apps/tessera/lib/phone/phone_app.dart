import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import '../labels.dart';
import '../platform/front_page.dart';
import '../platform/lens.dart';
import '../receipt.dart';
import '../scope.dart';
import '../theme.dart';
import '../tiles.dart';
import '../widgets.dart';
import 'portrait.dart';
import 'scan.dart';
import 'scenario.dart';

/// The employee app. It owns its navigator, so it runs full screen on a phone
/// and inside the frame of the desktop demo without knowing which.
class PhoneApp extends StatefulWidget {
  const PhoneApp({super.key});

  @override
  State<PhoneApp> createState() => _PhoneAppState();
}

class _PhoneAppState extends State<PhoneApp> {
  final _nav = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => NavigatorPopHandler(
    onPopWithResult: (_) => _nav.currentState?.maybePop(),
    child: Navigator(
      key: _nav,
      onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => const _Tabs()),
    ),
  );
}

class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  var _tab = 0;
  var _scenario = Scenario.own;

  static const _items = [
    (LucideIcons.house, 'Beranda'),
    (LucideIcons.calendarDays, 'Riwayat'),
    (LucideIcons.userRound, 'Saya'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: switch (_tab) {
      0 => _Home(scenario: _scenario, onScenario: (s) => setState(() => _scenario = s)),
      1 => const _HistoryPage(),
      _ => const _MePage(),
    },
    bottomNavigationBar: DecoratedBox(
      decoration: const BoxDecoration(
        color: C.sheet,
        border: Border(top: BorderSide(color: C.rule)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (final (i, (icon, label)) in _items.indexed)
              Expanded(
                child: Semantics(
                  selected: i == _tab,
                  button: true,
                  child: InkWell(
                    onTap: () => setState(() => _tab = i),
                    child: SizedBox(
                      height: 60,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 21, color: i == _tab ? C.lapis : C.muted),
                          const SizedBox(height: 3),
                          Text(
                            label,
                            style: T.small.copyWith(
                              fontSize: 12.5,
                              fontWeight: i == _tab ? FontWeight.w600 : null,
                              color: i == _tab ? C.lapis : C.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class _Home extends StatelessWidget {
  const _Home({required this.scenario, required this.onScenario});
  final Scenario scenario;
  final ValueChanged<Scenario> onScenario;

  Future<void> _scan(BuildContext context, {bool live = false}) async {
    final record = await Navigator.of(context).push(
      MaterialPageRoute<AttemptRecord>(
        builder: (_) => ScanPage(scenario: scenario, live: live),
      ),
    );
    if (record == null || !context.mounted) return;
    await _push(context, ReceiptPage(record: record, fresh: true));
  }

  Future<void> _pick(BuildContext context) async {
    final next = await showModalBottomSheet<Scenario>(
      context: context,
      backgroundColor: C.sheet,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Apa yang terjadi di depan kamera?', style: T.title),
              ),
              const SizedBox(height: 10),
              for (final s in Scenario.values)
                RowButton(
                  selected: s == scenario,
                  onTap: () => Navigator.pop(context, s),
                  child: SizedBox(
                    height: 62,
                    child: Row(
                      children: [
                        FaceThumb(s.subject, setting: s.setting),
                        const SizedBox(width: 14),
                        Expanded(child: TwoLine(s.title, s.detail)),
                        if (s == scenario) const Icon(LucideIcons.check, size: 18, color: C.lapis),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (next != null) onScenario(next);
  }

  /// One sentence about this person's own rhythm, from the week shown above it.
  static String _habit(List<WorkDay> days, int startMinute) {
    final arrivals = [
      for (final d in days)
        if (d.checkIn case final t?) t.hour * 60 + t.minute,
    ];
    if (arrivals.isEmpty) return 'Belum ada absen pekan lalu.';
    final mean = (arrivals.reduce((a, b) => a + b) / arrivals.length).round();
    final early = startMinute - mean;
    final when = early > 0
        ? '$early menit sebelum sif dimulai'
        : early == 0
        ? 'tepat saat sif dimulai'
        : '${-early} menit setelah sif dimulai';
    return 'Rata-rata kamu masuk pukul ${minuteOfDay(mean)}, $when.';
  }

  static String _countdown(Duration d) {
    final late = d.isNegative;
    final s = d.inSeconds.abs();
    final text = s >= 60 ? '${s ~/ 60} menit ${s % 60} detik' : '$s detik';
    return late ? 'Sif dimulai $text yang lalu' : 'Sif dimulai $text lagi';
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final me = store.employee(demoEmployeeCode);
    final ws = store.site(me.siteId);
    final now = ws.localTime(store.now);
    final state = store.stateOf(me);
    final mine = store.attempts(since: store.today, employeeCode: me.code);
    final counted = mine.where((a) => a.verdict.decision != Decision.rejected).firstOrNull;
    final d = ws.site.fence.signedDistanceM(scenario.input(store).location.position);
    final enrolled = store.enrolled(me.code);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              CustomPaint(
                painter: const TileBandPainter(cell: 18),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 58),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Lockup(size: 24, onDark: true),
                            const Spacer(),
                            Text(dayDate(now), style: T.small.copyWith(color: C.onInkMuted)),
                          ],
                        ),
                        const SizedBox(height: 26),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${greeting(now)}, ${me.firstName}.',
                                    style: T.body.copyWith(fontSize: 17, color: C.onInk),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      counted == null
                                          ? hms(now)
                                          : 'Masuk ${hm(ws.localTime(counted.at))}',
                                      style: T.display.copyWith(
                                        fontSize: 44,
                                        letterSpacing: -1.4,
                                        color: Colors.white,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Today's token stays empty until an attempt lays its tiles.
                            Seal(
                              mine.firstOrNull?.verdict.checks ?? const [],
                              size: 76,
                              onDark: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            StateTile(state, size: 16),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(switch (state) {
                                TodayState.present =>
                                  'Hadir. Sif selesai pukul ${minuteOfDay(me.shift.endMinute)}.',
                                TodayState.late =>
                                  'Terlambat ${store.lateMinutes(me, counted!.at)} menit.',
                                TodayState.review => 'Menunggu tinjauan supervisor.',
                                _ => _countdown(store.shiftStart(me).difference(store.now)),
                              }, style: T.body.copyWith(color: C.onInk)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          d <= 0 ? LucideIcons.mapPinCheck : LucideIcons.mapPinOff,
                          size: 21,
                          color: d <= 0 ? C.lapis : C.fail,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TwoLine(
                            ws.name,
                            d <= 0
                                ? 'Kamu di dalam area, ${meters(d)} dari tepi'
                                : 'Kamu ${meters(d)} di luar area',
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    const Text('Lima hari kerja terakhir', style: T.strong),
                    const SizedBox(height: 14),
                    _Week(store.history(me.code).take(5).toList()),
                    const SizedBox(height: 16),
                    Text(
                      _habit(store.history(me.code).take(5).toList(), me.shift.startMinute),
                      style: T.body,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          color: C.porcelain,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (counted == null && enrolled) ...[
                InkWell(
                  onTap: () => _pick(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        FaceThumb(scenario.subject, setting: scenario.setting),
                        const SizedBox(width: 12),
                        Expanded(child: TwoLine(scenario.title, 'Skenario demo')),
                        Text('Ganti', style: T.strong.copyWith(color: C.lapis)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              if (counted != null)
                OutlinedButton.icon(
                  onPressed: () => _push(context, ReceiptPage(record: counted)),
                  icon: const Icon(LucideIcons.receiptText, size: 19),
                  label: const Text('Lihat tanda terima'),
                )
              else if (!enrolled)
                FilledButton.icon(
                  onPressed: () => _push(context, const EnrollPage()),
                  icon: const Icon(LucideIcons.scanFace, size: 20),
                  label: const Text('Daftarkan wajah dulu'),
                )
              else ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                  onPressed: () => _scan(context),
                  icon: const Icon(LucideIcons.scanFace, size: 22),
                  label: Text(mine.isEmpty ? 'Absen masuk' : 'Coba lagi'),
                ),
                if (Lens.available)
                  TextButton.icon(
                    onPressed: () => _scan(context, live: true),
                    icon: const Icon(LucideIcons.camera, size: 19),
                    label: const Text('Coba dengan kameraku'),
                  ),
                if (!store.faceRequired(me.division))
                  TextButton(
                    onPressed: () {
                      final r = store.submit(
                        me.code,
                        scenario.input(store, method: Method.button),
                        device: 'Browser demo',
                      );
                      _push(context, ReceiptPage(record: r, fresh: true));
                    },
                    child: const Text('Absen dengan tombol'),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Week extends StatelessWidget {
  const _Week(this.days);
  final List<WorkDay> days;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final d in days.reversed)
        Expanded(
          child: Column(
            children: [
              StateTile(tileFor(d.outcome.status), size: 34, onDark: false),
              const SizedBox(height: 6),
              Text(shortDate(d.date).split(',').first, style: T.small.copyWith(fontSize: 12.5)),
              Text(
                d.checkIn == null ? d.outcome.status.label : hm(d.checkIn!),
                style: T.small.copyWith(fontSize: 12.5, color: C.text),
              ),
            ],
          ),
        ),
    ],
  );
}

class _SubPage extends StatelessWidget {
  const _SubPage({required this.title, required this.child, this.bottom});
  final String title;
  final Widget child;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: T.title),
      centerTitle: false,
      titleSpacing: 0,
      backgroundColor: C.porcelain,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        tooltip: 'Kembali',
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(LucideIcons.arrowLeft, size: 21),
      ),
    ),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 20), children: [child]),
          ),
          if (bottom != null)
            Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 14), child: bottom),
        ],
      ),
    ),
  );
}

class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.record, this.fresh = false});
  final AttemptRecord record;
  final bool fresh;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final rejected = record.verdict.decision == Decision.rejected;
    return _SubPage(
      title: 'Tanda terima',
      bottom: !fresh
          ? null
          : Row(
              children: [
                if (rejected) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _push(context, CorrectionPage(record: record)),
                      child: const Text('Ajukan koreksi'),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(rejected ? 'Coba lagi' : 'Kembali ke beranda'),
                  ),
                ),
              ],
            ),
      child: Receipt(
        record: record,
        employee: store.employee(record.employeeCode),
        site: store.site(record.siteId),
        animate: fresh,
      ),
    );
  }
}

class CorrectionPage extends StatefulWidget {
  const CorrectionPage({super.key, required this.record});
  final AttemptRecord record;

  @override
  State<CorrectionPage> createState() => _CorrectionPageState();
}

class _CorrectionPageState extends State<CorrectionPage> {
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _send() {
    final text = _reason.text.trim();
    if (text.length < 10) {
      setState(() => _error = 'Tulis alasannya sedikit lebih lengkap, minimal 10 huruf.');
      return;
    }
    final at = widget.record.at;
    StoreScope.read(context).requestCorrection(
      code: widget.record.employeeCode,
      date: DateTime(at.year, at.month, at.day),
      proposedCheckIn: at,
      reason: text,
      attemptId: widget.record.id,
    );
    toast(context, 'Koreksi terkirim ke Hendra Wibisono.');
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) => _SubPage(
    title: 'Ajukan koreksi',
    bottom: SizedBox(
      width: double.infinity,
      child: FilledButton(onPressed: _send, child: const Text('Kirim ke supervisor')),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Absen masuk ${hm(widget.record.at)}, ${dayDate(widget.record.at)}', style: T.strong),
        const SizedBox(height: 4),
        Text('Ditolak karena: ${widget.record.verdict.headline}', style: T.small),
        const SizedBox(height: 22),
        const Text('Alasan', style: T.strong),
        const SizedBox(height: 6),
        TextField(
          controller: _reason,
          maxLines: 4,
          maxLength: 240,
          style: T.body,
          onChanged: (_) => _error == null ? null : setState(() => _error = null),
          decoration: InputDecoration(
            hintText: 'Contoh: menerima kontainer di gerbang timur',
            errorText: _error,
            errorMaxLines: 2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tanda terima yang ditolak ikut terlampir. Supervisor melihat alasan dan hasil pemeriksaannya.',
          style: T.small,
        ),
      ],
    ),
  );
}

class _HistoryPage extends StatelessWidget {
  const _HistoryPage();

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final days = store.history(demoEmployeeCode);
    final r = Recap.of(store.employee(demoEmployeeCode), days);
    final attempts = store.attempts(employeeCode: demoEmployeeCode);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        children: [
          Semantics(header: true, child: Text('Riwayat', style: T.display.copyWith(fontSize: 28))),
          const SizedBox(height: 4),
          Text(
            '${r.workdays} hari kerja terakhir: ${r.present} hadir, ${r.late} terlambat, ${r.leave + r.absent} tidak masuk.',
            style: T.body.copyWith(color: C.muted),
          ),
          const SizedBox(height: 16),
          Align(alignment: Alignment.centerLeft, child: DayStrip(days, size: 13, gap: 2)),
          const SizedBox(height: 20),
          Panel(
            padding: EdgeInsets.zero,
            title: 'Hari kerja',
            child: PagedRows(
              items: days,
              rowHeight: 58,
              empty: 'Belum ada hari kerja yang tercatat.',
              row: (context, d) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Expanded(
                      child: TwoLine(
                        shortDate(d.date),
                        d.checkIn == null
                            ? 'Tidak ada absen'
                            : 'Masuk ${hm(d.checkIn!)}, pulang ${hm(d.checkOut!)}',
                      ),
                    ),
                    Text(
                      d.outcome.status == DayStatus.late
                          ? '${d.outcome.lateMinutes} menit'
                          : d.outcome.status.label,
                      style: T.strong.copyWith(color: d.outcome.status.color),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            padding: EdgeInsets.zero,
            title: 'Tanda terima',
            note: 'Termasuk percobaan yang ditolak',
            child: PagedRows(
              items: attempts,
              rowHeight: 58,
              empty: 'Tanda terima muncul setelah kamu absen.',
              row: (context, a) => RowButton(
                onTap: () => _push(context, ReceiptPage(record: a)),
                child: Row(
                  children: [
                    Seal(a.verdict.checks, size: 38),
                    const SizedBox(width: 12),
                    Expanded(child: TwoLine('${shortDate(a.at)}, ${hm(a.at)}', a.verdict.headline)),
                    const SizedBox(width: 8),
                    Text(
                      a.verdict.decision.label,
                      style: T.strong.copyWith(color: a.verdict.decision.color),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MePage extends StatelessWidget {
  const _MePage();

  Future<void> _delete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        backgroundColor: C.sheet,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Hapus data wajahmu?', style: T.title),
        content: const Text(
          'Templat 128 angka milikmu dihapus permanen dan tercatat di jejak audit. '
          'Kamu tidak bisa absen dengan wajah sampai mendaftar lagi.',
          style: T.body,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: C.fail),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus data wajah'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    StoreScope.read(context).deleteTemplate(demoEmployeeCode);
    toast(context, 'Data wajah sudah dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final me = store.employee(demoEmployeeCode);
    final enrolled = store.enrolled(me.code);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
        children: [
          Semantics(header: true, child: Text(me.name, style: T.display.copyWith(fontSize: 28))),
          const SizedBox(height: 4),
          Text(
            '${me.division}, ${store.site(me.siteId).name}',
            style: T.body.copyWith(color: C.muted),
          ),
          Text(me.code, style: T.mono.copyWith(color: C.muted)),
          const SizedBox(height: 20),
          Panel(
            title: 'Data biometrik saya',
            note: enrolled
                ? 'Terdaftar 9 Nov 2026, persetujuan versi 1.2'
                : 'Belum ada data tersimpan',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 32 / 4,
                  child: Semantics(
                    label: enrolled
                        ? 'Gambaran templat wajah: 128 angka, bukan foto'
                        : 'Templat wajah kosong',
                    child: CustomPaint(painter: _TemplatePainter(enrolled)),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  enrolled
                      ? 'Ini seluruh data wajahmu di Tessera: 128 angka, digambar di atas sebagai ubin. Tidak ada foto yang disimpan.'
                      : 'Daftarkan wajah untuk bisa absen lagi. Prosesnya kurang dari satu menit.',
                  style: T.body,
                ),
                const SizedBox(height: 14),
                if (enrolled)
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: C.fail),
                    onPressed: () => _delete(context),
                    child: const Text('Hapus data wajah'),
                  )
                else
                  FilledButton(
                    onPressed: () => _push(context, const EnrollPage()),
                    child: const Text('Daftarkan wajah'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Panel(
            title: 'Yang tidak dilakukan Tessera',
            child: Text(
              'Lokasimu hanya dibaca saat kamu menekan tombol absen. Tidak ada pelacakan sepanjang hari, '
              'dan wajahmu hanya dicocokkan dengan templat milikmu sendiri.',
              style: T.body,
            ),
          ),
          if (hasFrontPage) ...[
            const SizedBox(height: 16),
            const OutlinedButton(onPressed: openFrontPage, child: Text('Ke halaman depan')),
          ],
        ],
      ),
    );
  }
}

/// Draws 128 template values as tiles, 32 by 4 rows of brightness.
class _TemplatePainter extends CustomPainter {
  const _TemplatePainter(this.filled);
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final values = math.Random(127);
    final cell = size.width / 32;
    for (var i = 0; i < 128; i++) {
      final r = Rect.fromLTWH(i % 32 * cell, i ~/ 32 * cell, cell - 2, cell - 2);
      final v = values.nextDouble();
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(1.5)),
        Paint()
          ..color = filled
              ? Color.lerp(const Color(0xFFD5DEFA), C.lapis, v)!
              : const Color(0xFFE4E8EE),
      );
    }
  }

  @override
  bool shouldRepaint(_TemplatePainter old) => old.filled != filled;
}

class EnrollPage extends StatefulWidget {
  const EnrollPage({super.key});

  @override
  State<EnrollPage> createState() => _EnrollPageState();
}

class _EnrollPageState extends State<EnrollPage> {
  var _agreed = false;

  @override
  Widget build(BuildContext context) {
    const facts = [
      ('Yang disimpan', '128 angka hasil perhitungan dari tiga pose wajahmu.'),
      ('Yang tidak disimpan', 'Foto dan video. Gambar kamera dibuang setelah dihitung.'),
      ('Dipakai untuk', 'Memastikan yang absen memang kamu. Tidak untuk mencari orang.'),
      ('Berapa lama', 'Sampai kamu menghapusnya, atau 30 hari setelah berhenti bekerja.'),
    ];
    return _SubPage(
      title: 'Daftarkan wajah',
      bottom: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: !_agreed
              ? null
              : () {
                  StoreScope.read(context).enroll(demoEmployeeCode);
                  toast(context, 'Templat tersimpan. Fotomu tidak disimpan.');
                  Navigator.of(context).pop();
                },
          child: const Text('Daftarkan dengan kamera simulasi'),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (k, v) in facts) ...[
            Text(k, style: T.strong),
            Text(v, style: T.body.copyWith(color: C.muted)),
            const SizedBox(height: 14),
          ],
          const Divider(),
          CheckboxListTile(
            value: _agreed,
            onChanged: (v) => setState(() => _agreed = v!),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Saya setuju data biometrik saya diproses untuk absensi.',
              style: T.body,
            ),
          ),
        ],
      ),
    );
  }
}
