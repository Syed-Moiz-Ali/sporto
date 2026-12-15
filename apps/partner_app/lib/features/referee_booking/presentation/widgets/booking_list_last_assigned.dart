import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import 'booking_referee_card.dart';

/// Figma 01 — "Last Assigned / View all" region.
///
/// Source of truth: `Last Assigned` 14/500 `#A0A0A0`; `View all`
/// 12/400 blue-gradient text with a 7x11 blue chevron. Card list reuses
/// [BookingRefereeCard] so card styling is never duplicated.
class BookingListLastAssigned extends StatelessWidget {
  const BookingListLastAssigned({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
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
              GestureDetector(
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
            ],
          ),
        ),
        BookingRefereeCard(
          name: 'Suresh Reddy',
          sport: 'Cricket',
          experience: '8 yrs',
          level: '3 Level',
          rating: '4.8',
          matches: '34 matches',
          price: '\u20B9800',
          onTap: () => context.go('/book-referee/referee/r1'),
        ),
        SizedBox(height: layout.space10),
        BookingRefereeCard(
          name: 'Vijay Mohan',
          sport: 'Cricket',
          experience: '8 yrs',
          level: '3 Level',
          rating: '4.8',
          matches: '34 matches',
          price: '\u20B9800',
          onTap: () => context.go('/book-referee/referee/r2'),
        ),
      ],
    );
  }
}
