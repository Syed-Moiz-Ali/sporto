// Strict, read-only mapping helpers for Booking History / Booking Detail
// (Figma 100/101/103/106/108 and the Live/Upcoming/Completed booking titles
// 36/37/38). Every value comes from a real API field; missing fields resolve
// to empty/null so the UI omits them instead of fabricating sample data.
import 'package:referee_data/referee_data.dart';

import '../bookings/bookings_common.dart';

enum BookingHistoryFilter { all, accepted, completed, declined, expired }

extension BookingHistoryFilterX on BookingHistoryFilter {
  String get label => switch (this) {
        BookingHistoryFilter.all => 'All',
        BookingHistoryFilter.accepted => 'Accepted',
        BookingHistoryFilter.completed => 'Completed',
        BookingHistoryFilter.declined => 'Declined',
        BookingHistoryFilter.expired => 'Expired',
      };
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

List<Map<String, dynamic>> _rawMaps(RefereeMatchResponse match) => [
      match.raw,
      _asMap(match.raw['booking']),
      _asMap(match.raw['match']),
      _asMap(match.raw['assignment']),
    ];

bool _meaningful(Object? value) {
  if (value == null || value is Map || value is List) return false;
  final text = value.toString().trim();
  return text.isNotEmpty && text.toLowerCase() != 'null';
}

String _firstRawString(
  RefereeMatchResponse match,
  List<String> keys,
) {
  for (final map in _rawMaps(match)) {
    for (final key in keys) {
      final value = map[key];
      if (_meaningful(value)) return value.toString().trim();
    }
  }
  return '';
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString().trim() ?? '');
}

String historyBookingStatusRaw(RefereeMatchResponse match) {
  final status = _firstRawString(
    match,
    const [
      'booking_status',
      'booking_display_status',
      'display_status',
      'status_text',
    ],
  );
  if (status.isNotEmpty) return status.toUpperCase();
  final label = match.statusLabel?.trim() ?? '';
  if (label.isNotEmpty) return label.toUpperCase();
  return match.displayStatus.trim().toUpperCase();
}

bool historyIsExpired(RefereeMatchResponse match) =>
    historyBookingStatusRaw(match).contains('EXPIR');

bool historyIsDeclined(RefereeMatchResponse match) {
  final status = historyBookingStatusRaw(match);
  return status.contains('DECLIN') || status.contains('REJECT');
}

bool historyIsCancelled(RefereeMatchResponse match) =>
    historyBookingStatusRaw(match).contains('CANCEL');

bool historyIsTerminal(RefereeMatchResponse match) =>
    historyIsExpired(match) ||
    historyIsDeclined(match) ||
    historyIsCancelled(match);

bool historyIsCompleted(RefereeMatchResponse match) {
  if (historyIsTerminal(match)) return false;
  final status = historyBookingStatusRaw(match);
  if (status.contains('COMPLETE') || status.contains('FINISH')) return true;
  final labels = status.split(RegExp(r'[^A-Z]+'));
  return labels.contains('END') || labels.contains('ENDED');
}

bool historyIsLive(RefereeMatchResponse match) {
  if (historyIsTerminal(match) || historyIsCompleted(match)) return false;
  if (match.raw['is_live'] == true) return true;
  final status = historyBookingStatusRaw(match);
  return status.contains('ONGOING') ||
      status.contains('LIVE') ||
      status.contains('STARTED') ||
      status.contains('PROGRESS') ||
      status.contains('ACTIVE');
}

bool historyIsAccepted(RefereeMatchResponse match) =>
    !historyIsTerminal(match) && !historyIsCompleted(match);

String historyStatusLabel(RefereeMatchResponse match) {
  if (historyIsExpired(match)) return 'Expired';
  if (historyIsDeclined(match)) return 'Declined';
  if (historyIsCancelled(match)) return 'Cancelled';
  if (historyIsCompleted(match)) return 'Completed';
  if (historyIsLive(match)) return 'Live';
  return 'Accepted';
}

bool historyMatchesFilter(
  RefereeMatchResponse match,
  BookingHistoryFilter filter,
) {
  return switch (filter) {
    BookingHistoryFilter.all => true,
    BookingHistoryFilter.accepted => historyIsAccepted(match),
    BookingHistoryFilter.completed => historyIsCompleted(match),
    BookingHistoryFilter.declined =>
      historyIsDeclined(match) || historyIsCancelled(match),
    BookingHistoryFilter.expired => historyIsExpired(match),
  };
}

String historyPaymentStatusRaw(RefereeMatchResponse match) => _firstRawString(
      match,
      const ['payment_status', 'payment_state'],
    );

