// Live / Upcoming / Completed match + booking cards (Figma 27/29/33).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'bookings_common.dart';

enum BookingsMatchVariant { live, upcoming, completed }

class BookingsMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final BookingsMatchVariant variant;
  final DateTime now;
  final VoidCallback? onViewDetails;
  final VoidCallback? onStart;

  const BookingsMatchCard({
    super.key,
    required this.scale,
    required this.match,
    required this.variant,
    required this.now,
    this.onViewDetails,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    switch (variant) {
      case BookingsMatchVariant.live:
        return _LiveMatchCard(
          scale: scale,
          match: match,
          now: now,
          onViewDetails: onViewDetails,
        );
      case BookingsMatchVariant.upcoming:
        return _UpcomingMatchCard(
          scale: scale,
          match: match,
          now: now,
          onViewDetails: onViewDetails,
          onStart: onStart,
        );
      case BookingsMatchVariant.completed:
        return _CompletedMatchCard(
          scale: scale,
          match: match,
          onViewDetails: onViewDetails,
        );
    }
  }
}

const LinearGradient _matchOverlayGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0x0A00D816),
    Color(0x144FBAF0),
    Color(0x0AFEBD38),
  ],
  stops: [0.0, 0.5385, 1.0],
);

Widget? _buildTextBody({
  required double scale,
  required String customer,
  required String tournament,
}) {
  final lines = <Widget>[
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
        height: 18 * scale,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            tournament,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bookingStyle(
              scale: scale,
              size: 14,
              weight: FontWeight.w600,
              color: const Color(0xFFFFFFFF),
              lineHeight: 18,
            ),
          ),
        ),
      ),
  ];
  if (lines.isEmpty) return null;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < lines.length; i++) ...[
        if (i > 0) SizedBox(height: 2 * scale),
        lines[i],
      ],
    ],
  );
}

// ---------------------------------------------------------------------------
// Live card (Figma 27, 350x167)
// ---------------------------------------------------------------------------

