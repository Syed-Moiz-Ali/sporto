import 'package:flutter/services.dart';

/// Shared test-font harness for referee_app widget tests.
///
/// Mirrors the working partner_app pattern
/// (`apps/partner_app/test/figma/partner_booking_redesign_test.dart`
/// `_loadFonts`): widget tests run with the Ahem fallback font unless the
/// real glyphs are loaded, which is why screenshots used to render as
/// white/grey blocks.
///
/// Partner screens only need Quicksand, but referee screens also use Space
/// Grotesk, Inter and Mulish (see `SportoTextStyles` and the ui_kit
/// `pubspec.yaml` fonts section), so all four families are loaded here —
/// each under both the `packages/ui_kit/<Family>` key (ui_kit text styles)
/// and the plain `<Family>` key (referee `RefereeFigmaTheme` text theme).
/// MaterialIcons is loaded for icon glyphs.
///
/// This is test-only wiring: no behavior/routes/themes change.
Future<void> loadTestFonts() async {
  const quiksand = [
    'packages/ui_kit/assets/fonts/Quicksand-Regular.ttf',
    'packages/ui_kit/assets/fonts/Quicksand-Medium.ttf',
    'packages/ui_kit/assets/fonts/Quicksand-SemiBold.ttf',
    'packages/ui_kit/assets/fonts/Quicksand-Bold.ttf',
  ];
  const spaceGrotesk = [
    'packages/ui_kit/assets/fonts/SpaceGrotesk-Regular.ttf',
    'packages/ui_kit/assets/fonts/SpaceGrotesk-Medium.ttf',
    'packages/ui_kit/assets/fonts/SpaceGrotesk-SemiBold.ttf',
    'packages/ui_kit/assets/fonts/SpaceGrotesk-Bold.ttf',
  ];
  const inter = [
    'packages/ui_kit/assets/fonts/Inter-Regular.ttf',
    'packages/ui_kit/assets/fonts/Inter-Medium.ttf',
    'packages/ui_kit/assets/fonts/Inter-SemiBold.ttf',
    'packages/ui_kit/assets/fonts/Inter-Bold.ttf',
  ];
  const mulish = [
    'packages/ui_kit/assets/fonts/Mulish-Regular.ttf',
    'packages/ui_kit/assets/fonts/Mulish-Medium.ttf',
    'packages/ui_kit/assets/fonts/Mulish-SemiBold.ttf',
    'packages/ui_kit/assets/fonts/Mulish-Bold.ttf',
  ];

  for (final font in const {
    'MaterialIcons': ['fonts/MaterialIcons-Regular.otf'],
    'packages/ui_kit/Quicksand': quiksand,
    'Quicksand': quiksand,
    'packages/ui_kit/Space Grotesk': spaceGrotesk,
    'Space Grotesk': spaceGrotesk,
    'packages/ui_kit/Inter': inter,
    'Inter': inter,
    'packages/ui_kit/Mulish': mulish,
    'Mulish': mulish,
  }.entries) {
    final loader = FontLoader(font.key);
    for (final asset in font.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
