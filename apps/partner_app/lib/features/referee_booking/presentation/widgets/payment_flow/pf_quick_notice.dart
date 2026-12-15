import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Amber Quick Booking note (Figma 11/33 `DocCard` 350x87, r16, pad 14/10):
/// gold @6% fill + gold gradient hairline, 6px gold dot, gold-gradient
/// 12/500 text at 1.5 line height.
class PfQuickNotice extends StatelessWidget {
  final String text;

  const PfQuickNotice({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final goldFill = LinearGradient(
      colors: tokens.gradientGold.colors
          .map((c) => c.withValues(alpha: 0.06))
          .toList(),
    );
    return SportoGlassSurface(
      radius: layout.radius16,
      blur: layout.glassBlur,
      gradient: goldFill,
      borderGradient: tokens.gradientGold,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: tokens.gold),
            ),
          ),
          SizedBox(width: layout.space6),
          Expanded(
            child: SportoGradientText(
              text,
              gradient: tokens.gradientGold,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.medium,
                color: Colors.white,
                height: 1.5,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quick-booking explainer copy (Figma 11/33, verbatim).
const pfQuickNoticeText =
    'This is a Quick Booking - your request goes out to eligible nearby '
    'referees after payment. The first to accept is assigned.';
