// Shared formatting helpers and small design-system primitives for the
// Bookings tab (Figma screens 06/15/27/29/33).
//
// All helpers are strict: they read only real API fields and return
// empty/null when the backend did not send a value. No Figma sample copy is
// rendered as a fallback.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';

// ---------------------------------------------------------------------------
// Text style + date/time helpers
// ---------------------------------------------------------------------------

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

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

/// Quicksand style with an optional absolute Figma line height.
TextStyle bookingStyle({
  required double scale,
  required double size,
  FontWeight weight = FontWeight.w500,
  Color? color,
  double? lineHeight,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'packages/ui_kit/Quicksand',
    fontSize: size * scale,
    fontWeight: weight,
    color: color,
    height: lineHeight == null ? null : lineHeight / size,
    letterSpacing: letterSpacing,
  );
}

String _pad2(int value) => value.toString().padLeft(2, '0');

String formatWeekdayDate(DateTime date) =>
    '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';

String formatTime12(DateTime date, {bool padHour = false}) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final hourText = padHour ? _pad2(hour) : '$hour';
  final minute = _pad2(date.minute);
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hourText:$minute $period';
}

String formatClock24(DateTime date) =>
    '${_pad2(date.hour)}:${_pad2(date.minute)}';

String formatCompletedDateTime(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}, '
    '${formatTime12(date, padHour: true)}';

String formatCountdownHms(Duration remaining) {
  final totalSeconds = remaining.inSeconds;
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;
  return '${_pad2(hours)}:${_pad2(minutes)}:${_pad2(seconds)}';
}

String formatRemainingMinutesSeconds(Duration remaining) {
  final totalSeconds = remaining.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${_pad2(minutes)}:${_pad2(seconds)}';
}

bool _meaningful(Object? value) {
  if (value == null) return false;
  if (value is Map || value is List) return false;
  final text = value.toString().trim();
  return text.isNotEmpty && text.toLowerCase() != 'null';
}

String _firstText(Iterable<Object?> values) {
  for (final value in values) {
    if (_meaningful(value)) return value.toString().trim();
  }
  return '';
}

Map<String, dynamic> _asMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

/// Raw maps in priority order: top-level, then nested API envelopes.
List<Map<String, dynamic>> _rawMaps(RefereeMatchResponse match) {
  final raw = match.raw;
  return [
    raw,
    _asMap(raw['booking']),
    _asMap(raw['match']),
    _asMap(raw['assignment']),
  ];
}

Object? _rawValue(RefereeMatchResponse match, List<String> keys) {
  for (final map in _rawMaps(match)) {
    for (final key in keys) {
      final value = map[key];
      if (_meaningful(value)) return value;
    }
  }
  return null;
}

num? _numberValue(Object? value) {
  if (value is num) return value;
  if (value == null) return null;
  return num.tryParse(value.toString().trim().replaceAll(',', ''));
}

DateTime? parseFlexibleDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  final iso = text.contains(' ') ? text.replaceFirst(' ', 'T') : text;
  final parsed = DateTime.tryParse(iso);
  if (parsed != null) return parsed.toLocal();
  return null;
}

DateTime? parseTimeOfDay(Object? value) {
  if (value == null) return null;
  if (value is DateTime) {
    return DateTime(2000, 1, 1, value.hour, value.minute);
  }
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  if (text.contains('T') || (text.contains(' ') && text.contains(':'))) {
    final parsed = parseFlexibleDateTime(text);
    if (parsed != null) {
      return DateTime(2000, 1, 1, parsed.hour, parsed.minute);
    }
  }
  final h24 = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(text);
  if (h24 != null) {
    final h = int.tryParse(h24.group(1)!);
    final m = int.tryParse(h24.group(2)!);
    if (h != null && m != null && h < 24 && m < 60) {
      return DateTime(2000, 1, 1, h, m);
    }
  }
  final h12 = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AaPp])[Mm]\.?$')
      .firstMatch(text);
  if (h12 != null) {
    var h = int.tryParse(h12.group(1)!) ?? 0;
    final m = int.tryParse(h12.group(2)!) ?? 0;
    final pm = h12.group(3)!.toUpperCase() == 'P';
    if (pm && h < 12) h += 12;
    if (!pm && h == 12) h = 0;
    if (h < 24 && m < 60) return DateTime(2000, 1, 1, h, m);
  }
  return null;
}