String historyEarningStatusRaw(RefereeMatchResponse match) => _firstRawString(
      match,
      const ['earning_status', 'earning_state'],
    );

String historyBookingReason(RefereeMatchResponse match) {
  return _firstRawString(
    match,
    const [
      'decline_reason',
      'declined_reason',
      'rejection_reason',
      'reject_reason',
      'cancellation_reason',
      'cancellation_notes',
      'cancel_reason',
      'expiry_reason',
      'expired_reason',
      'terminal_reason',
      'status_reason',
      'reason',
    ],
  );
}

String _nameFromAny(Object? value) {
  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    for (final key in const [
      'name',
      'team_name',
      'display_name',
      'title',
    ]) {
      final name = map[key];
      if (_meaningful(name)) return name.toString().trim();
    }
    return '';
  }
  if (!_meaningful(value)) return '';
  return value.toString().trim();
}

String _teamName(RefereeMatchResponse match, String side) {
  final keys = side == 'a'
      ? const ['team_a', 'team1', 'home_team', 'team_a_name']
      : const ['team_b', 'team2', 'away_team', 'team_b_name'];
  final raw = _firstRawString(match, keys);
  if (raw.isNotEmpty) return raw;
  for (final map in _rawMaps(match)) {
    for (final key in keys) {
      final name = _nameFromAny(map[key]);
      if (name.isNotEmpty) return name;
    }
  }
  final modelName = side == 'a' ? match.teamA?.name : match.teamB?.name;
  final trimmed = modelName?.trim() ?? '';
  if (trimmed.isEmpty) return '';
  if (trimmed == 'Team A' || trimmed == 'Team B' || trimmed == 'Booking') {
    return '';
  }
  return trimmed;
}

String historyTeamA(RefereeMatchResponse match) => _teamName(match, 'a');

String historyTeamB(RefereeMatchResponse match) => _teamName(match, 'b');

String historyPrimaryTitle(RefereeMatchResponse match) {
  final a = historyTeamA(match);
  final b = historyTeamB(match);
  if (a.isNotEmpty && b.isNotEmpty && a != b) return '$a Vs $b';
  if (a.isNotEmpty) return a;
  if (b.isNotEmpty) return b;
  final customer = bookingCustomerName(match);
  if (customer.isNotEmpty) return customer;
  final tournament = bookingTournamentName(match);
  if (tournament.isNotEmpty) return tournament;
  final code = bookingCode(match);
  if (code.isNotEmpty) return code;
  return 'Booking #${match.id}';
}

String historySubtitle(RefereeMatchResponse match) {
  final tournament = bookingTournamentName(match);
  if (tournament.isEmpty) return '';
  final primary = historyPrimaryTitle(match);
  if (tournament.toLowerCase() == primary.toLowerCase()) return '';
  final teamsA = historyTeamA(match);
  final teamsB = historyTeamB(match);
  if (teamsA.isEmpty && teamsB.isEmpty) return '';
  return tournament;
}

/// Compact real duration label (`2 hr`, `1 hr 30 min`) or null when unknown.
String? formatBookingMinutes(int? minutes) {
  if (minutes == null || minutes <= 0) return null;
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours == 0) return '$mins min';
  if (mins == 0) return '$hours hr';
  return '$hours hr $mins min';
}

class BookingGroupSummary {
  const BookingGroupSummary({
    this.groupId,
    this.originalBookingId,
    this.activeServiceBookingId,
    this.originalDurationMinutes,
    this.extensionDurationMinutes,
    this.totalConfirmedDurationMinutes,
  });

  final int? groupId;
  final int? originalBookingId;
  final int? activeServiceBookingId;
  final int? originalDurationMinutes;
  final int? extensionDurationMinutes;
  final int? totalConfirmedDurationMinutes;

  bool get hasDetails =>
      groupId != null ||
      originalBookingId != null ||
      activeServiceBookingId != null ||
      originalDurationMinutes != null ||
      extensionDurationMinutes != null ||
      totalConfirmedDurationMinutes != null;
}

