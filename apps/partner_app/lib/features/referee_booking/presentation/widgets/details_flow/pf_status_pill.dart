import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Pill colour family for a live booking status.
enum PFStatusKind { green, blue, amber, red, grey }

/// Status pill for the live booking-details flow (Figma 39/42/56 referee
/// header): r50, padding `3/2/5/2`, 12px leading icon, 10px Quicksand
/// Medium label, 6% tint fill. The shared [FigmaStatusPill] only knows
/// Confirmed/Ongoing/Completed; live bookings also need Pending Payment,
/// Cancelled and Expired, rendered honestly in their own colours here.
class PFStatusPill extends StatelessWidget {
  final String label;
  final PFStatusKind kind;

  const PFStatusPill({super.key, required this.label, required this.kind});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2BB673);
    const blueTop = Color(0xFF7AD3FF);
    const blueBottom = Color(0xFF4FBAF0);
    const amber = Color(0xFFF4B41A);
    const red = Color(0xFFFE464B);
    final grey = context.sporto.muted;

    final (Color fill, Color textColor, Widget icon) = switch (kind) {
      PFStatusKind.green => (
          const Color(0x0F2BB673),
          green,
          const SportoSvgIcon(SportoRefereeBookingIcons.tickCircle, size: 12),
        ),
      PFStatusKind.blue => (
          const Color(0x147AD3FF),
          blueTop,
          const SportoSvgIcon(SportoRefereeBookingIcons.clockBlue, size: 12),
        ),
      PFStatusKind.amber => (
          const Color(0x14F4B41A),
          amber,
          const Icon(Icons.schedule_rounded, size: 12, color: amber),
        ),
      PFStatusKind.red => (
          const Color(0x14FE464B),
          red,
          const Icon(Icons.cancel_outlined, size: 12, color: red),
        ),
      PFStatusKind.grey => (
          const Color(0x14FFFFFF),
          grey,
          Icon(Icons.info_outline_rounded, size: 12, color: grey),
        ),
    };

    final labelWidget = kind == PFStatusKind.blue
        ? SportoGradientText(
            label,
            gradient: const LinearGradient(
              colors: [blueTop, blueBottom],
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
              color: textColor,
              letterSpacing: 0,
            ),
          );

    return Container(
      padding: const EdgeInsets.fromLTRB(3, 2, 5, 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon,
          const SizedBox(width: 2),
          labelWidget,
        ],
      ),
    );
  }
}
