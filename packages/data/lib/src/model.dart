import 'package:tessera_core/tessera_core.dart';

/// All instants are naive WIB wall-clock times; [WorkSite.offsetHours] shifts
/// them for display at sites in another zone.
final class WorkSite {
  const WorkSite({
    required this.site,
    required this.shortName,
    required this.city,
    required this.center,
    this.zone = 'WIB',
    this.offsetHours = 0,
  });
  final Site site;
  final String shortName;
  final String city;
  final LatLng center;
  final String zone;
  final int offsetHours;

  String get id => site.id;
  String get name => site.name;

  DateTime localTime(DateTime wib) => wib.add(Duration(hours: offsetHours));

  WorkSite withFence(Geofence fence) => WorkSite(
        site: Site(id: site.id, name: site.name, fence: fence, maxAccuracyM: site.maxAccuracyM),
        shortName: shortName,
        city: city,
        center: center,
        zone: zone,
        offsetHours: offsetHours,
      );
}

final class Employee {
  const Employee({
    required this.code,
    required this.name,
    required this.division,
    required this.siteId,
    required this.shift,
  });
  final String code;
  final String name;
  final String division;
  final String siteId;
  final Shift shift;

  String get firstName => name.split(' ').first;

  String get initials {
    final parts = name.split(' ');
    return parts.length == 1 ? parts.first[0] : '${parts.first[0]}${parts.last[0]}';
  }
}

final class AttemptRecord {
  const AttemptRecord({
    required this.id,
    required this.employeeCode,
    required this.siteId,
    required this.at,
    required this.input,
    required this.verdict,
    required this.device,
  });
  final String id;
  final String employeeCode;
  final String siteId;
  final DateTime at;
  final AttemptInput input;
  final Verdict verdict;
  final String device;

  bool get accepted => verdict.decision == Decision.accepted;
}

final class WorkDay {
  const WorkDay({
    required this.date,
    required this.outcome,
    this.checkIn,
    this.checkOut,
    this.corrected = false,
  });
  final DateTime date;
  final DayOutcome outcome;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final bool corrected;
}

enum CorrectionStatus { pending, approved, rejected }

final class Correction {
  const Correction({
    required this.id,
    required this.employeeCode,
    required this.date,
    required this.proposedCheckIn,
    required this.reason,
    required this.submittedAt,
    this.status = CorrectionStatus.pending,
    this.attemptId,
  });
  final String id;
  final String employeeCode;
  final DateTime date;
  final DateTime proposedCheckIn;
  final String reason;
  final DateTime submittedAt;
  final CorrectionStatus status;
  final String? attemptId;

  Correction withStatus(CorrectionStatus next) => Correction(
        id: id,
        employeeCode: employeeCode,
        date: date,
        proposedCheckIn: proposedCheckIn,
        reason: reason,
        submittedAt: submittedAt,
        status: next,
        attemptId: attemptId,
      );
}

final class AuditEntry {
  const AuditEntry({
    required this.at,
    required this.actor,
    required this.action,
    required this.detail,
  });
  final DateTime at;
  final String actor;
  final String action;
  final String detail;
}
