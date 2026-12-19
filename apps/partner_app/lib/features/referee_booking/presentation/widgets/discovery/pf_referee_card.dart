import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../application/booking_models.dart';

/// Referee card for the discovery flow (Figma 04 DocCard 350x73, Figma 22
/// 350x94 with the distance row).
///
/// Data honesty: every segment is rendered only when the [Referee] model
/// actually carries it (rating/matches/price > 0, distance != null). The
/// model has no experience-years or availability field, so those Figma
/// segments are omitted instead of being invented.
class PfRefereeCard extends StatelessWidget {
  final Referee referee;
  final VoidCallback? onTap;

  /// Figma 22 choose-referee cards show the distance row; Figma 04
  /// last-assigned cards (73h) do not. Region-level choice, data intact.
  final bool showDistance;

  const PfRefereeCard({
    super.key,
    required this.referee,
    this.onTap,
    this.showDistance = true,
  });

  String get _priceLabel {
    final p = referee.pricePerMatch;
    return p == p.roundToDouble() ? '\u20B9${p.toInt()}' : '\u20B9$p';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final segments = <Widget>[
      Text(
        referee.sport,
        style: SportoTextStyles.text(
          size: SportoTextStyles.size12,
          weight: SportoTextStyles.semiBold,
          color: tokens.accentGreen,
          letterSpacing: 0,
        ),
      ),
      if (referee.level > 0) ...[
        const _Dot(),
        _LeadMixed(
          text: '${referee.level} Level',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            letterSpacing: 0,
          ),
          muted: tokens.muted,
        ),
      ],
    ];
    final card = SportoGlassSurface(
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
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: tokens.avatarGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13.16),
                ),
                clipBehavior: Clip.antiAlias,
                child: const SportoAssetIcon(
                  SportoRefereeBookingIcons.avatarRefereePhoto,
                  size: 50,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: layout.space10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      referee.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size15,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(children: segments),
                    if (referee.rating > 0 || referee.matches > 0) ...[
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (referee.rating > 0) ...[
                            const SportoSvgIcon(
                              SportoRefereeBookingIcons.starGold,
                              width: 12,
                              height: 11,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              referee.rating.toStringAsFixed(1),
                              style: SportoTextStyles.text(
                                size: SportoTextStyles.size12,
                                weight: SportoTextStyles.medium,
                                color: tokens.muted,
                                letterSpacing: 0,
                              ),
                            ),
                          ],
                          if (referee.rating > 0 && referee.matches > 0) ...[
                            const SizedBox(width: 6),
                            const SportoSvgIcon(
                              SportoRefereeBookingIcons.dotSeparatorSmall,
                              size: 2,
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (referee.matches > 0)
                            Text(
                              '${referee.matches} matches',
                              style: SportoTextStyles.text(
                                size: SportoTextStyles.size12,
                                weight: SportoTextStyles.medium,
                                color: tokens.muted,
                                letterSpacing: 0,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (referee.pricePerMatch > 0) ...[
                SizedBox(width: layout.space10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _priceLabel,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                        letterSpacing: 0,
                      ),
                    ),
                    Text(
                      'per match',
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size10,
                        weight: SportoTextStyles.medium,
                        color: tokens.muted,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          if (showDistance && referee.distanceKm != null) ...[
            SizedBox(height: layout.space10),
            Row(
              children: [
                const SportoSvgIcon(
                  SportoRefereeBookingIcons.pinGoldSmall,
                  width: 12,
                  height: 11,
                ),
                SizedBox(width: layout.space4),
                Text(
                  '${referee.distanceKm!.toStringAsFixed(1)} km away',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return card;
    return Semantics(
      button: true,
      label: 'View ${referee.name}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: card,
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 5),
        child: SportoSvgIcon(SportoRefereeBookingIcons.dotSeparator, size: 3),
      );
}

/// `3 Level` as Figma does: first token white, the rest muted.
class _LeadMixed extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color muted;

  const _LeadMixed({
    required this.text,
    required this.style,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final space = text.indexOf(' ');
    if (space <= 0) {
      return Text(
        text,
        maxLines: 1,
        style: style.copyWith(color: Colors.white),
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: text.substring(0, space),
            style: style.copyWith(color: Colors.white),
          ),
          TextSpan(
            text: text.substring(space),
            style: style.copyWith(color: muted),
          ),
        ],
      ),
      maxLines: 1,
    );
  }
}