BookingGroupSummary? historyBookingGroup(RefereeMatchResponse match) {
  Map<String, dynamic>? group;
  for (final map in _rawMaps(match)) {
    final candidate = map['booking_group'];
    if (candidate is Map && candidate.isNotEmpty) {
      group = Map<String, dynamic>.from(candidate);
      break;
    }
  }
  if (group == null) return null;
  final originalMap = _asMap(group['original']);
  final originalBookingId = _asInt(group['original_booking_id']) ??
      _asInt(originalMap['booking_id']) ??
      _asInt(_asMap(group['original_booking'])['booking_id']);
  final summary = BookingGroupSummary(
    groupId: _asInt(group['booking_group_id'] ?? group['id']),
    originalBookingId: originalBookingId,
    activeServiceBookingId: _asInt(group['active_service_booking_id']),
    originalDurationMinutes: _asInt(group['original_duration_minutes']),
    extensionDurationMinutes: _asInt(group['extension_duration_minutes']),
    totalConfirmedDurationMinutes:
        _asInt(group['total_confirmed_duration_minutes']),
  );
  return summary.hasDetails ? summary : null;
}

bool historyIsExtension(RefereeMatchResponse match) {
  for (final map in _rawMaps(match)) {
    if (map['is_extension'] == true) return true;
    if (_asInt(map['extension_of_booking_id']) != null) return true;
  }
  return false;
}

int? historyParentBookingId(RefereeMatchResponse match) {
  for (final map in _rawMaps(match)) {
    final id = _asInt(map['extension_of_booking_id']);
    if (id != null) return id;
  }
  return null;
}

class BookingHistoryEntry {
  const BookingHistoryEntry.group(this.group) : booking = null;
  const BookingHistoryEntry.item(this.booking) : group = null;

  final BookingGroupSummary? group;
  final RefereeMatchResponse? booking;
}

/// Groups cards only when the API actually returned `booking_group`. Each
/// individual booking stays in the list with its own ID and actions.
List<BookingHistoryEntry> buildHistoryEntries(
  List<RefereeMatchResponse> items,
) {
  final order = <Object>[];
  final grouped = <int, List<RefereeMatchResponse>>{};
  final summaries = <int, BookingGroupSummary>{};
  final singles = <String, RefereeMatchResponse>{};
  var singleSeq = 0;

  for (final item in items) {
    final summary = historyBookingGroup(item);
    final groupId = summary?.groupId;
    if (summary != null && groupId != null) {
      summaries[groupId] = summary;
      if (!grouped.containsKey(groupId)) {
        order.add(groupId);
        grouped[groupId] = [];
      }
      grouped[groupId]!.add(item);
    } else {
      final key = 'single:${singleSeq++}';
      order.add(key);
      singles[key] = item;
    }
  }

  final entries = <BookingHistoryEntry>[];
  for (final key in order) {
    if (key is int) {
      entries.add(BookingHistoryEntry.group(summaries[key]!));
      for (final item in grouped[key]!) {
        entries.add(BookingHistoryEntry.item(item));
      }
    } else {
      entries.add(BookingHistoryEntry.item(singles[key as String]!));
    }
  }
  return entries;
}

class BookingHistoryStats {
  const BookingHistoryStats({
    required this.total,
    required this.completed,
    required this.declined,
    required this.earned,
  });

  final int total;
  final int completed;
  final int declined;
  final int? earned;
}

BookingHistoryStats computeHistoryStats(List<RefereeMatchResponse> items) {
  var completed = 0;
  var declined = 0;
  var earned = 0;
  var hasEarned = false;
  for (final item in items) {
    if (historyIsCompleted(item)) {
      completed++;
      final fee = bookingFeeValue(item);
      if (fee != null) {
        earned += fee;
        hasEarned = true;
      }
    } else if (historyIsDeclined(item) || historyIsCancelled(item)) {
      declined++;
    }
  }
  return BookingHistoryStats(
    total: items.length,
    completed: completed,
    declined: declined,
    earned: hasEarned ? earned : null,
  );
}

String formatRupeeAmount(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
  }
  return '\u20B9$buffer';
}

String humanizeApiStatus(String? raw) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty) return '';
  final normalized = text.replaceAll('_', ' ').toLowerCase();
  switch (text.toUpperCase()) {
    case 'SUCCESS':
      return 'Paid';
    case 'PENDING':
      return 'Pending';
    case 'FAILED':
      return 'Failed';
    case 'REFUNDED':
      return 'Refunded';
    case 'PAID':
      return 'Paid';
    case 'PAYOUT_PENDING':
      return 'Payout pending';
    case 'EXPECTED_NOT_PAID':
      return 'Expected (not paid)';
    case 'SIMULATED_UNFUNDED':
      return 'Simulated (unfunded)';
  }
  return normalized.isEmpty
      ? ''
      : '${normalized[0].toUpperCase()}${normalized.substring(1)}';
}

String? formatIsoDateTime(Object? raw) {
  final date = parseFlexibleDateTime(raw);
  if (date == null) return null;
  return formatCompletedDateTime(date);
}
