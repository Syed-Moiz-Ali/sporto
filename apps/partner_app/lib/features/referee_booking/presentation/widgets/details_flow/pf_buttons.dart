import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

/// `#FF9364 -> #F25F33` @6% fill.
const _orangeFill6 = LinearGradient(
  colors: [Color(0x0FFF9364), Color(0x0FF25F33)],
);

/// `#FF9364 -> #F25F33` @20% hairline.
const _orangeBorder20 = LinearGradient(
  colors: [Color(0x33FF9364), Color(0x33F25F33)],
);

/// `#FFFFFF` 0.2 -> 0.1 -> 0.2 @40% hairline.
const _whiteBorder40 = LinearGradient(
  colors: [Color(0x14FFFFFF), Color(0x0AFFFFFF), Color(0x14FFFFFF)],
  stops: [0, 0.475, 1],
);

/// Figma blue primary CTA (270x48, r16, `#7AD3FF -> #4FBAF0`, 16/700
/// `#090C10`, blue glow). Used for Start Session / Pay Now on live details.
class PFBlueCta extends StatelessWidget {
  final String label;
  final double width;
  final VoidCallback? onTap;

  const PFBlueCta({
    super.key,
    required this.label,
    this.width = 270,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: width,
          height: 48,
          decoration: BoxDecoration(
            gradient: tokens.gradientBlue,
            borderRadius: BorderRadius.circular(layout.radius16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x5964C6F7),
                blurRadius: 10,
                offset: Offset(1, 4),
              ),
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.bold,
                color: const Color(0xFF090C10),
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma orange-outline "Extend Booking" (r14, orange @6% fill + @20%
/// hairline, 20px timer, 14/500 orange-gradient label). Visual height 41
/// inside a 44px tap target. Default tap keeps the existing navigation to
/// the payment-extension route.
class PFExtendBookingButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double? width;

  const PFExtendBookingButton({super.key, this.onTap, this.width});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final resolvedWidth = width ??
        min(330.0, MediaQuery.sizeOf(context).width - layout.space20 * 2);
    final tap = onTap ?? () => context.go('/book-referee/payment-extension');
    return Semantics(
      button: true,
      label: 'Extend Booking',
      child: SizedBox(
        height: 44,
        child: Center(
          child: GestureDetector(
            onTap: tap,
            behavior: HitTestBehavior.opaque,
            child: SportoGlassSurface(
              width: resolvedWidth,
              height: 41,
              radius: layout.radius14,
              gradient: _orangeFill6,
              borderGradient: _orangeBorder20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SportoSvgIcon(
                      SportoRefereeBookingIcons.timerOrange,
                      size: 20,
                    ),
                    SizedBox(width: layout.space10),
                    SportoGradientText(
                      'Extend Booking',
                      gradient: tokens.gradientOrange,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.medium,
                        color: Colors.white,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dark secondary outline button (r14) for the preserved secondary live
/// actions (toss OTP, configure match, review). Full width, 44px tall.
class PFSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? foregroundColor;
  final IconData? icon;

  const PFSecondaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.foregroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final color = foregroundColor ?? Colors.white;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: double.infinity,
          height: 44,
          radius: layout.radius14,
          color: tokens.border.withValues(alpha: 0.5),
          borderGradient: _whiteBorder40,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: color),
                  SizedBox(width: layout.space8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size14,
                      weight: SportoTextStyles.medium,
                      color: color,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma quiet "Cancel Booking" pill (140x38, r14, `#283040` @50% + white
/// hairline @40%, 14/500 muted) inside a 44px tap target.
class PFCancelPill extends StatelessWidget {
  final VoidCallback? onTap;

  const PFCancelPill({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Cancel Booking',
      child: SizedBox(
        height: 44,
        child: Center(
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: SportoGlassSurface(
              width: 140,
              height: 38,
              radius: layout.radius14,
              color: tokens.border.withValues(alpha: 0.5),
              borderGradient: _whiteBorder40,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 7.5),
              child: Center(
                child: Text(
                  'Cancel Booking',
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
        ),
      ),
    );
  }
}
