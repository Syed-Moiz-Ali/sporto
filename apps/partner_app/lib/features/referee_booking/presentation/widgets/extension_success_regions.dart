import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 52 — extension success regions.
///
/// Every value is derived from the real extension child booking (and its
/// parent) in bloc state; see [ExtensionSuccessScreen]. Nothing here is
/// hardcoded sample copy: unknown values render as `—` or are omitted.
class ExtensionSuccessData {
  final String? refereeName;
  final String? stayUntilLabel;
  final String? originalEndLabel;
  final String? newEndLabel;
  final String? remainingLabel;
  final String extensionHoursLabel;
  final String totalBookedLabel;
  final String amountPaidLabel;
  final String paidViaLabel;
  final String? extensionId;
  final String? bookingRef;
  final String sport;

  const ExtensionSuccessData({
    required this.refereeName,
    required this.stayUntilLabel,
    required this.originalEndLabel,
    required this.newEndLabel,
    required this.remainingLabel,
    required this.extensionHoursLabel,
    required this.totalBookedLabel,
    required this.amountPaidLabel,
    required this.paidViaLabel,
    required this.extensionId,
    required this.bookingRef,
    required this.sport,
  });
}

/// White-gradient divider (`Line 8` @50%).
const _dividerGradient = LinearGradient(
  colors: [Color(0x0DFFFFFF), Color(0x80FFFFFF), Color(0x0DFFFFFF)],
  stops: [0, 0.5, 1],
);

/// Green accepted hero (Figma 13 `DocCard` 350x300, pad 20/30, gap 30,
/// r30, SOLID `#1C2026`, green hairline): 120px `#E5F4D9` @12% disc,
/// 76px green-gradient check, 24/700 white title, 14/500 mixed subtitle.
class ExtensionAcceptedHero extends StatelessWidget {
  final ExtensionSuccessData data;

