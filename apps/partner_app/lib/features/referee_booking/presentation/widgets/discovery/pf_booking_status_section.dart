import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../application/booking_models.dart';
import '../figma_status_pill.dart';

/// Figma 04/38/45/55 status section: gold @6% card (350 wide, pad 10, r16)
/// with Upcoming/Ongoing/Completed tabs (counts from real bookings) and
/// the filtered booking rows. Tabs keep their 27px visual inside a 44px
/// tap target. Empty tab states are designed, not blank.
class PfBookingStatusSection extends StatelessWidget {
  final List<Booking> bookings;
  final BookingStatus selected;
  final ValueChanged<BookingStatus> onSelect;

  const PfBookingStatusSection({
    super.key,
    required this.bookings,
    required this.selected,
    required this.onSelect,
  });

  int _count(BookingStatus s) => bookings.where((b) => b.status == s).length;

  String get _emptyLabel => switch (selected) {
        BookingStatus.upcoming => 'No upcoming bookings yet',
        BookingStatus.ongoing => 'No ongoing bookings right now',
        BookingStatus.completed => 'No completed bookings yet',
      };

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final visible = bookings.where((b) => b.status == selected).toList();
    return SportoGlassSurface(
      radius: layout.radius16,
      color: tokens.gold.withValues(alpha: 0.06),
      borderGradient: SportoGlassBorders.gold,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _StatusTab(
                  label: 'Upcoming (${_count(BookingStatus.upcoming)})',
                  selected: selected == BookingStatus.upcoming,
                  onTap: () => onSelect(BookingStatus.upcoming),
                ),
                SizedBox(width: layout.space10),
                _StatusTab(
                  label: 'Ongoing (${_count(BookingStatus.ongoing)})',
                  selected: selected == BookingStatus.ongoing,
                  onTap: () => onSelect(BookingStatus.ongoing),
                ),
                SizedBox(width: layout.space10),
                _StatusTab(
                  label: 'Completed (${_count(BookingStatus.completed)})',
                  selected: selected == BookingStatus.completed,
                  onTap: () => onSelect(BookingStatus.completed),
                ),
              ],
            ),
          ),
          SizedBox(height: layout.space10),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  _emptyLabel,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                    letterSpacing: 0,
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < visible.length; i++) ...[
              GestureDetector(
                onTap: () => context.go('/bookings/${visible[i].id}'),
                behavior: HitTestBehavior.opaque,
                child: Semantics(
                  button: true,
                  label: '${visible[i].refereeName}, ${visible[i].statusLabel}',
                  child: _BookingRow(booking: visible[i]),
                ),
              ),
              if (i != visible.length - 1) SizedBox(height: layout.space10),
            ],
        ],
      ),
    );
  }
}

class _StatusTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _StatusTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44,
          child: Center(
            child: SportoGlassSurface(
              radius: 10,
              color: selected ? tokens.accentGreen : tokens.cardElevated,
              borderGradient: selected
                  ? SportoGlassBorders.green
                  : const LinearGradient(
                      colors: [
                        Color(0x082BB673),
                        Color(0x192BB673),
                        Color(0x082BB673),
                      ],
                      stops: [0, 0.525, 1],
                    ),
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              child: Text(
                label,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: selected
                      ? SportoTextStyles.semiBold
                      : SportoTextStyles.medium,
                  color: selected ? const Color(0xFF0E0C08) : Colors.white,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 04 booking row (328x70, r16, pad 10): avatar, name, sport + venue,
/// status pill, duration / date / time, price. Empty date/time/price
/// segments are omitted rather than rendered blank.
class _BookingRow extends StatelessWidget {
  final Booking booking;

  const _BookingRow({required this.booking});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final meta = <Widget>[
      Text(
        booking.durationLabel,
        style: SportoTextStyles.text(
          size: SportoTextStyles.size10,
          weight: SportoTextStyles.medium,
          color: tokens.gold,
          letterSpacing: 0,
        ),
      ),
      if (booking.dateLabel.isNotEmpty) ...[
        const _MiniDot(),
        Flexible(
          child: Text(
            booking.dateLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size10,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
              letterSpacing: 0,
            ),
          ),
        ),
      ],
      if (booking.timeLabel.isNotEmpty) ...[
        const _MiniDot(),
        Text(
          booking.timeLabel,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size10,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
            letterSpacing: 0,
          ),
        ),
      ],
    ];
    return SportoGlassSurface(
      radius: layout.radius16,
      color: tokens.card,
      borderGradient: SportoGlassBorders.green,
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: tokens.avatarGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13.16),
            ),
            clipBehavior: Clip.antiAlias,
            child: const SportoAssetIcon(
              SportoRefereeBookingIcons.avatarRefereePhoto,
              size: 50,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: layout.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            booking.refereeName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size14,
                              weight: SportoTextStyles.semiBold,
                              color: Colors.white,
                              letterSpacing: 0,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                booking.sport,
                                style: SportoTextStyles.text(
                                  size: SportoTextStyles.size10,
                                  weight: SportoTextStyles.semiBold,
                                  color: tokens.accentGreen,
                                  letterSpacing: 0,
                                ),
                              ),
                              if (booking.venue.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 5),
                                  child: SportoSvgIcon(
                                    SportoRefereeBookingIcons.dotSeparator,
                                    size: 3,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    booking.venue,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SportoTextStyles.text(
                                      size: SportoTextStyles.size10,
                                      weight: SportoTextStyles.medium,
                                      color: tokens.muted,
                                      letterSpacing: 0,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: layout.space8),
                    _statusPill(booking.status),
                  ],
                ),
                SizedBox(height: layout.space4),
                Row(
                  children: [
                    Expanded(child: Row(children: meta)),
                    if (booking.price > 0) ...[
                      SizedBox(width: layout.space8),
                      Text(
                        '\u20B9${booking.price.toInt()}',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: Colors.white,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(BookingStatus status) => switch (status) {
        // Figma 04 Upcoming: orange gradient pill (no shared variant exists).
        BookingStatus.upcoming => Container(
            padding: const EdgeInsets.fromLTRB(3, 2, 5, 2),
            decoration: BoxDecoration(
              color: const Color(0x0FF26034),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SportoSvgIcon(
                  SportoRefereeBookingIcons.clockOrange,
                  size: 12,
                ),
                const SizedBox(width: 2),
                SportoGradientText(
                  'Upcoming',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF9463), Color(0xFFF26034)],
                  ),
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size10,
                    weight: SportoTextStyles.medium,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        BookingStatus.ongoing => const FigmaStatusPill.ongoing(),
        BookingStatus.completed => const FigmaStatusPill.completed(),
      };
}

class _MiniDot extends StatelessWidget {
  const _MiniDot();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: SportoSvgIcon(
          SportoRefereeBookingIcons.dotSeparatorSmall,
          size: 2,
        ),
      );
}

extension on Booking {
  String get statusLabel => switch (status) {
        BookingStatus.upcoming => 'Upcoming',
        BookingStatus.ongoing => 'Ongoing',
        BookingStatus.completed => 'Completed',
      };
}
