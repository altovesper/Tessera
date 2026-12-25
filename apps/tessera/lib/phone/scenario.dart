import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import 'portrait.dart';

/// What the visitor lets happen in front of the simulated camera.
enum Scenario {
  own('Wajah Dewi', 'Orang dan tempatnya benar', Subject.dewi),
  replay('Video di layar ponsel', 'Rekaman Dewi di depan kamera', Subject.photo),
  stranger('Orang lain', 'Rekan kerja mencoba titip absen', Subject.stranger),
  outside('Dewi di luar area', '140 m dari pagar gudang', Subject.dewi, Setting.fence),
  weakGps('Sinyal GPS lemah', 'Di bawah atap baja, akurasi 85 m', Subject.dewi, Setting.weakSignal),
  unsure('Cahaya buruk', 'Skor jatuh sedikit di bawah ambang', Subject.dewi, Setting.dark);

  const Scenario(this.title, this.detail, this.subject, [this.setting = Setting.plain]);
  final String title;
  final String detail;
  final Subject subject;
  final Setting setting;

  AttemptInput input(AttendanceStore store, {Method method = Method.face}) {
    final ws = store.site('ckr');
    // North of the warehouse fence; one degree of latitude is about 111,195 m.
    final outside = LatLng(ws.center.lat + 262 / 111195, ws.center.lng);
    final face = method == Method.face;
    return AttemptInput(
      direction: Direction.checkIn,
      method: method,
      location: LocationSample(
        position: this == Scenario.outside ? outside : ws.center,
        accuracyM: this == Scenario.weakGps ? 85 : 9,
        source: LocationSource.simulated,
      ),
      liveness: face
          ? const LivenessOutcome(
              challenges: [LivenessChallenge.blink, LivenessChallenge.turnLeft],
              completed: 2,
              durationMs: 3300,
            )
          : null,
      passiveLivenessScore: face ? (this == Scenario.replay ? 0.21 : 0.96) : null,
      faceMatchScore: !face
          ? null
          : switch (this) {
              // Just under whatever threshold HR has set.
              Scenario.unsure => store.policy.faceMatchThreshold - 0.02,
              Scenario.stranger => 0.14,
              _ => 0.64,
            },
    );
  }
}
