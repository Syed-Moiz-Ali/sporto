import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../application/booking_models.dart';

/// Last-assigned referee row on the bookings list, derived from real
/// [Booking] state (no invented experience/rating/price: fields the booking
/// model does not carry are omitted). Tapping opens that booking's details.
class PFLastAssignedRow extends StatelessWidget {
  final Booking booking;

  const PFLastAssignedRow({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;

    final subline = [
      if (booking.venue.trim().isNotEmpty) booking.venue.trim(),
      if (booking.dateLabel.trim().isNotEmpty) booking.dateLabel.trim(),
    ].join(' • ');
    final hasPrice = booking.price > 0;

    return Semantics(
      button: true,
      label:
          'Last assigned referee ${booking.refereeName}. View booking details.',
      child: GestureDetector(
        onTap: () => context.go('/bookings/${booking.id}'),
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          radius: layout.radius16,
          color: tokens.card,
          borderGradient: SportoGlassBorders.green,
          padding: const EdgeInsets.all(10),
          child: Row(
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
                      booking.refereeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size15,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                        letterSpacing: 0,
                      ),
                    ),
                    Row(
                      children: [
                        if (booking.sport.trim().isNotEmpty)
                          Text(
                            booking.sport,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.semiBold,
                              color: tokens.accentGreen,
                              letterSpacing: 0,
                            ),
                          ),
                        if (booking.sport.trim().isNotEmpty &&
                            booking.level > 0) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 5),
                            child: SportoSvgIcon(
                              SportoRefereeBookingIcons.dotSeparator,
                              size: 3,
                            ),
                          ),
                          Text(
                            '${booking.level} Level',
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.medium,
                              color: tokens.muted,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subline.isNotEmpty)
                      Text(
                        subline,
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
              if (hasPrice) ...[
                SizedBox(width: layout.space8),
                Text(
                  '\u20B9${booking.price.toInt()}',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.semiBold,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
