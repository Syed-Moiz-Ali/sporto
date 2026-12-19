import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 40 session-OTP card (350 wide, r20, blue-tinted glass): centered
/// phase title, share instruction, and the issued code in a blue inset box.
///
/// Shown only after the live OTP has actually been issued; the code and the
/// delivery note come straight from the API response.
class PFStartOtpCard extends StatelessWidget {
  final String phase;
  final String otp;
  final String? delivery;
  final VoidCallback onCopy;

  const PFStartOtpCard({
    super.key,
    required this.phase,
    required this.otp,
    this.delivery,
    required this.onCopy,
  });

  ({String title, String subtitle}) get _copy => switch (phase) {
        'end' => (
            title: 'End Session OTP',
            subtitle: 'Share this OTP with your referee to end the session.',
          ),
        'toss' => (
            title: 'Toss OTP',
            subtitle: 'Share this OTP with your referee for the toss.',
          ),
        _ => (
            title: 'Start Session OTP',
            subtitle: 'Share this OTP with your referee to start the session.',
          ),
      };

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final copy = _copy;
    return Semantics(
      container: true,
      label: '${copy.title}. ${copy.subtitle} Code $otp.',
      child: SportoGlassSurface(
        radius: layout.radius20,
        gradient: LinearGradient(
          colors: tokens.gradientBlue.colors
              .map((c) => c.withValues(alpha: 0.06))
              .toList(),
        ),
        borderGradient: LinearGradient(
          colors: tokens.gradientBlue.colors
              .map((c) => c.withValues(alpha: 0.5))
              .toList(),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              copy.title,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.bold,
                color: Colors.white,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: layout.space6),
            Text(
              copy.subtitle,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: layout.space14),
            SportoGlassSurface(
              radius: layout.radius14,
              color: tokens.cardElevated.withValues(alpha: 0.6),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Center(
                child: SportoGradientText(
                  otp,
                  gradient: tokens.gradientBlue,
                  textAlign: TextAlign.center,
                  style: SportoTextStyles.text(
                    size: 32,
                    weight: SportoTextStyles.bold,
                    color: Colors.white,
                    letterSpacing: 6,
                  ),
                ),
              ),
            ),
            if (delivery != null && delivery!.isNotEmpty) ...[
              SizedBox(height: layout.space10),
              Text(
                delivery!,
                textAlign: TextAlign.center,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size11,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
            ],
            SizedBox(height: layout.space6),
            TextButton.icon(
              onPressed: onCopy,
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy OTP'),
            ),
          ],
        ),
      ),
    );
  }
}
