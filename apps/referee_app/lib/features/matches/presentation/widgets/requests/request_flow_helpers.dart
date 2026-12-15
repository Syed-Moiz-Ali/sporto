// Strict field + state parsing for the request flow (Figma 07/08/09/10 and
// variants 11/14/16/17/19/20/107/109).
//
// Every value is read from real API fields (or derived from real values).
// Missing fields return empty/null so the UI hides them instead of showing
// Figma sample copy.
import 'package:referee_data/referee_data.dart';

import '../bookings/bookings_common.dart';
import '../bookings/bookings_request_card.dart' show extensionInfoFor;
import '../referee_request_widgets.dart' show requestDurationText;

enum RequestFlowState {
  pending,
  extensionPending,
  extensionAccepted,
  expired,
  declined,
  cancelled,
}

Map<String, dynamic> requestMapOf(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

bool requestHasValue(Object? value) {
  if (value == null) return false;
  if (value is Map || value is List) return false;
  final text = value.toString().trim();
  return text.isNotEmpty && text.toLowerCase() != 'null';
}

bool? _boolValue(Object? value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value == num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text.isEmpty || text == 'null') return null;
  if (text == 'true' || text == '1' || text == 'yes') return true;
  if (text == 'false' || text == '0' || text == 'no') return false;
  return null;
}

List<Map<String, dynamic>> _maps(RefereeMatchResponse request) {
  final raw = request.raw;
  final booking = requestMapOf(raw['booking']);
  final assignment = requestMapOf(raw['assignment']);
  return [
    raw,
    assignment,
    booking,
    requestMapOf(raw['extension_details']),
    requestMapOf(raw['extension']),
    requestMapOf(raw['extension_data']),
    requestMapOf(raw['actions']),
    requestMapOf(booking['extension_details']),
    requestMapOf(booking['extension']),
  ];
}

Object? _firstValue(
  RefereeMatchResponse request,
  List<String> keys, {
  bool allowBool = true,
}) {
  for (final map in _maps(request)) {
    for (final key in keys) {
      final value = map[key];
      if (allowBool && value is bool) {
        if (requestHasValue(value.toString())) return value;
      } else if (requestHasValue(value)) {
        return value;
      }
    }
  }
  return null;
}

bool? _firstBool(RefereeMatchResponse request, List<String> keys) {
  for (final map in _maps(request)) {
    for (final key in keys) {
      final value = _boolValue(map[key]);
      if (value != null) return value;
    }
  }
  return null;
}

int? _firstInt(RefereeMatchResponse request, List<String> keys) {
  for (final map in _maps(request)) {
    for (final key in keys) {
      final value = map[key];
      if (value == null) continue;
      final number = value is num
          ? value
          : num.tryParse(value.toString().trim().replaceAll(',', ''));
      if (number != null && number > 0) return number.round();
    }
  }
  return null;
}

