import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_models.dart';
import 'figma_status_pill.dart';

/// Figma 01 — three-tab status section region.
///
/// Source of truth: section card 350 wide, pad 10, gap 10, r16,
/// `#F4B41A` @6% fill + gold hairline. Tabs h27, pad 9/6, gap 6, r10:
/// selected SOLID `#2BB673` + green hairline with `#0E0C08` 12/600 label;
/// unselected `#1C2026` + green hairline @50% with white 12/500 label.
///
/// Each tab keeps its 27px visual inside a 44px-minimum tap target
/// (a11y gate). Counts come from real [Booking.status]; routes untouched.
class BookingListStatusSection extends StatelessWidget {
  final List<Booking> bookings;
  final BookingStatus selected;
  final ValueChanged<BookingStatus> onSelect;

  const BookingListStatusSection({
    super.key,
    required this.bookings,
    required this.selected,
    required this.onSelect,
  });

  int _count(BookingStatus s) => bookings.where((b) => b.status == s).length;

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
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  'No bookings here yet',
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
                child: BookingListBookingRow(booking: visible[i]),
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

/// Single booking row (Figma 01 `DocCard` 328x70): photo avatar, name,
/// sport, pill, Full Day · date · time, price.
class BookingListBookingRow extends StatelessWidget {
  final Booking booking;
  const BookingListBookingRow({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final pill = switch (booking.status) {
      BookingStatus.upcoming => const FigmaStatusPill.confirmed(),
      BookingStatus.ongoing => const FigmaStatusPill.ongoing(),
      BookingStatus.completed => const FigmaStatusPill.completed(),
    };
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
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: layout.space8),
                    pill,
                  ],
                ),
                SizedBox(height: layout.space4),
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            booking.durationLabel,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size10,
                              weight: SportoTextStyles.medium,
                              color: tokens.gold,
                              letterSpacing: 0,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: SportoSvgIcon(
                              SportoRefereeBookingIcons.dotSeparatorSmall,
                              size: 2,
                            ),
                          ),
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
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4),
                            child: SportoSvgIcon(
                              SportoRefereeBookingIcons.dotSeparatorSmall,
                              size: 2,
                            ),
                          ),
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
                      ),
                    ),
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
