import 'dart:math' as math;

import 'package:tessera_core/tessera_core.dart';

import 'model.dart';

/// The demo opens on this Monday morning, minutes before the office shift.
final demoStart = DateTime(2026, 12, 21, 7, 56);

/// The employee a visitor plays in the phone demo.
const demoEmployeeCode = 'ALN-0127';

const officeShift = Shift(name: 'Kantor', startMinute: 8 * 60, endMinute: 17 * 60);
const morningShift = Shift(name: 'Gudang pagi', startMinute: 6 * 60, endMinute: 14 * 60);
const afternoonShift = Shift(name: 'Gudang siang', startMinute: 14 * 60, endMinute: 22 * 60);

const divisions = ['Operasional Gudang', 'Distribusi', 'Keuangan', 'HR dan Umum', 'Penjualan'];

final class DemoSeed {
  DemoSeed({
    required this.sites,
    required this.employees,
    required this.attempts,
    required this.history,
    required this.onLeaveToday,
    required this.corrections,
    required this.audit,
  });
  final List<WorkSite> sites;
  final List<Employee> employees;

  /// Last week and today, oldest first. Today's may lie after [demoStart].
  final List<AttemptRecord> attempts;

  /// Closed working days per employee code, newest first.
  final Map<String, List<WorkDay>> history;
  final Set<String> onLeaveToday;
  final List<Correction> corrections;
  final List<AuditEntry> audit;
}

const _first = [
  'Adit', 'Bagas', 'Citra', 'Dimas', 'Eka', 'Farah', 'Galih', 'Hana', //
  'Indra', 'Jihan', 'Kurnia', 'Lestari', 'Mira', 'Naufal', 'Olivia', 'Putra',
  'Qonita', 'Rangga', 'Sekar', 'Tegar', 'Utami', 'Vino', 'Wulan', 'Yoga',
  'Zahra', 'Arief', 'Bella', 'Cahyo', 'Dinda', 'Erlangga', 'Fitri', 'Gilang',
];
const _last = [
  'Pratama', 'Wijayanti', 'Saputra', 'Maharani', 'Nugroho', 'Anindita', 'Setiawan', //
  'Permata', 'Hidayat', 'Puspita', 'Ramadhan', 'Kartika', 'Santoso', 'Amalia', 'Firmansyah',
];

LatLng _offset(LatLng p, double northM, double eastM) =>
    LatLng(p.lat + northM / 111195, p.lng + eastM / (111195 * math.cos(p.lat * math.pi / 180)));

List<WorkSite> _sites() {
  const hq = LatLng(-6.2297, 106.8295);
  const warehouse = LatLng(-6.3105, 107.1420);
  const surabaya = LatLng(-7.2905, 112.7340);
  const makassar = LatLng(-5.1477, 119.4327);
  return [
    const WorkSite(
      site: Site(id: 'kng', name: 'Kantor Pusat Kuningan', fence: CircleFence(hq, 100)),
      shortName: 'Kuningan',
      city: 'Jakarta Selatan',
      center: hq,
    ),
    WorkSite(
      site: Site(
        id: 'ckr',
        name: 'Gudang Cikarang',
        fence: PolygonFence([
          _offset(warehouse, 110, -150),
          _offset(warehouse, 130, 120),
          _offset(warehouse, 20, 170),
          _offset(warehouse, -120, 140),
          _offset(warehouse, -100, -130),
        ]),
      ),
      shortName: 'Cikarang',
      city: 'Kabupaten Bekasi',
      center: warehouse,
    ),
    const WorkSite(
      site: Site(id: 'sby', name: 'Cabang Surabaya', fence: CircleFence(surabaya, 90)),
      shortName: 'Surabaya',
      city: 'Surabaya',
      center: surabaya,
    ),
    const WorkSite(
      site: Site(id: 'mks', name: 'Cabang Makassar', fence: CircleFence(makassar, 90)),
      shortName: 'Makassar',
      city: 'Makassar',
      center: makassar,
      zone: 'WITA',
      offsetHours: 1,
    ),
  ];
}

