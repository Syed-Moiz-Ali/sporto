import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 04 tournament banner region: 350 wide, r20, solid `#F4B41A`,
/// pad 14. `Tournament` 12/600 + `Book A Referee` 16/700 in `#090C10`;
/// `Book Now` pill 93x30 r12 dark with a 44px-minimum tap target.
class PfOverviewBanner extends StatelessWidget {
  final VoidCallback onBookNow;

  const PfOverviewBanner({super.key, required this.onBookNow});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return SportoGlassSurface(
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
          Semantics(
            button: true,
            label: 'Book Now',
            child: GestureDetector(
              onTap: onBookNow,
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
          ),
        ],
      ),
    );
  }
}
