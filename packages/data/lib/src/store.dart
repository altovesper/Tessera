import 'package:tessera_core/tessera_core.dart';

import 'model.dart';
import 'seed.dart';

/// Where an employee stands today; one tile in the workforce mosaic.
enum TodayState { upcoming, waiting, rejected, review, present, late, onLeave }

/// Attendance state shared by the console and the phone app.
///
/// Attempts are append-only. Seeded attempts later than [now] stay hidden until
/// the demo clock reaches them, which is what makes the morning fill up live.
final class AttendanceStore {
  AttendanceStore({DemoSeed? seed, Duration Function()? elapsed}) : _seed = seed ?? buildSeed() {
    final watch = Stopwatch()..start();
    _elapsed = elapsed ?? () => watch.elapsed;
    _sites = [..._seed.sites];
    _attempts = [..._seed.attempts];
    _corrections = [..._seed.corrections];
    _audit = [..._seed.audit];
    _enrolled = {for (final e in _seed.employees) e.code};
    _byCode = {for (final e in _seed.employees) e.code: e};
  }

  final DemoSeed _seed;
  late final Duration Function() _elapsed;
  late final List<WorkSite> _sites;
  late final List<AttemptRecord> _attempts;
  late final List<Correction> _corrections;
  late final List<AuditEntry> _audit;
  late final Set<String> _enrolled;
  late final Map<String, Employee> _byCode;
  final _history = <String, List<WorkDay>>{};
  final _listeners = <void Function()>[];
  var _policy = const Policy();
  final _faceRequired = {'Operasional Gudang'};
  var _serial = 0;

  static const _dayLimit = Duration(minutes: 59);

  DateTime get now {
    final e = _elapsed();
    return demoStart.add(e > _dayLimit ? _dayLimit : e);
  }

  DateTime get today => DateTime(demoStart.year, demoStart.month, demoStart.day);

  List<Employee> get employees => _seed.employees;
  List<WorkSite> get sites => List.unmodifiable(_sites);
  List<Correction> get corrections => List.unmodifiable(_corrections);
  List<AuditEntry> get audit => List.unmodifiable(_audit);
  Policy get policy => _policy;

  Employee employee(String code) => _byCode[code]!;
  WorkSite site(String id) => _sites.firstWhere((s) => s.id == id);
  bool faceRequired(String division) => _faceRequired.contains(division);
  bool enrolled(String code) => _enrolled.contains(code);

  /// Closed working days, newest first, including approved corrections.
  List<WorkDay> history(String code) => _history[code] ?? _seed.history[code] ?? const [];

  /// Attempts up to now, newest first.
  List<AttemptRecord> attempts({DateTime? since, String? employeeCode}) {
    final t = now;
    return [
      for (final a in _attempts.reversed)
        if (!a.at.isAfter(t) &&
            (since == null || !a.at.isBefore(since)) &&
            (employeeCode == null || a.employeeCode == employeeCode))
          a,
    ];
  }

  List<AttemptRecord> get todayAttempts => attempts(since: today);

  /// Face scores of the past week, for the threshold preview.
  List<double> get recentFaceScores => [
    for (final a in attempts())
      if (a.verdict.checks.any(
        (c) => c.kind == CheckKind.faceMatch && c.result != CheckResult.skipped,
      ))
        a.input.faceMatchScore!,
  ];

  TodayState stateOf(Employee e, [List<AttemptRecord>? known]) {
    if (_seed.onLeaveToday.contains(e.code)) return TodayState.onLeave;
    final mine = (known ?? todayAttempts).where((a) => a.employeeCode == e.code);
    final counted = mine.where((a) => a.verdict.decision != Decision.rejected).lastOrNull;
    if (counted != null) {
      if (counted.verdict.decision == Decision.needsReview) return TodayState.review;
      return lateMinutes(e, counted.at) > 0 ? TodayState.late : TodayState.present;
    }
    if (mine.isNotEmpty) return TodayState.rejected;
    return shiftStart(e).difference(now) > const Duration(hours: 2)
        ? TodayState.upcoming
        : TodayState.waiting;
  }

  /// Today's shift start in WIB.
  DateTime shiftStart(Employee e, [DateTime? day]) => (day ?? today)
      .add(Duration(minutes: e.shift.startMinute))
      .subtract(Duration(hours: site(e.siteId).offsetHours));

  int lateMinutes(Employee e, DateTime at) => dayStatus(
    shift: e.shift,
    checkInMinute:
        e.shift.startMinute +
        (at.difference(shiftStart(e, DateTime(at.year, at.month, at.day))).inSeconds / 60).floor(),
  ).lateMinutes;

