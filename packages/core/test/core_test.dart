import 'dart:math' as math;

import 'package:tessera_core/tessera_core.dart';
import 'package:test/test.dart';

const hq = LatLng(-6.2297, 106.8295);

// Offset a point north by [m] metres.
LatLng north(LatLng p, double m) => LatLng(p.lat + m / 111195.0, p.lng);

final site = Site(id: 'hq', name: 'Kantor Pusat Kuningan', fence: const CircleFence(hq, 100));

AttemptInput face({
  LatLng position = hq,
  double accuracy = 12,
  bool mocked = false,
  bool? integrity = true,
  int completed = 2,
  double spoof = 0.95,
  double match = 0.52,
}) => AttemptInput(
  direction: Direction.checkIn,
  method: Method.face,
  location: LocationSample(position: position, accuracyM: accuracy, mocked: mocked),
  deviceIntegrityOk: integrity,
  liveness: LivenessOutcome(
    challenges: const [LivenessChallenge.blink, LivenessChallenge.turnLeft],
    completed: completed,
    durationMs: 3400,
  ),
  passiveLivenessScore: spoof,
  faceMatchScore: match,
);

void main() {
  group('geo', () {
    test('haversine matches a known distance', () {
      // Monas to Bundaran HI is roughly 2.3 km.
      final d = haversineM(const LatLng(-6.1754, 106.8272), const LatLng(-6.1950, 106.8230));
      expect(d, closeTo(2230, 80));
    });

    test('circle distance is signed', () {
      const fence = CircleFence(hq, 100);
      expect(fence.signedDistanceM(north(hq, 40)), closeTo(-60, 1));
      expect(fence.signedDistanceM(north(hq, 240)), closeTo(140, 1));
    });

    test('polygon reports distance to the nearest edge', () {
      // About 200 m square centred on hq.
      const h = 100 / 111195.0;
      final poly = PolygonFence([
        LatLng(hq.lat - h, hq.lng - h),
        LatLng(hq.lat - h, hq.lng + h),
        LatLng(hq.lat + h, hq.lng + h),
        LatLng(hq.lat + h, hq.lng - h),
      ]);
      expect(poly.contains(hq), isTrue);
      expect(poly.signedDistanceM(hq), closeTo(-99.4, 1.5));
      expect(poly.signedDistanceM(north(hq, 150)), closeTo(50, 1.5));
    });

    test('random points agree between contains and signed distance', () {
      final rnd = math.Random(7);
      const fence = CircleFence(hq, 100);
      for (var i = 0; i < 500; i++) {
        final p = north(hq, rnd.nextDouble() * 400 - 200);
        expect(fence.contains(p), fence.signedDistanceM(p) <= 0);
      }
    });
  });

  group('engine', () {
    const policy = Policy();

    test('a clean face attempt is accepted with very high confidence', () {
      final v = evaluate(input: face(), site: site, policy: policy);
      expect(v.decision, Decision.accepted);
      expect(v.confidence, Confidence.veryHigh);
      expect(v.checks.map((c) => c.result), everyElement(CheckResult.pass));
      expect(v.checks, hasLength(7));
    });

    test('outside the area stops early and says how far', () {
      final v = evaluate(
        input: face(position: north(hq, 240)),
        site: site,
        policy: policy,
      );
      expect(v.decision, Decision.rejected);
      expect(v.reasonCode, 'outside_geofence');
      expect(v.headline, '140 m di luar area Kantor Pusat Kuningan.');
      expect(v.checks.where((c) => c.result == CheckResult.skipped), hasLength(4));
    });

    final table = <String, (AttemptInput, String)>{
      'poor gps': (face(accuracy: 80), 'gps_inaccurate'),
      'mock location': (face(mocked: true), 'mock_location'),
      'rooted device': (face(integrity: false), 'device_integrity'),
      'challenge timeout': (face(completed: 1), 'liveness_failed'),
      'photo held up': (face(spoof: 0.31), 'spoof_suspected'),
      'someone else': (face(match: 0.12), 'face_mismatch'),
    };
    table.forEach((name, row) {
      test('rejects: $name', () {
        final v = evaluate(input: row.$1, site: site, policy: policy);
        expect(v.decision, Decision.rejected);
        expect(v.reasonCode, row.$2);
        expect(v.nextStep, isNotEmpty);
      });
    });

    test('grey-zone match goes to review, not rejection', () {
      final v = evaluate(input: face(match: 0.33), site: site, policy: policy);
      expect(v.decision, Decision.needsReview);
      expect(v.confidence, Confidence.medium);
      expect(v.checks.last.explanation, contains('0,33'));
    });

    test('browser attempts without integrity data are high, not very high', () {
      final v = evaluate(input: face(integrity: null), site: site, policy: policy);
      expect(v.decision, Decision.accepted);
      expect(v.confidence, Confidence.high);
    });

    test('button is low confidence and refused where face is required', () {
      const input = AttemptInput(
        direction: Direction.checkIn,
        method: Method.button,
        location: LocationSample(position: hq, accuracyM: 10),
        deviceIntegrityOk: true,
      );
      expect(evaluate(input: input, site: site, policy: policy).confidence, Confidence.low);
      final v = evaluate(input: input, site: site, policy: policy.copyWith(requireFace: true));
      expect(v.reasonCode, 'face_required');
    });
  });

  group('schedule', () {
    const pagi = Shift(name: 'Pagi', startMinute: 8 * 60, endMinute: 17 * 60);
    const malam = Shift(name: 'Malam', startMinute: 22 * 60, endMinute: 6 * 60);

    test('within grace is present, after it is late by the full delay', () {
      expect(dayStatus(shift: pagi, checkInMinute: 8 * 60 + 9).status, DayStatus.present);
      final late = dayStatus(shift: pagi, checkInMinute: 8 * 60 + 17);
      expect(late.status, DayStatus.late);
      expect(late.lateMinutes, 17);
    });

    test('night shift handles midnight', () {
      expect(malam.crossesMidnight, isTrue);
      expect(dayStatus(shift: malam, checkInMinute: 21 * 60 + 50).status, DayStatus.present);
      expect(dayStatus(shift: malam, checkInMinute: 25).lateMinutes, 145);
    });

    test('leave and holiday win over missing check-in', () {
      expect(dayStatus(shift: pagi, onLeave: true).status, DayStatus.onLeave);
      expect(dayStatus(shift: pagi, holiday: true).status, DayStatus.holiday);
      expect(dayStatus(shift: pagi).status, DayStatus.absent);
    });
  });

  group('threshold impact', () {
    test('raising the threshold reports newly reviewed and rejected attempts', () {
      const current = Policy();
      final next = current.copyWith(faceMatchThreshold: 0.45, faceReviewFloor: 0.38);
      final r = previewThreshold(
        scores: const [0.60, 0.40, 0.36, 0.31, 0.20],
        current: current,
        next: next,
      );
      expect(r.total, 5);
      expect(r.newlyReview, 1); // 0.40
      expect(r.newlyRejected, 2); // 0.36, 0.31
      expect(r.changed, 3);
    });
  });

  group('format', () {
    test('Indonesian numbers', () {
      expect(meters(1204.4), '1,2 km');
      expect(meters(140.4), '140 m');
      expect(score(0.363), '0,36');
      expect(count(1204), '1.204');
      expect(clock(7, 5), '07.05');
      expect(seconds(3400), '3,4 detik');
    });
  });
}
