// Tokens for the referee request flow (Figma full_refree_figma 07/08/09/10
// + variants 11/14/16/17/19/20/107/109). Values come from
// `redesign/full_refree_figma/tokens/tokens.css` and the exported screen JSON.
import 'package:flutter/material.dart';

abstract final class RequestTokens {
  static const background = Color(0xFF090C10);
  static const cardBase = Color(0xFF1C2026);
  static const cardFill30 = Color(0x4D1C2026); // #1C2026 @ 30%
  static const cardFill40 = Color(0x661C2026); // #1C2026 @ 40%
  static const sheet = Color(0xFF1C2026);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFA0A0A0);
  static const textFaint = Color(0xFF666666);
  static const textDim = Color(0xFFAAAAAA);

  static const green = Color(0xFF2BB673);
  static const greenBrightA = Color(0xFF99FFA3);
  static const greenBrightB = Color(0xFF68EE76);
  static const amber = Color(0xFFF4B41A);
  static const amberDeep = Color(0xFFED7B00);
  static const amberDim = Color(0xFFCF9E24);
  static const blue = Color(0xFF7AD3FF);
  static const blueDeep = Color(0xFF4FBAF0);
  static const pink = Color(0xFFFF58DD);
  static const pinkDeep = Color(0xFFDC65AC);
  static const gold = Color(0xFFFFD572);
  static const goldDeep = Color(0xFFFEBD38);
  static const orange = Color(0xFFFF9364);
  static const orangeDeep = Color(0xFFF25F33);
  static const red = Color(0xFFFE464B);
  static const redLight = Color(0xFFFE6C6C);
  static const inkDark = Color(0xFF0E0C08);

  static const blueGradient = LinearGradient(colors: [blue, blueDeep]);
  static const pinkGradient = LinearGradient(colors: [pink, pinkDeep]);
  static const goldGradient = LinearGradient(colors: [gold, goldDeep]);
  static const orangeGradient = LinearGradient(colors: [orange, orangeDeep]);
  static const amberGradient = LinearGradient(colors: [amberDeep, amberDim]);
  static const redGradient = LinearGradient(colors: [redLight, red]);
  static const greenGradient = LinearGradient(
    colors: [greenBrightA, greenBrightB],
  );

  static const requestWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x0A00D816), Color(0x144FBAF0), Color(0x0AFEBD38)],
    stops: [0.0, 0.54, 1.0],
  );

  static const pinkWash = LinearGradient(
    colors: [Color(0x1AFF58DD), Color(0x1ADC65AC)],
  );
  static const blueWash = LinearGradient(
    colors: [Color(0x1A7AD3FF), Color(0x1A4FBAF0)],
  );
  static const goldWash = LinearGradient(
    colors: [Color(0x0FFFD572), Color(0x0FFEBD38)],
  );
  static const orangeWash = LinearGradient(
    colors: [Color(0x0AFF9364), Color(0x0AF25F33)],
  );
  static const redWash = LinearGradient(
    colors: [Color(0x1AFE6C6C), Color(0x1AFE464B)],
  );
  static const greenWash = LinearGradient(
    colors: [Color(0x0F2BB673), Color(0x0F2BB673)],
  );

  static const hairline = Color(0x33FFFFFF);
}

TextStyle requestText({
  required double scale,
  required double size,
  FontWeight weight = FontWeight.w500,
  Color color = RequestTokens.textPrimary,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'packages/ui_kit/Quicksand',
    fontSize: size * scale,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}
