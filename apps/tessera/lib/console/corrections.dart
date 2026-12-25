import 'package:material_ui/material_ui.dart';
import 'package:tessera_data/tessera_data.dart';

import '../labels.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

extension on CorrectionStatus {
  String get label => switch (this) {
    CorrectionStatus.pending => 'Menunggu',
    CorrectionStatus.approved => 'Disetujui',
    CorrectionStatus.rejected => 'Ditolak',
  };
  Color get color => switch (this) {
    CorrectionStatus.pending => C.warn,
    CorrectionStatus.approved => C.pass,
    CorrectionStatus.rejected => C.fail,
  };
}

class CorrectionsBody extends StatefulWidget {
  const CorrectionsBody({super.key});

  @override
  State<CorrectionsBody> createState() => _CorrectionsBodyState();
}

class _CorrectionsBodyState extends State<CorrectionsBody> {
  String? _selected;

  void _decide(AttendanceStore store, Correction c, bool approve) {
    store.decideCorrection(c.id, approve: approve, actor: consoleUser);
    toast(context, '${c.id} ${approve ? 'disetujui' : 'ditolak'}. Tercatat di jejak audit.');
    setState(() => _selected = c.id);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final list = [...store.corrections]
      ..sort((a, b) {
        final s = a.status.index.compareTo(b.status.index);
        return s != 0 ? s : b.submittedAt.compareTo(a.submittedAt);
      });
    final c = list.where((x) => x.id == _selected).firstOrNull ?? list.first;
    final e = store.employee(c.employeeCode);
    final ws = store.site(e.siteId);
    final day = store.history(e.code).where((d) => d.date == c.date).firstOrNull;
    final attempt = c.attemptId == null
        ? null
        : store.attempts(employeeCode: e.code).where((a) => a.id == c.attemptId).firstOrNull;
    return SplitView(
      main: Panel(
        title: 'Pengajuan',
        padding: EdgeInsets.zero,
        child: PagedRows(
          items: list,
          rowHeight: 68,
          empty: 'Tidak ada pengajuan. Koreksi dari ponsel pegawai muncul di sini.',
          row: (context, x) => RowButton(
            selected: x.id == c.id,
            onTap: () => setState(() => _selected = x.id),
            child: Row(
              children: [
                Expanded(child: TwoLine(store.employee(x.employeeCode).name, x.reason)),
                const SizedBox(width: 16),
                SizedBox(
                  width: 96,
                  child: TwoLine(
                    x.status.label,
                    shortDate(x.date),
                    end: true,
                    color: x.status.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      side: Panel(
        title: e.name,
        note: '${e.division}, ${ws.name}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(c.reason, style: T.body.copyWith(fontSize: 16)),
            const SizedBox(height: 18),
            for (final (k, v) in [
              ('Tanggal', dayDate(c.date)),
              (
                'Tercatat',
                day?.checkIn == null
                    ? 'Belum tercatat'
                    : '${hm(ws.localTime(day!.checkIn!))} ${ws.zone}',
              ),
              ('Diajukan menjadi', '${hm(ws.localTime(c.proposedCheckIn))} ${ws.zone}'),
              ('Dikirim', '${shortDate(c.submittedAt)}, ${hm(c.submittedAt)}'),
              ('Nomor', c.id),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(child: Text(k, style: T.small)),
                    Text(v, style: T.strong),
                  ],
                ),
              ),
            if (attempt != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => showReceipt(context, attempt),
                  child: const Text('Lihat tanda terima yang ditolak'),
                ),
              ),
            const SizedBox(height: 18),
            if (c.status == CorrectionStatus.pending)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _decide(store, c, false),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _decide(store, c, true),
                      child: const Text('Setujui koreksi'),
                    ),
                  ),
                ],
              )
            else
              Text(
                '${c.status.label} oleh $consoleUser.',
                style: T.strong.copyWith(color: c.status.color),
              ),
          ],
        ),
      ),
    );
  }
}
