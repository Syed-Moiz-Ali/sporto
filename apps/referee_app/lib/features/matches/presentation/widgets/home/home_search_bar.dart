import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'home_tokens.dart';

/// Figma search bar: 358x50 at x=16, 16px radius, translucent fill,
/// 1px white edge, search glyph + placeholder + divider + mic.
class HomeSearchBar extends StatelessWidget {
  final double scale;
  final VoidCallback? onTap;
  final VoidCallback? onMicTap;

  const HomeSearchBar({
    super.key,
    required this.scale,
    this.onTap,
    this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16 * scale);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16 * scale,
        vertical: 10 * scale,
      ),
      child: Semantics(
        button: onTap != null,
        label: 'Search cricket, football',
        child: GestureDetector(
          key: const ValueKey('home_search_bar'),
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: 50 * scale,
                padding: EdgeInsets.symmetric(horizontal: 12 * scale),
                decoration: BoxDecoration(
                  color: const Color(0x1F767680),
                  borderRadius: radius,
                  border: Border.all(
                    color: const Color(0x14FFFFFF),
                    width: 1 * scale,
                  ),
                ),
                child: Row(
                  children: [
                    SportoSvgIcon(
                      SportoHomeRedesignIcons.search,
                      size: 22 * scale,
                    ),
                    SizedBox(width: 20 * scale),
                    Expanded(
                      child: Text(
                        'Search cricket, football..',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w400,
                          color: HomeTokens.textMuted,
                          fontFamily: 'packages/ui_kit/Quicksand',
                        ),
                      ),
                    ),
                    Container(
                      width: 1 * scale,
                      height: 30 * scale,
                      color: const Color(0x33A0A0A0),
                    ),
                    SizedBox(width: 4 * scale),
                    Semantics(
                      button: onMicTap != null,
                      label: 'Voice search',
                      child: GestureDetector(
                        key: const ValueKey('home_search_mic'),
                        onTap: onMicTap,
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          width: 44 * scale,
                          height: 44 * scale,
                          child: Center(
                            child: SportoSvgIcon(
                              SportoHomeRedesignIcons.mic,
                              size: 24 * scale,
                            ),
                          ),
                        ),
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
