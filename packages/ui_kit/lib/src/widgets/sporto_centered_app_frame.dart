import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Keeps every app screen at a phone-sized width and centres it on wide
/// displays (tablet, web, desktop) instead of stretching to the full
/// viewport.
///
/// Phone windows are always full-bleed: a phone in landscape is much wider
/// than [maxWidth] but must still fill the screen, so the cap only applies
/// when the shortest side is tablet-sized (>= 600 dp, Material's breakpoint).
/// The nested [MediaQuery] also reports the constrained width so proportional
/// layout code (`MediaQuery.sizeOf(context).width`) stays consistent with the
/// visible app.
class SportoCenteredAppFrame extends StatelessWidget {
  const SportoCenteredAppFrame({
    super.key,
    required this.child,
    this.maxWidth = 430,
  });

  final Widget child;
  final double maxWidth;

  /// Material 3 medium window class: tablets and larger.
  static const double tabletBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final background = Theme.of(context).scaffoldBackgroundColor;

    return ColoredBox(
      color: background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : media.size.width;
          final availableHeight = constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : media.size.height;
          final isTablet = media.size.shortestSide >= tabletBreakpoint;
          final width =
              isTablet ? math.min(availableWidth, maxWidth) : availableWidth;

          return Center(
            child: SizedBox(
              width: width,
              height: availableHeight,
              child: MediaQuery(
                data: media.copyWith(size: Size(width, availableHeight)),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
