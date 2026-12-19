import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma stat tiles: 80x59, radius 12, padding 4/10, value 16 w700 white,
/// label 12 #A0A0A0, gap 10. Counts are derived by the caller from the
/// tournament list by status (Live = in-progress, Upcoming = published to
/// check-in, Completed, In review = pending approval).
class PartnerHomeStatsTiles extends StatelessWidget {
  final int live;
  final int upcoming;
  final int completed;
  final int inReview;
  final bool isLoading;

  const PartnerHomeStatsTiles({
    super.key,
    required this.live,
    required this.upcoming,
    required this.completed,
    required this.inReview,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    if (isLoading) {
      return Row(
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) SizedBox(width: 10 * scale),
            Expanded(child: _ShimmerTile(scale: scale)),
          ],
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            value: '$live',
            label: 'Live',
            semanticLabel: '$live live tournaments',
            dotColor: const Color(0xFFFE464B),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3B1A1E), Color(0xFF221619)],
            ),
            borderColor: const Color(0x47FE464B),
          ),
        ),
        SizedBox(width: 10 * scale),
        Expanded(
          child: _StatTile(
            value: '$upcoming',
            label: 'Upcoming',
            semanticLabel: '$upcoming upcoming tournaments',
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF362512), Color(0xFF211A10)],
            ),
            borderColor: const Color(0x38F97316),
          ),
        ),
        SizedBox(width: 10 * scale),
        Expanded(
          child: _StatTile(
            value: '$completed',
            label: 'Completed',
            semanticLabel: '$completed completed tournaments',
            fill: const Color(0x1A2BB673),
            borderColor: const Color(0x332BB673),
          ),
        ),
        SizedBox(width: 10 * scale),
        Expanded(
          child: _StatTile(
            value: '$inReview',
            label: 'In review',
            semanticLabel: '$inReview tournaments in review',
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF17303A), Color(0xFF121B20)],
            ),
            borderColor: const Color(0x3866C7F8),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final String semanticLabel;
  final Color? dotColor;
  final Gradient? gradient;
  final Color? fill;
  final Color borderColor;

  const _StatTile({
    required this.value,
    required this.label,
    required this.semanticLabel,
    required this.borderColor,
    this.dotColor,
    this.gradient,
    this.fill,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          height: 59 * scale,
          padding:
              EdgeInsets.fromLTRB(4 * scale, 10 * scale, 4 * scale, 10 * scale),
          decoration: BoxDecoration(
            color: fill,
            gradient: gradient,
            borderRadius: BorderRadius.circular(12 * scale),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (dotColor != null) ...[
                    Container(
                      width: 8 * scale,
                      height: 8 * scale,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle, color: dotColor),
                    ),
                    SizedBox(width: 5 * scale),
                  ],
                  Text(
                    value,
                    maxLines: 1,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w700,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4 * scale),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFFA0A0A0),
                  fontSize: 12 * scale,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShimmerTile extends StatelessWidget {
  final double scale;
  const _ShimmerTile({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 59 * scale,
      padding:
          EdgeInsets.fromLTRB(4 * scale, 10 * scale, 4 * scale, 10 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(12 * scale),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SportoShimmer(
              width: 28 * scale, height: 16 * scale, borderRadius: 4 * scale),
          SizedBox(height: 6 * scale),
          SportoShimmer(
              width: 52 * scale, height: 12 * scale, borderRadius: 4 * scale),
        ],
      ),
    );
  }
}
