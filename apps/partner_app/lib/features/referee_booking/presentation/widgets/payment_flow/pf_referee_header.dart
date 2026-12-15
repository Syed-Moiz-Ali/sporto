import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Pink-gradient referee header cards (Figma 33 confirm / 25 payment),
/// r20, pad 14: 50x50 avatar (r13.16) + name/meta column.
///
/// Direct-confirm variant ([paymentVariant] false, Figma 33): name 16/600
/// white, green `Available` pill at top-right, meta line
/// `Cricket \u2022 8 yrs \u2022 3 Level` (sport green, rest muted).
/// Payment variant (Figma 25): `Referee` label on top, name white,
/// sport in green, then the venue pin block below.
class PfRefereeHeaderCard extends StatelessWidget {
  final String name;
  final String sport;
  final String? meta;
  final bool available;
  final bool paymentVariant;
  final String? venue;
  final String? area;

  const PfRefereeHeaderCard({
    super.key,
    required this.name,
    required this.sport,
    this.meta,
    this.available = false,
    this.paymentVariant = false,
    this.venue,
    this.area,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final pink = LinearGradient(
      colors: tokens.gradientPink.colors
          .map((c) => c.withValues(alpha: 0.2))
          .toList(),
    );
    return SportoGlassSurface(
      radius: layout.radius20,
      blur: layout.glassBlur,
      gradient: pink,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (paymentVariant) ...[
            Text(
              'Referee',
              style: SportoTextStyles.text(
                size: SportoTextStyles.size14,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: layout.space10),
          ],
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
                  SportoRefereeBookingIcons.avatarReferee,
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size16,
                              weight: SportoTextStyles.semiBold,
                              color: Theme.of(context).colorScheme.onSurface,
                              letterSpacing: 0,
                            ),
                          ),
                        ),
                        if (available && !paymentVariant) ...[
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: tokens.statusGreen,
                            ),
                          ),
                          SizedBox(width: layout.space4),
                          Text(
                            'Available',
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.medium,
                              color: tokens.accentGreen,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: layout.space2),
                    if (paymentVariant)
                      Text(
                        sport,
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.accentGreen,
                          letterSpacing: 0,
                        ),
                      )
                    else
                      Text(
                        meta ?? sport,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.muted,
                          letterSpacing: 0,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (paymentVariant && venue != null) ...[
            SizedBox(height: layout.space10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SportoSvgIcon(SportoRefereeBookingIcons.pinGreen,
                    width: 11, height: 12),
                SizedBox(width: layout.space4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        venue!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size14,
                          weight: SportoTextStyles.medium,
                          color: Theme.of(context).colorScheme.onSurface,
                          letterSpacing: 0,
                        ),
                      ),
                      if (area != null)
                        Text(
                          area!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.regular,
                            color: tokens.muted,
                            letterSpacing: 0,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