  const ExtensionAcceptedHero({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius30,
      color: tokens.cardElevated,
      borderGradient: SportoGlassBorders.green,
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 30),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0x1FE5F4D9),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Center(
              child: Container(
                width: 76,
                height: 76,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFBFF0A8),
                      Color(0xFF84DC6F),
                      Color(0xFF16B704),
                      Color(0xFF13B601),
                    ],
                    stops: [0.144, 0.279, 0.529, 1],
                  ),
                ),
                child: const Center(
                  child: SportoSvgIcon(
                    SportoRefereeBookingIcons.checkHero,
                    width: 34,
                    height: 25,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: layout.space30),
          Text(
            'YOUR BOOKING HAS BEEN ACCEPTED',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size24,
              weight: SportoTextStyles.bold,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: data.refereeName ?? '',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
                TextSpan(
                  text: ' will stay until ',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                    letterSpacing: 0,
                  ),
                ),
                TextSpan(
                  text: '${data.stayUntilLabel ?? '\u2014'}.',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: tokens.accentGreen,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// "Session Extended!" card (Figma 13 `Frame 1261154865` 350x120,
/// pad 14/14/14/10, gap 10, r20, blue-gradient @6% fill + hairline @20%):
/// title 18/700 green-gradient; subtitle 12/500 muted; white-gradient
/// divider; end-time columns (labels 11/500 `#666666`, values 14/500
/// white / green) with the 18x8 muted arrow.
class ExtensionSessionCard extends StatelessWidget {
  final ExtensionSuccessData data;

  const ExtensionSessionCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius20,
      gradient: LinearGradient(
        colors: [
          tokens.gradientBlue.colors[0].withValues(alpha: 0.06),
          tokens.gradientBlue.colors[1].withValues(alpha: 0),
        ],
      ),
      borderGradient: LinearGradient(
        colors: [
          tokens.gradientBlue.colors[0].withValues(alpha: 0.2),
          tokens.gradientBlue.colors[1].withValues(alpha: 0),
        ],
      ),
      borderWidth: 0.5,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportoGradientText(
            'Session Extended!',
            gradient: const LinearGradient(
              colors: [Color(0xFF99FFA3), Color(0xFF68EE76)],
            ),
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size18,
              weight: SportoTextStyles.bold,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your match session has been successfully extended.',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 1,
            decoration: const BoxDecoration(gradient: _dividerGradient),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _endCol(
                  context,
                  'Original End Time',
                  data.originalEndLabel ?? '\u2014',
                  Colors.white,
                ),
              ),
              const SportoSvgIcon(
                SportoRefereeBookingIcons.arrowMuted,
                width: 18,
                height: 8,
              ),
              Expanded(
                child: _endCol(
                  context,
                  'New End Time',
                  data.newEndLabel ?? '\u2014',
                  tokens.accentGreen,
                  right: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _endCol(BuildContext context, String label, String value, Color color,
      {bool right = false}) {
    final tokens = context.sporto;
    return Column(
      crossAxisAlignment:
          right ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          textAlign: right ? TextAlign.right : TextAlign.left,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size11,
            weight: SportoTextStyles.medium,
            color: tokens.textTertiary,
            letterSpacing: 0,
          ),
        ),
        Text(
          value,
          textAlign: right ? TextAlign.right : TextAlign.left,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.medium,
            color: color,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

/// Remaining timer card (Figma 13 `SIGNATURE` 350x108, pad 14/20, gap 2,
/// r20, `#2BB673` @5% fill + hairline @50%): `01:00` 36/700 white +
/// ` hr` 12/500 white, `Remaining` 16/500 blue-gradient.
class ExtensionRemainingCard extends StatelessWidget {
  final ExtensionSuccessData data;

  const ExtensionRemainingCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius20,
      color: tokens.accentGreen.withValues(alpha: 0.05),
      borderGradient: const LinearGradient(
        colors: [Color(0x802BB673), Color(0x802BB673)],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: data.remainingLabel ?? '\u2014',
                    style: SportoTextStyles.text(
                      size: 36,
                      weight: SportoTextStyles.bold,
                      color: Colors.white,
                      letterSpacing: 0,
                    ),
                  ),
                  TextSpan(
                    text: ' hr',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size12,
                      weight: SportoTextStyles.medium,
                      color: Colors.white,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            SportoGradientText(
              'Remaining',
              gradient: tokens.gradientBlue,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.medium,
                color: Colors.white,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scheduled details region (Figma 13): booking strip (`DocCard` 350x56,
/// pad 12, gap 4, r16, SOLID `#17191E`, green hairline) + details card
/// (`DocCard` 350x177, pad 12, gap 14, r16, SOLID `#12161C`).
class ExtensionScheduledDetails extends StatelessWidget {
  final ExtensionSuccessData data;

  const ExtensionScheduledDetails({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SportoGlassSurface(
          radius: layout.radius16,
          color: tokens.card,
          borderGradient: SportoGlassBorders.green,
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      data.bookingRef ?? '\u2014',
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size10,
                        weight: SportoTextStyles.medium,
                        color: tokens.muted,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.accentGreen,
                    ),
                  ),
                  SizedBox(width: layout.space4),
                  Text(
                    'Booking Confirmed',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size10,
                      weight: SportoTextStyles.medium,
                      color: tokens.accentGreen,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  data.sport,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.semiBold,
                    color: tokens.accentGreen,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: layout.space16),
        SportoGlassSurface(
          radius: layout.radius16,
          color: tokens.section,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Scheduled Details',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 14),
              _row(context, 'Extension', data.extensionHoursLabel),
              const SizedBox(height: 6),
              _row(context, 'New End Time', data.stayUntilLabel ?? '\u2014'),
              const SizedBox(height: 6),
              _row(context, 'Total Booked Time', data.totalBookedLabel),
              const SizedBox(height: 6),
              _row(context, 'Amount Paid', data.amountPaidLabel),
              const SizedBox(height: 6),
              _row(context, 'Paid Via', data.paidViaLabel),
              const SizedBox(height: 6),
              _row(context, 'Extension ID', data.extensionId ?? '\u2014'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final tokens = context.sporto;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
              letterSpacing: 0,
            ),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.right,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.regular,
            color: Colors.white,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