DateTime? _combineDateAndTime(String dateText, String timeText) {
  final date = parseFlexibleDateTime(dateText);
  final time = parseTimeOfDay(timeText);
  if (date == null || time == null) return null;
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}

/// Formats a raw time value (ISO, 24h clock or 12h string) as "5:30 PM".
String? formatRawTime12(Object? value) {
  if (!_meaningful(value)) return null;
  final text = value.toString().trim();
  final parsed = parseFlexibleDateTime(text);
  if (parsed != null) return formatTime12(parsed);
  final time = parseTimeOfDay(text);
  if (time != null) return formatTime12(time);
  if (RegExp(r'[AaPp][Mm]').hasMatch(text)) return text.toUpperCase();
  return null;
}

// ---------------------------------------------------------------------------
// Match / booking field extraction (strict)
// ---------------------------------------------------------------------------

/// Reads a boolean booking request flag (`can_accept`, `can_reject`, ...)
/// from the raw API payload. Returns null when the backend omitted it so
/// callers never default a nullable permission to allowed.
bool? bookingRequestFlag(RefereeMatchResponse match, String key) {
  for (final map in _rawMaps(match)) {
    if (!map.containsKey(key)) continue;
    final value = map[key];
    if (value is bool) return value;
    final text = value?.toString().trim().toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
  }
  return null;
}

String bookingSport(RefereeMatchResponse match) {
  for (final map in _rawMaps(match)) {
    for (final key in const ['sport', 'sport_name', 'sportName']) {
      final value = map[key];
      if (value is Map) {
        final name = _firstText([value['name'], value['title']]);
        if (name.isNotEmpty) return name;
      } else if (_meaningful(value)) {
        return value.toString().trim();
      }
    }
  }
  return '';
}

String bookingCode(RefereeMatchResponse match) {
  final explicit = _rawValue(
    match,
    const ['match_code', 'booking_number', 'fixture_code', 'code'],
  );
  if (explicit != null) return explicit.toString().trim();
  if (_meaningful(match.matchNumber)) return match.matchNumber!.trim();
  return '';
}

String _sourceLabelFromText(String text) {
  final raw = text.toLowerCase();
  if (raw.contains('partner')) return 'by Partner';
  if (raw.contains('tournament')) return 'by Tournament';
  if (raw.contains('user') ||
      raw.contains('customer') ||
      raw.contains('player')) {
    return 'by User';
  }
  return '';
}

String bookingSourceLabel(RefereeMatchResponse match) {
  final direct = requestSourceLabel(match);
  if (direct.isNotEmpty) return direct;
  final rawText = _rawMaps(match)
      .expand((map) => const [
            'booked_by_type',
            'booking_source',
            'source',
            'created_by',
          ].map((key) => map[key]))
      .whereType<Object>()
      .map((value) => value.toString())
      .join(' ');
  return _sourceLabelFromText(rawText);
}

String bookingSourcePillLabel(
  RefereeMatchResponse match, {
  bool capitalizePartner = false,
}) {
  final label = bookingSourceLabel(match);
  if (capitalizePartner && label.toLowerCase() == 'by partner') {
    return 'By Partner';
  }
  return label;
}

String bookingCustomerName(RefereeMatchResponse match) =>
    requestCustomerName(match);

String bookingTournamentName(RefereeMatchResponse match) {
  final direct = _firstText([
    match.tournamentName,
    match.raw['tournament_name'],
    match.raw['competition_name'],
    match.raw['tournament'] is Map
        ? _asMap(match.raw['tournament'])['name']
        : null,
  ]);
  if (direct.isNotEmpty) return direct;
  final nested = _rawValue(
    match,
    const ['tournament_name', 'competition_name'],
  );
  if (nested != null) return nested.toString().trim();
  for (final map in _rawMaps(match)) {
    final tournament = map['tournament'];
    if (tournament is Map) {
      final name = _firstText([tournament['name'], tournament['title']]);
      if (name.isNotEmpty) return name;
    }
  }
  return '';
}

/// True when the API actually carries a start time (not a date-only row).
bool bookingHasStartTime(RefereeMatchResponse match) {
  final scheduled = match.scheduledAt?.trim() ?? '';
  if (scheduled.contains('T') || scheduled.contains(' ')) return true;
  final schedule = _asMap(match.raw['schedule']);
  final localStart = _firstText([schedule['local_start_time']]);
  if (localStart.isNotEmpty) return true;
  final rawStart = _rawValue(match, const ['local_start_time', 'start_time']);
  if (rawStart != null) return true;
  return _firstText([match.startTime]).isNotEmpty;
}

