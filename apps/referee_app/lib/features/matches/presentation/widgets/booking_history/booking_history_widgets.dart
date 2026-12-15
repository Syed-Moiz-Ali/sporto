// Figma-faithful primitives for Booking History (100/101/103/106/108).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../bookings/bookings_common.dart';
import 'booking_history_helpers.dart';
import '../referee_request_widgets.dart';

abstract final class BookingHistoryColors {
  static const canvas = Color(0xFF090C10);
  static const card = Color(0xFF17191E);
  static const cardRaised = Color(0xFF1C2026);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFFA0A0A0);
  // Figma #666666 is below WCAG AA on #17191E; lifted to #8A929C (5.2:1).
  static const faint = Color(0xFF8A929C);
  static const green = Color(0xFF2BB673);
  static const greenBright = Color(0xFF99FFA3);
  static const greenEnd = Color(0xFF68EE76);
  static const amber = Color(0xFFF4B41A);
  static const blueA = Color(0xFF7AD3FF);
  static const blueB = Color(0xFF4FBAF0);
  static const redA = Color(0xFFFE6C6C);
  static const redB = Color(0xFFFE464B);
  static const borderRed = Color(0xFFFE595C);
  static const goldA = Color(0xFFFFD572);
  static const goldB = Color(0xFFFEBD38);
  static const orangeA = Color(0xFFFF9364);
  static const orangeB = Color(0xFFF25F33);
  static const hairline = Color(0x1AFFFFFF);
}

class _StatusPalette {
  const _StatusPalette({
    required this.colorA,
    required this.colorB,
    required this.border,
  });

  final Color colorA;
  final Color colorB;
  final Color border;
}

_StatusPalette _paletteFor(String label) {
  switch (label) {
    case 'Completed':
      return const _StatusPalette(
        colorA: BookingHistoryColors.blueA,
        colorB: BookingHistoryColors.blueB,
        border: BookingHistoryColors.green,
      );
    case 'Declined':
    case 'Cancelled':
      return const _StatusPalette(
        colorA: BookingHistoryColors.redA,
        colorB: BookingHistoryColors.redB,
        border: BookingHistoryColors.borderRed,
      );
    case 'Expired':
      return const _StatusPalette(
        colorA: BookingHistoryColors.goldA,
        colorB: BookingHistoryColors.goldB,
        border: Color(0x80FEBD38),
      );
    case 'Live':
      return const _StatusPalette(
        colorA: BookingHistoryColors.orangeA,
        colorB: BookingHistoryColors.orangeB,
        border: Color(0x4DF53E02),
      );
    default:
      return const _StatusPalette(
        colorA: BookingHistoryColors.blueA,
        colorB: BookingHistoryColors.blueB,
        border: Color(0x1FD5CFC4),
      );
  }
}

/// 44px header with a 36px back chip at x=20 and title at x=66 (Figma 100).
class BookingHistoryHeader extends StatelessWidget {
  final double scale;
  final String title;
  final VoidCallback? onBack;
  final Key? backKey;

  const BookingHistoryHeader({
    super.key,
    required this.scale,
    required this.title,
    this.onBack,
    this.backKey,
  });

