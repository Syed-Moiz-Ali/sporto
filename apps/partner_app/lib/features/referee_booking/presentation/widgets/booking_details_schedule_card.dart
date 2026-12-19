import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 02/05 schedule region: gold-bordered card with
/// Date / Start Time / Booking columns plus Actual Start line for
/// ongoing sessions.
///
/// Source of truth: `DocCard` 350x82, pad 14/10, gap 10, r16, gold-gradient
/// fill @6% + gold-gradient hairline @50%. Header `Schedule • ref`
/// 12/500 `#A0A0A0`; values 14/500 gold-gradient; labels 11/500
/// `#A0A0A0`, all centered in 3 equal columns. Ongoing adds a
/// white-gradient divider + `Actual Start:` 12/500 `#666666` /
/// value 12/500 `#A0A0A0`, centered.
///
/// Live bookings may lack individual fields: null/empty [date],
/// [startTime] or [bookingValue] omits that column, and a null [refId]
/// omits the `• ref` suffix. The preview passes every value, so its
/// rendering is unchanged.
class BookingDetailsScheduleCard extends StatelessWidget {
  final String? refId;
  final String? date;
  final String? startTime;
  final String bookingLabel;
  final String? bookingValue;
  final String? actualStart;

  const BookingDetailsScheduleCard({
    super.key,
    this.refId,
    this.date,
    this.startTime,
    this.bookingLabel = 'Booking',
    this.bookingValue,
    this.actualStart,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius16,
      gradient: LinearGradient(
        colors: tokens.gradientGold.colors
            .map((c) => c.withValues(alpha: 0.06))
            .toList(),
      ),
      borderGradient: LinearGradient(
        colors: tokens.gradientGold.colors
            .map((c) => c.withValues(alpha: 0.5))
            .toList(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Schedule',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                    letterSpacing: 0,
                  ),
                ),
                if (refId != null && refId!.trim().isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: SportoSvgIcon(
                      SportoRefereeBookingIcons.dotSeparator,
                      size: 3,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      refId!,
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
              ],
            ),
          ),
          if ((date?.trim().isNotEmpty ?? false) ||
              (startTime?.trim().isNotEmpty ?? false) ||
              (bookingValue?.trim().isNotEmpty ?? false)) ...[
            SizedBox(height: layout.space10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (date?.trim().isNotEmpty ?? false)
                  Expanded(child: _col(context, date!, 'Date')),
                if (startTime?.trim().isNotEmpty ?? false)
                  Expanded(child: _col(context, startTime!, 'Start Time')),
                if (bookingValue?.trim().isNotEmpty ?? false)
                  Expanded(child: _col(context, bookingValue!, bookingLabel)),
              ],
            ),
          ],
          if (actualStart != null && actualStart!.trim().isNotEmpty) ...[
            SizedBox(height: layout.space10),
            Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x0DFFFFFF),
                    Color(0x80FFFFFF),
                    Color(0x0DFFFFFF),
                  ],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
            SizedBox(height: layout.space10),
            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Actual Start: ',
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size12,
                        weight: SportoTextStyles.medium,
                        color: tokens.textTertiary,
                        letterSpacing: 0,
                      ),
                    ),
                    TextSpan(
                      text: actualStart,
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
            ),
          ],
        ],
      ),
    );
  }

  Widget _col(BuildContext context, String value, String label) {
    final tokens = context.sporto;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SportoGradientText(
          value,
          gradient: tokens.gradientGold,
          textAlign: TextAlign.center,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.medium,
            color: Colors.white,
            letterSpacing: 0,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size11,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
