import 'package:flutter/material.dart';

import 'home_tokens.dart';

/// Figma Ads Banner: 350x60, radius 20, dark fill with an amber gradient
/// outline, label left and a 36x36 translucent arrow tile right.
class HomeAdsBanner extends StatelessWidget {
  final double scale;
  final String title;
  final VoidCallback? onTap;

  const HomeAdsBanner({
    super.key,
    required this.scale,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (title.trim().isEmpty) return const SizedBox.shrink();
    final card = Container(
      key: const ValueKey('home_ads_banner'),
      height: 60 * scale,
      padding: EdgeInsets.only(left: 20 * scale, right: 12 * scale),
      decoration: BoxDecoration(
        color: HomeTokens.background,
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: HomeTokens.amberDim,
          width: 1 * scale,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16 * scale,
                fontWeight: FontWeight.w700,
                color: HomeTokens.textPrimary,
                height: 1.0,
                fontFamily: 'packages/ui_kit/Quicksand',
                shadows: [
                  Shadow(
                    color: const Color(0x33000000),
                    blurRadius: 4 * scale,
                    offset: Offset(0, 1 * scale),
                  ),
                ],
              ),
            ),
          ),
          if (onTap != null)
            Semantics(
              button: true,
              label: 'Open advertisement',
              child: GestureDetector(
                onTap: onTap,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44 * scale,
                  height: 44 * scale,
                  child: Center(
                    child: Container(
                      width: 36 * scale,
                      height: 36 * scale,
                      decoration: BoxDecoration(
                        color: const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(10 * scale),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x1F000000),
                            blurRadius: 4 * scale,
                            offset: Offset(0, 2 * scale),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.chevron_right_rounded,
                        size: 20 * scale,
                        color: HomeTokens.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Semantics(
      container: true,
      label: title,
      child: card,
    );
  }
}
