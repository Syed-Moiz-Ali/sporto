import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'verify_tokens.dart';

/// Figma sport/code/source/status strip (screens 18/21/28/31/32/50/51/52).
class VerifySportCard extends StatelessWidget {
  final String sport;
  final String code;
  final String sourceLabel;
  final String statusLabel;

  const VerifySportCard({
    super.key,
    required this.sport,
    required this.code,
    required this.sourceLabel,
    required this.statusLabel,
  });

  bool get _partner => sourceLabel.trim().toLowerCase() == 'by partner';
  bool get _ongoing =>
      statusLabel.trim().toLowerCase() == 'ongoing' ||
      statusLabel.trim().toLowerCase() == 'live';

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final sourceGradient =
        _partner ? VerifyGradients.pinkText : VerifyGradients.blueText;
    final sourceWash = _partner
        ? const LinearGradient(
            colors: [Color(0x1AFF58DD), Color(0x1ADC65AC)],
          )
        : const LinearGradient(
            colors: [Color(0x1A7AD3FF), Color(0x1A4FBAF0)],
          );
    final statusGradient =
        _ongoing ? VerifyGradients.blueText : VerifyGradients.orangeText;
    final statusWash = _ongoing
        ? const LinearGradient(colors: [Color(0x1A7AD3FF), Color(0x1A4FBAF0)])
        : const LinearGradient(
            colors: [Color(0x1AFF9364), Color(0x1AF25F33)],
          );
    return Container(
      height: 47 * scale,
      padding: EdgeInsets.symmetric(horizontal: 14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: VerifyGradients.pinkWash,
      ),
      child: Row(
        children: [
          if (sport.trim().isNotEmpty)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 100 * scale),
              child: Text(
                sport,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verifyText(
                  size: 14 * scale,
                  weight: FontWeight.w600,
                  color: VerifyColors.green,
                  height: 18 / 14,
                ),
              ),
            ),
          if (sport.trim().isNotEmpty && code.trim().isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 6 * scale),
              child: Container(
                width: 2 * scale,
                height: 2 * scale,
                decoration: const BoxDecoration(
                  color: VerifyColors.muted,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          if (code.trim().isNotEmpty)
            Flexible(
              child: Text(
                code,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w500,
                  color: VerifyColors.faint,
                ),
              ),
            ),
          const Spacer(),
          if (sourceLabel.isNotEmpty) ...[
            Container(
              height: 23 * scale,
              padding: EdgeInsets.symmetric(horizontal: 8 * scale),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10 * scale),
                gradient: sourceWash,
              ),
              child: VerifyGradientText(
                sourceLabel,
                gradient: sourceGradient,
                maxLines: 1,
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w500,
                  height: 15 / 12,
                ),
              ),
            ),
            SizedBox(width: 8 * scale),
          ],
          if (statusLabel.isNotEmpty)
            Container(
              height: 23 * scale,
              padding: EdgeInsets.symmetric(horizontal: 6 * scale),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10 * scale),
                gradient: statusWash,
              ),
              child: VerifyGradientText(
                statusLabel,
                gradient: statusGradient,
                maxLines: 1,
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w500,
                  height: 15 / 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma 52 match ticket (350×100): tournament, venue, teams.
class VerifyMatchInfoCard extends StatelessWidget {
  final String tournament;
  final String venue;
  final String teamA;
  final String teamB;

  const VerifyMatchInfoCard({
    super.key,
    required this.tournament,
    required this.venue,
    required this.teamA,
    required this.teamB,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * scale),
        gradient: const LinearGradient(
          colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
        ),
        border: Border.all(color: const Color(0x3364C6F7), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tournament,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: verifyText(
              size: 16 * scale,
              weight: FontWeight.w600,
              color: VerifyColors.white,
              height: 20 / 16,
            ),
          ),
          SizedBox(height: 4 * scale),
          Text(
            venue,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: verifyText(
              size: 12 * scale,
              weight: FontWeight.w500,
              color: VerifyColors.muted,
              height: 15 / 12,
            ),
          ),
          SizedBox(height: 8 * scale),
          Container(height: 0.5, color: const Color(0x33FFFFFF)),
          SizedBox(height: 6 * scale),
          Row(
            children: [
              Expanded(
                child: Text(
                  teamA,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: verifyText(
                    size: 14 * scale,
                    weight: FontWeight.w600,
                    color: VerifyColors.amber,
                    height: 18 / 14,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 10 * scale),
                child: Text(
                  'Vs',
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w700,
                    color: VerifyColors.divider,
                    height: 15 / 12,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  teamB,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: verifyText(
                    size: 14 * scale,
                    weight: FontWeight.w600,
                    color: VerifyColors.amber,
                    height: 18 / 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma "Booked by" card (350×68): avatar, label, name, Call action.
class VerifyBookedByCard extends StatelessWidget {
  final String customerName;
  final VoidCallback? onCall;

  const VerifyBookedByCard({
    super.key,
    required this.customerName,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      height: 68 * scale,
      padding:
          EdgeInsets.symmetric(horizontal: 14 * scale, vertical: 12 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: VerifyGradients.pinkWash,
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.53 * scale),
            child: SportoAssetIcon(
              SportoRefereeBookingIcons.avatarReferee,
              size: 40 * scale,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Booked by',
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.faint,
                    height: 15 / 12,
                  ),
                ),
                SizedBox(height: 2 * scale),
                VerifyGradientText(
                  customerName,
                  gradient: VerifyGradients.pinkText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: verifyText(
                    size: 16 * scale,
                    weight: FontWeight.w600,
                    height: 20 / 16,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8 * scale),
          Semantics(
            container: true,
            button: onCall != null,
            label: 'Call $customerName',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onCall,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                width: 62 * scale,
                height: 44 * scale,
                child: Center(
                  child: Container(
                    width: 62 * scale,
                    height: 31 * scale,
                    decoration: BoxDecoration(
                      color: const Color(0x1AF4B41A),
                      borderRadius: BorderRadius.circular(10 * scale),
                      border: Border.all(color: const Color(0x33F4B41A)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.call_rounded,
                          size: 14 * scale,
                          color: VerifyColors.amber,
                        ),
                        SizedBox(width: 4 * scale),
                        Text(
                          'Call',
                          style: verifyText(
                            size: 12 * scale,
                            weight: FontWeight.w500,
                            height: 15 / 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradientRoundedBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double radius;
  final double width;

  const _GradientRoundedBorderPainter({
    required this.gradient,
    required this.radius,
    required this.width,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(width / 2),
      Radius.circular(radius),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = gradient.createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientRoundedBorderPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.width != width ||
      oldDelegate.gradient != gradient;
}

/// Figma Booking Location card (350×110): venue, address, distance pill.
class VerifyLocationCard extends StatelessWidget {
  final String venue;
  final String location;
  final String? distanceLabel;
  final String title;

  const VerifyLocationCard({
    super.key,
    required this.venue,
    required this.location,
    this.distanceLabel,
    this.title = 'Booking Location',
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final hasVenue = venue.trim().isNotEmpty;
    final hasLocation = location.trim().isNotEmpty;
    return CustomPaint(
      foregroundPainter: _GradientRoundedBorderPainter(
        gradient: const LinearGradient(
          colors: [
            Color(0x1AFFD572),
            Color(0x1A2BB673),
            Color(0x1AFEBD38),
          ],
        ),
        radius: 16 * scale,
        width: 0.5,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16 * scale),
        child: Container(
          color: const Color(0x4D1C2026),
          child: Container(
            decoration:
                const BoxDecoration(gradient: VerifyGradients.locationWash),
            padding: EdgeInsets.fromLTRB(
              14 * scale,
              14 * scale,
              14 * scale,
              15 * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.faint,
                    height: 15 / 12,
                  ),
                ),
                SizedBox(height: 8 * scale),
                if (hasVenue)
                  Text(
                    venue,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: verifyText(
                      size: 13 * scale,
                      weight: FontWeight.w500,
                      color: VerifyColors.white,
                      height: 16 / 13,
                    ),
                  ),
                SizedBox(height: hasVenue ? 4 * scale : 0),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: hasLocation
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                SportoSvgIcon(
                                  SportoRefereeBookingIcons.pinGreenSmall,
                                  size: 16 * scale,
                                ),
                                SizedBox(width: 4 * scale),
                                Expanded(
                                  child: Text(
                                    location,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: verifyText(
                                      size: 12 * scale,
                                      weight: FontWeight.w500,
                                      color: VerifyColors.muted,
                                      height: 15 / 12,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                    if (distanceLabel != null &&
                        distanceLabel!.trim().isNotEmpty) ...[
                      SizedBox(width: 8 * scale),
                      Container(
                        height: 31 * scale,
                        padding: EdgeInsets.symmetric(horizontal: 9 * scale),
                        decoration: BoxDecoration(
                          color: const Color(0x1AF4B41A),
                          borderRadius: BorderRadius.circular(10 * scale),
                          border: Border.all(color: const Color(0x33F4B41A)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SportoSvgIcon(
                              SportoRefereeBookingIcons.pinGreenSmall,
                              size: 15 * scale,
                            ),
                            SizedBox(width: 3 * scale),
                            Text(
                              distanceLabel!,
                              maxLines: 1,
                              style: verifyText(
                                size: 12 * scale,
                                weight: FontWeight.w500,
                                height: 15 / 12,
                              ),
                            ),
                            SizedBox(width: 6 * scale),
                            SportoSvgIcon(
                              SportoHomeRedesignIcons.navigation,
                              size: 16 * scale,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma Booking Details card (350×82): Date / Start Time / Duration.
class VerifyBookingDetailsCard extends StatelessWidget {
  final String date;
  final String startTime;
  final String duration;
  final String timeLabel;

  const VerifyBookingDetailsCard({
    super.key,
    required this.date,
    required this.startTime,
    required this.duration,
    this.timeLabel = 'Start Time',
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        10 * scale,
        14 * scale,
        11 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: VerifyGradients.goldWash,
        border: Border.all(color: const Color(0x80FFD572), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Details',
            style: verifyText(
              size: 12 * scale,
              weight: FontWeight.w500,
              color: VerifyColors.muted,
              height: 15 / 12,
            ),
          ),
          SizedBox(height: 10 * scale),
          Row(
            children: [
              _cell(context, date, 'Date'),
              _cell(context, startTime, timeLabel),
              _cell(context, duration, 'Duration'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, String value, String label) {
    final scale = context.sportoScale;
    final shown = value.trim().isEmpty ? '—' : value;
    return Expanded(
      child: Column(
        children: [
          VerifyGradientText(
            shown,
            gradient: VerifyGradients.goldText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: verifyText(
              size: 14 * scale,
              weight: FontWeight.w500,
              height: 18 / 14,
            ),
          ),
          SizedBox(height: 4 * scale),
          Text(
            label,
            style: verifyText(
              size: 11 * scale,
              weight: FontWeight.w500,
              color: VerifyColors.muted,
              height: 14 / 11,
            ),
          ),
        ],
      ),
    );
  }
}
