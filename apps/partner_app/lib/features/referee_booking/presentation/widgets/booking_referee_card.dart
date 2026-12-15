import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Referee list card (Figma 01 `DocCard` 350x73): photo avatar, name,
/// level row, rating row, availability + price column.
///
/// Source of truth: pad 10, gap 6, r16, SOLID `#17191E` fill, green
/// hairline. Name 15/600 white; sport 12/600 `#2BB673`; `8 yrs` /
/// `3 Level` mixed white + muted 12/500; gold star + `4.8` /
/// `34 matches` 12/500 muted; `Available` 10/500 `#2BB673` with 4px dot;
/// price 14/600 white; `per match` 10/500 muted.
class BookingRefereeCard extends StatelessWidget {
  final String name;
  final String sport;
  final String experience;
  final String level;
  final String rating;
  final String matches;
  final String price;
  final String? distance;
  final bool available;
  final VoidCallback? onTap;

  const BookingRefereeCard({
    super.key,
    required this.name,
    required this.sport,
    required this.experience,
    required this.level,
    required this.rating,
    required this.matches,
    required this.price,
    this.distance,
    this.available = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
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
                      name,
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
                    Row(
                      children: [
                        Text(
                          sport,
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.semiBold,
                            color: tokens.accentGreen,
                            letterSpacing: 0,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5),
                          child: SportoSvgIcon(
                            SportoRefereeBookingIcons.dotSeparator,
                            size: 3,
                          ),
                        ),
                        Flexible(
                          child: _LeadMixed(
                            text: experience,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.medium,
                              letterSpacing: 0,
                            ),
                            muted: tokens.muted,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 5),
                          child: SportoSvgIcon(
                            SportoRefereeBookingIcons.dotSeparator,
                            size: 3,
                          ),
                        ),
                        Flexible(
                          child: _LeadMixed(
                            text: level,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.medium,
                              letterSpacing: 0,
                            ),
                            muted: tokens.muted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const SportoSvgIcon(
                          SportoRefereeBookingIcons.starGold,
                          width: 12,
                          height: 11,
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: Text(
                            rating,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.medium,
                              color: tokens.muted,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const SportoSvgIcon(
                          SportoRefereeBookingIcons.dotSeparatorSmall,
                          size: 2,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            matches,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.medium,
                              color: tokens.muted,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: layout.space10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (available)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: tokens.accentGreen,
                          ),
                        ),
                        SizedBox(width: layout.space4),
                        Text(
                          'Available',
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size10,
                            weight: SportoTextStyles.medium,
                            color: tokens.accentGreen,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  Text(
                    price,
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
          ),
          if (distance != null) ...[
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
                  distance!,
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
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: card,
    );
  }
}

/// Renders `8 yrs` / `3 Level` as Figma does: first token white, the rest
/// muted (`styledSegments` in the 01 export).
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
        overflow: TextOverflow.ellipsis,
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
      overflow: TextOverflow.ellipsis,
    );
  }
}
