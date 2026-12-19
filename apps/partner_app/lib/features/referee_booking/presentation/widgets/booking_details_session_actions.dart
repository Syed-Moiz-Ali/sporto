import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import 'details_flow/pf_end_session_card.dart';

/// Figma 02/05 session action region: Start Session (upcoming),
/// Extend Booking + End-session card (ongoing), Cancel Booking.
///
/// Source of truth (node layout):
/// * Start `Controls` 270x48, r16, `#7AD3FF -> #4FBAF0` fill, label
///   16/700 `#090C10`, glow `#64C6F7` @35% (blur 10, off 1,4) + black @10%.
/// * Extend upcoming 269x45 (pad 16/10) / ongoing 330x41 (pad 16/8), r14,
///   orange-gradient fill @6% + hairline @20%, 20px orange timer +
///   14/500 orange-gradient label.
/// * End card (05) 350 wide, pad 20, gap 14, r20, red-gradient @4% fill +
///   hairline @50%: title 16/700 white; subtitle 12/500 `#A0A0A0`;
///   timer box (pad 40/20, r14, red @4%): countdown 20/500 red-gradient
///   (`letterSpacing` 1.2) + `Session end in` 12/500 `#666666` (0.72);
///   `Yes, End Session` 144x41, pad 16/8, r14, red @6% + hairline @20%,
///   14/500 red-gradient label; bottom row `Session Started At`
///   12/500 `#A0A0A0` + value 12/500 white, centered. The timer box is
///   rendered by [PFEndSessionCard] only from real remaining-seconds data;
///   the preview passes none, so no fake countdown is shown.
/// * Cancel 140x38, pad 16/7.5, r14, `#283040` @50% + white hairline @40%,
///   label 14/500 `#A0A0A0`, wrapped to a 44px tap target.
///
/// OTP start/finish flow is preserved: Start/End dispatch through the
/// existing live OTP path via callbacks supplied by the screen. Cancel on
/// completed bookings is intentionally NOT rendered â€” Figma 06/09 shows a
/// "Cancel Booking" tag even on completed/rate-review screens, which the
/// designer must confirm. See report flag `COMPLETED_CANCEL_QUERY`.
class BookingDetailsSessionActions extends StatelessWidget {
  final bool isUpcoming;
  final bool isOngoing;
  final bool showCancel;
  final VoidCallback? onStartSession;
  final VoidCallback? onEndSession;
  final String? sessionStartedAtLabel;

  const BookingDetailsSessionActions({
    super.key,
    required this.isUpcoming,
    required this.isOngoing,
    this.showCancel = true,
    this.onStartSession,
    this.onEndSession,
    this.sessionStartedAtLabel,
  });

  @override
  Widget build(BuildContext context) {
    final layout = context.sportoLayout;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isUpcoming) ...[
          Center(
            child: _BlueCta(
              label: 'Start Session',
              onTap: onStartSession ?? () {},
            ),
          ),
          SizedBox(height: layout.space16),
          const Center(
            child: _OutlineCta(
              label: 'Extend Booking',
              width: 269,
              height: 45,
              horizontalPadding: 16,
              verticalPadding: 10,
            ),
          ),
        ],
        if (isOngoing) ...[
          const Center(
            child: _OutlineCta(
              label: 'Extend Booking',
              width: 330,
              height: 41,
              horizontalPadding: 16,
              verticalPadding: 8,
            ),
          ),
          SizedBox(height: layout.space16),
          PFEndSessionCard(
            onEnd: onEndSession,
            startedAtLabel: sessionStartedAtLabel,
          ),
        ],
        if (showCancel) ...[
          SizedBox(height: layout.space16),
          Center(
            child: SizedBox(
              height: 44,
              child: Center(
                child: _CancelPill(onTap: () => _confirmCancel(context)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmCancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'Are you sure you want to cancel this booking?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.go('/book-referee/bookings');
    }
  }
}

/// `#FF9364 -> #F25F33` @6% fill.
const _orangeFill6 = LinearGradient(
  colors: [Color(0x0FFF9364), Color(0x0FF25F33)],
);

/// `#FF9364 -> #F25F33` @20% hairline.
const _orangeBorder20 = LinearGradient(
  colors: [Color(0x33FF9364), Color(0x33F25F33)],
);

/// `#FFFFFF` 0.2 -> 0.1 -> 0.2 @40% hairline.
const _whiteBorder40 = LinearGradient(
  colors: [Color(0x14FFFFFF), Color(0x0AFFFFFF), Color(0x14FFFFFF)],
  stops: [0, 0.475, 1],
);

class _BlueCta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _BlueCta({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 270,
          height: 48,
          decoration: BoxDecoration(
            gradient: tokens.gradientBlue,
            borderRadius: BorderRadius.circular(layout.radius16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x5964C6F7),
                blurRadius: 10,
                offset: Offset(1, 4),
              ),
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.bold,
                color: const Color(0xFF090C10),
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineCta extends StatelessWidget {
  final String label;
  final double width;
  final double height;
  final double horizontalPadding;
  final double verticalPadding;
  const _OutlineCta({
    required this.label,
    required this.width,
    required this.height,
    required this.horizontalPadding,
    required this.verticalPadding,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () => context.go('/book-referee/payment-extension'),
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: width,
          height: height,
          radius: layout.radius14,
          gradient: _orangeFill6,
          borderGradient: _orangeBorder20,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SportoSvgIcon(
                  SportoRefereeBookingIcons.timerOrange,
                  size: 20,
                ),
                SizedBox(width: layout.space10),
                SportoGradientText(
                  label,
                  gradient: tokens.gradientOrange,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CancelPill extends StatelessWidget {
  final VoidCallback onTap;
  const _CancelPill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: 'Cancel Booking',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: 140,
          height: 38,
          radius: layout.radius14,
          color: tokens.border.withValues(alpha: 0.5),
          borderGradient: _whiteBorder40,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7.5),
          child: Center(
            child: Text(
              'Cancel Booking',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size14,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
