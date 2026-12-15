import 'package:flutter/material.dart';

import '../../theme/referee_figma_theme.dart';

/// Tokens for the 5-tab Home dashboard.
///
/// Every value comes from `redesign/full_refree_figma/tokens/tokens.css` or
/// the Home screen JSON (01-04). Feature widgets reference these names only.
abstract final class HomeTokens {
  static const background = Color(0xFF090C10);

  static const surface = RefereeFigmaTheme.cardBase; // #1C2026
  static const surfaceAlt = Color(0xFF1B2335);
  static const surfaceOverlay = Color(0x661B2335); // #1B2335 @ 40%

  static const textPrimary = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFA0A0A0);
  // Raised from Figma #666666 to meet WCAG AA (5.2:1 on #1C2026) while
  // keeping the same muted visual role.
  static const textFaint = Color(0xFF8A929C);
  static const textDim = Color(0xFFAAAAAA);

  static const green = RefereeFigmaTheme.green; // #2BB673
  static const greenBright = Color(0xFF99FFA3);
  static const amber = RefereeFigmaTheme.amber; // #F4B41A
  static const amberDeep = RefereeFigmaTheme.amberDeep; // #ED7B00
  static const amberDim = Color(0xFFCF9E24);
  static const blue = RefereeFigmaTheme.blueA; // #7AD3FF
  static const blueDeep = RefereeFigmaTheme.blueB; // #4FBAF0
  static const pink = RefereeFigmaTheme.pinkA; // #FF58DD
  static const pinkDeep = RefereeFigmaTheme.pinkB; // #DC65AC
  static const gold = RefereeFigmaTheme.goldA; // #FFD572
  static const goldDeep = RefereeFigmaTheme.goldB; // #FEBD38
  static const orange = RefereeFigmaTheme.orangeA; // #FF9364
  static const orangeDeep = RefereeFigmaTheme.orangeB; // #F25F33
  static const red = RefereeFigmaTheme.liveRed; // #FE464B

  static const liveRedTop = Color(0xFFFF4444);
  static const liveRedBottom = Color(0xFFFF1919);

  static const hairline = Color(0x33FFFFFF);
  static const hairlineFaint = Color(0x1AFFFFFF);
  static const borderAmber = Color(0x80FEBD38);
  static const borderGreen = Color(0x802BB673);

  static const gradientOrange = LinearGradient(
    colors: [amberDeep, amberDim],
  );

  static const gradientGreenBlueGold = LinearGradient(
    colors: [Color(0xFF00D816), blueDeep, goldDeep],
    stops: [0.0, 0.5, 1.0],
  );

  static const gradientGreenText = LinearGradient(
    colors: [greenBright, Color(0xFF68EE76)],
  );

  static const gradientBlueText = LinearGradient(
    colors: [blue, blueDeep],
  );

  static const gradientPinkText = LinearGradient(
    colors: [pink, pinkDeep],
  );

  static const gradientGoldText = LinearGradient(
    colors: [gold, goldDeep],
  );

  static const gradientOrangeText = LinearGradient(
    colors: [orange, orangeDeep],
  );

  static const gradientRedText = LinearGradient(
    colors: [Color(0xFFFE6C6C), red],
  );

  static const gradientLiveDot = LinearGradient(
    colors: [liveRedTop, liveRedBottom],
  );

  static const gradientActionOrange = LinearGradient(
    colors: [Color(0xFFDF3F00), Color(0xFFF65800)],
  );

  static const gradientWalletWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x292BB673), Color(0x29F4B41A), Color(0x29F4B41A)],
    stops: [0.0, 0.45, 1.0],
  );

  static const gradientRequestWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x0A00D816), Color(0x144FBAF0), Color(0x0AFEBD38)],
    stops: [0.0, 0.54, 1.0],
  );

  static const gradientLiveWash = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x33B40003), Color(0x33ED7B00), Color(0x26CF9E24)],
    stops: [0.0, 0.5, 1.0],
  );

  static const gradientStatusEnabled = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF173824), Color(0xE60E2418)],
    stops: [0.0, 0.7],
  );

  static const gradientStatusDisabled = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF4B41A), Color(0xFFE5A100)],
  );

  static const gradientStatusBorder = LinearGradient(
    colors: [Color(0x0FF4B41A), Color(0x33F4B41A), Color(0x0FF4B41A)],
    stops: [0.0, 0.52, 1.0],
  );

  static const gradientStatLiveBorder = LinearGradient(
    colors: [
      Color(0x00FE595C),
      Color(0x4DFE595C),
      Color(0x00FE595C),
    ],
    stops: [0.0, 0.52, 1.0],
  );

  static const gradientStatGreenBorder = LinearGradient(
    colors: [
      Color(0x0F2BB673),
      Color(0x332BB673),
      Color(0x0F2BB673),
    ],
    stops: [0.0, 0.52, 1.0],
  );

  static const gradientHairline = LinearGradient(
    colors: [
      Color(0x1AFFFFFF),
      Color(0x80FFFFFF),
      Color(0x1AFFFFFF),
    ],
    stops: [0.0, 0.5, 1.0],
  );
}
