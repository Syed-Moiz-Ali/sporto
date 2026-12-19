import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import 'details_flow/pf_last_assigned_row.dart';

/// Figma 01 — "Last Assigned / View all" region.
///
/// Source of truth: `Last Assigned` 14/500 `#A0A0A0`; `View all`
/// 12/400 blue-gradient text with a 7x11 blue chevron.
///
/// Rows are derived from the live [Booking] state (most recent distinct
/// referees first, max 2); the section hides itself when no booking has a
/// referee yet. Nothing here is hardcoded demo data.
class BookingListLastAssigned extends StatelessWidget {
  const BookingListLastAssigned({super.key});

  static List<Booking> _entries(List<Booking> bookings) {
    final seen = <String>{};
    final entries = <Booking>[];
    for (final booking in bookings) {
      final name = booking.refereeName.trim();
      if (name.isEmpty ||
          name == 'Awaiting referee' ||
          name == 'Awaiting assignment') {
        continue;
      }
      if (!seen.add(name.toLowerCase())) continue;
      entries.add(booking);
      if (entries.length == 2) break;
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final entries = _entries(context.watch<BookingBloc>().state.bookings);
    if (entries.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Text(
                'Last Assigned',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
              const Spacer(),
              Semantics(
                button: true,
                label: 'View all referees',
                child: GestureDetector(
                  onTap: () => context.go('/book-referee/referee'),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SportoGradientText(
                          'View all',
                          gradient: tokens.gradientBlue,
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.regular,
                            color: Colors.white,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const SportoSvgIcon(
                          SportoRefereeBookingIcons.chevronRight,
                          width: 7,
                          height: 11,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        for (var i = 0; i < entries.length; i++) ...[
          PFLastAssignedRow(booking: entries[i]),
          if (i != entries.length - 1) SizedBox(height: layout.space10),
        ],
      ],
    );
  }
}
