import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'home_tokens.dart';

/// Figma Referee Status card (350x81).
///
/// Disabled (Figma 01): amber card, "Not taking new matches".
/// Enabled (Figma 02-04): dark green tinted gradient with gold/red glows.
class HomeStatusCard extends StatelessWidget {
  final double scale;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onAvailability;

  const HomeStatusCard({
    super.key,
    required this.scale,
    required this.enabled,
    required this.onChanged,
    required this.onAvailability,
  });

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Container(
      height: 81 * scale,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: HomeTokens.gradientStatusBorder,
        boxShadow: [
          BoxShadow(
            color: const Color(0x38FFB020),
            blurRadius: 14 * scale,
            offset: Offset(2 * scale, 4 * scale),
          ),
        ],
      ),
      padding: EdgeInsets.all(0.8 * scale),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.2 * scale),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: enabled ? HomeTokens.surface : null,
                  gradient: enabled
                      ? HomeTokens.gradientStatusEnabled
                      : HomeTokens.gradientStatusDisabled,
                ),
              ),
            ),
            if (enabled) ...[
              Positioned(
                top: -50 * scale,
                right: -30 * scale,
                width: 150 * scale,
                height: 150 * scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFF2B705).withValues(alpha: 0.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -70 * scale,
                left: -40 * scale,
                width: 160 * scale,
                height: 160 * scale,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFE1263F).withValues(alpha: 0.35),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
            Padding(
              padding: EdgeInsets.fromLTRB(
                12.2 * scale,
                10.2 * scale,
                12.2 * scale,
                0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 20 * scale,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Referee Status',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14 * scale,
                              fontWeight: FontWeight.w600,
                              color: enabled
                                  ? HomeTokens.textMuted
                                  : HomeTokens.textPrimary,
                              height: 1.15,
                              fontFamily: 'packages/ui_kit/Quicksand',
                            ),
                          ),
                        ),
                        Text(
                          enabled ? 'On' : 'Off',
                          style: TextStyle(
                            fontSize: 14 * scale,
                            fontWeight: FontWeight.w600,
                            color: enabled
                                ? HomeTokens.textMuted
                                : const Color(0xFF283040),
                            height: 1.15,
                            fontFamily: 'packages/ui_kit/Quicksand',
                          ),
                        ),
                        SizedBox(width: 6 * scale),
                        SizedBox(width: 40 * scale, height: 20 * scale),
                      ],
                    ),
                  ),
                  SizedBox(height: 2 * scale),
                  SizedBox(
                    height: 20 * scale,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        enabled
                            ? 'Ready for your next match'
                            : 'Not taking new matches',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w700,
                          color: enabled
                              ? HomeTokens.textPrimary
                              : const Color(0xFF0E0C08),
                          height: 1.25,
                          fontFamily: 'packages/ui_kit/Quicksand',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 2 * scale),
                  SizedBox(
                    height: 15 * scale,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            enabled
                                ? 'New referee requests can reach you.'
                                : "You won't receive new referee requests.",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12 * scale,
                              fontWeight: FontWeight.w500,
                              color: enabled
                                  ? HomeTokens.textMuted
                                  : const Color(0xFF373435),
                              height: 15 / 12,
                              fontFamily: 'packages/ui_kit/Quicksand',
                            ),
                          ),
                        ),
                        SizedBox(width: 4 * scale),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            enabled
                                ? RefereeGradientText(
                                    'Availability',
                                    gradient: HomeTokens.gradientBlueText,
                                    style: TextStyle(
                                      fontSize: 12 * scale,
                                      fontWeight: FontWeight.w600,
                                      height: 15 / 12,
                                      fontFamily: 'packages/ui_kit/Quicksand',
                                    ),
                                  )
                                : Text(
                                    'Availability',
                                    style: TextStyle(
                                      fontSize: 12 * scale,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF1B2335),
                                      height: 15 / 12,
                                      fontFamily: 'packages/ui_kit/Quicksand',
                                    ),
                                  ),
                            SizedBox(width: 2 * scale),
                            if (enabled)
                              SportoSvgIcon(
                                SportoHomeRedesignIcons.arrowRight,
                                width: 12 * scale,
                                height: 8 * scale,
                              )
                            else
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 13 * scale,
                                color: const Color(0xFF1B2335),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // 44px availability target, overlaid on the 15px visual row.
            Positioned(
              right: 8 * scale,
              bottom: 0,
              width: 96 * scale,
              height: 44 * scale,
              child: Semantics(
                button: true,
                label: 'Availability settings',
                child: GestureDetector(
                  key: const ValueKey('home_availability_link'),
                  onTap: onAvailability,
                  behavior: HitTestBehavior.opaque,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            // 44px toggle target, overlaid so the card keeps its 81px height.
            Positioned(
              right: 10.2 * scale,
              top: -1.8 * scale,
              width: 44 * scale,
              height: 44 * scale,
              child: Semantics(
                toggled: enabled,
                label: 'Referee availability',
                child: GestureDetector(
                  key: const ValueKey('home_status_toggle'),
                  onTap: () => onChanged(!enabled),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Container(
                      width: 40 * scale,
                      height: 20 * scale,
                      padding: EdgeInsets.all(2 * scale),
                      decoration: BoxDecoration(
                        color: enabled
                            ? const Color(0xFF0E0C08)
                            : const Color(0xFFFFE7A3),
                        borderRadius: BorderRadius.circular(10 * scale),
                      ),
                      child: AnimatedAlign(
                        duration: disableAnimations
                            ? Duration.zero
                            : const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        alignment: enabled
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          width: 16 * scale,
                          height: 16 * scale,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient:
                                enabled ? HomeTokens.gradientOrange : null,
                            color: enabled ? null : HomeTokens.textPrimary,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0x33000000),
                                blurRadius: 2 * scale,
                                offset: Offset(-1 * scale, 0.5 * scale),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
