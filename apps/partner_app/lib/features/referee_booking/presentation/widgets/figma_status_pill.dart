import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Which Figma pill variant to render.
enum FigmaPillVariant { confirmed, ongoing, completed }

/// Figma-exact status pill used by the partner referee-booking screens
/// (Figma 01 `Frame 1261154583` / `Frame 29`, 02/05/06/09 referee header,
/// 02 list rows, 12 extension header).
///
/// Source of truth (node layout): height 18–19, `r50`, padding
/// `fromLTRB(3, 2, 5, 2)`, gap 2, 6%-tint fill, invisible hairline, 12px
/// leading icon and a 10px Quicksand Medium label (`letterSpacing` 0).
///
/// * [FigmaPillVariant.confirmed] — `#2BB673` tint fill + tick-circle +
///   `#2BB673` text.
/// * [FigmaPillVariant.ongoing] — `#7AD3FF -> #4FBAF0` gradient tint +
///   blue clock + blue-gradient text.
/// * [FigmaPillVariant.completed] — `#2BB673` tint fill + green
///   clock-check + `#2BB673` text (Figma 06/09 header).
class FigmaStatusPill extends StatelessWidget {
  final FigmaPillVariant variant;
  final String label;

  const FigmaStatusPill.confirmed({super.key, this.label = 'Confirmed'})
      : variant = FigmaPillVariant.confirmed;

  const FigmaStatusPill.ongoing({super.key, this.label = 'Ongoing'})
      : variant = FigmaPillVariant.ongoing;

  const FigmaStatusPill.completed({super.key, this.label = 'Completed'})
      : variant = FigmaPillVariant.completed;

  @override
  Widget build(BuildContext context) {
    final bool ongoing = variant == FigmaPillVariant.ongoing;
    final String iconAsset = switch (variant) {
      FigmaPillVariant.confirmed => SportoRefereeBookingIcons.tickCircle,
      FigmaPillVariant.ongoing => SportoRefereeBookingIcons.clockBlue,
      FigmaPillVariant.completed => SportoRefereeBookingIcons.clockGreen,
    };
    const Color green = Color(0xFF2BB673);
    final labelWidget = ongoing
        ? SportoGradientText(
            label,
            gradient: const LinearGradient(
              colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
            ),
            style: SportoTextStyles.text(
              size: SportoTextStyles.size10,
              weight: SportoTextStyles.medium,
              color: Colors.white,
              letterSpacing: 0,
            ),
          )
        : Text(
            label,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size10,
              weight: SportoTextStyles.medium,
              color: green,
              letterSpacing: 0,
            ),
          );
    return Container(
      padding: const EdgeInsets.fromLTRB(3, 2, 5, 2),
      decoration: BoxDecoration(
        color: ongoing ? null : const Color(0x0F2BB673),
        gradient: ongoing
            ? const LinearGradient(
                colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
              )
            : null,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportoSvgIcon(iconAsset, size: 12),
          const SizedBox(width: 2),
          labelWidget,
        ],
      ),
    );
  }
}
