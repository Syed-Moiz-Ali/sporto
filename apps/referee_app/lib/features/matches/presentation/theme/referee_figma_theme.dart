// Local referee-booking theme derived from
// `redesign/refree_updated_booking` (Quicksand, radii, dark canvas).
//
// NOTE: kept local on purpose — `ui_kit` is shared with the partner app and
// owned there. Request: promote these roles into `ui_kit` (via the partner
// owner) instead of copying hexes per screen. Do not add partner mutations
// here.
import 'package:flutter/material.dart';

/// Figma-backed roles for the referee booking flow (Home-Schedule 01/10,
/// Incoming Details 03/04/06-09/11/12/14/15, Booking Confirmed 05,
/// Verify Teams 13/16).
abstract final class RefereeFigmaTheme {
  static const background = Color(0xFF0B0E13);

  // Cards: dark surfaces with tinted gradient washes.
  static const cardBase = Color(0xFF12161C);
  static const cardRaised = Color(0xFF1C2026);
  static const bookedByTintA = Color(0xFF2A1B2E);
  static const bookedByTintB = Color(0xFF1D1524);
  static const venueTintA = Color(0xFF10201B);
  static const venueTintB = Color(0xFF14231F);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFA0A0A0);
  static const textFaint = Color(0xFF666666);

  static const green = Color(0xFF2BB673);
  static const greenBright = Color(0xFF34E07A);
  static const amber = Color(0xFFF4B41A);
  static const amberDeep = Color(0xFFED7B00);
  static const pinkA = Color(0xFFFF58DD);
  static const pinkB = Color(0xFFDC65AC);
  static const blueA = Color(0xFF7AD3FF);
  static const blueB = Color(0xFF4FBAF0);
  static const orangeA = Color(0xFFFF9364);
  static const orangeB = Color(0xFFF25F33);
  static const goldA = Color(0xFFFFD572);
  static const goldB = Color(0xFFFEBD38);
  static const liveRed = Color(0xFFFE464B);

  static const borderAmber = Color(0x80FEBD38);
  static const borderGreen = Color(0x802BB673);
  static const hairline = Color(0x33FFFFFF);

  static const pinkWash = LinearGradient(
    colors: [Color(0x1AFF58DD), Color(0x1ADC65AC)],
  );
  static const blueWash = LinearGradient(
    colors: [Color(0x1A7AD3FF), Color(0x1A4FBAF0)],
  );
  static const goldText = LinearGradient(
    colors: [goldA, goldB],
  );
  static const pinkText = LinearGradient(
    colors: [pinkA, pinkB],
  );
  static const blueText = LinearGradient(
    colors: [blueA, blueB],
  );
  static const orangeText = LinearGradient(
    colors: [orangeA, orangeB],
  );

  static const double radiusCard = 16;
  static const double radiusPill = 10;
  static const double radiusButton = 14;

  static TextStyle title(double scale) => TextStyle(
        fontSize: 18 * scale,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        fontFamily: 'packages/ui_kit/Quicksand',
      );

  static TextStyle sectionLabel(double scale) => TextStyle(
        fontSize: 12 * scale,
        fontWeight: FontWeight.w500,
        color: textMuted,
        fontFamily: 'packages/ui_kit/Quicksand',
      );

  static TextStyle goldValue(double scale, {double size = 14}) => TextStyle(
        fontSize: size * scale,
        fontWeight: FontWeight.w500,
        color: goldB,
        fontFamily: 'packages/ui_kit/Quicksand',
      );
}