DateTime? _firstDateTime(RefereeMatchResponse request, List<String> keys) {
  for (final map in _maps(request)) {
    for (final key in keys) {
      final value = map[key];
      if (!requestHasValue(value)) continue;
      final parsed = parseFlexibleDateTime(value);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

String? _firstText(RefereeMatchResponse request, List<String> keys) {
  for (final map in _maps(request)) {
    for (final key in keys) {
      final value = map[key];
      if (requestHasValue(value)) return value.toString().trim();
    }
  }
  return null;
}

String requestSportLabel(RefereeMatchResponse request) => bookingSport(request);

String requestCodeLabel(RefereeMatchResponse request) {
  for (final map in _maps(request)) {
    for (final key in const [
      'booking_number',
      'match_code',
      'fixture_code',
      'match_number',
      'code',
    ]) {
      final value = map[key];
      if (requestHasValue(value)) return value.toString().trim();
    }
  }
  final number = request.matchNumber?.trim();
  return number ?? '';
}

String requestSourceLabelStrict(RefereeMatchResponse request) =>
    bookingSourceLabel(request);

String requestClockLabel(RefereeMatchResponse request) =>
    bookingClockText(request);

String requestCustomerLabel(RefereeMatchResponse request) =>
    bookingCustomerName(request);

String requestTournamentLabel(RefereeMatchResponse request) =>
    bookingTournamentName(request);

String requestVenueLabel(RefereeMatchResponse request) =>
    bookingVenueTitle(request);

String requestLocationLabel(RefereeMatchResponse request) =>
    bookingAddressText(request);

String? requestDistanceLabel(RefereeMatchResponse request) =>
    bookingDistanceText(request);

String? requestFeeLabel(RefereeMatchResponse request) =>
    bookingFeeText(request);

String requestDateLabel(RefereeMatchResponse request) =>
    bookingDateLabel(request);

String requestStartTimeLabel(RefereeMatchResponse request) {
  final start = bookingStartWithTime(request);
  if (start != null) return formatTime12(start);
  final raw = _firstText(
    request,
    const ['local_start_time', 'start_time', 'display_start_time'],
  );
  if (raw != null) {
    final formatted = formatRawTime12(raw);
    if (formatted != null) return formatted;
  }
  final fallback = request.startTime;
  if (fallback != null && fallback.trim().isNotEmpty) {
    final formatted = formatRawTime12(fallback);
    if (formatted != null) return formatted;
  }
  return '';
}

String requestTimeRangeLabel(RefereeMatchResponse request) =>
    bookingTimeRange(request);

String requestDurationLabel(RefereeMatchResponse request) =>
    requestDurationText(request);

String requestDurationHoursLabel(RefereeMatchResponse request) {
  final hours = bookingDurationHours(request);
  if (hours == null || hours <= 0) return '';
  if (hours == hours.roundToDouble()) return '${hours.round()} Hours';
  return requestDurationText(request);
}

String _titleCase(String text) {
  if (text.isEmpty) return text;
  return '${text[0].toUpperCase()}${text.substring(1).toLowerCase()}';
}

/// Normalised display status. Maps known API state enums to the Figma copy
/// while preserving any real supplied label.
String requestStatusLabel(RefereeMatchResponse request) {
  final maps = _maps(request);
  String? raw;
  for (final map in maps) {
    for (final key in const [
      'display_status',
      'assignment_status_label',
      'status_label',
      'booking_status',
      'status_text',
      'state',
      'status',
    ]) {
      final value = map[key];
      if (value is num) continue;
      if (requestHasValue(value)) {
        raw = value.toString().trim();
        break;
      }
    }
    if (raw != null) break;
  }
  final text = (raw ?? request.statusLabel ?? request.displayStatus).trim();
  if (text.isEmpty) return 'Request Received';
  final lower = text.toLowerCase().replaceAll('_', ' ');
  switch (lower) {
    case 'requested':
    case 'assigned':
    case 'pending':
    case 'searching':
    case 'scheduled':
    case 'request received':
      return 'Request Received';
    case 'accepted':
      return 'Accepted';
    case 'confirmed':
      return 'Confirmed';
    case 'upcoming':
      return 'Upcoming';
    case 'completed':
      return 'Completed';
    case 'ongoing':
      return 'Ongoing';
    case 'live':
      return 'Live';
    case 'rejected':
    case 'declined':
      return 'Declined';
    case 'expired':
      return 'Expired';
    case 'cancelled':
    case 'canceled':
      return 'Cancelled';
    default:
      return text.contains(' ') ? text : _titleCase(text);
  }
}

class RequestFlowInfo {
  const RequestFlowInfo({
    required this.state,
    required this.canAccept,
    required this.canReject,
    required this.isExtension,
    required this.canStartExtendedSession,
    required this.extensionStartDeadlineAt,
    required this.declineReason,
    required this.extensionMinutes,
    required this.currentSessionMinutes,
    required this.totalSessionMinutes,
    required this.extensionEndTime,
    required this.statusLabel,
    required this.isLiveExtension,
  });

  factory RequestFlowInfo.from(RefereeMatchRequestResponse request) {
    final statusLower = [
      requestStatusLabel(request),
      request.statusLabel ?? '',
      request.displayStatus,
      ..._maps(request).map((map) => [
            map['assignment_status_label'],
            map['booking_status'],
            map['status_label'],
            map['display_status'],
            map['status_text'],
            map['state'],
            map['status'],
            map['extension_status'],
            map['session_status'],
          ].where(requestHasValue).join(' ')),
    ].join(' ').toLowerCase();

    final canAccept = _firstBool(request, const ['can_accept']);
    final canReject = _firstBool(request, const ['can_reject']);
    final canStartExtended = _firstBool(
      request,
      const ['can_start_extended_session'],
    );
    final deadline = _firstDateTime(
      request,
      const ['extension_start_deadline_at'],
    );
    final expiredAt = _firstDateTime(
      request,
      const ['expired_at', 'expired_on', 'request_expired_at'],
    );
    final extensionWindowExpired = _firstBool(
      request,
      const ['extension_start_window_expired'],
    );
    final reason = _firstText(
      request,
      const [
        'declined_reason',
        'decline_reason',
        'reject_reason',
        'rejection_reason',
      ],
    );
    final declinedAt = _firstDateTime(
      request,
      const ['declined_at', 'rejected_at'],
    );
    final assignmentStatus =
        request.assignmentStatus ?? _assignmentStatusOf(request);

    final isExpired = statusLower.contains('expir') ||
        expiredAt != null ||
        extensionWindowExpired == true;
    final isDeclined = statusLower.contains('declin') ||
        statusLower.contains('reject') ||
        declinedAt != null ||
        reason != null ||
        assignmentStatus == RefereeAssignmentStatus.rejected;
    final isCancelled = statusLower.contains('cancel') ||
        assignmentStatus == RefereeAssignmentStatus.cancelled;
    final isAccepted = statusLower.contains('accept') ||
        statusLower.contains('confirm') ||
        statusLower.contains('upcoming') ||
        request.assignmentStatus == RefereeAssignmentStatus.accepted;
    final isExtension = extensionInfoFor(request) != null;

    final extensionMinutes = _firstInt(
      request,
      const [
        'requested_extension_minutes',
        'extension_minutes',
        'extension_duration_minutes',
        'requested_extension',
        'duration_minutes',
        'extension_duration',
        'extension_mins',
      ],
    );
    final currentMinutes = _firstInt(
      request,
      const [
        'original_duration_minutes',
        'current_session_duration_minutes',
        'current_duration_minutes',
        'current_session_minutes',
        'current_session_duration',
      ],
    );
    var totalMinutes = _firstInt(
      request,
      const [
        'total_confirmed_duration_minutes',
        'total_duration_minutes',
        'total_session_duration_minutes',
      ],
    );
    if (totalMinutes == null &&
        currentMinutes != null &&
        extensionMinutes != null) {
      totalMinutes = currentMinutes + extensionMinutes;
    }
    final endRaw = _firstValue(
      request,
      const [
        'extension_end_time',
        'end_time',
        'session_end_time',
        'requested_end_time',
        'scheduled_end_at',
      ],
    );
    String? endTime;
    if (requestHasValue(endRaw)) {
      if (endRaw is String && endRaw.contains(':')) {
        endTime = formatRawTime12(endRaw);
      }
    }
    final isLive = extensionInfoFor(request)?.isLive ?? false;

    RequestFlowState state;
    if (isExpired) {
      state = RequestFlowState.expired;
    } else if (isDeclined) {
      state = RequestFlowState.declined;
    } else if (isCancelled) {
      state = RequestFlowState.cancelled;
    } else if (isExtension) {
      final accepted =
          canStartExtended == true || deadline != null || isAccepted;
      state = accepted
          ? RequestFlowState.extensionAccepted
          : RequestFlowState.extensionPending;
    } else {
      state = RequestFlowState.pending;
    }

    return RequestFlowInfo(
      state: state,
      canAccept: canAccept,
      canReject: canReject,
      isExtension: isExtension,
      canStartExtendedSession: canStartExtended,
      extensionStartDeadlineAt: deadline,
      declineReason: reason,
      extensionMinutes: extensionMinutes,
      currentSessionMinutes: currentMinutes,
      totalSessionMinutes: totalMinutes,
      extensionEndTime: endTime,
      statusLabel: requestStatusLabel(request),
      isLiveExtension: isLive,
    );
  }

  final RequestFlowState state;
  final bool? canAccept;
  final bool? canReject;
  final bool isExtension;
  final bool? canStartExtendedSession;
  final DateTime? extensionStartDeadlineAt;
  final String? declineReason;
  final int? extensionMinutes;
  final int? currentSessionMinutes;
  final int? totalSessionMinutes;
  final String? extensionEndTime;
  final String statusLabel;
  final bool isLiveExtension;

  bool get isTerminal =>
      state == RequestFlowState.expired ||
      state == RequestFlowState.declined ||
      state == RequestFlowState.cancelled;

  bool get showAccept =>
      !isTerminal &&
      canAccept == true &&
      state != RequestFlowState.extensionAccepted;

  bool get showDecline =>
      !isTerminal &&
      canReject == true &&
      state != RequestFlowState.extensionAccepted;

  bool get showStartExtended =>
      state == RequestFlowState.extensionAccepted &&
      canStartExtendedSession == true;
}

int? _assignmentStatusOf(RefereeMatchResponse request) {
  for (final map in _maps(request)) {
    final value = map['assignment_status'];
    if (value == null) continue;
    final number =
        value is num ? value.toInt() : int.tryParse(value.toString().trim());
    if (number != null) return number;
  }
  return null;
}

String? formatExtensionMinutesLabel(int? minutes) {
  if (minutes == null || minutes <= 0) return null;
  return '${minutes.toString().padLeft(2, '0')}:00';
}

String? formatCurrentSessionLabel(int? minutes) {
  if (minutes == null || minutes <= 0) return null;
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  return '${hours.toString().padLeft(2, '0')}:'
      '${mins.toString().padLeft(2, '0')} hr';
}

String? formatTotalSessionLabel(int? minutes) {
  if (minutes == null || minutes <= 0) return null;
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  return '${hours.toString().padLeft(2, '0')}:'
      '${mins.toString().padLeft(2, '0')}:00 mins';
}

String? formatDeadlineLabel(DateTime? deadline) {
  if (deadline == null) return null;
  return formatTime12(deadline.toLocal());
}

class DeclineReasonOption {
  const DeclineReasonOption(this.label);
  final String label;
}

const List<DeclineReasonOption> kDeclineReasonOptions = [
  DeclineReasonOption("I'm unavailable on this date"),
  DeclineReasonOption('Schedule conflict'),
  DeclineReasonOption('Too far from venue'),
  DeclineReasonOption("Match timing doesn't work"),
  DeclineReasonOption('Other'),
];

class DeclineReasonResult {
  const DeclineReasonResult({required this.reason, this.note});
  final String reason;
  final String? note;
}
