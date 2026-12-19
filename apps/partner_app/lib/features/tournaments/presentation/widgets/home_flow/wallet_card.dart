import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma yellow wallet card: 350x92, radius 20, fill #F4B41A, padding 14.
/// Label 12 w500 #222222, amount 26 black, subline 12 w600.
/// Values are pre-formatted by the caller from real dashboard data; the
/// card is omitted entirely by the caller when no amount is available.
/// Tapping the card opens the wallet screen (`GET /v1/partner/wallet`).
/// The Figma "Withdraw" pill stays omitted: no partner withdraw
/// endpoint exists.
class PartnerHomeWalletCard extends StatelessWidget {
  final String label;
  final String amountText;
  final String? sublineText;
  final bool isLoading;
  final VoidCallback? onTap;

  const PartnerHomeWalletCard({
    super.key,
    required this.label,
    required this.amountText,
    this.sublineText,
    required this.isLoading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final card = Container(
      height: 92 * scale,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFFF4B41A),
        borderRadius: BorderRadius.circular(20 * scale),
      ),
      child: isLoading
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SportoShimmer(
                    width: 90 * scale,
                    height: 12 * scale,
                    borderRadius: 4 * scale),
                SizedBox(height: 8 * scale),
                SportoShimmer(
                    width: 150 * scale,
                    height: 22 * scale,
                    borderRadius: 4 * scale),
                SizedBox(height: 6 * scale),
                SportoShimmer(
                    width: 170 * scale,
                    height: 12 * scale,
                    borderRadius: 4 * scale),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF222222),
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w500,
                    height: 1.25,
                  ),
                ),
                SizedBox(height: 6 * scale),
                Text(
                  amountText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF0E0C08),
                    fontSize: 26 * scale,
                    fontWeight: FontWeight.w700,
                    height: 0.95,
                  ),
                ),
                if (sublineText != null) ...[
                  SizedBox(height: 2 * scale),
                  Text(
                    sublineText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: const Color(0xFF0E0C08),
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                ],
              ],
            ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: 'Open wallet',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      ),
    );
  }
}
