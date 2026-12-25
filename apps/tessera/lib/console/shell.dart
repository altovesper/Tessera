import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_data/tessera_data.dart';

import '../labels.dart';
import '../receipt.dart';
import '../scope.dart';
import '../theme.dart';
import '../tiles.dart';
import 'account.dart';
import 'audit.dart';
import 'corrections.dart';
import 'guide.dart';
import 'people.dart';
import 'reports.dart';
import 'sites.dart';
import 'today.dart';
import 'verification.dart';

/// The signed-in console user of the demo.
const consoleUser = 'Maya Kusumawardani';

enum Section {
  today('Hari ini', LucideIcons.layoutGrid),
  people('Pegawai', LucideIcons.users),
  sites('Lokasi kerja', LucideIcons.map),
  corrections('Koreksi', LucideIcons.clipboardPen),
  reports('Laporan', LucideIcons.fileSpreadsheet),
  verification('Verifikasi', LucideIcons.slidersHorizontal),
  audit('Jejak audit', LucideIcons.history),
  guide('Panduan', LucideIcons.bookOpen);

  const Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

class ConsoleShell extends StatelessWidget {
  const ConsoleShell({super.key, required this.section, required this.onNavigate});
  final Section section;
  final ValueChanged<Section> onNavigate;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final narrow = w < 720;
      final gutter = (w * 0.03).clamp(16.0, 48.0);
      final body = SingleChildScrollView(
        key: PageStorageKey(section),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Band(section: section, gutter: gutter, onNavigate: onNavigate),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1680),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 40),
                  child: switch (section) {
                    Section.today => TodayBody(onNavigate: onNavigate),
                    Section.people => const PeopleBody(),
                    Section.sites => const SitesBody(),
                    Section.corrections => const CorrectionsBody(),
                    Section.reports => const ReportsBody(),
                    Section.verification => const VerificationBody(),
                    Section.audit => const AuditBody(),
                    Section.guide => const GuideBody(),
                  },
                ),
              ),
            ),
          ],
        ),
      );
      return Scaffold(
        appBar: narrow
            ? AppBar(
                backgroundColor: C.sheet,
                surfaceTintColor: Colors.transparent,
                title: const Lockup(size: 26),
              )
            : null,
        drawer: narrow
            ? Drawer(
                backgroundColor: C.sheet,
                child: _Nav(
                  section: section,
                  compact: false,
                  onNavigate: (s) {
                    Navigator.of(context).pop();
                    onNavigate(s);
                  },
                ),
              )
            : null,
        body: narrow
            ? body
            : Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Nav(section: section, compact: w < 1120, onNavigate: onNavigate),
                  Expanded(child: body),
                ],
              ),
      );
    },
  );
}

class _Nav extends StatelessWidget {
  const _Nav({required this.section, required this.compact, required this.onNavigate});
  final Section section;
  final bool compact;
  final ValueChanged<Section> onNavigate;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final pending = store.corrections.where((c) => c.status == CorrectionStatus.pending).length;
    return Container(
      width: compact ? 68 : 224,
      decoration: const BoxDecoration(
        color: C.sheet,
        border: Border(right: BorderSide(color: C.rule)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 76,
                      child: compact
                          ? const Center(child: TesseraMark(size: 32))
                          : const Padding(
                              padding: EdgeInsets.only(left: 18),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Lockup(size: 32),
                              ),
                            ),
                    ),
                    for (final s in Section.values) ...[
                      if (s == Section.reports || s == Section.guide) const SizedBox(height: 18),
                      _NavItem(
                        section: s,
                        selected: s == section,
                        compact: compact,
                        count: s == Section.corrections ? pending : 0,
                        onTap: () => onNavigate(s),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AccountBlock(compact: compact),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.section,
    required this.selected,
    required this.compact,
    required this.count,
    required this.onTap,
  });
  final Section section;
  final bool selected;
  final bool compact;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : C.text;
    final item = Semantics(
      selected: selected,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
        child: Material(
          color: selected ? C.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          child: InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: onTap,
            child: SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  if (!compact) const SizedBox(width: 12),
                  Icon(
                    section.icon,
                    size: 19,
                    color: selected ? C.lapisLight : C.muted,
                    semanticLabel: compact ? section.label : null,
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        section.label,
                        style: T.body.copyWith(
                          color: color,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (count > 0)
                      Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Text(
                          '$count',
                          style: T.strong.copyWith(color: selected ? C.warnOnInk : C.warn),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return compact ? Tooltip(message: section.label, child: item) : item;
  }
}

class _Band extends StatelessWidget {
  const _Band({required this.section, required this.gutter, required this.onNavigate});
  final Section section;
  final double gutter;
  final ValueChanged<Section> onNavigate;

  static const _intro = {
    Section.people: 'Siapa bekerja di mana, dan seperti apa sebulan terakhirnya.',
    Section.sites: 'Atur area absen dan lihat di mana percobaan terjadi.',
    Section.corrections: 'Absen yang perlu keputusan manusia.',
    Section.reports: 'Rekap tiga puluh hari terakhir per pegawai.',
    Section.verification: 'Seberapa ketat wajah dicocokkan, dan siapa yang wajib memakainya.',
    Section.audit: 'Siapa mengubah apa. Catatan ini tidak bisa diedit.',
    Section.guide: 'Untuk apa Tessera, siapa memakai layar mana, dan apa yang belum ada.',
  };

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final now = store.now;
    return CustomPaint(
      painter: const TileBandPainter(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1680),
          child: Padding(
            padding: EdgeInsets.fromLTRB(gutter, 22, gutter, 66),
            child: section == Section.today
                ? const TodayBand()
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                section.label,
                                style: T.display.copyWith(color: Colors.white),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(_intro[section]!, style: T.body.copyWith(color: C.onInkMuted)),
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
          ),
        ),
      ),
    );
  }
}

/// Opens one receipt over the console.
void showReceipt(BuildContext context, AttemptRecord record) {
  final store = StoreScope.read(context);
  showDialog<void>(
    context: context,
    useRootNavigator: false,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Receipt(
                record: record,
                employee: store.employee(record.employeeCode),
                site: store.site(record.siteId),
                animate: true,
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: IconButton(
                tooltip: 'Tutup tanda terima',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(LucideIcons.x, size: 20),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
