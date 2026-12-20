import 'package:partner_data/partner_data.dart';

import '../referee_management_screen.dart' show RefereeScheduleMatch;

/// Data plumbing for the standalone Referees tab (`redesign/refree_standalone_tab`).
///
/// The presentation is new, but the sources are the ones the app already uses:
/// * matches needing a referee: every tournament -> its matches
///   (`GET /partner/tournaments`, `GET /partner/tournaments/{id}/matches`),
///   mapped through the existing [RefereeScheduleMatch.fromApi].
/// * bookings awaiting a match: `GET /partner/referee/bookings`
///   ([PartnerRemoteDataSource.listPartnerBookings]) filtered to confirmed
///   bookings with no `match_id`.
/// * eligible referees for [Assign]: `POST /partner/referee/search` when the
///   booking carries a full slot, else `GET /partner/tournaments/{id}/referees`
///   (eligible) with the partner referee directory as fallback.

/// Local sort applied by the By Date / By Venue chips.
enum RefereeTabSort { none, date, venue }

/// Loads every not-yet-completed match of the partner's tournaments.
///
/// Mirrors the legacy referee-management aggregation (same API calls and the
/// same [RefereeScheduleMatch.fromApi] mapping) so the two surfaces never
/// disagree about a match.
Future<List<RefereeScheduleMatch>> loadNeedingRefereeMatches(
  PartnerRemoteDataSource remote,
) async {
  final tournaments = await remote.listTournamentsData();
  final matches = <RefereeScheduleMatch>[];
  for (final tournament in tournaments) {
    final list = await remote.listTournamentMatchesData(tournament.id);
    matches.addAll(
      list
          .where((match) => !match.isCompleted)
          .map((match) => RefereeScheduleMatch.fromApi(match, tournament)),
    );
  }
  return matches;
}

/// Reads the first non-empty text out of [keys] in a booking payload.
String? _firstText(Map<String, dynamic> raw, List<String> keys) {
  for (final key in keys) {
    final value = raw[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
  }
  return null;
}

int? _intValue(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().trim());
}

const List<String> _months = [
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

/// `2026-10-13…` -> `13 Oct 2026`; human strings pass through.
String? formatTabDate(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final parsed = DateTime.tryParse(raw.trim());
  if (parsed == null) return raw.trim();
  final local = parsed.toLocal();
  return '${local.day} ${_months[local.month - 1]} ${local.year}';
}

/// `17:00[:00]` -> `5:00 PM`; ISO datetimes -> their time; human strings pass.
String? formatTabTime(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final value = raw.trim();
  final parsed = DateTime.tryParse(value);
  if (parsed != null && value.contains('T')) {
    final local = parsed.toLocal();
    final hour12 = ((local.hour + 11) % 12) + 1;
    return '$hour12:${local.minute.toString().padLeft(2, '0')} '
        '${local.hour >= 12 ? 'PM' : 'AM'}';
  }
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(value);
  if (match == null) return value;
  final hour = int.parse(match.group(1)!);
  if (hour > 23) return value;
  return '${((hour + 11) % 12) + 1}:${match.group(2)} ${hour >= 12 ? 'PM' : 'AM'}';
}

/// `Today, 08:00 PM` / `Tomorrow, 08:00 PM` / `20 Dec, 08:00 PM` from the raw
/// match fields. Unparseable input falls back to the raw values joined, never
/// to invented copy.
///
/// [now] is injectable so time-aware labels stay testable and goldens stable.
String? formatMatchTimeLabel({
  String? date,
  String? time,
  DateTime? now,
}) {
  final dateValue = date?.trim() ?? '';
  final timeValue = time?.trim() ?? '';
  if (dateValue.isEmpty && timeValue.isEmpty) return null;

  DateTime? parsedDate = DateTime.tryParse(dateValue);
  final parsedTime = DateTime.tryParse(timeValue);

  int? hour;
  int? minute;
  if (parsedTime != null && timeValue.contains('T')) {
    hour = parsedTime.hour;
    minute = parsedTime.minute;
  } else {
    final match = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(timeValue);
    if (match != null) {
      final h = int.parse(match.group(1)!);
      if (h <= 23) {
        hour = h;
        minute = int.parse(match.group(2)!);
      }
    }
  }
  // A full ISO datetime in the time field can also carry the date.
  if (parsedDate == null && parsedTime != null && timeValue.contains('T')) {
    parsedDate = parsedTime;
  }
  String time12(int h, int m) {
    final h12 = ((h + 11) % 12) + 1;
    return '${h12.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
  }

  if (parsedDate == null) {
    if (hour != null && minute != null) return time12(hour, minute);
    final parts =
        [dateValue, timeValue].where((value) => value.isNotEmpty).toList();
    return parts.isEmpty ? null : parts.join(', ');
  }

  final day = DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);
  final diff = day.difference(today).inDays;
  final dayLabel = switch (diff) {
    0 => 'Today',
    1 => 'Tomorrow',
    _ => '${day.day} ${_months[day.month - 1]}',
  };
  if (hour == null) return dayLabel;
  return '$dayLabel, ${time12(hour, minute!)}';
}

