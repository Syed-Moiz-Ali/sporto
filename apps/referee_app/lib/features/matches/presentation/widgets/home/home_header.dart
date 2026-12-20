import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'home_tokens.dart';

/// Figma Home header: greeting + referee name + wallet chip + bell.
///
/// JSON (02/03/04): frame 390x49, greeting 14px, name 18px w700, wallet chip
/// 24px tall (60 + 25), bell 28px framed inside a 44px target.
class HomeHeader extends StatelessWidget {
  final double scale;
  final String greeting;
  final String? displayName;
  final String walletAmount;
  final VoidCallback? onWalletTap;
  final VoidCallback? onBellTap;

  const HomeHeader({
    super.key,
    required this.scale,
    required this.greeting,
    required this.walletAmount,
    this.displayName,
    this.onWalletTap,
    this.onBellTap,
  });

  @override
  Widget build(BuildContext context) {
    final name = (displayName ?? '').trim();
    return SizedBox(
      height: 49 * scale,
      child: Padding(
        // Right padding is 12 so the 44px bell target keeps the Figma bell
        // centre (x=356) and the wallet chip still ends at x=332.
        padding: EdgeInsets.only(left: 20 * scale, right: 12 * scale),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RefereeGradientText(
                    greeting,
                    gradient: HomeTokens.gradientOrange,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14 * scale,
                      fontWeight: FontWeight.w400,
                      height: 18 / 14,
                      fontFamily: 'packages/ui_kit/Quicksand',
                    ),
                  ),
                  Text(
                    name.isEmpty ? 'Referee' : name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18 * scale,
                      fontWeight: FontWeight.w700,
                      color: HomeTokens.textPrimary,
                      height: 23 / 18,
                      fontFamily: 'packages/ui_kit/Quicksand',
                    ),
                  ),
                ],
              ),
            ),
            Semantics(
              button: true,
              label: 'Wallet balance $walletAmount rupees',
              child: GestureDetector(
                onTap: onWalletTap,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  height: 44 * scale,
                  child: Center(
                    child: Container(
                      height: 24 * scale,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: const Color(0x33767680),
                        borderRadius: BorderRadius.circular(6 * scale),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6 * scale,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SportoSvgIcon(
                                  SportoHomeRedesignIcons.rupee,
                                  width: 8.3 * scale,
                                  height: 12 * scale,
                                ),
                                SizedBox(width: 4 * scale),
                                Text(
                                  walletAmount,
                                  style: TextStyle(
                                    fontSize: 16 * scale,
                                    fontWeight: FontWeight.w600,
                                    color: HomeTokens.textPrimary,
                                    height: 1.0,
                                    fontFamily: 'packages/ui_kit/Quicksand',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 25 * scale,
                            height: 24 * scale,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              gradient: HomeTokens.gradientOrange,
                            ),
                            child: SportoSvgIcon(
                              SportoHomeRedesignIcons.plus,
                              size: 12 * scale,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 2 * scale),
            Semantics(
              button: true,
              label: 'Notification settings',
              child: GestureDetector(
                onTap: onBellTap,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44 * scale,
                  height: 44 * scale,
                  child: Center(
                    child: SportoSvgIcon(
                      SportoHomeRedesignIcons.bell,
                      size: 24 * scale,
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
