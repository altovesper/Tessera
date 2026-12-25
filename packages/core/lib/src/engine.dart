import 'format.dart';
import 'model.dart';

/// Runs the checks of one attempt in order and explains the outcome.
///
/// The first hard failure stops the run; the remaining checks are kept as
/// skipped so the receipt still shows what would have been checked.
Verdict evaluate({required AttemptInput input, required Site site, required Policy policy}) {
  final checks = <VerificationCheck>[];
  final planned = [
    CheckKind.gpsAccuracy,
    CheckKind.mockLocation,
    CheckKind.geofence,
    CheckKind.deviceIntegrity,
    if (input.method == Method.face) ...[
      CheckKind.livenessActive,
      CheckKind.livenessPassive,
      CheckKind.faceMatch,
    ],
  ];

  Verdict reject(String code, String headline, String nextStep) {
    for (final kind in planned.skip(checks.length)) {
      checks.add(
        VerificationCheck(
          kind: kind,
          result: CheckResult.skipped,
          explanation: 'Tidak diperiksa karena pemeriksaan sebelumnya gagal.',
        ),
      );
    }
    return Verdict(
      decision: Decision.rejected,
      confidence: Confidence.low,
      checks: List.unmodifiable(checks),
      headline: headline,
      reasonCode: code,
      nextStep: nextStep,
    );
  }

  if (input.method == Method.button && policy.requireFace) {
    return reject(
      'face_required',
      'Divisi ini wajib absen dengan wajah.',
      'Pilih Absen dengan wajah.',
    );
  }

  final loc = input.location;
  final maxAcc = site.maxAccuracyM ?? policy.defaultMaxAccuracyM;
  final accOk = loc.accuracyM <= maxAcc;
  checks.add(
    VerificationCheck(
      kind: CheckKind.gpsAccuracy,
      result: accOk ? CheckResult.pass : CheckResult.fail,
      score: loc.accuracyM,
      threshold: maxAcc,
      explanation: accOk
          ? 'Akurasi lokasi ${meters(loc.accuracyM)}, batasnya ${meters(maxAcc)}.'
          : 'Akurasi lokasi ${meters(loc.accuracyM)}, lebih buruk dari batas ${meters(maxAcc)}.',
    ),
  );
  if (!accOk) {
    return reject(
      'gps_inaccurate',
      'Lokasi belum cukup akurat.',
      'Pindah ke dekat jendela atau area terbuka, lalu coba lagi.',
    );
  }

  checks.add(
    VerificationCheck(
      kind: CheckKind.mockLocation,
      result: loc.mocked ? CheckResult.fail : CheckResult.pass,
      explanation: loc.mocked
          ? 'Perangkat melaporkan lokasi dari aplikasi pemalsu lokasi.'
          : switch (loc.source) {
              LocationSource.simulated => 'Lokasi berasal dari simulator demo.',
              _ => 'Tidak ada tanda lokasi palsu.',
            },
    ),
  );
  if (loc.mocked) {
    return reject(
      'mock_location',
      'Lokasi palsu terdeteksi.',
      'Matikan aplikasi pemalsu lokasi, lalu coba lagi.',
    );
  }

  final d = site.fence.signedDistanceM(loc.position);
  final inside = d <= 0;
  checks.add(
    VerificationCheck(
      kind: CheckKind.geofence,
      result: inside ? CheckResult.pass : CheckResult.fail,
      score: d,
      threshold: 0,
      explanation: inside
          ? 'Di dalam area ${site.name}.'
          : '${meters(d)} di luar area ${site.name}.',
    ),
  );
  if (!inside) {
    return reject(
      'outside_geofence',
      '${meters(d)} di luar area ${site.name}.',
      'Masuk ke area kerja, atau ajukan koreksi bila sedang tugas luar.',
    );
  }

  final integrity = input.deviceIntegrityOk;
  final integrityFail = integrity == false && policy.rejectFailedIntegrity;
  checks.add(
    VerificationCheck(
      kind: CheckKind.deviceIntegrity,
      result: switch (integrity) {
        null => CheckResult.skipped,
        true => CheckResult.pass,
        false => policy.rejectFailedIntegrity ? CheckResult.fail : CheckResult.review,
      },
      explanation: switch (integrity) {
        null => 'Integritas perangkat tidak bisa diperiksa di browser.',
        true => 'Perangkat tidak di-root dan bukan emulator.',
        false => 'Perangkat di-root, emulator, atau aplikasinya diubah.',
      },
    ),
  );
  if (integrityFail) {
    return reject(
      'device_integrity',
      'Perangkat ini tidak bisa dipakai untuk absen.',
      'Gunakan ponsel kerja yang tidak di-root, atau hubungi HR.',
    );
  }

  if (input.method == Method.button) {
    return Verdict(
      decision: Decision.accepted,
      confidence: Confidence.low,
      checks: List.unmodifiable(checks),
      headline: 'Absen diterima dengan tombol.',
    );
  }

  final live = input.liveness;
  final liveOk = live != null && live.passed;
  checks.add(
    VerificationCheck(
      kind: CheckKind.livenessActive,
      result: liveOk ? CheckResult.pass : CheckResult.fail,
      score: live?.completed.toDouble(),
      threshold: live?.challenges.length.toDouble(),
      explanation: live == null
          ? 'Tantangan gerak tidak dijalankan.'
          : liveOk
          ? '${live.challenges.length} tantangan acak selesai dalam ${seconds(live.durationMs)}.'
          : '${live.completed} dari ${live.challenges.length} tantangan selesai sebelum waktu habis.',
    ),
  );
  if (!liveOk) {
    return reject(
      'liveness_failed',
      'Tantangan gerak belum selesai.',
      'Ikuti petunjuk di layar, misalnya kedipkan mata atau tengok ke kiri.',
    );
  }

  final spoof = input.passiveLivenessScore ?? 0;
  final spoofOk = spoof >= policy.passiveLivenessThreshold;
  checks.add(
    VerificationCheck(
      kind: CheckKind.livenessPassive,
      result: spoofOk ? CheckResult.pass : CheckResult.fail,
      score: spoof,
      threshold: policy.passiveLivenessThreshold,
      explanation: spoofOk
          ? 'Wajah asli, skor ${score(spoof)} dari batas ${score(policy.passiveLivenessThreshold)}.'
          : 'Terlihat seperti foto atau layar, skor ${score(spoof)} di bawah batas ${score(policy.passiveLivenessThreshold)}.',
    ),
  );
  if (!spoofOk) {
    return reject(
      'spoof_suspected',
      'Kamera melihat foto atau layar, bukan wajah langsung.',
      'Hadapkan wajahmu sendiri ke kamera, tanpa layar atau kertas di depannya.',
    );
  }

  final m = input.faceMatchScore ?? 0;
  final result = m >= policy.faceMatchThreshold
      ? CheckResult.pass
      : m >= policy.faceReviewFloor
      ? CheckResult.review
      : CheckResult.fail;
  checks.add(
    VerificationCheck(
      kind: CheckKind.faceMatch,
      result: result,
      score: m,
      threshold: policy.faceMatchThreshold,
      explanation: switch (result) {
        CheckResult.pass =>
          'Cocok dengan templat wajah, skor ${score(m)} dari ambang ${score(policy.faceMatchThreshold)}.',
        CheckResult.review =>
          'Skor ${score(m)} sedikit di bawah ambang ${score(policy.faceMatchThreshold)}; supervisor akan meninjau.',
        _ =>
          'Tidak cocok dengan templat wajah, skor ${score(m)} dari ambang ${score(policy.faceMatchThreshold)}.',
      },
    ),
  );
  return switch (result) {
    CheckResult.pass => Verdict(
      decision: Decision.accepted,
      confidence: integrity == true ? Confidence.veryHigh : Confidence.high,
      checks: List.unmodifiable(checks),
      headline: 'Absen diterima.',
    ),
    CheckResult.review => Verdict(
      decision: Decision.needsReview,
      confidence: Confidence.medium,
      checks: List.unmodifiable(checks),
      headline: 'Absen tercatat dan menunggu tinjauan.',
      reasonCode: 'face_review',
      nextStep: 'Tidak perlu absen ulang. Kamu akan diberi tahu hasil tinjauannya.',
    ),
    _ => reject(
      'face_mismatch',
      'Wajah tidak cocok dengan pemilik akun.',
      'Coba lagi dengan cahaya cukup dari depan. Bila tetap gagal, minta HR mendaftarkan ulang wajahmu.',
    ),
  };
}
