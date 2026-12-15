// Requests tab cards (Figma 06/15):
//   - Normal request card: 350x170
//   - Extension request card: 350x258 (only when real extension fields exist)
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';

import '../referee_request_widgets.dart';
import 'bookings_common.dart';

// ---------------------------------------------------------------------------
// Extension field parsing (real fields only)
// ---------------------------------------------------------------------------

class BookingExtensionInfo {
  final String? requestedExtension;
  final String? sessionStatus;
  final String? endTime;
  final String? sessionDate;
  final String? sessionStart;
  final String? sessionEnd;
  final String? timeRemaining;
  final String? sessionTimeRemaining;
  final String? requestedBy;
  final String? tournament;
  final String? timeRange;
  final String? requestReceived;
  final String? statusLabel;
  final bool isLive;

  const BookingExtensionInfo({
    this.requestedExtension,
    this.sessionStatus,
    this.endTime,
    this.sessionDate,
    this.sessionStart,
    this.sessionEnd,
    this.timeRemaining,
    this.sessionTimeRemaining,
    this.requestedBy,
    this.tournament,
    this.timeRange,
    this.requestReceived,
    this.statusLabel,
    this.isLive = false,
  });
}

Map<String, dynamic> _mapOf(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

bool _hasValue(Object? value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is Map || value is List) return false;
  final text = value.toString().trim();
  return text.isNotEmpty && text.toLowerCase() != 'null';
}

bool _truthy(Object? value) {
  if (value == true) return true;
  if (value == 1) return true;
  final text = value?.toString().trim().toLowerCase();
  return text == 'true' || text == '1';
}

Object? _pickFromMaps(
  List<Map<String, dynamic>> maps,
  List<String> keys,
) {
  for (final map in maps) {
    for (final key in keys) {
      final value = map[key];
      if (_hasValue(value)) return value;
    }
  }
  return null;
}

String? _formatMinutesLabel(Object? value, {required String suffix}) {
  if (!_hasValue(value)) return null;
  final number = value is num ? value : num.tryParse(value.toString().trim());
  if (number != null) return '${number.round()} $suffix';
  return value.toString().trim();
}

String? _formatTimeRemaining(Object? value) {
  if (!_hasValue(value)) return null;
  final text = value.toString().trim();
  final number = value is num ? value : num.tryParse(text);
  if (number != null) {
    final minutes = number.floor();
    final seconds = ((number - minutes) * 60).round();
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')} mins';
  }
  return text;
}

String? _formatTimeValue(Object? value) => formatRawTime12(value);

String? _formatDateValue(Object? value) {
  if (!_hasValue(value)) return null;
  final text = value.toString().trim();
  final parsed = parseFlexibleDateTime(text);
  if (parsed != null) return formatWeekdayDate(parsed);
  return text;
}

String _statusTitle(Object? value) {
  final text = value.toString().trim();
  if (text.isEmpty) return text;
  final lower = text.toLowerCase();
  if (lower == 'pending' ||
      lower == 'approved' ||
      lower == 'rejected' ||
      lower == 'completed' ||
      lower == 'live' ||
      lower == 'upcoming') {
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  }
  return text;
}