DateTime? bookingStartAt(RefereeMatchResponse match) {
  final fromHelper = requestDateTime(match);
  if (fromHelper != null) return fromHelper;
  final dateRaw = _rawValue(
    match,
    const ['local_date', 'booking_date', 'match_date', 'date'],
  );
  final timeRaw = _rawValue(
    match,
    const ['local_start_time', 'start_time'],
  );
  if (dateRaw != null && timeRaw != null) {
    final combined = _combineDateAndTime(
      dateRaw.toString(),
      timeRaw.toString(),
    );
    if (combined != null) return combined;
  }
  final scheduled = _rawValue(
    match,
    const ['scheduled_start_at', 'scheduled_at', 'start_at'],
  );
  if (scheduled != null) {
    final parsed = parseFlexibleDateTime(scheduled);
    if (parsed != null) return parsed;
  }
  if (dateRaw != null) return parseFlexibleDateTime(dateRaw);
  return null;
}

DateTime? bookingStartWithTime(RefereeMatchResponse match) {
  if (!bookingHasStartTime(match)) return null;
  return bookingStartAt(match);
}

double? bookingDurationHours(RefereeMatchResponse match) {
  for (final key in const ['duration_hours', 'duration', 'hours']) {
    final number = _numberValue(_rawValue(match, [key]));
    if (number != null && number > 0) return number.toDouble();
  }
  for (final key in const ['duration_minutes', 'duration_mins']) {
    final minutes = _numberValue(_rawValue(match, [key]));
    if (minutes != null && minutes > 0) return minutes / 60.0;
  }
  return null;
}

DateTime? bookingEndAt(RefereeMatchResponse match) {
  final startWithTime = bookingStartWithTime(match);
  final dateBase = startWithTime ?? bookingStartAt(match);
  final endRaw = _rawValue(
    match,
    const ['local_end_time', 'end_time', 'session_end_time', 'session_end'],
  );
  if (endRaw != null) {
    final full = parseFlexibleDateTime(endRaw);
    if (full != null && endRaw.toString().contains('-')) {
      // Full ISO/date-time string.
      if (endRaw.toString().contains(':') || endRaw.toString().contains('T')) {
        return full;
      }
    }
    final time = parseTimeOfDay(endRaw);
    if (time != null && dateBase != null) {
      var end = DateTime(
        dateBase.year,
        dateBase.month,
        dateBase.day,
        time.hour,
        time.minute,
      );
      if (startWithTime != null && !end.isAfter(startWithTime)) {
        end = end.add(const Duration(days: 1));
      }
      return end;
    }
  }
  final duration = bookingDurationHours(match);
  if (startWithTime != null && duration != null) {
    return startWithTime.add(
      Duration(minutes: (duration * 60).round()),
    );
  }
  return null;
}

String bookingDateLabel(RefereeMatchResponse match) {
  final start = bookingStartAt(match);
  if (start != null) return formatWeekdayDate(start);
  final rawDate = _rawValue(
    match,
    const ['local_date', 'booking_date', 'match_date', 'date'],
  );
  if (rawDate == null) return '';
  final text = rawDate.toString().trim();
  final parsed = parseFlexibleDateTime(text);
  if (parsed != null) return formatWeekdayDate(parsed);
  return text;
}

String bookingClockText(RefereeMatchResponse match) {
  final display = _rawValue(
    match,
    const ['display_time', 'booking_time', 'clock'],
  );
  if (display != null) {
    final text = display.toString().trim();
    final parsed = parseFlexibleDateTime(text);
    if (parsed != null) return formatClock24(parsed);
    final time = parseTimeOfDay(text);
    if (time != null) return formatClock24(time);
    return text;
  }
  final start = bookingStartWithTime(match);
  if (start != null) return formatClock24(start);
  final startRaw = _rawValue(
    match,
    const ['local_start_time', 'start_time'],
  );
  final time = parseTimeOfDay(startRaw ?? match.startTime);
  if (time != null) return formatClock24(time);
  return '';
}

String bookingTimeRange(RefereeMatchResponse match) {
  final start = bookingStartWithTime(match);
  if (start != null) {
    final startText = formatTime12(start);
    final end = bookingEndAt(match);
    if (end == null) return startText;
    return '$startText \u2013 ${formatTime12(end)}';
  }
  final startRaw = _rawValue(match, const ['local_start_time', 'start_time']) ??
      match.startTime;
  final startTime = parseTimeOfDay(startRaw);
  if (startTime == null) return '';
  final startText = formatTime12(startTime);
  final endRaw = _rawValue(
    match,
    const ['local_end_time', 'end_time', 'session_end_time', 'session_end'],
  );
  final endTime = parseTimeOfDay(endRaw);
  if (endTime == null) return startText;
  return '$startText \u2013 ${formatTime12(endTime)}';
}

