import 'package:flutter/material.dart';

import '../referee_request_widgets.dart';
import 'home_tokens.dart';

/// Figma 01 empty assigned-matches card (350x314, radius 30).
class HomeEmptyAssignedCard extends StatelessWidget {
  final double scale;

  const HomeEmptyAssignedCard({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 314 * scale,
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        30 * scale,
        20 * scale,
        20 * scale,
      ),
      decoration: BoxDecoration(
        color: HomeTokens.surface,
        borderRadius: BorderRadius.circular(30 * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 140 * scale,
            height: 120 * scale,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10 * scale),
              gradient: const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0x1AFF9364), Color(0x1AF25F33)],
              ),
            ),
          ),
          SizedBox(height: 20 * scale),
          SizedBox(
            height: 20 * scale,
            child: Center(
              child: Text(
                'No Assigned Matches',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18 * scale,
                  fontWeight: FontWeight.w700,
                  color: HomeTokens.textPrimary,
                  height: 1.0,
                  fontFamily: 'packages/ui_kit/Quicksand',
                ),
              ),
            ),
          ),
          SizedBox(height: 10 * scale),
          SizedBox(
            height: 18 * scale,
            child: Center(
              child: RefereeGradientText(
                'Enjoy your day!',
                gradient: HomeTokens.gradientGreenText,
                style: TextStyle(
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                  fontFamily: 'packages/ui_kit/Quicksand',
                ),
              ),
            ),
          ),
          SizedBox(height: 20 * scale),
          Container(height: 0.8 * scale, color: const Color(0xFF283040)),
          SizedBox(height: 20 * scale),
          Expanded(
            child: Center(
              child: Text(
                "We'll notify you when new matches are assigned.",
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w500,
                  color: HomeTokens.textMuted,
                  height: 1.3,
                  fontFamily: 'packages/ui_kit/Quicksand',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
