import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'figma_status_pill.dart';

/// Figma 12 — extension payment summary region.
///
/// Source of truth (node layout):
/// * Stepper `Bars` 350x40, pad 12/10, gap 6/10, r12, pink-gradient fill
///   @6%: done circles 16px SOLID `#F4B41A` + number 10/700 `#090C10` and
///   labels 12/500 `#F4B41A`; pending circle stroked `#666666` with number
///   10/600 `#666666` and label 12/500 `#666666`; green-gradient arrows.
/// * Referee header `DocCard` 350x151, pad 2, gap 12, r16, pink-gradient
///   fill @10%: `Referee • REF-71910900` 12/500 `#A0A0A0` + Confirmed pill;
///   40x40 r10.53 avatar (`#28A166` @10% + Figma `Frame 2` photo);
///   `Suresh Reddy` 16/600 pink gradient; `Cricket` 12/600 `#2BB673`;
///   venue block in `#090C10` @40% (346x59, pad 10/10/10/12, gap 4):
///   venue 14/500 white + date 12/500 `#A0A0A0`, `Team:` 12/400 muted +
///   value 12/400 `#2BB673`.
/// * Breakdown card 350x131, pad 14, gap 10, r16, SOLID `#1C2026`:
///   rows 12/500 (`Extension Time`/`Referee Fee x 3`/`Platform Fee 10%`
///   muted; `7:00 PM → 10:00 PM` `#2BB673`; amounts white);
///   white-gradient divider; `Total Paid` 14/600 white + `#F4B41A`.
///
/// Extension numbers are MOCK (see `isExtensionMock` on [PaymentScreen]) —
/// never derived from real totals.
class ExtensionPaymentSummary extends StatelessWidget {
  const ExtensionPaymentSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final layout = context.sportoLayout;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _StepperRow(),
        SizedBox(height: layout.space16),
        const _RefereeHeaderCard(),
        SizedBox(height: layout.space16),
        const _BreakdownCard(),
      ],
    );
  }
}

/// White-gradient divider (`Line 8` @50%).
const _dividerGradient = LinearGradient(
  colors: [Color(0x0DFFFFFF), Color(0x80FFFFFF), Color(0x0DFFFFFF)],
  stops: [0, 0.5, 1],
);

class _StepperRow extends StatelessWidget {
  const _StepperRow();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius12,
      gradient: LinearGradient(
        colors: tokens.gradientPink.colors
            .map((c) => c.withValues(alpha: 0.06))
            .toList(),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          _step(context, '1', 'Hours', done: true),
          SizedBox(width: layout.space10),
          const SportoSvgIcon(
            SportoRefereeBookingIcons.stepArrow,
            width: 12,
            height: 6,
          ),
          SizedBox(width: layout.space10),
          _step(context, '2', 'Confirmed', done: true),
          SizedBox(width: layout.space10),
          const SportoSvgIcon(
            SportoRefereeBookingIcons.stepArrow,
            width: 12,
            height: 6,
          ),
          SizedBox(width: layout.space10),
          _step(context, '3', 'Confirmed', done: false),
        ],
      ),
    );
  }

  Widget _step(BuildContext context, String n, String label,
      {required bool done}) {
    final tokens = context.sporto;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? tokens.gold : Colors.transparent,
            border: done
                ? Border.all(color: tokens.gold)
                : Border.all(color: tokens.textTertiary),
          ),
          child: Center(
            child: Text(
              n,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size10,
                weight:
                    done ? SportoTextStyles.bold : SportoTextStyles.semiBold,
                color: done ? const Color(0xFF090C10) : tokens.textTertiary,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: done ? tokens.gold : tokens.textTertiary,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _RefereeHeaderCard extends StatelessWidget {
  const _RefereeHeaderCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius16,
      gradient: LinearGradient(
        colors: tokens.gradientPink.colors
            .map((c) => c.withValues(alpha: 0.1))
            .toList(),
      ),
      padding: const EdgeInsets.all(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Referee \u2022 REF-71910900',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.muted,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    const FigmaStatusPill.confirmed(),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: tokens.avatarGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10.53),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: const SportoAssetIcon(
                        SportoRefereeBookingIcons.avatarRefereePhoto,
                        size: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: layout.space10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SportoGradientText(
                            'Suresh Reddy',
                            gradient: tokens.gradientPink,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size16,
                              weight: SportoTextStyles.semiBold,
                              color: Colors.white,
                              letterSpacing: 0,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Cricket',
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size12,
                              weight: SportoTextStyles.semiBold,
                              color: tokens.accentGreen,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: layout.space12),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
            decoration: BoxDecoration(
              color: const Color(0x66090C10),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(14),
                bottomRight: Radius.circular(14),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Kompally Turf Arena',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size14,
                          weight: SportoTextStyles.medium,
                          color: Colors.white,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    Text(
                      '24 Aug 2026',
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size12,
                        weight: SportoTextStyles.medium,
                        color: tokens.muted,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Team: ',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.regular,
                          color: tokens.muted,
                          letterSpacing: 0,
                        ),
                      ),
                      TextSpan(
                        text: 'Smash Arena',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.regular,
                          color: tokens.accentGreen,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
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

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius14,
      color: tokens.cardElevated,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row(context, 'Extension Time', '7:00 PM \u2192 10:00 PM',
              tokens.accentGreen),
          SizedBox(height: layout.space10),
          _row(context, 'Referee Fee x 3', '\u20B91200', Colors.white),
          SizedBox(height: layout.space10),
          _row(context, 'Platform Fee 10%', '\u20B9120', Colors.white),
          SizedBox(height: layout.space10),
          Container(
              height: 1,
              decoration: const BoxDecoration(
                gradient: _dividerGradient,
              )),
          SizedBox(height: layout.space10),
          _row(context, 'Total Paid', '\u20B91320', tokens.gold, big: true),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value,
    Color color, {
    bool big = false,
  }) {
    final tokens = context.sporto;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: SportoTextStyles.text(
              size: big ? SportoTextStyles.size14 : SportoTextStyles.size12,
              weight: big ? SportoTextStyles.semiBold : SportoTextStyles.medium,
              color: big ? Colors.white : tokens.muted,
              letterSpacing: 0,
            ),
          ),
        ),
        Text(
          value,
          textAlign: TextAlign.right,
          style: SportoTextStyles.text(
            size: big ? SportoTextStyles.size14 : SportoTextStyles.size12,
            weight: big ? SportoTextStyles.semiBold : SportoTextStyles.medium,
            color: color,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}