String bookingScheduleLabel(RefereeMatchResponse match, DateTime now) {
  final start = bookingStartWithTime(match);
  if (start != null) {
    final isToday = start.year == now.year &&
        start.month == now.month &&
        start.day == now.day;
    if (isToday) return 'Today, ${formatTime12(start, padHour: true)}';
    return '${formatWeekdayDate(start)}, ${formatTime12(start, padHour: true)}';
  }
  final display = _rawValue(match, const ['display_schedule', 'schedule_text']);
  if (display != null) {
    final text = display.toString().trim();
    if (text.isNotEmpty && text != 'Schedule not set') return text;
  }
  return '';
}

String bookingCompletedDateTimeLabel(RefereeMatchResponse match) {
  final start = bookingStartAt(match);
  if (start != null) {
    if (bookingHasStartTime(match)) return formatCompletedDateTime(start);
    return '${start.day} ${_months[start.month - 1]} ${start.year}';
  }
  final display = _rawValue(match, const ['display_schedule', 'completed_at']);
  if (display != null) {
    final parsed = parseFlexibleDateTime(display);
    if (parsed != null) return formatCompletedDateTime(parsed);
    return display.toString().trim();
  }
  return '';
}

String bookingVenueTitle(RefereeMatchResponse match) {
  final direct = _firstText([
    match.venueName,
    match.raw['venue_name'],
  ]);
  if (direct.isNotEmpty) return direct;
  final nested = _rawValue(match, const ['venue_name']);
  if (nested != null) return nested.toString().trim();
  for (final map in _rawMaps(match)) {
    final venue = map['venue'];
    if (venue is Map) {
      final name = _firstText([
        venue['venue_name'],
        venue['name'],
      ]);
      if (name.isNotEmpty) return name;
    }
  }
  return '';
}

String bookingAddressText(RefereeMatchResponse match) {
  final rawAddress = _rawValue(
    match,
    const [
      'location',
      'address',
      'venue_address',
      'venue_location',
      'full_address',
    ],
  );
  if (rawAddress != null) return rawAddress.toString().trim();
  final direct = _firstText([match.location]);
  if (direct.isNotEmpty) return direct;
  return bookingVenueTitle(match);
}

String? bookingDistanceText(RefereeMatchResponse match) {
  final value = _rawValue(match, const ['distance_km', 'distance']);
  final number = _numberValue(value);
  if (number == null || number < 0) return null;
  return '${number.toDouble().toStringAsFixed(1)} km';
}

int? bookingFeeValue(RefereeMatchResponse match) {
  final value = _rawValue(
    match,
    const [
      'fee',
      'expected_earnings',
      'earnings',
      'amount',
      'price',
      'payment_amount',
      'referee_fee',
      'total_amount',
      'fee_amount',
    ],
  );
  final number = _numberValue(value);
  if (number == null || number <= 0) return null;
  return number.round();
}

String? bookingFeeText(RefereeMatchResponse match) {
  final value = bookingFeeValue(match);
  return value == null ? null : '\u20B9$value';
}

String? bookingDurationText(RefereeMatchResponse match) {
  final text = requestDurationText(match);
  return text.isEmpty ? null : text;
}

// ---------------------------------------------------------------------------
// Classification + countdowns
// ---------------------------------------------------------------------------

String _statusText(RefereeMatchResponse match) {
  final parts = <String>[
    match.displayStatus,
    match.statusLabel ?? '',
    match.bookingSessionStatus ?? '',
    _rawValue(match, const ['booking_status', 'session_status', 'status_text'])
            ?.toString() ??
        '',
  ];
  return parts.join(' ').toLowerCase();
}

bool bookingIsCancelled(RefereeMatchResponse match) {
  final status = _statusText(match);
  return status.contains('cancel') || status.contains('reject');
}

bool bookingIsCompleted(RefereeMatchResponse match) {
  if (match.isCompleted) return true;
  final status = _statusText(match);
  if (status.contains('complete') ||
      status.contains('finish') ||
      status.contains('ended')) {
    return true;
  }
  final labels = status.split(RegExp(r'[^a-z]+'));
  return labels.contains('end');
}