/// Returns extension details only when the API actually carries extension
/// fields; otherwise `null` so the normal request card is used.
BookingExtensionInfo? extensionInfoFor(RefereeMatchRequestResponse request) {
  final raw = request.raw;
  final extDetails = _mapOf(raw['extension_details']);
  final hasMap = extDetails.values.any(_hasValue);
  final hasFlag = _truthy(raw['is_extension']) ||
      _truthy(raw['extension_requested']) ||
      _truthy(raw['is_extended']) ||
      _truthy(raw['extended_session']) ||
      _truthy(extDetails['is_extension']) ||
      _truthy(extDetails['extension_requested']);
  final booking = _mapOf(raw['booking']);
  final hasLink = _hasValue(raw['original_booking_id']) ||
      _hasValue(raw['extension_of_booking_id']) ||
      _hasValue(booking['original_booking_id']) ||
      _hasValue(booking['extension_of_booking_id']) ||
      _hasValue(booking['extension_requested']);
  const fieldKeys = [
    'extension_minutes',
    'requested_extension_minutes',
    'extension_duration_minutes',
    'requested_extension',
    'extension_status',
    'extension_id',
  ];
  final hasFields = fieldKeys.any(
    (key) => _hasValue(raw[key]) || _hasValue(extDetails[key]),
  );
  if (!hasFlag && !hasMap && !hasLink && !hasFields) return null;

  final maps = <Map<String, dynamic>>[
    extDetails,
    _mapOf(raw['extension']),
    _mapOf(raw['extension_data']),
    raw,
    booking,
  ];

  final requestedExtension = _formatMinutesLabel(
    _pickFromMaps(
      maps,
      const [
        'requested_extension_minutes',
        'extension_minutes',
        'extension_duration_minutes',
        'requested_extension',
        'extension_duration',
        'extension_mins',
      ],
    ),
    suffix: 'Mins',
  );
  final sessionStatusRaw = _pickFromMaps(
    maps,
    const ['session_status', 'extension_session_status'],
  );
  final statusLabelRaw = _pickFromMaps(
    maps,
    const [
      'extension_status',
      'request_status',
      'status_label',
      'booking_status',
      'status',
    ],
  );
  final endTime = _formatTimeValue(
    _pickFromMaps(
      maps,
      const [
        'end_time',
        'extension_end_time',
        'requested_end_time',
        'session_end_time',
      ],
    ),
  );
  final sessionStart = _formatTimeValue(
    _pickFromMaps(
      maps,
      const [
        'session_start',
        'session_start_time',
        'current_session_start',
        'current_session_start_time',
        'extension_session_start',
      ],
    ),
  );
  final sessionEnd = _formatTimeValue(
    _pickFromMaps(
      maps,
      const [
        'session_end',
        'session_end_time',
        'current_session_end',
        'current_session_end_time',
      ],
    ),
  );
  final sessionDate = _formatDateValue(
    _pickFromMaps(
      maps,
      const ['current_session_date', 'session_date', 'current_date'],
    ),
  );
  final timeRemaining = _formatTimeRemaining(
    _pickFromMaps(
      maps,
      const [
        'time_remaining_minutes',
        'time_remaining',
        'remaining_minutes',
        'time_remaining_mins',
      ],
    ),
  );
  final sessionTimeRemaining = _formatTimeRemaining(
    _pickFromMaps(
      maps,
      const [
        'session_time_remaining_minutes',
        'session_time_remaining',
        'session_remaining_minutes',
      ],
    ),
  );
  final requestedByRaw = _pickFromMaps(
    maps,
    const [
      'requested_by',
      'requested_by_name',
      'requester_name',
      'booked_by',
      'customer_name',
    ],
  );
  final requestedBy = _hasValue(requestedByRaw)
      ? requestedByRaw.toString().trim()
      : (bookingCustomerName(request).isNotEmpty
          ? bookingCustomerName(request)
          : null);
  final tournamentRaw = _pickFromMaps(
    maps,
    const ['tournament_name', 'competition_name'],
  );
  final tournament = _hasValue(tournamentRaw)
      ? tournamentRaw.toString().trim()
      : (bookingTournamentName(request).isNotEmpty
          ? bookingTournamentName(request)
          : null);
  final requestReceived = formatRawTime12(
    _pickFromMaps(
      maps,
      const [
        'request_received_at',
        'requested_at',
        'request_received_time',
        'request_time',
        'created_at',
      ],
    ),
  );
  final sessionStatusText =
      _hasValue(sessionStatusRaw) ? _statusTitle(sessionStatusRaw) : null;
  final statusLabel =
      _hasValue(statusLabelRaw) ? _statusTitle(statusLabelRaw) : null;
  final isLive = _truthy(extDetails['is_live']) ||
      _truthy(raw['is_live']) ||
      (sessionStatusText?.toLowerCase().contains('live') ?? false) ||
      (statusLabel?.toLowerCase().contains('live') ?? false);
  final sessionStatus = sessionStatusText == null
      ? null
      : (sessionStatusText.toLowerCase() == 'live'
          ? 'Live Session'
          : sessionStatusText);
  final timeRangeRaw = bookingTimeRange(request);

  return BookingExtensionInfo(
    requestedExtension: requestedExtension,
    sessionStatus: sessionStatus,
    endTime: endTime,
    sessionDate: sessionDate,
    sessionStart: sessionStart,
    sessionEnd: sessionEnd,
    timeRemaining: timeRemaining,
    sessionTimeRemaining: sessionTimeRemaining,
    requestedBy: requestedBy,
    tournament: tournament,
    timeRange: timeRangeRaw.isEmpty ? null : timeRangeRaw,
    requestReceived: requestReceived,
    statusLabel: statusLabel,
    isLive: isLive,
    // Stored via `sessionDate`/`timeRange` where available; the card falls
    // back to bookingDateLabel when the extension has no session date.
  );
}

