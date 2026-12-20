import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'home_format.dart';
import 'home_tokens.dart';

/// Figma 02/03/04 Incoming Request card (350x170).
class HomeIncomingRequestCard extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final VoidCallback? onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final bool isProcessing;

  const HomeIncomingRequestCard({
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
    final source = _source(request);
    final clock = _clock(request);
    final customer = requestCustomerName(request);
    final date = _date(request);
    final range = _timeRange(request);
    final schedule =
        [date, range].where((value) => value.isNotEmpty).join('  ·  ');
    final location = requestLocationText(request);
    final distance = requestDistanceText(request);
    final fee = requestFeeText(request);
    final canAccept = homeBookingFlag(request, 'can_accept') == true;
    final canReject = homeBookingFlag(request, 'can_reject') == true;

    return SizedBox(
      height: 170 * scale,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16 * scale),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: HomeTokens.surface,
                  gradient: HomeTokens.gradientRequestWash,
                  border: Border.all(
                    color: const Color(0x1AFEBD38),
                    width: 0.6 * scale,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: EdgeInsets.all(10 * scale),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 19 * scale,
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  homeSport(request),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13 * scale,
                                    fontWeight: FontWeight.w600,
                                    color: HomeTokens.green,
                                    height: 1.0,
                                    fontFamily: 'packages/ui_kit/Quicksand',
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 5 * scale,
                                ),
                                child: Container(
                                  width: 2 * scale,
                                  height: 2 * scale,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: HomeTokens.textMuted,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  homeCode(request),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12 * scale,
                                    fontWeight: FontWeight.w500,
                                    color: HomeTokens.textFaint,
                                    height: 1.0,
                                    fontFamily: 'packages/ui_kit/Quicksand',
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (source.isNotEmpty) ...[
                                _SourcePill(scale: scale, source: source),
                                SizedBox(width: 10 * scale),
                              ],
                              if (clock.isNotEmpty)
                                RefereeGradientText(
                                  clock,
                                  gradient: HomeTokens.gradientOrange,
                                  style: TextStyle(
                                    fontSize: 15 * scale,
                                    fontWeight: FontWeight.w700,
                                    height: 1.0,
                                    fontFamily: 'packages/ui_kit/Quicksand',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        SizedBox(height: 6 * scale),
                        if (customer.isNotEmpty)
                          SizedBox(
                            height: 18 * scale,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: RefereeGradientText(
                                customer,
                                gradient: HomeTokens.gradientBlueText,
                                style: TextStyle(
                                  fontSize: 15 * scale,
                                  fontWeight: FontWeight.w600,
                                  height: 1.0,
                                  fontFamily: 'packages/ui_kit/Quicksand',
                                ),
                              ),
                            ),
                          ),
                        SizedBox(height: 2 * scale),
                        SizedBox(
                          height: 15 * scale,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              request.tournamentName?.trim() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13 * scale,
                                fontWeight: FontWeight.w500,
                                color: HomeTokens.textMuted,
                                height: 1.0,
                                fontFamily: 'packages/ui_kit/Quicksand',
                              ),
                            ),
                          ),
                        ),
                        if (schedule.isNotEmpty) ...[
                          SizedBox(height: 2 * scale),
                          SizedBox(
                            height: 15 * scale,
                            child: RefereeGradientText(
                              schedule,
                              gradient: HomeTokens.gradientGoldText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w600,
                                height: 1.0,
                                fontFamily: 'packages/ui_kit/Quicksand',
                              ),
                            ),
                          ),
                        ],
                        SizedBox(height: 6 * scale),
                        _hairline(scale),
                        SizedBox(height: 3.2 * scale),
                        SizedBox(
                          height: 23 * scale,
                          child: _locationRow(scale, location, distance),
                        ),
                        SizedBox(height: 3.2 * scale),
                        _hairline(scale),
                        const Spacer(),
                        SizedBox(
                          height: 30 * scale,
                          child: Row(
                            children: [
                              Expanded(
                                child: fee == null
                                    ? const SizedBox.shrink()
                                    : RefereeGradientText(
                                        fee,
                                        gradient: HomeTokens.gradientOrangeText,
                                        style: TextStyle(
                                          fontSize: 18 * scale,
                                          fontWeight: FontWeight.w700,
                                          height: 1.0,
                                          fontFamily: 'packages/ui_kit/Quicksand',
                                        ),
                                      ),
                              ),
                              if (canAccept)
                                IgnorePointer(
                                  child: _CardButton(
                                    scale: scale,
                                    width: 87,
                                    label: 'Accept',
                                    background: HomeTokens.amber,
                                    textColor: HomeTokens.background,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (canAccept && canReject)
                                SizedBox(width: 10 * scale),
                              if (canReject)
                                IgnorePointer(
                                  child: _CardButton(
                                    scale: scale,
                                    width: 89,
                                    label: 'Decline',
                                    background: const Color(0x1AFFFFFF),
                                    textColor: HomeTokens.textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (canAccept)
              Positioned(
                right: (canReject ? 109 : 10) * scale,
                bottom: 3 * scale,
                width: 87 * scale,
                height: 44 * scale,
                child: Semantics(
                  button: true,
                  label: 'Accept request',
                  child: GestureDetector(
                    key: const ValueKey('home_request_accept'),
                    onTap: isProcessing ? null : onAccept,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            if (canReject)
              Positioned(
                right: 10 * scale,
                bottom: 3 * scale,
                width: 89 * scale,
                height: 44 * scale,
                child: Semantics(
                  button: true,
                  label: 'Decline request',
                  child: GestureDetector(
                    key: const ValueKey('home_request_decline'),
                    onTap: isProcessing ? null : onDecline,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SourcePill extends StatelessWidget {
  final double scale;
  final String source;

  const _SourcePill({required this.scale, required this.source});

  @override
  Widget build(BuildContext context) {
    final isPartner = source.toLowerCase().contains('partner');
    return Container(
      height: 19 * scale,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isPartner
              ? const [Color(0x1AFF58DD), Color(0x1ADC65AC)]
              : const [Color(0x1A7AD3FF), Color(0x1A4FBAF0)],
        ),
        borderRadius: BorderRadius.circular(10 * scale),
      ),
      child: RefereeGradientText(
        source,
        gradient: isPartner
            ? HomeTokens.gradientPinkText
            : HomeTokens.gradientBlueText,
        style: TextStyle(
          fontSize: 12 * scale,
          fontWeight: FontWeight.w500,
          height: 1.0,
          fontFamily: 'packages/ui_kit/Quicksand',
        ),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  final double scale;
  final double width;
  final String label;
  final Color background;
  final Color textColor;
  final FontWeight fontWeight;

  const _CardButton({
    required this.scale,
    required this.width,
    required this.label,
    required this.background,
    required this.textColor,
    required this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width * scale,
      height: 30 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14 * scale),
        border: background == HomeTokens.amber
            ? Border.all(
                color: const Color(0x33F4B41A),
                width: 0.6 * scale,
              )
            : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14 * scale,
          fontWeight: fontWeight,
          color: textColor,
          height: 1.0,
          fontFamily: 'packages/ui_kit/Quicksand',
        ),
      ),
    );
  }
}

Widget _locationRow(double scale, String location, String? distance) {
  if (location.isEmpty && distance == null) {
    return const SizedBox.shrink();
  }
  return Row(
    children: [
      if (location.isNotEmpty)
        Expanded(
          child: Row(
            children: [
              SportoSvgIcon(
                SportoRefereeBookingIcons.pinGreenSmall,
                size: 16 * scale,
              ),
              SizedBox(width: 4 * scale),
              Expanded(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w400,
                    color: HomeTokens.textMuted,
                    height: 1.0,
                    fontFamily: 'packages/ui_kit/Quicksand',
                  ),
                ),
              ),
            ],
          ),
        )
      else
        const Spacer(),
      if (distance != null) ...[
        SizedBox(width: 6 * scale),
        _DistancePill(scale: scale, label: distance),
      ],
    ],
  );
}

class _DistancePill extends StatelessWidget {
  final double scale;
  final String label;

  const _DistancePill({required this.scale, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 23 * scale,
      padding: EdgeInsets.fromLTRB(
        4 * scale,
        3.5 * scale,
        3 * scale,
        3 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0x1AF4B41A),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border.all(
          color: const Color(0x33F4B41A),
          width: 0.6 * scale,
        ),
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
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w500,
              color: HomeTokens.textPrimary,
              height: 1.0,
              fontFamily: 'packages/ui_kit/Quicksand',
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

Widget _hairline(double scale) {
  return Container(
    height: 0.8 * scale,
    decoration: const BoxDecoration(gradient: HomeTokens.gradientHairline),
  );
}

String _source(RefereeMatchRequestResponse request) {
  final label = requestSourceLabel(request);
  if (label.isEmpty) return '';
  if (label.startsWith('by ')) return 'By ${label.substring(3)}';
  return label;
}

String _date(RefereeMatchRequestResponse request) {
  final date = requestDateTime(request);
  if (date == null) return '';
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
  return '${weekdays[date.weekday - 1]}, ${date.day} '
      '${months[date.month - 1]}';
}

String _timeRange(RefereeMatchRequestResponse request) {
  final start = requestDateTime(request);
  if (start == null) return '';
  final end = _endTime(request, start);
  if (end == null) return _twelve(start);
  return '${_twelve(start)} – ${_twelve(end)}';
}

DateTime? _endTime(RefereeMatchRequestResponse request, DateTime start) {
  final schedule = request.raw['schedule'];
  String? rawEnd;
  if (schedule is Map) {
    rawEnd =
        (schedule['local_end_time'] ?? schedule['end_time'])?.toString().trim();
  }
  rawEnd ??= (request.raw['local_end_time'] ?? request.raw['end_time'])
      ?.toString()
      .trim();
  if (rawEnd != null && rawEnd.isNotEmpty) {
    final parsed = _parseClock(rawEnd);
    if (parsed != null) {
      return DateTime(
        start.year,
        start.month,
        start.day,
        parsed.$1,
        parsed.$2,
      );
    }
  }
  final minutes = _durationMinutes(request);
  if (minutes != null) return start.add(Duration(minutes: minutes));
  return null;
}

(int, int)? _parseClock(String value) {
  final text = value.trim().toUpperCase();
  final match =
      RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AP]M)?$').firstMatch(text);
  if (match == null) return null;
  var hour = int.tryParse(match.group(1)!);
  final minute = int.tryParse(match.group(2)!);
  if (hour == null || minute == null) return null;
  final period = match.group(3);
  if (period == 'PM' && hour < 12) hour += 12;
  if (period == 'AM' && hour == 12) hour = 0;
  if (hour > 23 || minute > 59) return null;
  return (hour, minute);
}

int? _durationMinutes(RefereeMatchRequestResponse request) {
  num? value;
  for (final key in ['duration_hours', 'duration', 'hours']) {
    final raw = request.raw[key];
    value = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
    if (value != null && value > 0) return (value * 60).round();
  }
  final minutes = request.raw['duration_minutes'];
  value = minutes is num ? minutes : num.tryParse(minutes?.toString() ?? '');
  if (value != null && value > 0) return value.round();
  return null;
}

String _clock(RefereeMatchRequestResponse request) {
  final start = requestDateTime(request);
  if (start != null) {
    return '${start.hour.toString().padLeft(2, '0')}:'
        '${start.minute.toString().padLeft(2, '0')}';
  }
  return request.raw['display_time']?.toString().trim() ?? '';
}

String _twelve(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}
