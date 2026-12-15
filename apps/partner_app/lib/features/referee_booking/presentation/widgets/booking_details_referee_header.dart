import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import 'figma_status_pill.dart';

/// Figma 02–05 referee header region: "Referee" + Confirmed/Ongoing/
/// Completed pill + avatar + pink gradient name + green sport.
///
/// Source of truth: `DocCard` 350x92, pad 14, gap 6, r16, pink-gradient
/// fill @10% (`#FF58DD -> #DC65AC`), no hairline. `Referee` 12/500
/// `#A0A0A0`; avatar 40x40 r10.53 on `#28A166` @10% with the Figma
/// `Frame 2` photo; name 16/600 pink gradient; sport 12/600 `#2BB673`.
class BookingDetailsRefereeHeader extends StatelessWidget {
  final String referee;
  final String sport;
  final BookingDetailsStatus status;

  const BookingDetailsRefereeHeader({
    super.key,
    required this.referee,
    required this.sport,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final pill = switch (status) {
      BookingDetailsStatus.upcoming => const FigmaStatusPill.confirmed(),
      BookingDetailsStatus.ongoing => const FigmaStatusPill.ongoing(),
      BookingDetailsStatus.completed => const FigmaStatusPill.completed(),
    };
    return SportoGlassSurface(
      radius: layout.radius16,
      gradient: LinearGradient(
        colors: tokens.gradientPink.colors
            .map((c) => c.withValues(alpha: 0.1))
            .toList(),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                'Referee',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
              const Spacer(),
              pill,
            ],
          ),
          SizedBox(height: layout.space10),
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
                      referee,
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
                      sport,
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
        ],
      ),
    );
  }
}