List<Employee> _employees() {
  final list = <Employee>[
    const Employee(
      code: demoEmployeeCode,
      name: 'Dewi Larasati',
      division: 'Operasional Gudang',
      siteId: 'ckr',
      shift: officeShift,
    ),
    const Employee(
      code: 'ALN-0041',
      name: 'Hendra Wibisono',
      division: 'Operasional Gudang',
      siteId: 'ckr',
      shift: officeShift,
    ),
    const Employee(
      code: 'ALN-0018',
      name: 'Maya Kusumawardani',
      division: 'HR dan Umum',
      siteId: 'kng',
      shift: officeShift,
    ),
  ];
  const plan = {'kng': 22, 'ckr': 26, 'sby': 9, 'mks': 7};
  var n = 0;
  for (final MapEntry(key: siteId, value: total) in plan.entries) {
    final already = list.where((e) => e.siteId == siteId).length;
    for (var i = already; i < total; i++, n++) {
      final division = switch (siteId) {
        'ckr' => i < 20 ? divisions[0] : divisions[1],
        'kng' => divisions[2 + i % 3],
        _ => i.isEven ? divisions[1] : divisions[4],
      };
      list.add(
        Employee(
          code: 'ALN-${(130 + n * 7).toString().padLeft(4, '0')}',
          name:
              '${_first[n % _first.length]} ${_last[(n * 4 + n ~/ _first.length) % _last.length]}',
          division: division,
          siteId: siteId,
          shift: siteId != 'ckr' || i >= 20
              ? officeShift
              : i < 12
              ? morningShift
              : afternoonShift,
        ),
      );
    }
  }
  return List.unmodifiable(list);
}