/// A partner booking that is confirmed but not yet attached to a match.
///
/// Every getter reads a real field from the booking payload (`PartnerBooking`
/// keeps the full response in `raw`); nothing is synthesised. Getters return
/// null when the API did not send the value so the card can omit the segment.
class ReadyToAssignBooking {
  const ReadyToAssignBooking(this.booking);

  final PartnerBooking booking;

  Map<String, dynamic> get raw => booking.raw;

  int? get matchId => _intValue(raw['match_id']);

  /// Confirmed (not cancelled / pending payment / completed) and unassigned.
  bool get isReady {
    if (matchId != null) return false;
    final status =
        (booking.bookingStatus ?? booking.displayStatus ?? '').toUpperCase();
    const blocked = [
      'CANCEL',
      'PENDING',
      'COMPLETE',
      'EXPIRE',
      'REFUND',
      'FAILED',
    ];
    return !blocked.any(status.contains);
  }

  String get bookingNumber => booking.bookingNumber ?? '#${booking.id}';

  String get refereeName =>
      _firstText(raw, const ['referee_name', 'selected_referee_name']) ??
      'Referee';

  String? get sportName => _firstText(raw, const ['sport_name']);

  String? get venueName => _firstText(raw, const ['venue_name']);

  /// `Full Day` for daily bookings, else the real duration in hours/minutes.
  String? get durationLabel {
    final type = _firstText(raw, const ['booking_type'])?.toUpperCase();
    if (type == 'DAILY') return 'Full Day';
    final minutes = _intValue(raw['duration_minutes']);
    if (minutes == null || minutes <= 0) return null;
    if (minutes % 60 == 0) {
      final hours = minutes ~/ 60;
      return hours == 1 ? '1 Hour' : '$hours Hours';
    }
    return '$minutes Min';
  }

  String? get dateLabel =>
      formatTabDate(_firstText(raw, const ['booking_date'])) ??
      formatTabDate(_firstText(raw, const ['scheduled_start_at']));

  String? get timeLabel =>
      formatTabTime(_firstText(raw, const ['start_time'])) ??
      formatTabTime(_firstText(raw, const ['scheduled_start_at']));

  /// `Ongoing` while the session runs, otherwise `Upcoming` (the two pills the
  /// Figma shows on these rows).
  String get statusLabel {
    final status =
        (booking.bookingStatus ?? booking.displayStatus ?? '').toUpperCase();
    if (status.contains('ONGOING') || status.contains('START')) {
      return 'Ongoing';
    }
    return 'Upcoming';
  }

  bool get isOngoing => statusLabel == 'Ongoing';

  /// Sortable key for the By Date chip.
  DateTime? get sortDate => DateTime.tryParse(
        _firstText(raw, const ['scheduled_start_at', 'booking_date']) ?? '',
      );

  /// Sortable key for the By Venue chip.
  String get sortVenue => (venueName ?? '').toLowerCase();

  /// The slot fields `POST /partner/referee/search` needs, when the booking
  /// carries all of them.
  PartnerSearchSlot? get searchSlot {
    final sportId = _intValue(raw['sport_id']);
    final bookingDate = _firstText(raw, const ['booking_date']);
    final startTime = _firstText(raw, const ['start_time']);
    final duration = _intValue(raw['duration_minutes']);
    final venue = _firstText(raw, const ['venue_name']);
    final city = _firstText(raw, const ['city']);
    if (sportId == null ||
        bookingDate == null ||
        startTime == null ||
        duration == null ||
        venue == null ||
        city == null) {
      return null;
    }
    return PartnerSearchSlot(
      sportId: sportId,
      bookingDate: bookingDate,
      startTime: startTime,
      durationMinutes: duration,
      venueName: venue,
      city: city,
      bookingType: _firstText(raw, const ['booking_type']) ?? 'QUICK',
    );
  }
}

/// Slot needed by [PartnerRemoteDataSource.discoverAvailableReferees].
class PartnerSearchSlot {
  const PartnerSearchSlot({
    required this.sportId,
    required this.bookingDate,
    required this.startTime,
    required this.durationMinutes,
    required this.venueName,
    required this.city,
    required this.bookingType,
  });

  final int sportId;
  final String bookingDate;
  final String startTime;
  final int durationMinutes;
  final String venueName;
  final String city;
  final String bookingType;
}

/// Everything the success screen shows, captured from real state at the
/// moment the assign API confirms: the match being assigned, the referee that
/// was picked and, when the flow started from a booking, that booking.
class RefereeAssignmentResult {
  const RefereeAssignmentResult({
    required this.match,
    required this.refereeName,
    this.refereeId,
    this.bookingNumber,
    this.sportName,
    this.rating,
    this.experienceYears,
    this.level,
    this.matches,
    this.distanceKm,
    this.durationLabel,
  });

  final RefereeScheduleMatch match;
  final String refereeName;
  final int? refereeId;
  final String? bookingNumber;
  final String? sportName;
  final double? rating;
  final int? experienceYears;
  final int? level;
  final int? matches;
  final double? distanceKm;
  final String? durationLabel;
}

/// Case-insensitive local search over the strings a user can see.
bool matchesQuery(String query, Iterable<String?> values) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return true;
  return values.any(
    (value) => value != null && value.toLowerCase().contains(needle),
  );
}