  /// Verifies [input] under the current rules and records it, accepted or not.
  AttemptRecord submit(String code, AttemptInput input, {required String device}) {
    final e = employee(code);
    final record = AttemptRecord(
      id: 'TRX-${49000 + _serial++}',
      employeeCode: code,
      siteId: e.siteId,
      at: now,
      input: input,
      device: device,
      verdict: evaluate(
        input: input,
        site: site(e.siteId).site,
        policy: _policy.copyWith(requireFace: faceRequired(e.division)),
      ),
    );
    // Keep the list ordered: seeded arrivals may still lie ahead of now.
    final at = _attempts.indexWhere((a) => a.at.isAfter(record.at));
    _attempts.insert(at < 0 ? _attempts.length : at, record);
    _notify();
    return record;
  }

  void requestCorrection({
    required String code,
    required DateTime date,
    required DateTime proposedCheckIn,
    required String reason,
    String? attemptId,
  }) {
    _corrections.insert(
      0,
      Correction(
        id: 'KRS-${340 + _serial++}',
        employeeCode: code,
        date: date,
        proposedCheckIn: proposedCheckIn,
        reason: reason,
        submittedAt: now,
        attemptId: attemptId,
      ),
    );
    _notify();
  }

  void decideCorrection(String id, {required bool approve, required String actor}) {
    final i = _corrections.indexWhere((c) => c.id == id);
    final c = _corrections[i];
    if (c.status != CorrectionStatus.pending) return;
    _corrections[i] = c.withStatus(approve ? CorrectionStatus.approved : CorrectionStatus.rejected);
    if (approve) _applyCorrection(c);
    _log(
      actor,
      approve ? 'Koreksi disetujui' : 'Koreksi ditolak',
      '${c.id}, ${employee(c.employeeCode).name}.',
    );
  }

  void _applyCorrection(Correction c) {
    final e = employee(c.employeeCode);
    _history[c.employeeCode] = [
      for (final d in history(c.employeeCode))
        if (d.date == c.date)
          WorkDay(
            date: d.date,
            checkIn: c.proposedCheckIn,
            checkOut: d.checkOut,
            corrected: true,
            outcome: DayOutcome(
              lateMinutes(e, c.proposedCheckIn) > 0 ? DayStatus.late : DayStatus.present,
              lateMinutes: lateMinutes(e, c.proposedCheckIn),
            ),
          )
        else
          d,
    ];
  }

  ThresholdImpact previewPolicy(Policy next) =>
      previewThreshold(scores: recentFaceScores, current: _policy, next: next);

  void savePolicy(Policy next, {required String actor}) {
    final before = _policy.faceMatchThreshold;
    _policy = next;
    _log(
      actor,
      'Ambang wajah diubah',
      'Dari ${score(before)} menjadi ${score(next.faceMatchThreshold)} setelah pratinjau dampak.',
    );
  }

  void setFaceRequired(String division, bool required, {required String actor}) {
    required ? _faceRequired.add(division) : _faceRequired.remove(division);
    _log(
      actor,
      'Metode wajib diubah',
      required ? '$division wajib absen dengan wajah.' : '$division boleh absen dengan tombol.',
    );
  }

  void saveFence(String siteId, Geofence fence, {required String actor}) {
    final i = _sites.indexWhere((s) => s.id == siteId);
    _sites[i] = _sites[i].withFence(fence);
    _log(actor, 'Area kerja diubah', switch (fence) {
      CircleFence(:final radiusM) => '${_sites[i].name}: radius menjadi ${meters(radiusM)}.',
      PolygonFence(:final vertices) => '${_sites[i].name}: poligon ${vertices.length} titik.',
    });
  }

  void deleteTemplate(String code) {
    if (!_enrolled.remove(code)) return;
    _log(employee(code).name, 'Data wajah dihapus', 'Dihapus pemiliknya dari aplikasi.');
  }

  void enroll(String code) {
    if (!_enrolled.add(code)) return;
    _log(employee(code).name, 'Wajah didaftarkan', 'Persetujuan versi 1.2, tiga pose.');
  }

  void addListener(void Function() f) => _listeners.add(f);
  void removeListener(void Function() f) => _listeners.remove(f);

  void _log(String actor, String action, String detail) {
    _audit.insert(0, AuditEntry(at: now, actor: actor, action: action, detail: detail));
    _notify();
  }

  void _notify() {
    for (final f in [..._listeners]) {
      f();
    }
  }
}
