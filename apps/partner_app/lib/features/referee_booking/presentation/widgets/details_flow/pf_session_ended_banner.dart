import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// `#FE6C6C -> #FE464B` @4% fill.
const _redFill4 = LinearGradient(
  colors: [Color(0x0AFE6C6C), Color(0x0AFE464B)],
);

/// `#FE6C6C -> #FE464B` @50% hairline.
const _redBorder50 = LinearGradient(
  colors: [Color(0x80FE6C6C), Color(0x80FE464B)],
);

/// Figma 56 completed-session banner (350x125, pad 20, r20, red-gradient
/// @4% fill + hairline @50%): green "This Session has been Ended" title, a
/// white-gradient divider, then Started At -> End At. Each side is omitted
/// when its real API time is absent; the banner hides itself when both are.
class PFSessionEndedBanner extends StatelessWidget {
  final String? startedAtLabel;
  final String? endedAtLabel;

  const PFSessionEndedBanner({
    super.key,
    this.startedAtLabel,
    this.endedAtLabel,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final hasStart = startedAtLabel != null && startedAtLabel!.isNotEmpty;
    final hasEnd = endedAtLabel != null && endedAtLabel!.isNotEmpty;
    if (!hasStart && !hasEnd) return const SizedBox.shrink();

    return SportoGlassSurface(
      radius: layout.radius20,
      gradient: _redFill4,
      borderGradient: _redBorder50,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This Session has been Ended',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size16,
              weight: SportoTextStyles.bold,
              color: tokens.accentGreen,
              letterSpacing: 0,
            ),
          ),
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: hasStart
                    ? _side(
                        context,
                        label: 'Started At',
                        value: startedAtLabel!,
                        valueColor: Colors.white,
                        alignEnd: false,
                      )
                    : const SizedBox.shrink(),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                  color: Color(0xFF666666),
                ),
              ),
              Expanded(
                child: hasEnd
                    ? _side(
                        context,
                        label: 'End At',
                        value: endedAtLabel!,
                        valueColor: tokens.accentGreen,
                        alignEnd: true,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _side(
    BuildContext context, {
    required String label,
    required String value,
    required Color valueColor,
    required bool alignEnd,
  }) {
    final tokens = context.sporto;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: tokens.textTertiary,
            letterSpacing: 0,
          ),
        ),
        Text(
          value,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.semiBold,
            color: valueColor,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