  @override
  Widget build(BuildContext context) {
    final target = math.max(44.0, 44 * scale);
    return SizedBox(
      height: target,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: 16 * scale,
          end: 20 * scale,
        ),
        child: Row(
          children: [
            Semantics(
              container: true,
              button: onBack != null,
              enabled: onBack != null,
              label: 'Back',
              excludeSemantics: true,
              child: GestureDetector(
                key: backKey,
                onTap: onBack,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: target,
                  height: target,
                  child: Center(
                    child: Container(
                      width: 36 * scale,
                      height: 36 * scale,
                      decoration: BoxDecoration(
                        color: const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(10 * scale),
                      ),
                      alignment: Alignment.center,
                      child: SportoSvgIcon(
                        SportoRefereeBookingIcons.back,
                        width: 6 * scale,
                        height: 12 * scale,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 6 * scale),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: bookingStyle(
                  scale: scale,
                  size: 18,
                  weight: FontWeight.w700,
                  color: BookingHistoryColors.white,
                  lineHeight: 23,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Four 80x56 stat tiles (350 total at 390) derived strictly from real rows.
class BookingHistoryStatsRow extends StatelessWidget {
  final double scale;
  final BookingHistoryStats stats;

  const BookingHistoryStatsRow({
    super.key,
    required this.scale,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final earned = stats.earned;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 20 * scale,
        vertical: 10 * scale,
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatTile(
              key: const ValueKey('booking_history_stat_total'),
              scale: scale,
              value: '${stats.total}',
              label: 'Total',
              valueColor: BookingHistoryColors.white,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: _StatTile(
              key: const ValueKey('booking_history_stat_completed'),
              scale: scale,
              value: '${stats.completed}',
              label: 'Completed',
              valueColor: BookingHistoryColors.green,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: _StatTile(
              key: const ValueKey('booking_history_stat_declined'),
              scale: scale,
              value: '${stats.declined}',
              label: 'Declined',
              valueColor: BookingHistoryColors.amber,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: _StatTile(
              key: const ValueKey('booking_history_stat_earned'),
              scale: scale,
              value: earned == null ? '\u2014' : formatRupeeAmount(earned),
              label: 'Earned',
              valueColor: BookingHistoryColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final double scale;
  final String value;
  final String label;
  final Color valueColor;

  const _StatTile({
    super.key,
    required this.scale,
    required this.value,
    required this.label,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56 * scale,
      decoration: BoxDecoration(
        color: const Color(0x331B2335),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: const Color(0x661B2335), width: 1),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: 6 * scale,
        vertical: 6.8 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 23 * scale,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: bookingStyle(
                    scale: scale,
                    size: 18,
                    weight: FontWeight.w700,
                    color: valueColor,
                    lineHeight: 23,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 2 * scale),
          SizedBox(
            height: 15 * scale,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  label,
                  maxLines: 1,
                  style: bookingStyle(
                    scale: scale,
                    size: 12,
                    weight: FontWeight.w400,
                    color: BookingHistoryColors.muted,
                    lineHeight: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill tabs: All / Accepted / Completed / Declined / Expired (100/101/103/
/// 106/108). Visual pill is 27px tall; the hit target is 44px tall.
class BookingHistoryFilterTabs extends StatelessWidget {
  final double scale;
  final BookingHistoryFilter selected;
  final ValueChanged<BookingHistoryFilter> onSelected;

  const BookingHistoryFilterTabs({
    super.key,
    required this.scale,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final target = math.max(44.0, 44 * scale);
    return SizedBox(
      height: target,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 20 * scale),
        child: Row(
          children: [
            for (final filter in BookingHistoryFilter.values) ...[
              if (filter != BookingHistoryFilter.values.first)
                SizedBox(width: 8 * scale),
              _FilterPill(
                key: ValueKey('booking_history_tab_${filter.name}'),
                scale: scale,
                filter: filter,
                selected: selected == filter,
                onTap: () => onSelected(filter),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final double scale;
  final BookingHistoryFilter filter;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    super.key,
    required this.scale,
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final target = math.max(44.0, 44 * scale);
    return Semantics(
      button: true,
      selected: selected,
      label: '${filter.label} tab',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: target,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 4 * scale),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minWidth: target, minHeight: 27 * scale),
                child: Container(
                  height: 27 * scale,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(horizontal: 10 * scale),
                  decoration: BoxDecoration(
                    color: selected
                        ? BookingHistoryColors.green
                        : BookingHistoryColors.cardRaised,
                    borderRadius: BorderRadius.circular(20 * scale),
                    border: selected
                        ? Border.all(
                            color: BookingHistoryColors.green,
                            width: 1,
                          )
                        : null,
                  ),
                  child: Text(
                    filter.label,
                    maxLines: 1,
                    style: bookingStyle(
                      scale: scale,
                      size: 12,
                      weight: selected ? FontWeight.w700 : FontWeight.w400,
                      color: selected
                          ? const Color(0xFF0E0C08)
                          : BookingHistoryColors.muted,
                      lineHeight: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BookingHistoryCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final DateTime now;
  final VoidCallback? onTap;
  final VoidCallback? onStart;

  const BookingHistoryCard({
    super.key,
    required this.scale,
    required this.match,
    required this.now,
    this.onTap,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final statusLabel = historyStatusLabel(match);
    final acceptedLayout = historyIsAccepted(match);
    if (acceptedLayout) {
      return _AcceptedBookingCard(
        scale: scale,
        match: match,
        now: now,
        statusLabel: statusLabel,
        onTap: onTap,
        onStart: onStart,
      );
    }
    return _RecordBookingCard(
      scale: scale,
      match: match,
      now: now,
      statusLabel: statusLabel,
      onTap: onTap,
    );
  }
}

class _RecordBookingCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final DateTime now;
  final String statusLabel;
  final VoidCallback? onTap;

  const _RecordBookingCard({
    required this.scale,
    required this.match,
    required this.now,
    required this.statusLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(statusLabel);
    final source = bookingSourcePillLabel(match);
    final schedule = bookingScheduleLabel(match, now);
    final subtitle = historySubtitle(match);
    final sport = bookingSport(match);
    final venue = bookingVenueTitle(match);
    final fee = bookingFeeText(match);
    final reason = historyBookingReason(match);
    final completed = historyIsCompleted(match);

    return BookingsCardSurface(
      key: ValueKey('booking_history_card_${match.id}'),
      scale: scale,
      radius: 16,
      baseColor: BookingHistoryColors.card,
      borderColor: palette.border,
      borderWidth: 0.75,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(12 * scale),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 22 * scale,
              child: Row(
                children: [
                  BookingsWashPill(
                    scale: scale,
                    label: statusLabel,
                    height: 22,
                    radius: 80,
                    fontWeight: FontWeight.w600,
                    colorA: palette.colorA,
                    colorB: palette.colorB,
                  ),
                  if (source.isNotEmpty) ...[
                    SizedBox(width: 8 * scale),
                    Flexible(
                      child: BookingsSourcePill(scale: scale, label: source),
                    ),
                  ],
                  if (schedule.isNotEmpty) ...[
                    SizedBox(width: 8 * scale),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 150 * scale),
                      child: Text(
                        schedule,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: bookingStyle(
                          scale: scale,
                          size: 12,
                          weight: FontWeight.w500,
                          color: BookingHistoryColors.faint,
                          lineHeight: 15,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 8 * scale),
            _HistoryTitle(scale: scale, match: match),
            SizedBox(height: 8 * scale),
            if (subtitle.isNotEmpty)
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: bookingStyle(
                  scale: scale,
                  size: 12,
                  weight: FontWeight.w400,
                  color: BookingHistoryColors.muted,
                  lineHeight: 18,
                ),
              ),
            SizedBox(
              height: 18 * scale,
              child: Row(
                children: [
                  Expanded(
                    child: Row(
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
                                weight: FontWeight.w400,
                                color: BookingHistoryColors.green,
                                lineHeight: 15,
                              ),
                            ),
                          ),
                        if (sport.isNotEmpty && venue.isNotEmpty)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6 * scale,
                            ),
                            child: Container(
                              width: 3 * scale,
                              height: 3 * scale,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: BookingHistoryColors.faint,
                              ),
                            ),
                          ),
                        if (venue.isNotEmpty)
                          Expanded(
                            child: Text(
                              venue,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: bookingStyle(
                                scale: scale,
                                size: 12,
                                weight: FontWeight.w400,
                                color: BookingHistoryColors.faint,
                                lineHeight: 15,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (fee != null) ...[
                    SizedBox(width: 8 * scale),
                    Text(
                      fee,
                      maxLines: 1,
                      style: bookingStyle(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w700,
                        color: completed
                            ? BookingHistoryColors.green
                            : BookingHistoryColors.muted,
                        lineHeight: 18,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (reason.isNotEmpty) ...[
              SizedBox(height: 8 * scale),
              Text(
                'Reason: $reason',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: bookingStyle(
                  scale: scale,
                  size: 12,
                  weight: FontWeight.w400,
                  color: BookingHistoryColors.muted,
                  lineHeight: 18,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AcceptedBookingCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final DateTime now;
  final String statusLabel;
  final VoidCallback? onTap;
  final VoidCallback? onStart;

  const _AcceptedBookingCard({
    required this.scale,
    required this.match,
    required this.now,
    required this.statusLabel,
    this.onTap,
    this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _paletteFor(statusLabel);
    final source = bookingSourcePillLabel(match, capitalizePartner: true);
    final schedule = bookingScheduleLabel(match, now);
    final sport = bookingSport(match);
    final code = bookingCode(match);
    final hasSportRow = sport.isNotEmpty || code.isNotEmpty;
    final subtitle = historySubtitle(match);
    final address = bookingAddressText(match);
    final distance = bookingDistanceText(match);
    final hasLocation = address.isNotEmpty || distance != null;
    final countdown = bookingCountdownHms(match, now);
    final timeRange = bookingTimeRange(match);
    final hasFooterRow = countdown != null || timeRange.isNotEmpty;

    return BookingsCardSurface(
      key: ValueKey('booking_history_card_${match.id}'),
      scale: scale,
      radius: 14,
      baseColor: BookingHistoryColors.cardRaised,
      borderColor: palette.border,
      borderWidth: 0.75,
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
                  BookingsWashPill(
                    scale: scale,
                    label: statusLabel,
                    colorA: palette.colorA,
                    colorB: palette.colorB,
                  ),
                  if (source.isNotEmpty) ...[
                    SizedBox(width: 8 * scale),
                    Flexible(
                      child: BookingsSourcePill(scale: scale, label: source),
                    ),
                  ],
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
            if (hasSportRow) ...[
              SizedBox(height: 10 * scale),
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
            ],
            SizedBox(height: 10 * scale),
            _HistoryTitle(scale: scale, match: match),
            if (subtitle.isNotEmpty) ...[
              SizedBox(height: 2 * scale),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: bookingStyle(
                  scale: scale,
                  size: 12,
                  weight: FontWeight.w400,
                  color: BookingHistoryColors.muted,
                  lineHeight: 15,
                ),
              ),
            ],
            if (hasLocation) ...[
              SizedBox(height: 10 * scale),
              BookingsLocationBlock(
                scale: scale,
                address: address,
                distance: distance,
              ),
            ],
            SizedBox(height: 10 * scale),
            if (hasFooterRow) ...[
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
                                    color: BookingHistoryColors.white,
                                    lineHeight: 18,
                                  ),
                                ),
                                Flexible(
                                  child: RefereeGradientText(
                                    countdown,
                                    gradient: const LinearGradient(
                                      colors: [
                                        BookingHistoryColors.greenBright,
                                        BookingHistoryColors.greenEnd,
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: bookingStyle(
                                      scale: scale,
                                      size: 14,
                                      weight: FontWeight.w500,
                                      lineHeight: 18,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    if (timeRange.isNotEmpty)
                      Text(
                        'At $timeRange',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bookingStyle(
                          scale: scale,
                          size: 12,
                          weight: FontWeight.w500,
                          color: BookingHistoryColors.white,
                          lineHeight: 15,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 6 * scale),
            ],
            BookingsActionButton(
              buttonKey: ValueKey('booking_history_start_${match.id}'),
              scale: scale,
              width: 330,
              visualHeight: 34,
              radius: 10,
              label: 'START MATCH',
              semanticsLabel: 'Start match',
              color: BookingHistoryColors.green,
              shadow: true,
              textStyle: bookingStyle(
                scale: scale,
                size: 14,
                weight: FontWeight.w700,
                color: BookingHistoryColors.canvas,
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

class _HistoryTitle extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;

  const _HistoryTitle({required this.scale, required this.match});

  @override
  Widget build(BuildContext context) {
    final a = historyTeamA(match);
    final b = historyTeamB(match);
    final style = bookingStyle(
      scale: scale,
      size: 16,
      weight: FontWeight.w600,
      color: BookingHistoryColors.white,
      lineHeight: 20,
    );
    if (a.isNotEmpty && b.isNotEmpty && a != b) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8 * scale,
        runSpacing: 2 * scale,
        children: [
          Text(a, style: style),
          Text(
            'Vs',
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w600,
              color: BookingHistoryColors.faint,
              lineHeight: 15,
            ),
          ),
          Text(b, style: style),
        ],
      );
    }
    return Text(
      historyPrimaryTitle(match),
      style: style,
    );
  }
}

class BookingGroupBanner extends StatelessWidget {
  final double scale;
  final BookingGroupSummary group;

  const BookingGroupBanner({
    super.key,
    required this.scale,
    required this.group,
  });

  @override
  Widget build(BuildContext context) {
    final chips = <String>[
      if (group.originalBookingId != null)
        'Original #${group.originalBookingId}',
      if (formatBookingMinutes(group.originalDurationMinutes) != null)
        'Original ${formatBookingMinutes(group.originalDurationMinutes)}',
      if (formatBookingMinutes(group.extensionDurationMinutes) != null)
        'Extension ${formatBookingMinutes(group.extensionDurationMinutes)}',
      if (formatBookingMinutes(group.totalConfirmedDurationMinutes) != null)
        'Total ${formatBookingMinutes(group.totalConfirmedDurationMinutes)}',
      if (group.activeServiceBookingId != null)
        'Active service #${group.activeServiceBookingId}',
    ];
    final title = group.groupId == null
        ? 'Booking group'
        : 'Booking group #${group.groupId}';

    return Container(
      key: ValueKey('booking_history_group_${group.groupId ?? 'x'}'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 12 * scale,
        vertical: 10 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF12161C),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: const Color(0x331B2335)),
      ),
      child: Wrap(
        spacing: 8 * scale,
        runSpacing: 4 * scale,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            title,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w600,
              color: BookingHistoryColors.white,
              lineHeight: 15,
            ),
          ),
          for (final chip in chips)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 6 * scale,
                vertical: 2 * scale,
              ),
              decoration: BoxDecoration(
                color: const Color(0x1A7AD3FF),
                borderRadius: BorderRadius.circular(8 * scale),
              ),
              child: Text(
                chip,
                style: bookingStyle(
                  scale: scale,
                  size: 12,
                  weight: FontWeight.w500,
                  color: BookingHistoryColors.blueA,
                  lineHeight: 15,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class BookingHistorySkeleton extends StatelessWidget {
  final double scale;

  const BookingHistorySkeleton({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Loading booking history',
      child: ListView(
        key: const ValueKey('booking_history_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          10 * scale,
          20 * scale,
          32 * scale,
        ),
        children: [
          for (final height in const [118.0, 144.0, 118.0]) ...[
            Container(
              height: height * scale,
              decoration: BoxDecoration(
                color: BookingHistoryColors.card,
                borderRadius: BorderRadius.circular(16 * scale),
              ),
              padding: EdgeInsets.all(12 * scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120 * scale,
                    height: 16 * scale,
                    decoration: BoxDecoration(
                      color: const Color(0x33283040),
                      borderRadius: BorderRadius.circular(8 * scale),
                    ),
                  ),
                  SizedBox(height: 14 * scale),
                  Container(
                    width: 220 * scale,
                    height: 16 * scale,
                    decoration: BoxDecoration(
                      color: const Color(0x33283040),
                      borderRadius: BorderRadius.circular(6 * scale),
                    ),
                  ),
                  SizedBox(height: 10 * scale),
                  Container(
                    width: 160 * scale,
                    height: 12 * scale,
                    decoration: BoxDecoration(
                      color: const Color(0x22283040),
                      borderRadius: BorderRadius.circular(6 * scale),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14 * scale),
          ],
        ],
      ),
    );
  }
}

class BookingHistoryEmptyState extends StatelessWidget {
  final double scale;
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onRefresh;
  final Key? refreshKey;

  const BookingHistoryEmptyState({
    super.key,
    required this.scale,
    required this.icon,
    required this.title,
    required this.message,
    required this.onRefresh,
    this.refreshKey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24 * scale,
        48 * scale,
        24 * scale,
        24 * scale,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88 * scale,
            height: 88 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1C2026), Color(0xFF12161C)],
              ),
              border: Border.all(color: const Color(0x33F4B41A)),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 36 * scale,
              color: BookingHistoryColors.amber,
            ),
          ),
          SizedBox(height: 18 * scale),
          Text(
            title,
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 16,
              weight: FontWeight.w700,
              color: BookingHistoryColors.white,
              lineHeight: 22,
            ),
          ),
          SizedBox(height: 6 * scale),
          Text(
            message,
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: BookingHistoryColors.muted,
              lineHeight: 18,
            ),
          ),
          SizedBox(height: 18 * scale),
          Semantics(
            button: true,
            label: 'Refresh booking history',
            excludeSemantics: true,
            child: GestureDetector(
              key: refreshKey,
              behavior: HitTestBehavior.opaque,
              onTap: onRefresh,
              child: Container(
                height: math.max(44.0, 44 * scale),
                constraints: BoxConstraints(
                  minWidth: math.max(44.0, 120 * scale),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: BookingHistoryColors.amber,
                  borderRadius: BorderRadius.circular(14 * scale),
                ),
                child: Text(
                  'Refresh',
                  maxLines: 1,
                  style: bookingStyle(
                    scale: scale,
                    size: 14,
                    weight: FontWeight.w700,
                    color: const Color(0xFF0E0C08),
                    lineHeight: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BookingHistoryErrorCard extends StatelessWidget {
  final double scale;
  final VoidCallback onRetry;

  const BookingHistoryErrorCard({
    super.key,
    required this.scale,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: BookingHistoryColors.cardRaised,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x33F4B41A)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44 * scale,
            height: 44 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1AF4B41A),
              border: Border.all(color: const Color(0x33F4B41A)),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.cloud_off_rounded,
              size: 22 * scale,
              color: BookingHistoryColors.amber,
            ),
          ),
          SizedBox(height: 12 * scale),
          Text(
            "Couldn't load booking history",
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 15,
              weight: FontWeight.w700,
              color: BookingHistoryColors.white,
              lineHeight: 20,
            ),
          ),
          SizedBox(height: 4 * scale),
          Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: BookingHistoryColors.muted,
              lineHeight: 18,
            ),
          ),
          SizedBox(height: 14 * scale),
          Semantics(
            button: true,
            label: 'Retry loading booking history',
            excludeSemantics: true,
            child: GestureDetector(
              key: const ValueKey('booking_history_retry_button'),
              behavior: HitTestBehavior.opaque,
              onTap: onRetry,
              child: Container(
                height: math.max(44.0, 44 * scale),
                constraints:
                    BoxConstraints(minWidth: math.max(44.0, 120 * scale)),
                padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: BookingHistoryColors.amber,
                  borderRadius: BorderRadius.circular(14 * scale),
                ),
                child: Text(
                  'Retry',
                  maxLines: 1,
                  style: bookingStyle(
                    scale: scale,
                    size: 14,
                    weight: FontWeight.w700,
                    color: const Color(0xFF0E0C08),
                    lineHeight: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
