import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';
import 'package:test/test.dart';

AttemptInput inputFor(AttendanceStore s, {double match = 0.6, Method method = Method.face}) =>
    AttemptInput(
      direction: Direction.checkIn,
      method: method,
      location: LocationSample(position: s.site('ckr').center, accuracyM: 9),
      liveness: const LivenessOutcome(
        challenges: [LivenessChallenge.blink, LivenessChallenge.smile],
        completed: 2,
        durationMs: 2800,
      ),
      passiveLivenessScore: 0.95,
      faceMatchScore: match,
    );

void main() {
  var elapsed = Duration.zero;
  late AttendanceStore store;
  setUp(() {
    elapsed = Duration.zero;
    store = AttendanceStore(elapsed: () => elapsed);
  });

  test('the organization is complete and stable between runs', () {
    final a = buildSeed(), b = buildSeed();
    expect(a.employees, hasLength(64));
    expect(a.employees.map((e) => e.code).toSet(), hasLength(64));
    expect(a.employees.map((e) => e.name).toSet(), hasLength(64));
    expect(
      a.attempts.map((x) => '${x.id}${x.at}${x.verdict.reasonCode}'),
      b.attempts.map((x) => '${x.id}${x.at}${x.verdict.reasonCode}'),
    );
  });

  test('the morning fills up as the clock runs', () {
    int arrived() => store.employees
        .where((e) => const {TodayState.present, TodayState.late}.contains(store.stateOf(e)))
        .length;
    final before = arrived();
    elapsed = const Duration(minutes: 10);
    expect(before, inInclusiveRange(20, 45));
    expect(arrived(), greaterThan(before + 5));
  });

  test('last week holds accepted, rejected and reviewed attempts', () {
    expect(store.attempts().map((a) => a.verdict.decision).toSet(), Decision.values.toSet());
    expect(store.recentFaceScores.length, greaterThan(200));
  });

  test('a phone check-in shows up in the console state', () {
    final dewi = store.employee(demoEmployeeCode);
    expect(store.stateOf(dewi), TodayState.waiting);
    var notified = 0;
    store.addListener(() => notified++);
    store.submit(dewi.code, inputFor(store, match: 0.1), device: 'Browser');
    expect(store.stateOf(dewi), TodayState.rejected);
    final ok = store.submit(dewi.code, inputFor(store), device: 'Browser');
    expect(store.stateOf(dewi), TodayState.present);
    expect(store.todayAttempts.first.id, ok.id);
    expect(notified, 2);
  });

  test('warehouse staff cannot use the button until HR allows it', () {
    final input = inputFor(store, method: Method.button);
    expect(
      store.submit(demoEmployeeCode, input, device: 'Browser').verdict.reasonCode,
      'face_required',
    );
    store.setFaceRequired('Operasional Gudang', false, actor: 'Maya');
    expect(store.submit(demoEmployeeCode, input, device: 'Browser').accepted, isTrue);
  });

  test('an approved correction rewrites the day and is audited once', () {
    final c = store.corrections.first;
    WorkDay day() => store.history(c.employeeCode).firstWhere((d) => d.date == c.date);
    expect(day().outcome.status, DayStatus.late);
    store.decideCorrection(c.id, approve: true, actor: 'Hendra');
    expect(day().outcome.status, DayStatus.present);
    expect(day().corrected, isTrue);
    final entries = store.audit.length;
    store.decideCorrection(c.id, approve: false, actor: 'Hendra');
    expect(store.audit.length, entries);
  });

  test('threshold preview does not save, saving is audited', () {
    final next = store.policy.copyWith(faceMatchThreshold: 0.5, faceReviewFloor: 0.44);
    expect(store.previewPolicy(next).changed, greaterThan(0));
    expect(store.policy.faceMatchThreshold, 0.363);
    store.savePolicy(next, actor: 'Maya');
    expect(store.previewPolicy(next).changed, 0);
    expect(store.audit.first.detail, startsWith('Dari 0,36 menjadi 0,50'));
  });

  test('Makassar shifts start at 08.00 WITA, 07.00 WIB', () {
    final e = store.employees.firstWhere((e) => e.siteId == 'mks');
    expect(store.shiftStart(e).hour, 7);
    expect(store.site('mks').localTime(store.shiftStart(e)).hour, 8);
  });

  test('csv quotes commas and defuses formulas', () {
    const e = Employee(
      code: '=1+1',
      name: 'A, "B"',
      division: 'X',
      siteId: 'kng',
      shift: officeShift,
    );
    expect(
      recapCsv([Recap.of(e, const [])]).split('\r\n').last,
      startsWith('\'=1+1,"A, ""B""",X,0'),
    );
  });
}
