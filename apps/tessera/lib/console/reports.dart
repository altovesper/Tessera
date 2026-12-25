import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import '../platform/save_file.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets.dart';

class ReportsBody extends StatelessWidget {
  const ReportsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final rows = [for (final e in store.employees) Recap.of(e, store.history(e.code))]
      ..sort((a, b) => b.lateMinutes.compareTo(a.lateMinutes));
    int sum(int Function(Recap) f) => rows.fold(0, (n, r) => n + f(r));
    final workdays = sum((r) => r.workdays);
    String share(int n) => '${(n / workdays * 100).toStringAsFixed(1).replaceAll('.', ',')}%';
    final segments = [
      ('Hadir', sum((r) => r.present), C.lapis),
      ('Terlambat', sum((r) => r.late), const Color(0xFFC98A1B)),
      ('Izin', sum((r) => r.leave), const Color(0xFF9AA6B8)),
      ('Alfa', sum((r) => r.absent), C.fail),
    ];
    Widget num(int v, {bool strong = false}) => SizedBox(
      width: 84,
      child: Text(count(v), textAlign: TextAlign.right, style: strong ? T.strong : T.body),
    );
    Widget head(String t) => SizedBox(
      width: 84,
      child: Text(t, textAlign: TextAlign.right, style: T.small),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          title: '${count(workdays)} hari kerja tercatat',
          note: 'Jumlah seluruh pegawai, 21 Nov sampai 20 Des 2026',
          trailing: OutlinedButton.icon(
            onPressed: () async {
              await saveCsv('tessera-rekap-2026-12.csv', recapCsv(rows));
              if (context.mounted) {
                toast(context, 'Rekap ${rows.length} pegawai disimpan sebagai CSV.');
              }
            },
            icon: const Icon(LucideIcons.download, size: 18),
            label: const Text('Unduh CSV'),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  for (final (_, n, color) in segments)
                    Expanded(
                      flex: n,
                      child: Container(
                        height: 26,
                        margin: const EdgeInsets.only(right: 3),
                        color: color,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 28,
                runSpacing: 8,
                children: [
                  for (final (label, n, color) in segments)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(width: 12, height: 12, color: color),
                        const SizedBox(width: 8),
                        Text('$label ${count(n)}', style: T.strong),
                        const SizedBox(width: 6),
                        Text(share(n), style: T.small),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Panel(
          title: 'Per pegawai',
          note: 'Total menit terlambat terbanyak di atas',
          padding: EdgeInsets.zero,
          child: LayoutBuilder(
            builder: (context, box) {
              final wide = box.maxWidth > 720;
              return PagedRows(
                items: rows,
                rowHeight: 60,
                empty: 'Belum ada data.',
                header: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: Row(
                    children: [
                      const Expanded(child: Text('Pegawai', style: T.small)),
                      if (wide) ...[head('Hadir'), head('Izin'), head('Alfa')],
                      head('Terlambat'),
                      head('Menit'),
                    ],
                  ),
                ),
                row: (context, r) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(child: TwoLine(r.employee.name, r.employee.division)),
                      if (wide) ...[num(r.present), num(r.leave), num(r.absent)],
                      num(r.late),
                      num(r.lateMinutes, strong: true),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
