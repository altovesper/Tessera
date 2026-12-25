import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import 'theme.dart';

/// Every term shown on more than one surface lives here, so the console and the
/// phone can never drift apart.
const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des', //
];

String dayDate(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';
String shortDate(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]}';
String hm(DateTime d) => clock(d.hour, d.minute);
String hms(DateTime d) => '${hm(d)}.${d.second.toString().padLeft(2, '0')}';
String minuteOfDay(int m) => clock(m ~/ 60, m % 60);

String greeting(DateTime t) => switch (t.hour) {
  < 11 => 'Selamat pagi',
  < 15 => 'Selamat siang',
  < 18 => 'Selamat sore',
  _ => 'Selamat malam',
};

extension TodayStateLabel on TodayState {
  String get label => switch (this) {
    TodayState.upcoming => 'Sif belum mulai',
    TodayState.waiting => 'Belum absen',
    TodayState.rejected => 'Ditolak',
    TodayState.review => 'Perlu tinjau',
    TodayState.present => 'Hadir',
    TodayState.late => 'Terlambat',
    TodayState.onLeave => 'Izin',
  };

  Color get color => switch (this) {
    TodayState.present => C.pass,
    TodayState.late || TodayState.review => C.warn,
    TodayState.rejected => C.fail,
    _ => C.muted,
  };
}

extension DecisionLabel on Decision {
  String get label => switch (this) {
    Decision.accepted => 'Diterima',
    Decision.rejected => 'Ditolak',
    Decision.needsReview => 'Perlu tinjau',
  };
  Color get color => switch (this) {
    Decision.accepted => C.pass,
    Decision.rejected => C.fail,
    Decision.needsReview => C.warn,
  };
}

extension ConfidenceLabel on Confidence {
  String get label => switch (this) {
    Confidence.low => 'Rendah',
    Confidence.medium => 'Sedang',
    Confidence.high => 'Tinggi',
    Confidence.veryHigh => 'Sangat tinggi',
  };
}

extension CheckKindLabel on CheckKind {
  String get label => switch (this) {
    CheckKind.gpsAccuracy => 'Akurasi GPS',
    CheckKind.mockLocation => 'Keaslian lokasi',
    CheckKind.geofence => 'Area kerja',
    CheckKind.deviceIntegrity => 'Perangkat',
    CheckKind.livenessActive => 'Tantangan gerak',
    CheckKind.livenessPassive => 'Wajah asli',
    CheckKind.faceMatch => 'Kecocokan wajah',
  };
}

extension CheckResultIcon on CheckResult {
  IconData get icon => switch (this) {
    CheckResult.pass => LucideIcons.check,
    CheckResult.fail => LucideIcons.x,
    CheckResult.review => LucideIcons.eye,
    CheckResult.skipped => LucideIcons.minus,
  };
}

extension DayStatusLabel on DayStatus {
  String get label => switch (this) {
    DayStatus.present => 'Hadir',
    DayStatus.late => 'Terlambat',
    DayStatus.onLeave => 'Izin',
    DayStatus.absent => 'Alfa',
    DayStatus.holiday => 'Libur',
  };
  Color get color => switch (this) {
    DayStatus.present => C.pass,
    DayStatus.late => C.warn,
    DayStatus.absent => C.fail,
    _ => C.muted,
  };
}

extension ChallengeLabel on LivenessChallenge {
  String get prompt => switch (this) {
    LivenessChallenge.blink => 'Kedipkan mata',
    LivenessChallenge.turnLeft => 'Tengok ke kiri',
    LivenessChallenge.turnRight => 'Tengok ke kanan',
    LivenessChallenge.smile => 'Tersenyum',
  };
}
