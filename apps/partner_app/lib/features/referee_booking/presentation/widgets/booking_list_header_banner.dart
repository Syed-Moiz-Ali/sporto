import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 01 / 07 / 15 — tournament banner region.
///
/// Source of truth: `SIGNATURE: MATCH TICKET` 350x65.5, pad 14, gap 2,
/// r20, SOLID `#F4B41A` fill, pink-gradient hairline @20% (`sw` 0.5).
/// `Tournament` 12/600 + `Book A Referee` 16/700, both `#090C10`.
/// `Book Now` 93x30, pad 12/6, r12, SOLID `#090C10`, label 14/700 white.
///
/// The pill visual stays 30px tall; the tap target is wrapped to a 44px
/// minimum (a11y gate) without changing the pill itself.
class BookingListHeaderBanner extends StatelessWidget {
  const BookingListHeaderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Semantics(
      button: true,
      label: 'Tournament. Book a referee. Book now.',
      child: SportoGlassSurface(
        radius: 20,
        color: tokens.gold,
        borderGradient: const LinearGradient(
          colors: [Color(0x33FF58DD), Color(0x33DC65AC)],
        ),
        borderWidth: 0.5,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Tournament',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size12,
                      weight: SportoTextStyles.semiBold,
                      color: tokens.canvas,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Book A Referee',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size16,
                      weight: SportoTextStyles.bold,
                      color: tokens.canvas,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => context.go('/book-referee/sport'),
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: 44,
                child: Center(
                  child: Container(
                    width: 93,
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: tokens.canvas,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Book Now',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size14,
                          weight: SportoTextStyles.bold,
                          color: Colors.white,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
