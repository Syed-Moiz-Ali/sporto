import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Sport/venue summary card (Figma 10/22/23 `SIGNATURE: MATCH TICKET`:
/// pink gradient @20%, r20, pad 14). Every field is optional — rows with
/// no real value from bloc state are omitted; an all-empty card renders
/// nothing instead of invented venue copy.
class PfVenueSummary extends StatelessWidget {
  final String? sport;
  final String? venue;
  final String? area;
  final String? meta;

  const PfVenueSummary({
    super.key,
    this.sport,
    this.venue,
    this.area,
    this.meta,
  });

  bool get _hasAny =>
      (sport?.isNotEmpty ?? false) ||
      (venue?.isNotEmpty ?? false) ||
      (area?.isNotEmpty ?? false) ||
      (meta?.isNotEmpty ?? false);

  @override
  Widget build(BuildContext context) {
    if (!_hasAny) return const SizedBox.shrink();
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final pink = LinearGradient(
      colors: tokens.gradientPink.colors
          .map((c) => c.withValues(alpha: 0.2))
          .toList(),
    );
    return SportoGlassSurface(
      radius: 20,
      gradient: pink,
      blur: layout.glassBlur,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sport?.isNotEmpty ?? false)
            Row(
              children: [
                const SportoSvgIcon(
                  SportoRefereeBookingIcons.sport,
                  width: 17,
                  height: 16,
                ),
                SizedBox(width: layout.space8),
                Text(
                  sport!,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.bold,
                    color: tokens.accentGreen,
                  ),
                ),
              ],
            ),
          if ((sport?.isNotEmpty ?? false) &&
              ((venue?.isNotEmpty ?? false) || (area?.isNotEmpty ?? false)))
            SizedBox(height: layout.space6),
          if (venue?.isNotEmpty ?? false)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SportoSvgIcon(
                  SportoRefereeBookingIcons.pinGreen,
                  width: 11,
                  height: 12,
                ),
                SizedBox(width: layout.space4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        venue!,
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size14,
                          weight: SportoTextStyles.medium,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                      if (area?.isNotEmpty ?? false)
                        Text(
                          area!,
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.regular,
                            color: tokens.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            )
          else if (area?.isNotEmpty ?? false)
            Text(
              area!,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.regular,
                color: tokens.muted,
              ),
            ),
          if (meta?.isNotEmpty ?? false) ...[
            SizedBox(height: layout.space6),
            Center(
              child: Text(
                meta!,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