DemoSeed buildSeed() {
  final rnd = math.Random(2026);
  double gauss(double mean, double sd) {
    final u = 1 - rnd.nextDouble(), v = rnd.nextDouble();
    return mean + sd * math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * v);
  }

  final sites = _sites();
  final siteById = {for (final s in sites) s.id: s};
  final employees = _employees();
  final attempts = <AttemptRecord>[];
  final history = <String, List<WorkDay>>{};
  final today = DateTime(demoStart.year, demoStart.month, demoStart.day);
  const policy = Policy();
  const devices = ['Android 15', 'Android 14', 'iOS 26', 'Kiosk lobi'];
  var serial = 0;

  AttemptInput sample(Employee e, Direction direction, {String? fault}) {
    final ws = siteById[e.siteId]!;
    final inside = _offset(ws.center, gauss(0, 24), gauss(0, 28));
    final outside = _offset(ws.center, 170 + rnd.nextDouble() * 160, gauss(0, 90));
    const pool = LivenessChallenge.values;
    final start = rnd.nextInt(pool.length);
    final challenges = [pool[start], pool[(start + 1 + rnd.nextInt(3)) % pool.length]];
    return AttemptInput(
      direction: direction,
      method: Method.face,
      location: LocationSample(
        position: fault == 'area' ? outside : inside,
        accuracyM: fault == 'gps' ? 64 + rnd.nextDouble() * 60 : 5 + rnd.nextDouble() * 20,
      ),
      deviceIntegrityOk: true,
      liveness: LivenessOutcome(
        challenges: challenges,
        completed: fault == 'gerak' ? 1 : 2,
        durationMs: fault == 'gerak' ? 6000 : 2300 + rnd.nextInt(2200),
      ),
      passiveLivenessScore: fault == 'foto'
          ? 0.08 + rnd.nextDouble() * 0.4
          : 0.88 + rnd.nextDouble() * 0.11,
      faceMatchScore: switch (fault) {
        'orang' => 0.06 + rnd.nextDouble() * 0.18,
        'ragu' => 0.31 + rnd.nextDouble() * 0.045,
        _ => gauss(0.57, 0.07).clamp(0.37, 0.78),
      },
    );
  }

  void add(Employee e, DateTime at, Direction direction, {String? fault}) {
    final input = sample(e, direction, fault: fault);
    attempts.add(
      AttemptRecord(
        id: 'TRX-${(48210 + serial++).toString()}',
        employeeCode: e.code,
        siteId: e.siteId,
        at: at,
        input: input,
        verdict: evaluate(input: input, site: siteById[e.siteId]!.site, policy: policy),
        device: devices[(e.code.hashCode2 + (fault == null ? 0 : 1)) % devices.length],
      ),
    );
  }

  DateTime startOf(Employee e, DateTime day) => day
      .add(Duration(minutes: e.shift.startMinute))
      .subtract(Duration(hours: siteById[e.siteId]!.offsetHours));

  const faults = ['area', 'foto', 'orang', 'gerak', 'gps', 'ragu', 'area', 'foto'];
  var faultCursor = 0;

  // Thirty calendar days of closed working days, the last week with attempts.
  for (var back = 30; back >= 1; back--) {
    final day = DateTime(today.year, today.month, today.day - back);
    if (day.weekday > DateTime.friday) continue;
    for (final (index, e) in employees.indexed) {
      final roll = rnd.nextDouble();
      final days = history.putIfAbsent(e.code, () => []);
      if (roll < 0.018) {
        days.insert(0, WorkDay(date: day, outcome: const DayOutcome(DayStatus.onLeave)));
        continue;
      }
      if (roll < 0.024) {
        days.insert(0, WorkDay(date: day, outcome: const DayOutcome(DayStatus.absent)));
        continue;
      }
      final start = startOf(e, day);
      // Most people are early out of habit; a few struggle with the commute.
      final delayed = rnd.nextDouble() < (index % 9 == 5 ? 0.22 : 0.035);
      final early = gauss(-5 - index % 6, 5).clamp(-32, 6);
      final seconds = ((early + (delayed ? 18 + rnd.nextDouble() * 32 : 0)) * 60).round();
      final checkIn = start.add(Duration(seconds: seconds));
      final worked = e.shift.endMinute - e.shift.startMinute;
      final checkOut = start.add(Duration(minutes: worked, seconds: 60 + rnd.nextInt(2400)));
      days.insert(
        0,
        WorkDay(
          date: day,
          checkIn: checkIn,
          checkOut: checkOut,
          outcome: dayStatus(
            shift: e.shift,
            checkInMinute: e.shift.startMinute + (seconds / 60).floor(),
          ),
        ),
      );
      if (back > 7) continue;
      if (rnd.nextDouble() < 0.05) {
        add(
          e,
          checkIn.subtract(const Duration(seconds: 70)),
          Direction.checkIn,
          fault: faults[faultCursor++ % faults.length],
        );
      }
      add(e, checkIn, Direction.checkIn);
    }
  }

  final others = employees.where((e) => e.code != demoEmployeeCode).toList();
  final onLeave = {others[9].code, others[33].code, others[51].code};
  final absent = {others[27].code};
  // Minutes past the start of the 06.00 shift.
  const todayLate = {25: 19, 30: 13};
  const todayFaults = {4: 'gps', 12: 'area', 18: 'foto', 24: 'ragu', 40: 'area', 55: 'orang'};
  for (final (i, e) in others.indexed) {
    if (onLeave.contains(e.code) || absent.contains(e.code)) continue;
    if (e.shift == afternoonShift) continue;
    final minutes = todayLate[i] ?? gauss(-5, 6).clamp(-26, 24);
    final at = startOf(e, today).add(Duration(seconds: (minutes * 60).round()));
    final fault = todayFaults[i];
    if (fault != null) {
      add(e, at.subtract(const Duration(seconds: 85)), Direction.checkIn, fault: fault);
    }
    // A review already counts as recorded, so nobody repeats it.
    if (fault != 'ragu') add(e, at, Direction.checkIn);
  }
  attempts.sort((a, b) => a.at.compareTo(b.at));

  final lateDays =
      [
        for (final e in others)
          for (final d in history[e.code]!.take(5))
            if (d.outcome.status == DayStatus.late) (e, d),
      ]..sort((a, b) {
        // The first reason happens at the Cikarang gate.
        int away((Employee, WorkDay) x) => x.$1.siteId == 'ckr' ? 0 : 1;
        final site = away(a).compareTo(away(b));
        return site != 0 ? site : a.$1.code.compareTo(b.$1.code);
      });
  const reasons = [
    'Menerima kiriman kontainer di gerbang timur sebelum sempat absen.',
    'Kunjungan ke pelanggan di Karawang, langsung dari rumah.',
    'Ponsel mati di perjalanan, sudah lapor ke supervisor pukul 07.50.',
    'Rapat pagi di kantor pengelola kawasan, di luar area absen.',
    'KRL terhenti di Manggarai, surat keterangan sudah dikirim ke HR.',
    'Mengantar dokumen pajak ke kantor pelayanan sebelum masuk.',
  ];
  final corrections = [
    for (final (i, (e, d)) in lateDays.take(reasons.length).indexed)
      Correction(
        id: 'KRS-${312 + i}',
        employeeCode: e.code,
        date: d.date,
        proposedCheckIn: startOf(e, d.date).subtract(Duration(minutes: 3 + i)),
        reason: reasons[i],
        submittedAt: d.date.add(Duration(hours: 17, minutes: 6 + i * 9)),
        status: i == 5 ? CorrectionStatus.rejected : CorrectionStatus.pending,
      ),
  ];

  return DemoSeed(
    sites: sites,
    employees: employees,
    attempts: attempts,
    history: history,
    onLeaveToday: onLeave,
    corrections: corrections,
    audit: [
      AuditEntry(
        at: DateTime(2026, 12, 18, 18, 20),
        actor: 'Maya Kusumawardani',
        action: 'Koreksi ditolak',
        detail: 'KRS-317, tidak ada surat jalan.',
      ),
      AuditEntry(
        at: DateTime(2026, 12, 18, 16, 42),
        actor: 'Maya Kusumawardani',
        action: 'Ekspor laporan',
        detail: 'Rekap November 2026 diunduh sebagai CSV.',
      ),
      AuditEntry(
        at: DateTime(2026, 12, 17, 10, 15),
        actor: 'Maya Kusumawardani',
        action: 'Area kerja diubah',
        detail: 'Gudang Cikarang: batas timur digeser ke pagar baru.',
      ),
      AuditEntry(
        at: DateTime(2026, 12, 15, 9, 3),
        actor: 'Hendra Wibisono',
        action: 'Koreksi disetujui',
        detail: 'KRS-309, tugas luar di pelabuhan.',
      ),
      AuditEntry(
        at: DateTime(2026, 12, 14, 13, 28),
        actor: 'Maya Kusumawardani',
        action: 'Ambang wajah diubah',
        detail: 'Dari 0,34 menjadi 0,36 setelah pratinjau dampak.',
      ),
      AuditEntry(
        at: DateTime(2026, 12, 11, 8, 50),
        actor: 'Maya Kusumawardani',
        action: 'Metode wajib diubah',
        detail: 'Operasional Gudang wajib absen dengan wajah.',
      ),
      AuditEntry(
        at: DateTime(2026, 12, 9, 15, 37),
        actor: 'Vino Nugroho',
        action: 'Data wajah dihapus',
        detail: 'Dihapus pemiliknya, lalu didaftarkan ulang.',
      ),
    ],
  );
}

extension on String {
  // String.hashCode differs between the VM and the web; seeds must not.
  int get hashCode2 => codeUnits.fold(7, (h, c) => (h * 31 + c) % 65521);
}
