import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// White-gradient hairline used between price rows (Figma `Line 8`).
const pfDividerGradient = LinearGradient(
  colors: [Color(0x0DFFFFFF), Color(0x80FFFFFF), Color(0x0DFFFFFF)],
  stops: [0, 0.5, 1],
);

/// Payment breakdown card (Figma 11 `DocCard` 350x106, r16, pad 14, gap 10):
/// fee rows 12/500 muted + white values, hairline, total row 14/600 white
/// label + gold value. Values are display strings derived from state
/// (see `pf_amounts.dart`); pass `'\u2014'` when no amount exists yet.
class PfBreakdownCard extends StatelessWidget {
  final List<(String, String)> rows;
  final String totalLabel;
  final String totalValue;

  const PfBreakdownCard({
    super.key,
    required this.rows,
    required this.totalLabel,
    required this.totalValue,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoDocCard(
      plain: true,
      radius: layout.radius16,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in rows) ...[
            _line(context, row.$1, row.$2, tokens.muted, Colors.white,
                big: false),
            const SizedBox(height: 10),
          ],
          Container(
              height: 1,
              decoration: const BoxDecoration(gradient: pfDividerGradient)),
          const SizedBox(height: 10),
          _line(context, totalLabel, totalValue, Colors.white, tokens.gold,
              big: true),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, String label, String value,
      Color labelColor, Color valueColor,
      {required bool big}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: SportoTextStyles.text(
              size: big ? SportoTextStyles.size14 : SportoTextStyles.size12,
              weight: big ? SportoTextStyles.semiBold : SportoTextStyles.medium,
              color: labelColor,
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
            color: valueColor,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

/// Total-only card (Figma 12 `DocCard` 350x90, r14, pad 16/14, gap 12):
/// optional top row (e.g. `Referee` / `To Be Assigned`), hairline, then
/// `Total Amount` 16px white + gold value.
class PfTotalAmountCard extends StatelessWidget {
  final String? topLabel;
  final String? topValue;
  final String totalValue;

  const PfTotalAmountCard({
    super.key,
    this.topLabel,
    this.topValue,
    required this.totalValue,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoDocCard(
      plain: true,
      radius: layout.radius14,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (topLabel != null && topValue != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    topLabel!,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size12,
                      weight: SportoTextStyles.medium,
                      color: tokens.muted,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                Text(
                  topValue!,
                  textAlign: TextAlign.right,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 1,
              decoration: const BoxDecoration(gradient: pfDividerGradient),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Amount',
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size16,
                    weight: SportoTextStyles.semiBold,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ),
              Text(
                totalValue,
                textAlign: TextAlign.right,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size16,
                  weight: SportoTextStyles.bold,
                  color: tokens.gold,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