bool bookingIsLive(RefereeMatchResponse match) {
  if (bookingIsCancelled(match) || bookingIsCompleted(match)) return false;
  if (match.raw['is_live'] == true) return true;
  final status = _statusText(match);
  return status.contains('live') ||
      status.contains('ongoing') ||
      status.contains('progress') ||
      status.contains('started') ||
      status.contains('active');
}

String? bookingCountdownHms(RefereeMatchResponse match, DateTime now) {
  final start = bookingStartWithTime(match);
  if (start == null) return null;
  final diff = start.difference(now);
  if (diff <= Duration.zero) return null;
  return formatCountdownHms(diff);
}

String? bookingLiveRemainingText(
  RefereeMatchResponse match,
  DateTime now,
) {
  final end = bookingEndAt(match);
  if (end == null) return null;
  final diff = end.difference(now);
  if (diff <= Duration.zero) return null;
  return formatRemainingMinutesSeconds(diff);
}

// ---------------------------------------------------------------------------
// Shared card primitives
// ---------------------------------------------------------------------------

/// Full-width 350/340 card surface used by the Bookings tab.
class BookingsCardSurface extends StatelessWidget {
  final double scale;
  final double radius;
  final Color baseColor;
  final List<Color>? overlayColors;
  final List<double>? overlayStops;
  final Color borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final Widget child;

  const BookingsCardSurface({
    super.key,
    required this.scale,
    required this.radius,
    required this.baseColor,
    required this.borderColor,
    required this.child,
    this.overlayColors,
    this.overlayStops,
    this.borderWidth = 0.5,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius * scale);
    return Container(
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: borderRadius,
      ),
      foregroundDecoration: borderColor.a == 0
          ? null
          : BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(
                color: borderColor,
                width: borderWidth * scale,
              ),
            ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          if (overlayColors != null)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: overlayColors!,
                    stops: overlayStops,
                  ),
                ),
              ),
            ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: borderRadius,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// "8.4 km" distance pill (80x23 in Figma).
class BookingsDistancePill extends StatelessWidget {
  final double scale;
  final String label;

  const BookingsDistancePill({
    super.key,
    required this.scale,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 23 * scale,
      padding: EdgeInsets.fromLTRB(
        4 * scale,
        0,
        3 * scale,
        0,
      ),
      decoration: BoxDecoration(
        color: const Color(0x1AF4B41A),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border.all(color: const Color(0x33F4B41A), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportoSvgIcon(
            SportoRefereeBookingIcons.pinGreenSmall,
            size: 16 * scale,
          ),
          SizedBox(width: 1 * scale),
          Text(
            label,
            maxLines: 1,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: const Color(0xFFFFFFFF),
              lineHeight: 15,
            ),
          ),
          SizedBox(width: 2 * scale),
          SportoSvgIcon(
            SportoHomeRedesignIcons.navigation,
            size: 17 * scale,
          ),
        ],
      ),
    );
  }
}

/// 10% gradient wash pill with gradient text (Upcoming / source / Pending).
class BookingsWashPill extends StatelessWidget {
  final double scale;
  final String label;
  final Color colorA;
  final Color colorB;
  final double height;
  final double radius;
  final double fontSize;
  final FontWeight fontWeight;

  const BookingsWashPill({
    super.key,
    required this.scale,
    required this.label,
    required this.colorA,
    required this.colorB,
    this.height = 19,
    this.radius = 10,
    this.fontSize = 12,
    this.fontWeight = FontWeight.w500,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * scale,
      padding: EdgeInsets.symmetric(horizontal: 6 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius * scale),
        gradient: LinearGradient(
          colors: [
            colorA.withValues(alpha: 0.10),
            colorB.withValues(alpha: 0.10),
          ],
        ),
      ),
      child: Center(
        widthFactor: 1,
        child: RefereeGradientText(
          label,
          gradient: LinearGradient(colors: [colorA, colorB]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: bookingStyle(
            scale: scale,
            size: fontSize,
            weight: fontWeight,
            lineHeight: 15,
          ),
        ),
      ),
    );
  }
}

/// Pink "by Partner" / blue "by User" pill driven by a real source label.
class BookingsSourcePill extends StatelessWidget {
  final double scale;
  final String label;
  final double height;

