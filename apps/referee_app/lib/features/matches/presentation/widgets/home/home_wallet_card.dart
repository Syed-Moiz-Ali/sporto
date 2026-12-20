import 'package:flutter/material.dart';

import '../referee_request_widgets.dart';
import 'home_tokens.dart';

/// Figma Wallet Balance card (350x124, radius 18).
///
/// JSON: title gradient 16/600 at (12,12); Withdraw 93x32 at (245,12);
/// balance 28/700 amber at y=40; hairline at y=86; footer at y=94.
class HomeWalletCard extends StatelessWidget {
  final double scale;
  final String balance;
  final String totalEarned;
  final String pending;
  final VoidCallback? onWithdraw;

  const HomeWalletCard({
    super.key,
    required this.scale,
    required this.balance,
    required this.totalEarned,
    required this.pending,
    this.onWithdraw,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 124 * scale,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18 * scale),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: HomeTokens.surface,
                  gradient: HomeTokens.gradientWalletWash,
                  border: Border.all(
                    color: HomeTokens.goldDeep,
                    width: 0.8 * scale,
                  ),
                  borderRadius: BorderRadius.circular(18 * scale),
                ),
              ),
            ),
            Positioned(
              left: 12 * scale,
              top: 12 * scale,
              child: RefereeGradientText(
                'Wallet Balance',
                gradient: HomeTokens.gradientGreenBlueGold,
                style: TextStyle(
                  fontSize: 16 * scale,
                  fontWeight: FontWeight.w600,
                  height: 20 / 16,
                  fontFamily: 'packages/ui_kit/Quicksand',
                ),
              ),
            ),
            Positioned(
              left: 12 * scale,
              right: 118 * scale,
              top: 40 * scale,
              height: 38 * scale,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    balance,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 28 * scale,
                      fontWeight: FontWeight.w700,
                      color: HomeTokens.amber,
                      height: 1.0,
                      fontFamily: 'packages/ui_kit/Quicksand',
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12 * scale,
              right: 12 * scale,
              top: 86 * scale,
              child: Container(height: 0.8 * scale, color: HomeTokens.hairline),
            ),
            Positioned(
              left: 12 * scale,
              right: 12 * scale,
              top: 94 * scale,
              height: 18 * scale,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      '$totalEarned Total earned',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w500,
                        color: HomeTokens.textPrimary,
                        height: 18 / 12,
                        fontFamily: 'packages/ui_kit/Quicksand',
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                    child: Container(
                      width: 2 * scale,
                      height: 2 * scale,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: HomeTokens.textMuted,
                      ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '$pending Pending',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w500,
                        color: HomeTokens.textMuted,
                        height: 18 / 12,
                        fontFamily: 'packages/ui_kit/Quicksand',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 44px withdraw target: visual stays 93x32 at y=12.
            Positioned(
              right: 12 * scale,
              top: 6 * scale,
              width: 93 * scale,
              height: 44 * scale,
              child: Semantics(
                button: true,
                label: 'Withdraw from wallet',
                child: GestureDetector(
                  key: const ValueKey('home_wallet_withdraw'),
                  onTap: onWithdraw,
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Container(
                      width: 93 * scale,
                      height: 32 * scale,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: HomeTokens.gradientGreenBlueGold,
                        borderRadius: BorderRadius.circular(12 * scale),
                      ),
                      child: Text(
                        'Withdraw',
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w700,
                          color: HomeTokens.background,
                          height: 1.0,
                          fontFamily: 'packages/ui_kit/Quicksand',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
