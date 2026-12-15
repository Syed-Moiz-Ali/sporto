import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Payment-method selection block (Figma 12/25/51):
/// heading + Credit Card/Wallet segment tiles (167x50, gap 16) + rows
/// `G Pay` (saved, orange check), `Add UPI`, `Add New Wallet` (350x50, r16).
///
/// Selection model is preserved from the original screen: index 0 = Credit
/// Card (external), index 1 = Wallet (G Pay row selects it too). The
/// `Add ...` rows are visual-only, exactly as before — no fake saved
/// methods are invented.
class PfPaymentMethods extends StatelessWidget {
  final int method;
  final ValueChanged<int> onChanged;

  const PfPaymentMethods({
    super.key,
    required this.method,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Select Your Payment Method',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.semiBold,
            color: tokens.textTertiary,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: layout.space10),
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                selected: method == 0,
                label: 'Credit Card',
                child: SportoPaymentMethodTile(
                  label: 'Credit Card',
                  icon: const SportoSvgIcon(
                      SportoRefereeBookingIcons.creditCard,
                      size: 24),
                  selected: method == 0,
                  onTap: () => onChanged(0),
                ),
              ),
            ),
            SizedBox(width: layout.space16),
            Expanded(
              child: Semantics(
                button: true,
                selected: method == 1,
                label: 'Wallet',
                child: SportoPaymentMethodTile(
                  label: 'Wallet',
                  icon: const SportoSvgIcon(SportoRefereeBookingIcons.wallet,
                      size: 24),
                  selected: method == 1,
                  onTap: () => onChanged(1),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: layout.space16),
        _PfMethodRow(
          label: 'G Pay',
          selected: method == 1,
          onTap: () => onChanged(1),
          trailing: _SavedCheck(selected: method == 1),
        ),
        SizedBox(height: layout.space16),
        const _PfMethodRow(
          label: 'Add UPI',
          trailing:
              SportoSvgIcon(SportoRefereeBookingIcons.addSquare, size: 24),
        ),
        SizedBox(height: layout.space16),
        const _PfMethodRow(
          label: 'Add New Wallet',
          trailing:
              SportoSvgIcon(SportoRefereeBookingIcons.addSquare, size: 24),
        ),
      ],
    );
  }
}

class _PfMethodRow extends StatelessWidget {
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool selected;

  const _PfMethodRow({
    required this.label,
    required this.trailing,
    this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final row = SportoGlassSurface(
      radius: layout.radius16,
      blur: layout.glassBlur,
      color: tokens.cardElevated,
      borderGradient: const LinearGradient(
        colors: [Color(0x14FFFFFF), Color(0x0AFFFFFF), Color(0x14FFFFFF)],
        stops: [0, 0.475, 1],
      ),
      padding: EdgeInsets.symmetric(
          horizontal: layout.space16, vertical: layout.space16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size14,
                weight: SportoTextStyles.semiBold,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: row,
      ),
    );
  }
}

class _SavedCheck extends StatelessWidget {
  final bool selected;
  const _SavedCheck({required this.selected});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    if (!selected) {
      return Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: tokens.textTertiary),
        ),
      );
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: tokens.gradientOrange,
      ),
      child: const Center(
        child: SportoSvgIcon(
          SportoRefereeBookingIcons.check,
          width: 8,
          height: 6,
          color: Colors.white,
        ),
      ),
    );
  }
}