  const BookingsSourcePill({
    super.key,
    required this.scale,
    required this.label,
    this.height = 19,
  });

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    final partner = label.toLowerCase().contains('partner');
    return BookingsWashPill(
      scale: scale,
      label: label,
      height: height,
      colorA: partner ? const Color(0xFFFF58DD) : const Color(0xFF7AD3FF),
      colorB: partner ? const Color(0xFFDC65AC) : const Color(0xFF4FBAF0),
    );
  }
}

/// "Cricket · SP-10245" — hides whichever part is missing.
class BookingsSportCode extends StatelessWidget {
  final double scale;
  final String sport;
  final String code;

  const BookingsSportCode({
    super.key,
    required this.scale,
    required this.sport,
    required this.code,
  });

  @override
  Widget build(BuildContext context) {
    if (sport.isEmpty && code.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sport.isNotEmpty)
          Flexible(
            child: Text(
              sport,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bookingStyle(
                scale: scale,
                size: 12,
                weight: FontWeight.w600,
                color: const Color(0xFF2BB673),
                lineHeight: 15,
              ),
            ),
          ),
        if (sport.isNotEmpty && code.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * scale),
            child: Container(
              width: 2 * scale,
              height: 2 * scale,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFA0A0A0),
              ),
            ),
          ),
        if (code.isNotEmpty)
          Flexible(
            child: Text(
              code,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bookingStyle(
                scale: scale,
                size: 12,
                weight: FontWeight.w500,
                color: const Color(0xFF8A929C),
                lineHeight: 15,
              ),
            ),
          ),
      ],
    );
  }
}

class BookingsHairline extends StatelessWidget {
  final double scale;

  const BookingsHairline({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5 * scale,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0x1AFFFFFF),
            Color(0x66FFFFFF),
            Color(0x1AFFFFFF),
          ],
        ),
      ),
    );
  }
}

/// Hairline / address + distance pill / hairline block (Figma h=31).
class BookingsLocationBlock extends StatelessWidget {
  final double scale;
  final String address;
  final String? distance;

  const BookingsLocationBlock({
    super.key,
    required this.scale,
    required this.address,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 31 * scale,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: BookingsHairline(scale: scale),
          ),
          Positioned(
            top: 4 * scale,
            left: 0,
            right: 0,
            height: 23 * scale,
            child: Row(
              children: [
                if (address.isNotEmpty) ...[
                  SportoSvgIcon(
                    SportoRefereeBookingIcons.pinGreenSmall,
                    size: 16 * scale,
                  ),
                  SizedBox(width: 2 * scale),
                  Expanded(
                    child: Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bookingStyle(
                        scale: scale,
                        size: 12,
                        weight: FontWeight.w500,
                        color: const Color(0xFFA0A0A0),
                        lineHeight: 15,
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                if (distance != null) ...[
                  if (address.isNotEmpty) SizedBox(width: 6 * scale),
                  BookingsDistancePill(scale: scale, label: distance!),
                ],
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: BookingsHairline(scale: scale),
          ),
        ],
      ),
    );
  }
}

/// Standard footer action button with a >=44px tall hit target.
///
/// [visualHeight] and [visualTopInset] reproduce Figma's 30/34px pills while
/// the gesture detector covers the full 44px touch target.
class BookingsActionButton extends StatelessWidget {
  final double scale;
  final double width;
  final double visualHeight;
  final double radius;
  final double visualTopInset;
  final String label;
  final TextStyle textStyle;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;
  final bool shadow;
  final VoidCallback? onTap;
  final String semanticsLabel;
  final Key? buttonKey;

  const BookingsActionButton({
    super.key,
    required this.scale,
    required this.width,
    required this.visualHeight,
    required this.radius,
    required this.label,
    required this.textStyle,
    required this.semanticsLabel,
    this.visualTopInset = 0,
    this.gradient,
    this.color,
    this.borderColor,
    this.shadow = false,
    this.onTap,
    this.buttonKey,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius * scale);
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticsLabel,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width * scale,
          height: math.max(44.0, 44 * scale),
          child: Padding(
            padding: EdgeInsets.only(top: visualTopInset * scale),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: width * scale,
                height: visualHeight * scale,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: gradient,
                  color: gradient == null ? color : null,
                  borderRadius: borderRadius,
                  border: borderColor == null
                      ? null
                      : Border.all(color: borderColor!, width: 1),
                  boxShadow: shadow
                      ? [
                          BoxShadow(
                            color: const Color(0x1A4F0E00),
                            blurRadius: 6 * scale,
                            offset: Offset(0, 2 * scale),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: textStyle,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
