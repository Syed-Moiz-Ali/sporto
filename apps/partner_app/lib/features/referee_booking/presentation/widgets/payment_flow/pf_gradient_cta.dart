import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma `Controls` CTA (270x48, r16): `#ED7B00 -> #CF9E24` fill
/// (= [SportoDesignTokens.primaryGradient]), 16/700 white label, gold glow
/// (offset 2,10 blur 30 @35%) + black @10% drop shadow.
///
/// [enabled] false dims the fill and blocks taps (no quote amount yet);
/// [busy] keeps the button pressable-inert with a progress label.
class PfGradientCta extends StatelessWidget {
  final String label;
  final String busyLabel;
  final VoidCallback? onTap;
  final bool busy;
  final bool enabled;

  const PfGradientCta({
    super.key,
    required this.label,
    this.busyLabel = 'Processing\u2026',
    this.onTap,
    this.busy = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final active = enabled && !busy && onTap != null;
    return Semantics(
      button: true,
      enabled: active,
      label: busy ? busyLabel : label,
      child: GestureDetector(
        onTap: active ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Container(
            width: 270,
            height: 48,
            decoration: BoxDecoration(
              gradient: tokens.primaryGradient,
              borderRadius: BorderRadius.circular(layout.radius16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x59ED7B00),
                  blurRadius: 30,
                  offset: Offset(2, 10),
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
                busy ? busyLabel : label,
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
      ),
    );
  }
}

/// Outlined variant (Figma 13/26 `View My Bookings`): transparent fill,
/// gradient hairline, gradient label. 270x48, r16.
class PfOutlinedCta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const PfOutlinedCta({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: 270,
          height: 48,
          radius: layout.radius16,
          borderGradient: tokens.primaryGradient,
          borderWidth: 1.5,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            child: SportoGradientText(
              label,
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
