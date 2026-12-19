/// Small shared formatters for booking scheduled times (ISO strings as
/// returned by the partner booking APIs, e.g. `scheduled_end_at`).
///
/// Bookings are always quoted in `Asia/Kolkata`, so labels are rendered
/// from the IST wall clock (UTC+5:30) regardless of the device timezone:
/// the instant is shifted to UTC+5:30 and its components are formatted.
library;

/// Parses an ISO booking timestamp, or null when absent/invalid.
DateTime? parseBookingIso(String? iso) {
  if (iso == null || iso.trim().isEmpty) return null;
  return DateTime.tryParse(iso.trim());
}

/// [dt] expressed as Asia/Kolkata wall-clock components.
DateTime _istWallClock(DateTime dt) =>
    dt.toUtc().add(const Duration(hours: 5, minutes: 30));

/// `7:00 PM` clock label for [dt] in IST.
String bookingClockLabel(DateTime dt) {
  final ist = _istWallClock(dt);
  final hour12 =
      ist.hour == 0 ? 12 : (ist.hour > 12 ? ist.hour - 12 : ist.hour);
  final period = ist.hour >= 12 ? 'PM' : 'AM';
  final minute = ist.minute.toString().padLeft(2, '0');
  return '$hour12:$minute $period';
}

/// `7:00 PM` from [iso] (IST), or null when unparseable.
String? bookingTimeLabel(String? iso) {
  final dt = parseBookingIso(iso);
  return dt == null ? null : bookingClockLabel(dt);
}

/// `15 Dec 2026` date label from [iso] (IST), or null when unparseable.
String? bookingDateLabel(String? iso) {
  final dt = parseBookingIso(iso);
  if (dt == null) return null;
  final ist = _istWallClock(dt);
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${ist.day} ${months[ist.month - 1]} ${ist.year}';
}
