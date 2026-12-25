import 'package:tessera_core/tessera_core.dart';

import 'model.dart';

/// Totals of one employee over a period.
final class Recap {
  const Recap({
    required this.employee,
    required this.present,
    required this.late,
    required this.leave,
    required this.absent,
    required this.lateMinutes,
  });

  factory Recap.of(Employee employee, Iterable<WorkDay> days) {
    var present = 0, late = 0, leave = 0, absent = 0, minutes = 0;
    for (final d in days) {
      switch (d.outcome.status) {
        case DayStatus.present:
          present++;
        case DayStatus.late:
          late++;
          minutes += d.outcome.lateMinutes;
        case DayStatus.onLeave:
          leave++;
        case DayStatus.absent:
          absent++;
        case DayStatus.holiday:
          break;
      }
    }
    return Recap(
      employee: employee,
      present: present,
      late: late,
      leave: leave,
      absent: absent,
      lateMinutes: minutes,
    );
  }

  final Employee employee;
  final int present;
  final int late;
  final int leave;
  final int absent;
  final int lateMinutes;

  int get workdays => present + late + leave + absent;
}

String _cell(Object v) {
  var s = '$v';
  // A leading operator would run as a formula when the file opens in a spreadsheet.
  if (s.startsWith(RegExp(r'[=+\-@]'))) s = "'$s";
  return s.contains(RegExp('[",\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String recapCsv(Iterable<Recap> rows) => [
      'Kode,Nama,Divisi,Hadir,Terlambat,Izin,Alfa,Menit terlambat',
      for (final r in rows)
        [
          r.employee.code,
          r.employee.name,
          r.employee.division,
          r.present,
          r.late,
          r.leave,
          r.absent,
          r.lateMinutes,
        ].map(_cell).join(','),
    ].join('\r\n');
