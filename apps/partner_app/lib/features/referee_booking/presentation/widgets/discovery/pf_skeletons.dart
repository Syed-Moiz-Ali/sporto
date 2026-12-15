import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Loading skeleton shaped like a [PfRefereeCard] (avatar + name/segment
/// lines + price block), labelled for screen readers.
class PfRefereeCardSkeleton extends StatelessWidget {
  const PfRefereeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      label: 'Loading referees',
      child: SportoGlassSurface(
        radius: layout.radius16,
        color: tokens.card,
        borderGradient: SportoGlassBorders.green,
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 50, height: 50, radius: 13.16),
                SizedBox(width: layout.space10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SkeletonLine(width: 150, height: 16),
                      SizedBox(height: layout.space6),
                      const SkeletonLine(width: 200, height: 12),
                      SizedBox(height: layout.space6),
                      const SkeletonLine(width: 120, height: 12),
                    ],
                  ),
                ),
                SizedBox(width: layout.space10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SkeletonLine(width: 44, height: 16),
                    SizedBox(height: 6),
                    SkeletonLine(width: 52, height: 12),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