class _LiveMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final DateTime now;
  final VoidCallback? onViewDetails;

  const _LiveMatchCard({
    required this.scale,
    required this.match,
    required this.now,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final sport = bookingSport(match);
    final code = bookingCode(match);
    final source = bookingSourcePillLabel(match, capitalizePartner: true);
    final clock = bookingClockText(match);
    final customer = bookingCustomerName(match);
    final tournament = bookingTournamentName(match);
    final dateLabel = bookingDateLabel(match);
    final timeRange = bookingTimeRange(match);
    final venue = bookingVenueTitle(match);
    final addressRaw = bookingAddressText(match);
    final hasVenue = venue.isNotEmpty;
    final title = hasVenue ? venue : addressRaw;
    final address = hasVenue &&
            addressRaw.isNotEmpty &&
            addressRaw.toLowerCase() != venue.toLowerCase()
        ? addressRaw
        : '';
    final distance = bookingDistanceText(match);
    final remaining = bookingLiveRemainingText(match, now);
    final hasLocation =
        title.isNotEmpty || address.isNotEmpty || distance != null;

    final nameLine = customer.isNotEmpty
        ? SizedBox(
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
          )
        : (tournament.isNotEmpty
            ? SizedBox(
                height: 18 * scale,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tournament,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingStyle(
                      scale: scale,
                      size: 14,
                      weight: FontWeight.w600,
                      color: const Color(0xFFFFFFFF),
                      lineHeight: 18,
                    ),
                  ),
                ),
              )
            : null);

    final bodyLines = <Widget>[
      if (nameLine != null) nameLine,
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

    return BookingsCardSurface(
      key: ValueKey('live_match_card_${match.id}'),
      scale: scale,
      radius: 16,
      baseColor: const Color(0xFF1C2026),
      overlayColors: _matchOverlayGradient.colors,
      overlayStops: _matchOverlayGradient.stops,
      borderColor: const Color(0x1AFEBD38),
      onTap: onViewDetails,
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
              height: 22 * scale,
              child: Row(
                children: [
                  _LivePill(scale: scale),
                  SizedBox(width: 10 * scale),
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
            if (bodyLines.isNotEmpty) ...[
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
            ],
            if (hasLocation) ...[
              _LiveLocationBlock(
                scale: scale,
                title: title,
                address: address,
                distance: distance,
              ),
              SizedBox(height: 6 * scale),
            ],
            SizedBox(
              height: math.max(44.0, 44 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: remaining != null
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.end,
                children: [
                  if (remaining != null)
                    _SessionEndsPill(scale: scale, remaining: remaining),
                  _ViewDetailsButton(
                    scale: scale,
                    buttonKey: ValueKey('view_details_match_${match.id}'),
                    onTap: onViewDetails,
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

class _LivePill extends StatelessWidget {
  final double scale;

  const _LivePill({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22 * scale,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(80 * scale),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9364), Color(0xFFF25F33)],
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          Text(
            'Live',
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: const Color(0xFFFFFFFF),
              lineHeight: 15,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveLocationBlock extends StatelessWidget {
  final double scale;
  final String title;
  final String address;
  final String? distance;

  const _LiveLocationBlock({
    required this.scale,
    required this.title,
    required this.address,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = title.isNotEmpty || address.isNotEmpty;
    return SizedBox(
      height: 38 * scale,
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
            height: 30 * scale,
            child: Row(
              children: [
                if (hasText) ...[
                  SportoSvgIcon(
                    SportoRefereeBookingIcons.pinGreenSmall,
                    size: 16 * scale,
                  ),
                  SizedBox(width: 2 * scale),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title.isNotEmpty)
                          SizedBox(
                            height: 15 * scale,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: bookingStyle(
                                  scale: scale,
                                  size: 12,
                                  weight: FontWeight.w500,
                                  color: const Color(0xFFFFFFFF),
                                  lineHeight: 15,
                                ),
                              ),
                            ),
                          ),
                        if (title.isNotEmpty && address.isNotEmpty)
                          SizedBox(height: 2 * scale),
                        if (address.isNotEmpty)
                          SizedBox(
                            height: 13 * scale,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                address,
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
                    ),
                  ),
                ] else
                  const Spacer(),
                if (distance != null) ...[
                  if (hasText) SizedBox(width: 6 * scale),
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

class _SessionEndsPill extends StatelessWidget {
  final double scale;
  final String remaining;

  const _SessionEndsPill({required this.scale, required this.remaining});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34 * scale,
      padding: EdgeInsets.symmetric(horizontal: 14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12 * scale),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0DFE6C6C), Color(0x0DFE464B)],
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RefereeGradientText(
            remaining,
            gradient: const LinearGradient(
              colors: [Color(0xFFFE6C6C), Color(0xFFFE464B)],
            ),
            maxLines: 1,
            style: bookingStyle(
              scale: scale,
              size: 14,
              weight: FontWeight.w700,
              lineHeight: 18,
            ),
          ),
          SizedBox(width: 6 * scale),
          Text(
            'Session ends in',
            maxLines: 1,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: const Color(0xFFA0A0A0),
              lineHeight: 15,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Upcoming card (Figma 29, 340x193 / 340x213)
// ---------------------------------------------------------------------------

class _UpcomingMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final DateTime now;
  final VoidCallback? onViewDetails;
  final VoidCallback? onStart;

  const _UpcomingMatchCard({
    required this.scale,
    required this.match,
    required this.now,
    this.onViewDetails,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final sport = bookingSport(match);
    final code = bookingCode(match);
    final source = bookingSourcePillLabel(match, capitalizePartner: true);
    final schedule = bookingScheduleLabel(match, now);
    final customer = bookingCustomerName(match);
    final tournament = bookingTournamentName(match);
    final address = bookingAddressText(match);
    final distance = bookingDistanceText(match);
    final countdown = bookingCountdownHms(match, now);
    final timeRange = bookingTimeRange(match);
    final hasSportRow = sport.isNotEmpty || code.isNotEmpty;
    final textBody = _buildTextBody(
      scale: scale,
      customer: customer,
      tournament: tournament,
    );
    final hasLocation = address.isNotEmpty || distance != null;
    final startLabel = match.isBooking ? 'START SESSION' : 'START MATCH';

    return BookingsCardSurface(
      key: ValueKey('upcoming_match_card_${match.id}'),
      scale: scale,
      radius: 14,
      baseColor: const Color(0xFF1C2026),
      borderColor: Colors.transparent,
      onTap: onViewDetails,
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
                    child: Row(
                      children: [
                        BookingsWashPill(
                          scale: scale,
                          label: 'Upcoming',
                          colorA: const Color(0xFFFF9364),
                          colorB: const Color(0xFFF25F33),
                        ),
                        if (source.isNotEmpty) ...[
                          SizedBox(width: 8 * scale),
                          Flexible(
                            child: BookingsSourcePill(
                              scale: scale,
                              label: source,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (schedule.isNotEmpty) ...[
                    SizedBox(width: 8 * scale),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 140 * scale),
                      child: Text(
                        schedule,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: bookingStyle(
                          scale: scale,
                          size: 12,
                          weight: FontWeight.w600,
                          color: const Color(0xFFAAAAAA),
                          lineHeight: 15,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 10 * scale),
            if (hasSportRow || textBody != null) ...[
              if (hasSportRow)
                SizedBox(
                  height: 15 * scale,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BookingsSportCode(
                      scale: scale,
                      sport: sport,
                      code: code,
                    ),
                  ),
                ),
              if (hasSportRow && textBody != null) SizedBox(height: 2 * scale),
              if (textBody != null) textBody,
              SizedBox(height: 10 * scale),
            ],
            if (hasLocation) ...[
              BookingsLocationBlock(
                scale: scale,
                address: address,
                distance: distance,
              ),
              SizedBox(height: 10 * scale),
            ],
            SizedBox(
              height: 18 * scale,
              child: Row(
                children: [
                  Expanded(
                    child: countdown == null
                        ? const SizedBox.shrink()
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Starts in ',
                                style: bookingStyle(
                                  scale: scale,
                                  size: 14,
                                  weight: FontWeight.w500,
                                  color: const Color(0xFFFFFFFF),
                                  lineHeight: 18,
                                ),
                              ),
                              RefereeGradientText(
                                countdown,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF99FFA3),
                                    Color(0xFF68EE76),
                                  ],
                                ),
                                maxLines: 1,
                                style: bookingStyle(
                                  scale: scale,
                                  size: 14,
                                  weight: FontWeight.w500,
                                  lineHeight: 18,
                                ),
                              ),
                            ],
                          ),
                  ),
                  if (timeRange.isNotEmpty)
                    Text(
                      'At $timeRange',
                      maxLines: 1,
                      style: bookingStyle(
                        scale: scale,
                        size: 12,
                        weight: FontWeight.w500,
                        color: const Color(0xFFFFFFFF),
                        lineHeight: 15,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 6 * scale),
            BookingsActionButton(
              buttonKey: match.isBooking
                  ? ValueKey('start_session_${match.id}')
                  : ValueKey('start_match_${match.id}'),
              scale: scale,
              width: 320,
              visualHeight: 34,
              radius: 10,
              label: startLabel,
              semanticsLabel: match.isBooking ? 'Start session' : 'Start match',
              color: const Color(0xFF2BB673),
              shadow: true,
              textStyle: bookingStyle(
                scale: scale,
                size: 14,
                weight: FontWeight.w700,
                color: const Color(0xFF090C10),
                lineHeight: 18,
              ),
              onTap: onStart,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Completed card (Figma 33, 340x169)
// ---------------------------------------------------------------------------

class _CompletedMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final VoidCallback? onViewDetails;

  const _CompletedMatchCard({
    required this.scale,
    required this.match,
    this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final sport = bookingSport(match);
    final code = bookingCode(match);
    final source = bookingSourcePillLabel(match, capitalizePartner: true);
    final dateTimeLabel = bookingCompletedDateTimeLabel(match);
    final customer = bookingCustomerName(match);
    final tournament = bookingTournamentName(match);
    final address = bookingAddressText(match);
    final distance = bookingDistanceText(match);
    final fee = bookingFeeText(match);
    final hasSportRow = sport.isNotEmpty || code.isNotEmpty;
    final textBody = _buildTextBody(
      scale: scale,
      customer: customer,
      tournament: tournament,
    );
    final hasLocation = address.isNotEmpty || distance != null;

    return BookingsCardSurface(
      key: ValueKey('completed_match_card_${match.id}'),
      scale: scale,
      radius: 14,
      baseColor: const Color(0xFF1C2026),
      borderColor: Colors.transparent,
      onTap: onViewDetails,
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
                    child: Row(
                      children: [
                        BookingsWashPill(
                          scale: scale,
                          label: 'Completed',
                          colorA: const Color(0xFF2BB673),
                          colorB: const Color(0xFF2BB673),
                        ),
                        if (source.isNotEmpty) ...[
                          SizedBox(width: 8 * scale),
                          Flexible(
                            child: BookingsSourcePill(
                              scale: scale,
                              label: source,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (dateTimeLabel.isNotEmpty) ...[
                    SizedBox(width: 8 * scale),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 160 * scale),
                      child: Text(
                        dateTimeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: bookingStyle(
                          scale: scale,
                          size: 12,
                          weight: FontWeight.w600,
                          color: const Color(0xFFAAAAAA),
                          lineHeight: 15,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 10 * scale),
            if (hasSportRow || textBody != null) ...[
              if (hasSportRow)
                SizedBox(
                  height: 15 * scale,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BookingsSportCode(
                      scale: scale,
                      sport: sport,
                      code: code,
                    ),
                  ),
                ),
              if (hasSportRow && textBody != null) SizedBox(height: 2 * scale),
              if (textBody != null) textBody,
              SizedBox(height: 10 * scale),
            ],
            if (hasLocation) ...[
              BookingsLocationBlock(
                scale: scale,
                address: address,
                distance: distance,
              ),
              SizedBox(height: 10 * scale),
            ],
            SizedBox(
              height: math.max(44.0, 44 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (fee != null)
                    Expanded(
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: _EarningsPill(scale: scale, fee: fee),
                      ),
                    )
                  else
                    const Spacer(),
                  if (fee != null) SizedBox(width: 10 * scale),
                  _ViewDetailsButton(
                    scale: scale,
                    buttonKey: ValueKey('view_details_match_${match.id}'),
                    onTap: onViewDetails,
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

class _EarningsPill extends StatelessWidget {
  final double scale;
  final String fee;

  const _EarningsPill({required this.scale, required this.fee});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34 * scale,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12 * scale),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2A22), Color(0xFF121B16)],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 22 * scale,
            height: 22 * scale,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [Color(0xFFED7B00), Color(0xFFCF9E24)],
              ),
            ),
            alignment: Alignment.center,
            child: SportoSvgIcon(
              SportoHomeRedesignIcons.rupee,
              width: 8.3 * scale,
              height: 12 * scale,
              color: const Color(0xFF2B1E05),
            ),
          ),
          SizedBox(width: 6 * scale),
          Text(
            fee,
            maxLines: 1,
            style: bookingStyle(
              scale: scale,
              size: 14,
              weight: FontWeight.w700,
              color: const Color(0xFFFFFFFF),
              lineHeight: 18,
            ),
          ),
          SizedBox(width: 4 * scale),
          Text(
            'Earned',
            maxLines: 1,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w600,
              color: const Color(0xFFFEBD38),
              lineHeight: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewDetailsButton extends StatelessWidget {
  final double scale;
  final Key? buttonKey;
  final VoidCallback? onTap;

  const _ViewDetailsButton({
    required this.scale,
    this.buttonKey,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BookingsActionButton(
      buttonKey: buttonKey,
      scale: scale,
      width: 120,
      visualHeight: 34,
      radius: 12,
      label: 'View Details',
      semanticsLabel: 'View details',
      color: const Color(0xFF17191E),
      borderColor: const Color(0x337BD0FA),
      textStyle: bookingStyle(
        scale: scale,
        size: 14,
        weight: FontWeight.w500,
        color: const Color(0xFFA0A0A0),
        lineHeight: 18,
      ),
      onTap: onTap,
    );
  }
}