// ---------------------------------------------------------------------------
// Request card dispatcher
// ---------------------------------------------------------------------------

class BookingsRequestCard extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final bool isProcessing;

  const BookingsRequestCard({
    super.key,
    required this.scale,
    required this.request,
    this.onTap,
    this.onAccept,
    this.onDecline,
    this.isProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    final extension = extensionInfoFor(request);
    if (extension != null) {
      return _ExtensionRequestCard(
        scale: scale,
        request: request,
        info: extension,
        onTap: onTap,
      );
    }
    return _NormalRequestCard(
      scale: scale,
      request: request,
      onTap: onTap,
      onAccept: onAccept,
      onDecline: onDecline,
      isProcessing: isProcessing,
    );
  }
}

const LinearGradient _requestOverlayGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0x0A00D816),
    Color(0x144FBAF0),
    Color(0x0AFEBD38),
  ],
  stops: [0.0, 0.5385, 1.0],
);

class _NormalRequestCard extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final bool isProcessing;

  const _NormalRequestCard({
    required this.scale,
    required this.request,
    this.onTap,
    this.onAccept,
    this.onDecline,
    this.isProcessing = false,
  });

  @override
  Widget build(BuildContext context) {
    final sport = bookingSport(request);
    final code = bookingCode(request);
    final source = bookingSourceLabel(request);
    final clock = bookingClockText(request);
    final customer = bookingCustomerName(request);
    final tournament = bookingTournamentName(request);
    final dateLabel = bookingDateLabel(request);
    final timeRange = bookingTimeRange(request);
    final address = bookingAddressText(request);
    final distance = bookingDistanceText(request);
    final fee = bookingFeeText(request);
    final canAccept = bookingRequestFlag(request, 'can_accept') == true;
    final canReject = bookingRequestFlag(request, 'can_reject') == true;

    final bodyLines = <Widget>[
      if (customer.isNotEmpty)
        SizedBox(
          height: 18 * scale,
          child: Align(
            alignment: Alignment.centerLeft,
            child: RefereeGradientText(
              customer,
              gradient: const LinearGradient(
                colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bookingStyle(
                scale: scale,
                size: 14,
                weight: FontWeight.w600,
                lineHeight: 18,
              ),
            ),
          ),
        ),
      if (tournament.isNotEmpty)
        SizedBox(
          height: 15 * scale,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tournament,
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
        ),
      if (dateLabel.isNotEmpty || timeRange.isNotEmpty)
        SizedBox(
          height: 15 * scale,
          child: Row(
            children: [
              if (dateLabel.isNotEmpty)
                Flexible(
                  child: RefereeGradientText(
                    dateLabel,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD572), Color(0xFFFEBD38)],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingStyle(
                      scale: scale,
                      size: 12,
                      weight: FontWeight.w500,
                      lineHeight: 15,
                    ),
                  ),
                ),
              if (dateLabel.isNotEmpty && timeRange.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                  child: Container(
                    width: 2 * scale,
                    height: 2 * scale,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFEBD38),
                    ),
                  ),
                ),
              if (timeRange.isNotEmpty)
                Flexible(
                  child: RefereeGradientText(
                    timeRange,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD572), Color(0xFFFEBD38)],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingStyle(
                      scale: scale,
                      size: 12,
                      weight: FontWeight.w500,
                      lineHeight: 15,
                    ),
                  ),
                ),
            ],
          ),
        ),
    ];

    final hasLocation = address.isNotEmpty || distance != null;

    return BookingsCardSurface(
      key: ValueKey('booking_request_card_${request.id}'),
      scale: scale,
      radius: 16,
      baseColor: const Color(0xFF0F1217),
      overlayColors: _requestOverlayGradient.colors,
      overlayStops: _requestOverlayGradient.stops,
      borderColor: const Color(0x1AFEBD38),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          10 * scale,
          10 * scale,
          10 * scale,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 19 * scale,
              child: Row(
                children: [
                  Expanded(
                    child: BookingsSportCode(
                      scale: scale,
                      sport: sport,
                      code: code,
                    ),
                  ),
                  if (source.isNotEmpty)
                    BookingsSourcePill(scale: scale, label: source),
                  if (source.isNotEmpty && clock.isNotEmpty)
                    SizedBox(width: 10 * scale),
                  if (clock.isNotEmpty)
                    RefereeGradientText(
                      clock,
                      gradient: const LinearGradient(
                        colors: [Color(0xFFED7B00), Color(0xFFCF9E24)],
                      ),
                      maxLines: 1,
                      style: bookingStyle(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w600,
                        lineHeight: 18,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 6 * scale),
            if (bodyLines.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < bodyLines.length; i++) ...[
                    if (i > 0) SizedBox(height: 2 * scale),
                    bodyLines[i],
                  ],
                ],
              ),
            SizedBox(height: 6 * scale),
            if (hasLocation)
              BookingsLocationBlock(
                scale: scale,
                address: address,
                distance: distance,
              ),
            SizedBox(
              height: math.max(46.0, 46 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 11 * scale),
                      child: SizedBox(
                        height: 20 * scale,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: fee == null
                              ? const SizedBox.shrink()
                              : RefereeGradientText(
                                  fee,
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFF9364),
                                      Color(0xFFF25F33),
                                    ],
                                  ),
                                  maxLines: 1,
                                  style: bookingStyle(
                                    scale: scale,
                                    size: 16,
                                    weight: FontWeight.w600,
                                    lineHeight: 20,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                  if (canAccept) ...[
                    SizedBox(width: 10 * scale),
                    BookingsActionButton(
                      buttonKey: ValueKey('accept_request_${request.id}'),
                      scale: scale,
                      width: 87,
                      visualHeight: 30,
                      radius: 14,
                      visualTopInset: 6,
                      label: 'Accept',
                      semanticsLabel: 'Accept request',
                      color: const Color(0xFFF4B41A),
                      shadow: true,
                      textStyle: bookingStyle(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w700,
                        color: const Color(0xFF0E0C08),
                        lineHeight: 18,
                      ),
                      onTap: isProcessing ? null : onAccept,
                    ),
                  ],
                  if (canAccept && canReject) SizedBox(width: 10 * scale),
                  if (canReject)
                    BookingsActionButton(
                      buttonKey: ValueKey('decline_request_${request.id}'),
                      scale: scale,
                      width: 89,
                      visualHeight: 30,
                      radius: 14,
                      visualTopInset: 6,
                      label: 'Decline',
                      semanticsLabel: 'Decline request',
                      color: const Color(0x1AFFFFFF),
                      textStyle: bookingStyle(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w500,
                        color: const Color(0xFFA0A0A0),
                        lineHeight: 18,
                      ),
                      onTap: isProcessing ? null : onDecline,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Extension request card (Figma 06/15, 350x258)
// ---------------------------------------------------------------------------

enum _ExtValueStyle { plain, plainMuted, orange, gold, red, liveRed }

class _ExtCellData {
  final String label;
  final String value;
  final _ExtValueStyle style;

  const _ExtCellData(this.label, this.value, this.style);
}

class _ExtensionRequestCard extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final BookingExtensionInfo info;
  final VoidCallback? onTap;

  const _ExtensionRequestCard({
    required this.scale,
    required this.request,
    required this.info,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sport = bookingSport(request);
    final code = bookingCode(request);
    final source = bookingSourceLabel(request);
    final dateLabel = bookingDateLabel(request);
    final timeRange = info.timeRange ?? '';
    final requestedBy = info.requestedBy;
    final tournament = info.tournament;

    final extCells = <_ExtCellData>[];
    if (info.isLive) {
      if (info.timeRemaining != null) {
        extCells.add(
          _ExtCellData(
              'Time Remaining', info.timeRemaining!, _ExtValueStyle.red),
        );
      }
      if (info.sessionStatus != null) {
        extCells.add(
          _ExtCellData(
            'Session Status',
            info.sessionStatus!,
            _ExtValueStyle.liveRed,
          ),
        );
      }
      if (info.requestedExtension != null) {
        extCells.add(
          _ExtCellData(
            'Requested Extension',
            info.requestedExtension!,
            _ExtValueStyle.gold,
          ),
        );
      }
    } else {
      if (info.requestedExtension != null) {
        extCells.add(
          _ExtCellData(
            'Requested Extension',
            info.requestedExtension!,
            _ExtValueStyle.plain,
          ),
        );
      }
      if (info.sessionStatus != null) {
        extCells.add(
          _ExtCellData(
            'Session Status',
            info.sessionStatus!,
            _ExtValueStyle.orange,
          ),
        );
      }
      if (info.endTime != null) {
        extCells.add(
          _ExtCellData('End Time', info.endTime!, _ExtValueStyle.gold),
        );
      }
    }

    final sessionCells = <_ExtCellData>[];
    if (info.isLive) {
      if (info.sessionTimeRemaining != null) {
        sessionCells.add(
          _ExtCellData(
            'Session Time Remaining',
            info.sessionTimeRemaining!,
            _ExtValueStyle.red,
          ),
        );
      }
      if (info.sessionStart != null) {
        sessionCells.add(
          _ExtCellData(
              'Session Start', info.sessionStart!, _ExtValueStyle.plainMuted),
        );
      }
      if (info.sessionEnd != null) {
        sessionCells.add(
          _ExtCellData(
              'Session End', info.sessionEnd!, _ExtValueStyle.plainMuted),
        );
      }
    } else {
      if (info.sessionDate != null) {
        sessionCells.add(
          _ExtCellData(
            'Current Session Date',
            info.sessionDate!,
            _ExtValueStyle.plainMuted,
          ),
        );
      }
      if (info.sessionStart != null) {
        sessionCells.add(
          _ExtCellData(
              'Session Start', info.sessionStart!, _ExtValueStyle.plainMuted),
        );
      }
      if (info.sessionEnd != null) {
        sessionCells.add(
          _ExtCellData(
              'Session End', info.sessionEnd!, _ExtValueStyle.plainMuted),
        );
      }
    }

    final infoLines = <Widget>[
      if (requestedBy != null && requestedBy.isNotEmpty)
        SizedBox(
          height: 15 * scale,
          child: Row(
            children: [
              Text(
                'Requested By: ',
                style: bookingStyle(
                  scale: scale,
                  size: 12,
                  weight: FontWeight.w400,
                  color: const Color(0xFF8A929C),
                  lineHeight: 15,
                ),
              ),
              Flexible(
                child: RefereeGradientText(
                  requestedBy,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bookingStyle(
                    scale: scale,
                    size: 13,
                    weight: FontWeight.w700,
                    lineHeight: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      if (tournament != null && tournament.isNotEmpty)
        SizedBox(
          height: 13 * scale,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tournament,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: bookingStyle(
                scale: scale,
                size: 12,
                weight: FontWeight.w500,
                color: const Color(0xFFA0A0A0),
                lineHeight: 13,
              ),
            ),
          ),
        ),
      if (dateLabel.isNotEmpty || timeRange.isNotEmpty)
        SizedBox(
          height: 13 * scale,
          child: Row(
            children: [
              if (dateLabel.isNotEmpty)
                Text(
                  dateLabel,
                  style: bookingStyle(
                    scale: scale,
                    size: 12,
                    weight: FontWeight.w500,
                    color: const Color(0xFF8A929C),
                    lineHeight: 13,
                  ),
                ),
              if (dateLabel.isNotEmpty && timeRange.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                  child: Container(
                    width: 2 * scale,
                    height: 2 * scale,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF8A929C),
                    ),
                  ),
                ),
              if (timeRange.isNotEmpty)
                Flexible(
                  child: Text(
                    timeRange,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingStyle(
                      scale: scale,
                      size: 12,
                      weight: FontWeight.w500,
                      color: const Color(0xFF8A929C),
                      lineHeight: 13,
                    ),
                  ),
                ),
            ],
          ),
        ),
    ];

    return BookingsCardSurface(
      key: ValueKey('booking_extension_card_${request.id}'),
      scale: scale,
      radius: 16,
      baseColor: const Color(0xFF0F1217),
      overlayColors: _requestOverlayGradient.colors,
      overlayStops: _requestOverlayGradient.stops,
      borderColor: const Color(0x1AFEBD38),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          10 * scale,
          10 * scale,
          10 * scale,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 19 * scale,
              child: Row(
                children: [
                  Container(
                    height: 19 * scale,
                    padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10 * scale),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFDF3F00), Color(0xFFF65800)],
                      ),
                    ),
                    child: Text(
                      'Extend Request',
                      maxLines: 1,
                      style: bookingStyle(
                        scale: scale,
                        size: 12,
                        weight: FontWeight.w600,
                        color: const Color(0xFFFFFFFF),
                        lineHeight: 15,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                      child: Center(
                        child: info.requestReceived == null
                            ? const SizedBox.shrink()
                            : Text(
                                'Request Received : ${info.requestReceived}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: bookingStyle(
                                  scale: scale,
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: const Color(0xFFA0A0A0),
                                  lineHeight: 13,
                                ),
                              ),
                      ),
                    ),
                  ),
                  if (info.statusLabel != null)
                    BookingsWashPill(
                      scale: scale,
                      label: info.statusLabel!,
                      colorA: const Color(0xFFFF9364),
                      colorB: const Color(0xFFF25F33),
                    ),
                ],
              ),
            ),
            SizedBox(height: 6 * scale),
            SizedBox(
              height: 19 * scale,
              child: Row(
                children: [
                  Expanded(
                    child: BookingsSportCode(
                      scale: scale,
                      sport: sport,
                      code: code,
                    ),
                  ),
                  if (source.isNotEmpty)
                    BookingsSourcePill(scale: scale, label: source),
                ],
              ),
            ),
            SizedBox(height: 6 * scale),
            if (extCells.isNotEmpty) ...[
              _ExtDetailBox(
                scale: scale,
                title: 'Extension Details',
                cells: extCells,
                live: info.isLive,
                isSessionBox: false,
              ),
              SizedBox(height: 6 * scale),
            ],
            if (sessionCells.isNotEmpty) ...[
              _ExtDetailBox(
                scale: scale,
                title: null,
                cells: sessionCells,
                live: false,
                isSessionBox: true,
              ),
              SizedBox(height: 6 * scale),
            ],
            if (infoLines.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < infoLines.length; i++) ...[
                    if (i > 0) SizedBox(height: 2 * scale),
                    infoLines[i],
                  ],
                ],
              ),
            SizedBox(
              height: math.max(46.0, 46 * scale),
              child: Align(
                alignment: Alignment.topRight,
                child: BookingsActionButton(
                  buttonKey: ValueKey('view_request_details_${request.id}'),
                  scale: scale,
                  width: 158,
                  visualHeight: 30,
                  radius: 10,
                  visualTopInset: 6,
                  label: 'View Request Details',
                  semanticsLabel: 'View request details',
                  color: const Color(0x1AFFFFFF),
                  textStyle: bookingStyle(
                    scale: scale,
                    size: 14,
                    weight: FontWeight.w500,
                    color: const Color(0xFFA0A0A0),
                    lineHeight: 18,
                  ),
                  onTap: onTap,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtDetailBox extends StatelessWidget {
  final double scale;
  final String? title;
  final List<_ExtCellData> cells;
  final bool live;
  final bool isSessionBox;

  const _ExtDetailBox({
    required this.scale,
    required this.title,
    required this.cells,
    required this.live,
    required this.isSessionBox,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = live
        ? const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x1AFE6C6C), Color(0x1AFE464B)],
          )
        : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x1AFF9364), Color(0x1AF25F33)],
          );
    final borderRadius = BorderRadius.circular(8 * scale);
    if (isSessionBox) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: 8 * scale,
          vertical: 6 * scale,
        ),
        decoration: BoxDecoration(
          color: const Color(0x66090C10),
          borderRadius: borderRadius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < cells.length; i++) ...[
              if (i > 0) SizedBox(width: 6 * scale),
              Expanded(child: _sessionCell(cells[i])),
            ],
          ],
        ),
      );
    }
    return Container(
      padding: EdgeInsets.fromLTRB(
        8 * scale,
        6 * scale,
        8 * scale,
        6 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0x66090C10),
        gradient: gradient,
        borderRadius: borderRadius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            SizedBox(
              height: 13 * scale,
              child: RefereeGradientText(
                title!,
                gradient: live
                    ? const LinearGradient(
                        colors: [Color(0xFFFE6C6C), Color(0xFFFE464B)],
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFFF9364), Color(0xFFF25F33)],
                      ),
                maxLines: 1,
                style: bookingStyle(
                  scale: scale,
                  size: 12,
                  weight: FontWeight.w500,
                  lineHeight: 13,
                ),
              ),
            ),
            SizedBox(height: 4 * scale),
          ],
          SizedBox(
            height: 28 * scale,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < cells.length; i++) ...[
                  if (i > 0) SizedBox(width: 6 * scale),
                  Expanded(child: _extCell(cells[i])),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _extCell(_ExtCellData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 13 * scale,
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data.label,
              maxLines: 1,
              style: bookingStyle(
                scale: scale,
                size: 12,
                weight: FontWeight.w500,
                color: const Color(0xFF8A929C),
                lineHeight: 13,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 15 * scale,
          child: Align(
            alignment: Alignment.centerLeft,
            child: _extValue(data),
          ),
        ),
      ],
    );
  }

  Widget _sessionCell(_ExtCellData data) {
    final isRed = data.style == _ExtValueStyle.red;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 13 * scale,
          width: double.infinity,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data.label,
              maxLines: 1,
              style: bookingStyle(
                scale: scale,
                size: 12,
                weight: FontWeight.w500,
                color: const Color(0xFF8A929C),
                lineHeight: 13,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 13 * scale,
          child: Align(
            alignment: Alignment.centerLeft,
            child: isRed
                ? RefereeGradientText(
                    data.value,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFE6C6C), Color(0xFFFE464B)],
                    ),
                    maxLines: 1,
                    style: bookingStyle(
                      scale: scale,
                      size: 12,
                      weight: FontWeight.w500,
                      lineHeight: 13,
                    ),
                  )
                : Text(
                    data.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingStyle(
                      scale: scale,
                      size: 12,
                      weight: FontWeight.w500,
                      color: const Color(0xFFA0A0A0),
                      lineHeight: 13,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _extValue(_ExtCellData data) {
    final style = bookingStyle(
      scale: scale,
      size: 12,
      weight: FontWeight.w500,
      lineHeight: 15,
    );
    switch (data.style) {
      case _ExtValueStyle.plain:
        return Text(
          data.value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(color: const Color(0xFFFFFFFF)),
        );
      case _ExtValueStyle.plainMuted:
        return Text(
          data.value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(color: const Color(0xFFA0A0A0)),
        );
      case _ExtValueStyle.orange:
        return RefereeGradientText(
          data.value,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF9364), Color(0xFFF25F33)],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      case _ExtValueStyle.gold:
        return RefereeGradientText(
          data.value,
          gradient: const LinearGradient(
            colors: [Color(0xFFFFD572), Color(0xFFFEBD38)],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      case _ExtValueStyle.red:
      case _ExtValueStyle.liveRed:
        const redGradient = LinearGradient(
          colors: [Color(0xFFFE6C6C), Color(0xFFFE464B)],
        );
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (data.style == _ExtValueStyle.liveRed) ...[
              Container(
                width: 8 * scale,
                height: 8 * scale,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF4444), Color(0xFFFF1919)],
                  ),
                ),
              ),
              SizedBox(width: 6 * scale),
            ],
            Flexible(
              child: RefereeGradientText(
                data.value,
                gradient: redGradient,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
          ],
        );
    }
  }
}
