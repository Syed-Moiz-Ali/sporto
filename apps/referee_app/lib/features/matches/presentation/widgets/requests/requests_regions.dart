// Region widgets for the referee request flow (Figma 07/08/09/10 and
// variants 11/14/16/17/19/20/107/109). One widget per Figma region.
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../referee_request_widgets.dart';
import 'request_tokens.dart';

// ---------------------------------------------------------------------------
// Shared surfaces
// ---------------------------------------------------------------------------

class RequestHeader extends StatelessWidget {
  final double scale;
  final String title;
  final double bottomInset;
  final double titleSize;
  final VoidCallback onBack;

  const RequestHeader({
    super.key,
    required this.scale,
    required this.title,
    required this.onBack,
    this.bottomInset = 6,
    this.titleSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RequestTokens.background,
      padding: EdgeInsets.only(bottom: bottomInset * scale),
      child: SizedBox(
        height: 44 * scale,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 20 * scale,
            vertical: 4 * scale,
          ),
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Back',
                child: GestureDetector(
                  key: const ValueKey('request_back_button'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onBack,
                  child: SizedBox(
                    width: 44 * scale,
                    height: 44 * scale,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 36 * scale,
                        height: 36 * scale,
                        decoration: BoxDecoration(
                          color: const Color(0x1AFFFFFF),
                          borderRadius: BorderRadius.circular(10 * scale),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x1A000000),
                              blurRadius: 8 * scale,
                              offset: Offset(0, 2 * scale),
                            ),
                          ],
                        ),
                        child: Center(
                          child: SportoSvgIcon(
                            SportoRefereeBookingIcons.back,
                            width: 6 * scale,
                            height: 12 * scale,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 2 * scale),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: requestText(
                    scale: scale,
                    size: titleSize,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RequestWashPill extends StatelessWidget {
  final double scale;
  final String label;
  final Color colorA;
  final Color colorB;
  final double height;
  final double fontSize;
  final bool solidBackground;

  const RequestWashPill({
    super.key,
    required this.scale,
    required this.label,
    required this.colorA,
    required this.colorB,
    this.height = 19,
    this.fontSize = 12,
    this.solidBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * scale,
      padding: EdgeInsets.symmetric(
        horizontal: (height >= 23 ? 8 : 6) * scale,
        vertical: (height >= 23 ? 4 : 2) * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10 * scale),
        color: solidBackground ? colorA.withValues(alpha: 0.10) : null,
        gradient: solidBackground
            ? null
            : LinearGradient(
                colors: [
                  colorA.withValues(alpha: 0.10),
                  colorB.withValues(alpha: 0.10),
                ],
              ),
      ),
      child: Center(
        widthFactor: 1,
        child: solidBackground
            ? Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: requestText(
                  scale: scale,
                  size: fontSize,
                  color: colorA,
                ),
              )
            : RefereeGradientText(
                label,
                gradient: LinearGradient(colors: [colorA, colorB]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: requestText(scale: scale, size: fontSize),
              ),
      ),
    );
  }
}

class RequestSourcePill extends StatelessWidget {
  final double scale;
  final String label;
  final double height;

  const RequestSourcePill({
    super.key,
    required this.scale,
    required this.label,
    this.height = 23,
  });

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    final partner = label.toLowerCase().contains('partner');
    return RequestWashPill(
      scale: scale,
      label: label,
      height: height,
      colorA: partner ? RequestTokens.pink : RequestTokens.blue,
      colorB: partner ? RequestTokens.pinkDeep : RequestTokens.blueDeep,
    );
  }
}

class RequestStatusTag extends StatelessWidget {
  final double scale;
  final String label;
  final Color colorA;
  final Color colorB;
  final double height;

  const RequestStatusTag({
    super.key,
    required this.scale,
    required this.label,
    required this.colorA,
    required this.colorB,
    this.height = 19,
  });

  @override
  Widget build(BuildContext context) {
    return RequestWashPill(
      scale: scale,
      label: label,
      height: height,
      colorA: colorA,
      colorB: colorB,
    );
  }
}

class RequestDistancePill extends StatelessWidget {
  final double scale;
  final String label;
  final double height;

  const RequestDistancePill({
    super.key,
    required this.scale,
    required this.label,
    this.height = 31,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * scale,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      decoration: BoxDecoration(
        color: const Color(0x1AF4B41A),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border.all(color: const Color(0xFFF4B41A), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportoSvgIcon(
            SportoRefereeBookingIcons.pinGreenSmall,
            size: 16 * scale,
          ),
          SizedBox(width: 1 * scale),
          Text(
            label,
            maxLines: 1,
            style: requestText(scale: scale, size: 12),
          ),
          SizedBox(width: 2 * scale),
          SportoSvgIcon(
            SportoHomeRedesignIcons.navigation,
            size: 17 * scale,
          ),
        ],
      ),
    );
  }
}

class RequestHairline extends StatelessWidget {
  final double scale;

  const RequestHairline({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 0.5 * scale,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0x1AFFFFFF),
            Color(0x66FFFFFF),
            Color(0x1AFFFFFF),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _pinkWashDecoration(double scale) => BoxDecoration(
      borderRadius: BorderRadius.circular(16 * scale),
      gradient: RequestTokens.pinkWash,
    );

BoxDecoration _glassSectionDecoration(double scale) => BoxDecoration(
      borderRadius: BorderRadius.circular(16 * scale),
      color: RequestTokens.cardFill30,
      gradient: RequestTokens.requestWash,
      border: Border.all(color: const Color(0x1AFEBD38), width: 0.5),
    );

// ---------------------------------------------------------------------------
// Sport header / booked-by
// ---------------------------------------------------------------------------

class RequestSportHeader extends StatelessWidget {
  final double scale;
  final String sport;
  final String code;
  final String sourceLabel;
  final String clock;
  final String? statusLabel;
  final Color statusColorA;
  final Color statusColorB;
  final double minHeight;

  const RequestSportHeader({
    super.key,
    required this.scale,
    required this.sport,
    required this.code,
    required this.sourceLabel,
    required this.clock,
    this.statusLabel,
    this.statusColorA = RequestTokens.orange,
    this.statusColorB = RequestTokens.orangeDeep,
    this.minHeight = 49,
  });

  @override
  Widget build(BuildContext context) {
    if (sport.isEmpty &&
        code.isEmpty &&
        sourceLabel.isEmpty &&
        clock.isEmpty &&
        (statusLabel == null || statusLabel!.isEmpty)) {
      return const SizedBox.shrink();
    }
    final hasClock = clock.isNotEmpty;
    final pillHeight = (hasClock || minHeight >= 47) ? 23.0 : 19.0;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight * scale),
      padding: EdgeInsets.symmetric(
        horizontal: 14 * scale,
        vertical: 12 * scale,
      ),
      decoration: _pinkWashDecoration(scale),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                if (sport.isNotEmpty)
                  Flexible(
                    child: Text(
                      sport,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: requestText(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w600,
                        color: RequestTokens.green,
                      ),
                    ),
                  ),
                if (sport.isNotEmpty && code.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                    child: Container(
                      width: 2 * scale,
                      height: 2 * scale,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: RequestTokens.textMuted,
                      ),
                    ),
                  ),
                if (code.isNotEmpty)
                  Flexible(
                    child: Text(
                      code,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: requestText(
                        scale: scale,
                        size: 14,
                        weight: FontWeight.w500,
                        color: RequestTokens.textFaint,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (sourceLabel.isNotEmpty) ...[
            SizedBox(width: 10 * scale),
            RequestSourcePill(
              scale: scale,
              label: sourceLabel,
              height: pillHeight,
            ),
          ],
          if (statusLabel != null && statusLabel!.isNotEmpty) ...[
            SizedBox(width: 10 * scale),
            RequestStatusTag(
              scale: scale,
              label: statusLabel!,
              colorA: statusColorA,
              colorB: statusColorB,
              height: 19,
            ),
          ],
          if (hasClock) ...[
            SizedBox(width: 10 * scale),
            RefereeGradientText(
              clock,
              gradient: RequestTokens.amberGradient,
              maxLines: 1,
              style: requestText(
                scale: scale,
                size: 20,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class RequestBookedByCard extends StatelessWidget {
  final double scale;
  final String customerName;
  final String? statusText;

  const RequestBookedByCard({
    super.key,
    required this.scale,
    required this.customerName,
    this.statusText,
  });

  @override
  Widget build(BuildContext context) {
    if (customerName.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 69 * scale),
      padding: EdgeInsets.all(14 * scale),
      decoration: _pinkWashDecoration(scale),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10.5 * scale),
            child: SportoAssetIcon(
              SportoRefereeBookingIcons.avatarRefereePhoto,
              size: 40 * scale,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Booked by',
                        style: requestText(
                          scale: scale,
                          size: 12,
                          color: RequestTokens.textFaint,
                        ),
                      ),
                    ),
                    if (statusText != null && statusText!.isNotEmpty)
                      RequestWashPill(
                        scale: scale,
                        label: statusText!,
                        height: 19,
                        colorA: RequestTokens.green,
                        colorB: RequestTokens.green,
                        solidBackground: true,
                      ),
                  ],
                ),
                SizedBox(height: 2 * scale),
                RefereeGradientText(
                  customerName,
                  gradient: RequestTokens.pinkGradient,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: requestText(
                    scale: scale,
                    size: 16,
                    weight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Venue / location
// ---------------------------------------------------------------------------

class RequestVenueLocationCard extends StatelessWidget {
  final double scale;
  final String tournament;
  final String venue;
  final String location;
  final String? distanceLabel;

  const RequestVenueLocationCard({
    super.key,
    required this.scale,
    required this.tournament,
    required this.venue,
    required this.location,
    this.distanceLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (tournament.isEmpty && venue.isEmpty && location.isEmpty) {
      return const SizedBox.shrink();
    }
    final address = location.isEmpty ? venue : location;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: _glassSectionDecoration(scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tournament.isNotEmpty) ...[
            Text(
              tournament,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: requestText(
                scale: scale,
                size: 14,
                weight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 10 * scale),
            RequestHairline(scale: scale),
            SizedBox(height: 10 * scale),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: 8 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (venue.isNotEmpty) ...[
                  Text(
                    venue,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: requestText(
                      scale: scale,
                      size: 13,
                      weight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4 * scale),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1 * scale),
                      child: SportoSvgIcon(
                        SportoRefereeBookingIcons.pinGreenSmall,
                        size: 16 * scale,
                      ),
                    ),
                    SizedBox(width: 4 * scale),
                    Expanded(
                      child: Text(
                        address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: requestText(
                          scale: scale,
                          size: 12,
                          color: RequestTokens.textMuted,
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (distanceLabel != null) ...[
                      SizedBox(width: 6 * scale),
                      RequestDistancePill(
                        scale: scale,
                        label: distanceLabel!,
                        height: 31,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RequestLocationCard extends StatelessWidget {
  final double scale;
  final String title;
  final String venue;
  final String location;
  final String? distanceLabel;
  final bool terminalStyle;

  const RequestLocationCard({
    super.key,
    required this.scale,
    required this.venue,
    required this.location,
    this.title = 'Booking Location',
    this.distanceLabel,
    this.terminalStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    if (venue.isEmpty && location.isEmpty) return const SizedBox.shrink();
    final address = location.isEmpty ? venue : location;
    if (terminalStyle) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(14 * scale),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16 * scale),
          color: const Color(0x0F2BB673),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (venue.isNotEmpty)
              Text(
                venue,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: requestText(
                  scale: scale,
                  size: 12,
                  color: RequestTokens.textMuted,
                ),
              ),
            if (venue.isNotEmpty) SizedBox(height: 4 * scale),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 2 * scale),
                  child: SportoSvgIcon(
                    SportoRefereeBookingIcons.pinGreen,
                    size: 18 * scale,
                  ),
                ),
                SizedBox(width: 4 * scale),
                Expanded(
                  child: Text(
                    address,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: requestText(
                      scale: scale,
                      size: 14,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: _glassSectionDecoration(scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title.isNotEmpty) ...[
            Text(
              title,
              style: requestText(
                scale: scale,
                size: 12,
                color: RequestTokens.textFaint,
              ),
            ),
            SizedBox(height: 8 * scale),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4 * scale),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (venue.isNotEmpty) ...[
                  Text(
                    venue,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: requestText(
                      scale: scale,
                      size: 13,
                      weight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4 * scale),
                ],
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1 * scale),
                      child: SportoSvgIcon(
                        SportoRefereeBookingIcons.pinGreenSmall,
                        size: 16 * scale,
                      ),
                    ),
                    SizedBox(width: 4 * scale),
                    Expanded(
                      child: Text(
                        address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: requestText(
                          scale: scale,
                          size: 12,
                          color: RequestTokens.textMuted,
                          height: 1.25,
                        ),
                      ),
                    ),
                    if (distanceLabel != null) ...[
                      SizedBox(width: 6 * scale),
                      RequestDistancePill(
                        scale: scale,
                        label: distanceLabel!,
                        height: 31,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Booking details / status / responsibilities
// ---------------------------------------------------------------------------

class RequestBookingDetailsCard extends StatelessWidget {
  final double scale;
  final String date;
  final String startTime;
  final String duration;

  const RequestBookingDetailsCard({
    super.key,
    required this.scale,
    required this.date,
    required this.startTime,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[];
    if (date.isNotEmpty) cells.add(_cell(date, 'Date'));
    if (startTime.isNotEmpty) cells.add(_cell(startTime, 'Start Time'));
    if (duration.isNotEmpty) cells.add(_cell(duration, 'Duration'));
    if (cells.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 14 * scale,
        vertical: 10 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: RequestTokens.goldWash,
        border: Border.all(color: const Color(0x80FEBD38), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Details',
            style: requestText(
              scale: scale,
              size: 12,
              color: RequestTokens.textMuted,
            ),
          ),
          SizedBox(height: 10 * scale),
          Row(
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0) SizedBox(width: 6 * scale),
                Expanded(child: cells[i]),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RefereeGradientText(
          value,
          gradient: RequestTokens.goldGradient,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: requestText(scale: scale, size: 14),
        ),
        SizedBox(height: 4 * scale),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: requestText(
            scale: scale,
            size: 11,
            color: RequestTokens.textMuted,
          ),
        ),
      ],
    );
  }
}

class RequestStatusEarningsCard extends StatelessWidget {
  final double scale;
  final String status;
  final String? earnings;

  const RequestStatusEarningsCard({
    super.key,
    required this.scale,
    required this.status,
    this.earnings,
  });

  @override
  Widget build(BuildContext context) {
    if (status.isEmpty && earnings == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: RequestTokens.cardFill40,
      ),
      child: Column(
        children: [
          if (status.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Booking Status',
                    style: requestText(
                      scale: scale,
                      size: 12,
                      color: RequestTokens.textMuted,
                    ),
                  ),
                ),
                Flexible(
                  child: Text(
                    status,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: requestText(
                      scale: scale,
                      size: 12,
                      color: RequestTokens.green,
                    ),
                  ),
                ),
              ],
            ),
          if (status.isNotEmpty && earnings != null) ...[
            SizedBox(height: 9 * scale),
            RequestHairline(scale: scale),
            SizedBox(height: 9 * scale),
          ],
          if (earnings != null)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Expected Earnings',
                    style: requestText(
                      scale: scale,
                      size: 14,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
                Text(
                  earnings!,
                  style: requestText(
                    scale: scale,
                    size: 14,
                    weight: FontWeight.w600,
                    color: RequestTokens.orangeDeep,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class RequestResponsibilitiesCard extends StatelessWidget {
  final double scale;

  const RequestResponsibilitiesCard({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: RequestTokens.cardFill40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Referee Responsibilities',
            style: requestText(
              scale: scale,
              size: 12,
              color: RequestTokens.textMuted,
            ),
          ),
          SizedBox(height: 6 * scale),
          Text(
            'Conduct the booked referee service at the venue. Start and finish '
            'the session with OTPs provided by the user.',
            style: requestText(
              scale: scale,
              size: 13,
              weight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestPaymentNoteCard extends StatelessWidget {
  final double scale;

  const RequestPaymentNoteCard({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: RequestTokens.cardFill40,
      ),
      child: Text(
        'Payment is released to your SPOTO Wallet within 24 hours of partner '
        'confirmation. Cancellations inside 4 hours of match time may affect '
        'your referee rating.',
        textAlign: TextAlign.center,
        style: requestText(
          scale: scale,
          size: 11,
          color: RequestTokens.textMuted,
          height: 1.28,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

enum RequestPrimaryButtonStyle { amber, orangeGradient }

class RequestActionButton extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback? onTap;
  final RequestPrimaryButtonStyle style;
  final bool secondary;
  final Key? buttonKey;
  final String? semanticsLabel;

  const RequestActionButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onTap,
    this.style = RequestPrimaryButtonStyle.amber,
    this.secondary = false,
    this.buttonKey,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16 * scale);
    final gradient = style == RequestPrimaryButtonStyle.orangeGradient
        ? RequestTokens.amberGradient
        : null;
    final backgroundColor =
        secondary ? const Color(0x1AFFFFFF) : RequestTokens.amber;
    final textColor = secondary
        ? RequestTokens.textMuted
        : style == RequestPrimaryButtonStyle.orangeGradient
            ? RequestTokens.textPrimary
            : RequestTokens.inkDark;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticsLabel ?? label,
      child: SizedBox(
        width: double.infinity,
        height: 48 * scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: gradient,
            color: gradient == null ? backgroundColor : null,
            border: secondary
                ? null
                : Border.all(
                    color: style == RequestPrimaryButtonStyle.amber
                        ? const Color(0x33FFFFFF)
                        : Colors.transparent,
                    width: 1,
                  ),
            boxShadow: style == RequestPrimaryButtonStyle.orangeGradient
                ? [
                    BoxShadow(
                      color: const Color(0x59ED7B00),
                      blurRadius: 30 * scale,
                      offset: Offset(2 * scale, 10 * scale),
                    ),
                    BoxShadow(
                      color: const Color(0x1A000000),
                      blurRadius: 8 * scale,
                      offset: Offset(0, 2 * scale),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              key: buttonKey,
              borderRadius: radius,
              onTap: onTap,
              child: Center(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: requestText(
                    scale: scale,
                    size: 16,
                    weight: secondary ? FontWeight.w500 : FontWeight.w700,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RequestActionButtons extends StatelessWidget {
  final double scale;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final RequestPrimaryButtonStyle primaryStyle;
  final Key? primaryKey;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? secondaryKey;
  final bool busy;

  const RequestActionButtons({
    super.key,
    required this.scale,
    this.primaryLabel,
    this.onPrimary,
    this.primaryStyle = RequestPrimaryButtonStyle.amber,
    this.primaryKey,
    this.secondaryLabel = 'Decline',
    this.onSecondary,
    this.secondaryKey,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    if (primaryLabel == null && secondaryLabel == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10 * scale),
      child: Column(
        children: [
          if (primaryLabel != null)
            RequestActionButton(
              scale: scale,
              label: busy ? 'Please wait…' : primaryLabel!,
              onTap: busy ? null : onPrimary,
              style: primaryStyle,
              buttonKey: primaryKey,
            ),
          if (primaryLabel != null && secondaryLabel != null)
            SizedBox(height: 12 * scale),
          if (secondaryLabel != null)
            RequestActionButton(
              scale: scale,
              label: secondaryLabel!,
              onTap: busy ? null : onSecondary,
              secondary: true,
              buttonKey: secondaryKey,
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Accept / confirmed summary cards
// ---------------------------------------------------------------------------

class RequestSummaryCard extends StatelessWidget {
  final double scale;
  final String tournament;
  final String venue;
  final String date;
  final String timeRange;
  final String? fee;

  const RequestSummaryCard({
    super.key,
    required this.scale,
    required this.tournament,
    required this.venue,
    required this.date,
    required this.timeRange,
    this.fee,
  });

  @override
  Widget build(BuildContext context) {
    final hasSchedule = date.isNotEmpty || timeRange.isNotEmpty;
    if (tournament.isEmpty && venue.isEmpty && !hasSchedule && fee == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: const Color(0x0F2BB673),
        border: Border.all(color: const Color(0x332BB673), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tournament.isNotEmpty)
            Text(
              tournament,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: requestText(
                scale: scale,
                size: 14,
                weight: FontWeight.w600,
              ),
            ),
          if (tournament.isNotEmpty && venue.isNotEmpty)
            SizedBox(height: 2 * scale),
          if (venue.isNotEmpty)
            Text(
              venue,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: requestText(
                scale: scale,
                size: 12,
                color: RequestTokens.textMuted,
              ),
            ),
          if ((tournament.isNotEmpty || venue.isNotEmpty) && hasSchedule)
            SizedBox(height: 2 * scale),
          if (hasSchedule) _scheduleRow(),
          if (fee != null) ...[
            SizedBox(height: 6 * scale),
            RefereeGradientText(
              fee!,
              gradient: RequestTokens.orangeGradient,
              maxLines: 1,
              style: requestText(
                scale: scale,
                size: 16,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _scheduleRow() {
    return Row(
      children: [
        if (date.isNotEmpty)
          Flexible(
            child: RefereeGradientText(
              date,
              gradient: RequestTokens.goldGradient,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: requestText(scale: scale, size: 12),
            ),
          ),
        if (date.isNotEmpty && timeRange.isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 6 * scale),
            child: Container(
              width: 2 * scale,
              height: 2 * scale,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: RequestTokens.goldDeep,
              ),
            ),
          ),
        if (timeRange.isNotEmpty)
          Flexible(
            child: RefereeGradientText(
              timeRange,
              gradient: RequestTokens.goldGradient,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: requestText(scale: scale, size: 12),
            ),
          ),
      ],
    );
  }
}

class RequestLocationSummaryCard extends StatelessWidget {
  final double scale;
  final String venue;
  final String location;

  const RequestLocationSummaryCard({
    super.key,
    required this.scale,
    required this.venue,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    if (venue.isEmpty && location.isEmpty) return const SizedBox.shrink();
    final address = location.isEmpty ? venue : location;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: const Color(0x0F2BB673),
        border: Border.all(color: const Color(0x332BB673), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (venue.isNotEmpty)
            Text(
              venue,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: requestText(
                scale: scale,
                size: 12,
                color: RequestTokens.textMuted,
              ),
            ),
          if (venue.isNotEmpty) SizedBox(height: 4 * scale),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 2 * scale),
                child: SportoSvgIcon(
                  SportoRefereeBookingIcons.pinGreen,
                  size: 18 * scale,
                ),
              ),
              SizedBox(width: 4 * scale),
              Expanded(
                child: Text(
                  address,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: requestText(
                    scale: scale,
                    size: 14,
                    weight: FontWeight.w500,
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

// ---------------------------------------------------------------------------
// Extension cards
// ---------------------------------------------------------------------------

class RequestExtensionDurationCard extends StatelessWidget {
  final double scale;
  final bool accepted;
  final String? durationValue;
  final String? currentSession;
  final String? totalSession;

  const RequestExtensionDurationCard({
    super.key,
    required this.scale,
    required this.durationValue,
    this.accepted = false,
    this.currentSession,
    this.totalSession,
  });

  @override
  Widget build(BuildContext context) {
    if (durationValue == null &&
        currentSession == null &&
        totalSession == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        20 * scale,
        14 * scale,
        20 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * scale),
        color: const Color(0x0D2BB673),
        border: Border.all(color: const Color(0x802BB673), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1F2BB673),
            blurRadius: 6 * scale,
            offset: Offset(1 * scale, 4 * scale),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            accepted
                ? 'Extended Session Duration'
                : 'Requested Extend Session Duration',
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 14,
              color: RequestTokens.textMuted,
            ),
          ),
          SizedBox(height: 6 * scale),
          if (durationValue != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  durationValue!,
                  style: requestText(
                    scale: scale,
                    size: 36,
                    weight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 4 * scale),
                Text(
                  'mins',
                  style: requestText(scale: scale, size: 14),
                ),
              ],
            ),
          if (!accepted) ...[
            SizedBox(height: 2 * scale),
            RefereeGradientText(
              'Remaining',
              gradient: RequestTokens.blueGradient,
              textAlign: TextAlign.center,
              style: requestText(scale: scale, size: 16),
            ),
          ],
          if (currentSession != null || totalSession != null) ...[
            SizedBox(height: 12 * scale),
            RequestHairline(scale: scale),
            SizedBox(height: 8 * scale),
            if (currentSession != null)
              _durationRow(
                'Current Session Duration',
                currentSession!,
                RequestTokens.textFaint,
              ),
            if (currentSession != null && totalSession != null)
              SizedBox(height: 2 * scale),
            if (totalSession != null)
              _durationRow(
                'Total Session Duration',
                totalSession!,
                RequestTokens.textMuted,
              ),
          ],
        ],
      ),
    );
  }

  Widget _durationRow(String label, String value, Color color) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: requestText(scale: scale, size: 14, color: color),
          ),
        ),
        SizedBox(width: 2 * scale),
        Text(
          value,
          maxLines: 1,
          style: requestText(scale: scale, size: 14, color: color),
        ),
      ],
    );
  }
}

class RequestExtensionAcceptedCard extends StatelessWidget {
  final double scale;
  final String message;

  const RequestExtensionAcceptedCard({
    super.key,
    required this.scale,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        14 * scale,
        14 * scale,
        10 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * scale),
        gradient: const LinearGradient(
          colors: [Color(0x0F7AD3FF), Color(0x004FBAF0)],
        ),
        border: Border.all(color: const Color(0x334FBAF0), width: 1),
      ),
      child: Column(
        children: [
          RefereeGradientText(
            'Extension Accepted!',
            gradient: RequestTokens.greenGradient,
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 18,
              weight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8 * scale),
          Text(
            message,
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 12,
              color: RequestTokens.textMuted,
              height: 1.25,
            ),
          ),
          SizedBox(height: 8 * scale),
          RequestWashPill(
            scale: scale,
            label: 'Extension Confirmed',
            height: 23,
            colorA: RequestTokens.greenBrightA,
            colorB: RequestTokens.greenBrightB,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Booking Confirmed (Figma 10) regions
// ---------------------------------------------------------------------------

class RequestConfirmedHeroCard extends StatelessWidget {
  final double scale;

  const RequestConfirmedHeroCard({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 205 * scale),
      padding: EdgeInsets.symmetric(
        horizontal: 20 * scale,
        vertical: 24 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30 * scale),
        color: const Color(0x052BB673),
        border: Border.all(color: const Color(0x332BB673), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 76 * scale,
            height: 76 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFBFF0A8),
                  Color(0xFF84DC6F),
                  Color(0xFF16B704),
                  Color(0xFF13B601),
                ],
                stops: [0.14, 0.28, 0.53, 1.0],
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x332BB673),
                  blurRadius: 30 * scale,
                  offset: Offset(0, 2 * scale),
                ),
              ],
            ),
            child: Center(
              child: SportoSvgIcon(
                SportoRefereeBookingIcons.checkHero,
                width: 34 * scale,
                height: 28 * scale,
              ),
            ),
          ),
          SizedBox(height: 20 * scale),
          Text(
            'BOOKING CONFIRMED',
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 18,
              weight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8 * scale),
          Text(
            'Booking confirmed. It is now in your Upcoming bookings.',
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 12,
              color: RequestTokens.textMuted,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestConfirmedInfoCard extends StatelessWidget {
  final double scale;
  final String tournament;
  final String venue;
  final String location;
  final String? distanceLabel;
  final String date;
  final String timeRange;
  final String duration;

  const RequestConfirmedInfoCard({
    super.key,
    required this.scale,
    required this.tournament,
    required this.venue,
    required this.location,
    required this.date,
    required this.timeRange,
    required this.duration,
    this.distanceLabel,
  });

  @override
  Widget build(BuildContext context) {
    final address = location.isEmpty ? venue : location;
    final hasDateStrip =
        date.isNotEmpty || timeRange.isNotEmpty || duration.isNotEmpty;
    final hasAny = tournament.isNotEmpty ||
        venue.isNotEmpty ||
        location.isNotEmpty ||
        hasDateStrip;
    if (!hasAny) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 14 * scale,
        vertical: 12 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: const Color(0x0F2BB673),
        border: Border.all(color: const Color(0x332BB673), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tournament.isNotEmpty) ...[
            _labelValue('Tournament', tournament),
            SizedBox(height: 7 * scale),
          ],
          if (venue.isNotEmpty) ...[
            _labelValue('Venue', venue),
            SizedBox(height: 7 * scale),
          ],
          if (address.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Location'),
                      SizedBox(height: 2 * scale),
                      Text(
                        address,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: requestText(
                          scale: scale,
                          size: 12,
                          weight: FontWeight.w500,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                if (distanceLabel != null) ...[
                  SizedBox(width: 10 * scale),
                  RequestDistancePill(
                    scale: scale,
                    label: distanceLabel!,
                    height: 27,
                  ),
                ],
              ],
            ),
            if (hasDateStrip) SizedBox(height: 7 * scale),
          ],
          if (hasDateStrip)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 12 * scale,
                vertical: 8 * scale,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14 * scale),
                gradient: const LinearGradient(
                  colors: [Color(0x1A7AD3FF), Color(0x1A4FBAF0)],
                ),
                border: Border.all(color: const Color(0x334FBAF0), width: 0.5),
              ),
              child: Row(
                children: _dateCells(),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _dateCells() {
    final cells = <Widget>[];
    if (date.isNotEmpty) {
      cells.add(_stripCell('Date', date, TextAlign.left, flex: 73));
    }
    if (timeRange.isNotEmpty) {
      if (cells.isNotEmpty) cells.add(_divider());
      cells.add(_stripCell('Time', timeRange, TextAlign.left, flex: 101));
    }
    if (duration.isNotEmpty) {
      if (cells.isNotEmpty) cells.add(_divider());
      cells.add(_stripCell('Duration', duration, TextAlign.right, flex: 73));
    }
    return cells;
  }

  Widget _divider() {
    return Container(
      width: 0.5 * scale,
      height: 29 * scale,
      margin: EdgeInsets.symmetric(horizontal: 4 * scale),
      color: const Color(0x33FFFFFF),
    );
  }

  Widget _stripCell(
    String label,
    String value,
    TextAlign align, {
    required int flex,
  }) {
    return Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: align == TextAlign.right
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            textAlign: align,
            style: requestText(
              scale: scale,
              size: 10,
              color: RequestTokens.textFaint,
            ),
          ),
          SizedBox(height: 1 * scale),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: align,
            style: requestText(scale: scale, size: 12),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: requestText(
        scale: scale,
        size: 12,
        weight: FontWeight.w400,
        color: RequestTokens.textMuted,
      ),
    );
  }

  Widget _labelValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _label(label),
        SizedBox(height: 2 * scale),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: requestText(
            scale: scale,
            size: 12,
            weight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class RequestFeeCard extends StatelessWidget {
  final double scale;
  final String fee;

  const RequestFeeCard({
    super.key,
    required this.scale,
    required this.fee,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 41 * scale),
      padding: EdgeInsets.symmetric(
        horizontal: 12 * scale,
        vertical: 10 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14 * scale),
        gradient: RequestTokens.orangeWash,
        border: Border.all(color: const Color(0x33F25F33), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Fee',
              style: requestText(
                scale: scale,
                size: 14,
                weight: FontWeight.w500,
              ),
            ),
          ),
          RefereeGradientText(
            fee,
            gradient: RequestTokens.orangeGradient,
            maxLines: 1,
            style: requestText(
              scale: scale,
              size: 16,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestOutlinedGradientButton extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback onTap;
  final Key? buttonKey;

  const RequestOutlinedGradientButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onTap,
    this.buttonKey,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 270 * scale,
          height: 48 * scale,
          padding: EdgeInsets.all(1 * scale),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16 * scale),
            gradient: RequestTokens.amberGradient,
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: RequestTokens.background,
              borderRadius: BorderRadius.circular(15 * scale),
            ),
            child: RefereeGradientText(
              label,
              gradient: RequestTokens.amberGradient,
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 16,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Terminal (expired / declined) cards
// ---------------------------------------------------------------------------

class RequestTerminalHeroCard extends StatelessWidget {
  final double scale;
  final String title;

  const RequestTerminalHeroCard({
    super.key,
    required this.scale,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: LinearGradient(
          colors: [
            RequestTokens.redLight.withValues(alpha: 0.04),
            RequestTokens.red.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 60 * scale,
            height: 60 * scale,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10 * scale),
              gradient: LinearGradient(
                colors: [
                  RequestTokens.redLight.withValues(alpha: 0.12),
                  RequestTokens.red.withValues(alpha: 0.12),
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.close_rounded,
                size: 28 * scale,
                color: RequestTokens.red,
              ),
            ),
          ),
          SizedBox(height: 10 * scale),
          RefereeGradientText(
            title,
            gradient: RequestTokens.redGradient,
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 18,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestTerminalMessageCard extends StatelessWidget {
  final double scale;
  final String label;
  final String message;

  const RequestTerminalMessageCard({
    super.key,
    required this.scale,
    required this.label,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        gradient: LinearGradient(
          colors: [
            RequestTokens.redLight.withValues(alpha: 0.10),
            RequestTokens.red.withValues(alpha: 0.10),
          ],
        ),
        border: Border.all(color: const Color(0x80FE6C6C), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0x1AFE5A5D),
            blurRadius: 4 * scale,
            offset: Offset(0, 2 * scale),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          RefereeGradientText(
            label,
            gradient: RequestTokens.redGradient,
            style: requestText(scale: scale, size: 12),
          ),
          SizedBox(height: 6 * scale),
          Text(
            message,
            style: requestText(
              scale: scale,
              size: 14,
              weight: FontWeight.w500,
              height: 1.28,
            ),
          ),
        ],
      ),
    );
  }
}

class RequestTerminalNoteCard extends StatelessWidget {
  final double scale;
  final String message;

  const RequestTerminalNoteCard({
    super.key,
    required this.scale,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14 * scale),
        gradient: LinearGradient(
          colors: [
            RequestTokens.redLight.withValues(alpha: 0.04),
            RequestTokens.red.withValues(alpha: 0.04),
          ],
        ),
      ),
      child: Text(
        message,
        style: requestText(
          scale: scale,
          size: 13,
          weight: FontWeight.w400,
          color: RequestTokens.redLight,
          height: 1.25,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable "Booking Details" summary (terminal states)
// ---------------------------------------------------------------------------

class RequestTerminalSummaryCard extends StatelessWidget {
  final double scale;
  final String tournament;
  final String venue;
  final String date;
  final String timeRange;
  final String? fee;

  const RequestTerminalSummaryCard({
    super.key,
    required this.scale,
    required this.tournament,
    required this.venue,
    required this.date,
    required this.timeRange,
    this.fee,
  });

  @override
  Widget build(BuildContext context) {
    final hasSchedule = date.isNotEmpty || timeRange.isNotEmpty;
    if (tournament.isEmpty && venue.isEmpty && !hasSchedule && fee == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16 * scale),
        color: const Color(0x0F2BB673),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tournament.isNotEmpty)
            Text(
              tournament,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: requestText(
                scale: scale,
                size: 14,
                weight: FontWeight.w600,
              ),
            ),
          if (tournament.isNotEmpty && venue.isNotEmpty)
            SizedBox(height: 2 * scale),
          if (venue.isNotEmpty)
            Text(
              venue,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: requestText(
                scale: scale,
                size: 12,
                color: RequestTokens.textMuted,
              ),
            ),
          if ((tournament.isNotEmpty || venue.isNotEmpty) && hasSchedule)
            SizedBox(height: 2 * scale),
          if (hasSchedule)
            Row(
              children: [
                if (date.isNotEmpty)
                  Flexible(
                    child: RefereeGradientText(
                      date,
                      gradient: RequestTokens.goldGradient,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: requestText(scale: scale, size: 12),
                    ),
                  ),
                if (date.isNotEmpty && timeRange.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                    child: Container(
                      width: 2 * scale,
                      height: 2 * scale,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: RequestTokens.goldDeep,
                      ),
                    ),
                  ),
                if (timeRange.isNotEmpty)
                  Flexible(
                    child: RefereeGradientText(
                      timeRange,
                      gradient: RequestTokens.goldGradient,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: requestText(scale: scale, size: 12),
                    ),
                  ),
              ],
            ),
          if (fee != null) ...[
            SizedBox(height: 4 * scale),
            RefereeGradientText(
              fee!,
              gradient: RequestTokens.orangeGradient,
              maxLines: 1,
              style: requestText(
                scale: scale,
                size: 16,
                weight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
