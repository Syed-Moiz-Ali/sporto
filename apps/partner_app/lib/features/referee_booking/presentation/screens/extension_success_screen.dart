import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../widgets/extension_success_regions.dart';

/// Figma 13 — Cricket Match / extension success (NEW screen).
///
/// Mock content only — extension has no backend yet (see [PaymentScreen]
/// `isExtensionMock` TODO). Route: `/book-referee/extension-success`,
/// wired from the extension payment flow. Preserves the existing
/// `/book-referee/success` + `payBooking()` flow untouched.
///
/// Buttons (node layout): `View My Bookings` `Controls` 270x48, r16,
/// transparent fill, `#ED7B00 -> #CF9E24` hairline + gradient label
/// 16/700; `Back to Home` 170x34, pad 16/10, r12, `#283040` @50% +
/// white hairline @40%, label 14/500 `#A0A0A0`, wrapped to a 44px
/// tap target. Column gap 20 throughout.
class ExtensionSuccessScreen extends StatelessWidget {
  const ExtensionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: '',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
            children: [
              const ExtensionAcceptedHero(),
              SizedBox(height: gap.space20),
              const ExtensionSessionCard(),
              SizedBox(height: gap.space20),
              const ExtensionRemainingCard(),
              SizedBox(height: gap.space20),
              const ExtensionScheduledDetails(),
              SizedBox(height: gap.space20),
              Center(
                child: _ViewBookingsButton(
                  onTap: () => context.go('/book-referee/bookings'),
                ),
              ),
              SizedBox(height: gap.space20),
              Center(
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: _BackHomePill(
                      onTap: () => context.go('/'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ViewBookingsButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ViewBookingsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: 'View My Bookings',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: 270,
          height: 48,
          radius: layout.radius16,
          borderGradient: tokens.primaryGradient,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            child: SportoGradientText(
              'View My Bookings',
              gradient: tokens.primaryGradient,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.bold,
                color: Colors.white,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackHomePill extends StatelessWidget {
  final VoidCallback onTap;
  const _BackHomePill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: 'Back to Home',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: 170,
          height: 34,
          radius: layout.radius12,
          color: tokens.border.withValues(alpha: 0.5),
          borderGradient: const LinearGradient(
            colors: [
              Color(0x14FFFFFF),
              Color(0x0AFFFFFF),
              Color(0x14FFFFFF),
            ],
            stops: [0, 0.475, 1],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Center(
            child: Text(
              'Back to Home',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size14,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
