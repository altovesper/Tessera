/// A shift in local wall-clock minutes since midnight.
final class Shift {
  const Shift({
    required this.name,
    required this.startMinute,
    required this.endMinute,
    this.graceMinutes = 10,
  });
  final String name;
  final int startMinute;
  final int endMinute;
  final int graceMinutes;

  bool get crossesMidnight => endMinute <= startMinute;
}

enum DayStatus { present, late, onLeave, absent, holiday }

final class DayOutcome {
  const DayOutcome(this.status, {this.lateMinutes = 0});
  final DayStatus status;
  final int lateMinutes;
}

/// Status of one working day from the accepted check-in, in minutes since the
/// shift's own midnight. Night shifts that start before midnight may check in
/// up to [earlyWindow] minutes ahead without counting as the previous day.
DayOutcome dayStatus({
  required Shift shift,
  int? checkInMinute,
  bool onLeave = false,
  bool holiday = false,
  int earlyWindow = 120,
}) {
  if (holiday) return const DayOutcome(DayStatus.holiday);
  if (onLeave) return const DayOutcome(DayStatus.onLeave);
  if (checkInMinute == null) return const DayOutcome(DayStatus.absent);
  var delta = checkInMinute - shift.startMinute;
  // Normalize across midnight into (-12h, 12h].
  if (delta > 720) delta -= 1440;
  if (delta <= -720) delta += 1440;
  if (delta < -earlyWindow) return const DayOutcome(DayStatus.absent);
  final late = delta - shift.graceMinutes;
  return late > 0
      ? DayOutcome(DayStatus.late, lateMinutes: delta)
      : const DayOutcome(DayStatus.present);
}
