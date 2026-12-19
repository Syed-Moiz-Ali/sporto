import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 02/05 payment block region: "Payment" heading + Status Confirmed +
/// Referee Fee + Platform Fee + Total Paid card.
///
/// Source of truth: title 14/500 blue-gradient text; card 350x131, pad 14,
/// gap 10, r16, SOLID `#1C2026` @40%, no hairline. Rows 12/500:
/// labels `#A0A0A0`, `Confirmed` `#2BB673`, amounts white; white-gradient
/// divider; `Total Paid` 14/600 white + amount 14/600 `#F4B41A`.
///
/// All amounts come from the caller — this widget never invents numbers.
/// Live bookings omit rows the API did not send (null fee/total/status),
/// and [totalLabel] only reads "Total Paid" once the booking is actually
/// paid. The preview passes every value with the defaults, unchanged.
class BookingDetailsPaymentBlock extends StatelessWidget {
  final String? refereeFee;
  final String? platformFee;
  final String? totalPaid;
  final String statusLabel;
  final Color? statusColor;
  final String totalLabel;

  const BookingDetailsPaymentBlock({
    super.key,
    this.refereeFee,
    this.platformFee,
    this.totalPaid,
    this.statusLabel = 'Confirmed',
    this.statusColor,
    this.totalLabel = 'Total Paid',
  });

  static bool _present(String? value) =>
      value != null && value.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final hasStatus = statusLabel.trim().isNotEmpty;
    final hasRefereeFee = _present(refereeFee);
    final hasPlatformFee = _present(platformFee);
    final hasTotal = _present(totalPaid);
    if (!hasStatus && !hasRefereeFee && !hasPlatformFee && !hasTotal) {
      return const SizedBox.shrink();
    }

    final rows = <Widget>[];
    void addRow(Widget row) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: layout.space10));
      rows.add(row);
    }

    if (hasStatus) {
      addRow(_row(
        context,
        'Status',
        statusLabel,
        statusColor ?? tokens.accentGreen,
      ));
    }
    if (hasRefereeFee) {
      addRow(_row(context, 'Referee Fee', refereeFee!, Colors.white));
    }
    if (hasPlatformFee) {
      addRow(_row(context, 'Platform Fee', platformFee!, Colors.white));
    }
    if (hasTotal) {
      if (rows.isNotEmpty) {
        rows.add(SizedBox(height: layout.space10));
        rows.add(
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
        );
      }
      addRow(_row(context, totalLabel, totalPaid!, tokens.gold, big: true));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SportoGradientText(
          'Payment',
          gradient: tokens.gradientBlue,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.medium,
            color: Colors.white,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: layout.space10),
        SportoGlassSurface(
          radius: layout.radius16,
          color: tokens.cardElevated.withValues(alpha: 0.4),
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: rows,
          ),
        ),
      ],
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
