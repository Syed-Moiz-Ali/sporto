import 'package:partner_data/partner_data.dart';

/// Formatting helpers for the partner home redesign. Every helper returns
/// `null` when the backing value is absent so the UI can omit the segment
/// instead of inventing sample copy (times, team counts, amounts).

/// Formats a number as Indian-grouped rupees, e.g. 120400 -> "₹1,20,400".
String formatInr(num value) {
  final isInt = value == value.roundToDouble();
  final sign = value < 0 ? '-' : '';
  final abs = value.abs();
  final intPart = abs.floor().toString();
  var grouped = intPart;
  if (intPart.length > 3) {
    final tail = intPart.substring(intPart.length - 3);
    var head = intPart.substring(0, intPart.length - 3);
    final parts = <String>[];
    while (head.length > 2) {
      parts.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    parts.insert(0, head);
    grouped = '${parts.join(',')},$tail';
  }
  if (isInt) return '$sign₹$grouped';
  final decimals = (abs - abs.floor())
      .toStringAsFixed(2)
      .substring(1)
      .replaceAll(RegExp(r'0+$'), '');
  return '$sign₹$grouped$decimals';
}

/// Numeric revenue from the dashboard summary, mirroring
/// [PartnerDashboard.revenueLabel] parsing. `null` when the API sent none.
num? dashboardRevenueAmount(PartnerDashboard? dashboard) {
  if (dashboard == null) return null;
  final raw =
      dashboard.summary['revenue'] ?? dashboard.summary['total_revenue'];
  final amount = raw is Map ? raw['amount'] : raw;
  if (amount is num) return amount;
  return num.tryParse('$amount');
}

String? sportNameOf(PartnerTournamentResponse t) {
  final fromApi = t.sport?.name.trim();
  if (fromApi != null && fromApi.isNotEmpty) return fromApi;
  return const {
    1: 'Cricket',
    2: 'Football',
    3: 'Basketball',
    4: 'Volleyball',
    5: 'Badminton',
  }[t.sportId];
}

String initialsOf(String name) {
  final words = name.trim().split(' ').where((w) => w.isNotEmpty).toList();
  if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase();
  if (words.isEmpty) return '';
  final w = words.first;
  return w.substring(0, w.length.clamp(0, 2)).toUpperCase();
}

const _months = [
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

String _timeOf(DateTime dt) {
  final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
  final period = dt.hour >= 12 ? 'PM' : 'AM';
  return '${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period';
}

String? _dateOf(DateTime dt) => '${dt.day} ${_months[dt.month - 1]} ${dt.year}';

String? _tryTimeOnly(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed != null) return _timeOf(parsed.toLocal());
  final parts = raw.split(':');
  if (parts.length >= 2) {
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h != null && m != null) {
      final displayHour = h == 0 ? 12 : (h > 12 ? h - 12 : h);
      return '${displayHour.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} ${h >= 12 ? 'PM' : 'AM'}';
    }
  }
  return null;
}

/// "10:00 AM, 26 July 2026" style label from venue start time/date or the
/// tournament start. `null` when the API provided no usable time.
String? matchDateTimeLabel(PartnerTournamentResponse t) {
  final venue = t.tournamentVenues.isNotEmpty ? t.tournamentVenues.first : null;
  final venueStart = venue?.startTime;
  if (venueStart != null && venueStart.isNotEmpty) {
    final time = _tryTimeOnly(venueStart) ?? venueStart;
    final dateRaw = venue?.date ?? t.tournamentStartAt;
    final parsed = dateRaw != null ? DateTime.tryParse(dateRaw) : null;
    return parsed != null ? '$time, ${_dateOf(parsed.toLocal())}' : time;
  }
  final raw = t.tournamentStartAt;
  if (raw != null && raw.isNotEmpty) {
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt != null) return '${_timeOf(dt)}, ${_dateOf(dt)}';
  }
  return null;
}

/// "25 mins" / "2 hrs" / "Started" relative label. `null` when no start time.
String? startInLabel(PartnerTournamentResponse t) {
  final venue = t.tournamentVenues.isNotEmpty ? t.tournamentVenues.first : null;
  final raw = venue?.startTime ?? t.tournamentStartAt;
  if (raw == null || raw.isEmpty) return null;
  final dt = DateTime.tryParse(raw);
  if (dt == null) return null;
  final diff = dt.difference(DateTime.now());
  if (diff.isNegative) return 'Started';
  if (diff.inDays > 0) return '${diff.inDays} days';
  if (diff.inHours > 0) return '${diff.inHours} hrs';
  final mins = diff.inMinutes < 1 ? 1 : diff.inMinutes;
  return '$mins mins';
}

String? teamsLabel(PartnerTournamentResponse t) {
  final max = t.maximumTeams;
  if (max != null) return '$max Teams';
  final reg = t.registeredTeams;
  if (reg != null) return '$reg Teams registered';
  return null;
}
