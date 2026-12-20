import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'home_tokens.dart';

/// Figma 02/03/04 action row: Needs Attention (orange, 182x40) +
/// Booking History (dark, 156x40), 12px gap, radius 12.
class HomeQuickActions extends StatelessWidget {
  final double scale;
  final bool showAttention;
  final VoidCallback? onNeedsAttention;
  final VoidCallback? onBookingHistory;

  const HomeQuickActions({
    super.key,
    required this.scale,
    this.showAttention = true,
    this.onNeedsAttention,
    this.onBookingHistory,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44 * scale,
      child: Row(
        children: [
          if (showAttention) ...[
            Expanded(
              flex: 182,
              child: _ActionButton(
                key: const ValueKey('home_needs_attention'),
                scale: scale,
                label: 'Needs Attention',
                onTap: onNeedsAttention,
                gradient: HomeTokens.gradientActionOrange,
                shadow: const [
                  BoxShadow(
                    color: Color(0x4DEA4B00),
                    blurRadius: 20,
                    offset: Offset(2, 4),
                  ),
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 6,
                    offset: Offset(0, 1),
                  ),
                ],
                icon: SportoSvgIcon(
                  SportoHomeRedesignIcons.danger,
                  size: 18 * scale,
                ),
                textColor: HomeTokens.textPrimary,
              ),
            ),
            SizedBox(width: 12 * scale),
          ],
          Expanded(
            flex: 156,
            child: _ActionButton(
              key: const ValueKey('home_booking_history'),
              scale: scale,
              label: 'Booking History',
              onTap: onBookingHistory,
              gradient: const LinearGradient(
                colors: [HomeTokens.surfaceAlt, HomeTokens.surfaceAlt],
              ),
              shadow: const [
                BoxShadow(
                  color: Color(0x331B2335),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
                BoxShadow(
                  color: Color(0x1A000000),
                  blurRadius: 6,
                  offset: Offset(0, 1),
                ),
              ],
              textColor: HomeTokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback? onTap;
  final Gradient gradient;
  final List<BoxShadow> shadow;
  final Widget? icon;
  final Color textColor;

  const _ActionButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onTap,
    required this.gradient,
    required this.shadow,
    required this.textColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44 * scale,
          child: Center(
            child: Container(
              height: 40 * scale,
              padding: EdgeInsets.symmetric(horizontal: 12 * scale),
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(12 * scale),
                boxShadow: shadow,
              ),
              child: Row(
                children: [
                  if (icon != null) ...[
                    icon!,
                    SizedBox(width: 6 * scale),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14 * scale,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        height: 1.0,
                        fontFamily: 'packages/ui_kit/Quicksand',
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20 * scale,
                    color: textColor,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 4 stat tiles: 350x54, widths 75/71/75/99 with 10px gaps.
class HomeStatsRow extends StatelessWidget {
  final double scale;
  final int liveCount;
  final int upcomingCount;
  final int completedCount;
  final String earnings;
  final bool available;

  const HomeStatsRow({
    super.key,
    required this.scale,
    required this.liveCount,
    required this.upcomingCount,
    required this.completedCount,
    required this.earnings,
    this.available = true,
  });

  @override
  Widget build(BuildContext context) {
    final dash = available ? null : '—';
    return SizedBox(
      height: 54 * scale,
      child: Row(
        children: [
          Expanded(
            flex: 75,
            child: _StatTile(
              scale: scale,
              value: dash ?? '$liveCount',
              label: 'Live Now',
              border: HomeTokens.gradientStatLiveBorder,
              labelColor: HomeTokens.textPrimary,
              showLiveDot: true,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            flex: 71,
            child: _StatTile(
              scale: scale,
              value: dash ?? '$upcomingCount',
              label: 'Upcoming',
              border: HomeTokens.gradientStatLiveBorder,
              labelGradient: HomeTokens.gradientOrangeText,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            flex: 75,
            child: _StatTile(
              scale: scale,
              value: dash ?? '$completedCount',
              label: 'Completed',
              border: HomeTokens.gradientStatGreenBorder,
              labelColor: HomeTokens.green,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            flex: 99,
            child: _StatTile(
              scale: scale,
              value: dash ?? earnings,
              label: 'Earnings',
              border: HomeTokens.gradientStatGreenBorder,
              valueColor: HomeTokens.amber,
              labelColor: HomeTokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final double scale;
  final String value;
  final String label;
  final Gradient border;
  final Color? valueColor;
  final Color? labelColor;
  final Gradient? labelGradient;
  final bool showLiveDot;

  const _StatTile({
    required this.scale,
    required this.value,
    required this.label,
    required this.border,
    this.valueColor,
    this.labelColor,
    this.labelGradient,
    this.showLiveDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54 * scale,
      padding: EdgeInsets.all(0.8 * scale),
      decoration: BoxDecoration(
        gradient: border,
        borderRadius: BorderRadius.circular(14 * scale),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4 * scale),
        decoration: BoxDecoration(
          color: HomeTokens.surfaceOverlay,
          borderRadius: BorderRadius.circular(13.2 * scale),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 20 * scale,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 16 * scale,
                    fontWeight: FontWeight.w700,
                    color: valueColor ?? HomeTokens.textPrimary,
                    height: 1.0,
                    fontFamily: 'packages/ui_kit/Quicksand',
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            SizedBox(height: 4 * scale),
            SizedBox(
              height: 14 * scale,
              child: showLiveDot
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6 * scale,
                          height: 6 * scale,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: HomeTokens.gradientLiveDot,
                          ),
                        ),
                        SizedBox(width: 4 * scale),
                        Flexible(child: _labelText()),
                      ],
                    )
                  : _labelText(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _labelText() {
    final style = TextStyle(
      fontSize: 12 * scale,
      fontWeight: FontWeight.w500,
      height: 1.2,
      fontFamily: 'packages/ui_kit/Quicksand',
    );
    if (labelGradient != null) {
      return RefereeGradientText(
        label,
        gradient: labelGradient!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        label,
        maxLines: 1,
        style: style.copyWith(
          color: labelColor ?? HomeTokens.textPrimary,
        ),
      ),
    );
  }
}
