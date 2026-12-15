import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma `Section` details card (r16): label/value pairs
/// (Tournament/Venue/Location — only the pairs supplied render), then the
/// Date / Start Time / Duration strip (r14, vertical hairlines) and the
/// centred `Booking Type: Hourly` line.
///
/// Geometry variants:
/// * confirm (Figma 11/33): pad 14, gap 20, strip pad 14/10, pair gap 10.
/// * success (Figma 13/26): pad 12, gap 14, strip pad 12/8, pair gap 7.
class PfDetailsCard extends StatelessWidget {
  final String? tournament;
  final String? venue;
  final String? location;
  final String date;
  final String time;
  final String duration;
  final String bookingType;
  final bool compact;

  const PfDetailsCard({
    super.key,
    this.tournament,
    this.venue,
    this.location,
    required this.date,
    required this.time,
    required this.duration,
    required this.bookingType,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final layout = context.sportoLayout;
    final pairs = <Widget>[];
    if (tournament != null)
      pairs.add(_pair(context, 'Tournament', tournament!));
    if (venue != null) pairs.add(_pair(context, 'Venue', venue!));
    if (location != null) pairs.add(_pair(context, 'Location', location!));

    return SportoGlassSurface(
      radius: layout.radius16,
      blur: layout.glassBlur,
      color: context.sporto.section,
      padding: EdgeInsets.all(compact ? layout.space12 : layout.space14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pairs.isNotEmpty) ...[
            for (var i = 0; i < pairs.length; i++) ...[
              if (i > 0)
                SizedBox(height: compact ? layout.space6 : layout.space10),
              pairs[i],
            ],
            SizedBox(height: compact ? layout.space14 : layout.space20),
          ],
          _strip(context),
          SizedBox(height: compact ? layout.space10 : layout.space14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Booking Type: ',
                style: SportoTextStyles.text(
                  size: compact
                      ? SportoTextStyles.size12
                      : SportoTextStyles.size14,
                  weight: SportoTextStyles.medium,
                  color: context.sporto.muted,
                  letterSpacing: 0,
                ),
              ),
              Text(
                bookingType,
                style: SportoTextStyles.text(
                  size: compact
                      ? SportoTextStyles.size12
                      : SportoTextStyles.size14,
                  weight: SportoTextStyles.semiBold,
                  color: context.sporto.accentGreen,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pair(BuildContext context, String label, String value) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: SportoTextStyles.text(
            size: compact ? SportoTextStyles.size12 : SportoTextStyles.size14,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: layout.space2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SportoTextStyles.text(
            size: compact ? SportoTextStyles.size14 : SportoTextStyles.size16,
            weight: SportoTextStyles.medium,
            color: Theme.of(context).colorScheme.onSurface,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }

  Widget _strip(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final divider = Container(
      width: 1,
      height: compact ? 29 : 38,
      color: tokens.border.withValues(alpha: 0.5),
    );
    return SportoGlassSurface(
      radius: layout.radius14,
      color: tokens.cardElevated.withValues(alpha: 0.5),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? layout.space12 : layout.space14,
        vertical: compact ? layout.space8 : layout.space10,
      ),
      child: Row(
        children: [
          Expanded(child: _stat(context, 'Date', date, alignEnd: false)),
          SizedBox(width: layout.space14),
          divider,
          SizedBox(width: layout.space14),
          Expanded(child: _stat(context, 'Start Time', time, alignEnd: false)),
          SizedBox(width: layout.space14),
          divider,
          SizedBox(width: layout.space14),
          Expanded(child: _stat(context, 'Duration', duration, alignEnd: true)),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value,
      {required bool alignEnd}) {
    final tokens = context.sporto;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
            letterSpacing: 0,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          style: SportoTextStyles.text(
            size: compact ? SportoTextStyles.size12 : SportoTextStyles.size14,
            weight: SportoTextStyles.semiBold,
            color: Theme.of(context).colorScheme.onSurface,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
