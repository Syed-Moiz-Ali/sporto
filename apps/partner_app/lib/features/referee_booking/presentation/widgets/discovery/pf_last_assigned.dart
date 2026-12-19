import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../application/booking_models.dart';
import 'pf_referee_card.dart';

/// Figma 04 `Last Assigned / View all` region, driven by real referees
/// from `BookingRepository.fetchReferees()` (no hardcoded names).
class PfLastAssigned extends StatelessWidget {
  final List<Referee> referees;
  final ValueChanged<Referee> onRefereeTap;
  final VoidCallback onViewAll;

  const PfLastAssigned({
    super.key,
    required this.referees,
    required this.onRefereeTap,
    required this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 44,
          child: Row(
            children: [
              Text(
                'Last Assigned',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
              const Spacer(),
              Semantics(
                button: true,
                label: 'View all referees',
                child: GestureDetector(
                  onTap: onViewAll,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SportoGradientText(
                          'View all',
                          gradient: tokens.gradientBlue,
                          style: SportoTextStyles.text(
                            size: SportoTextStyles.size12,
                            weight: SportoTextStyles.regular,
                            color: Colors.white,
                            letterSpacing: 0,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const SportoSvgIcon(
                          SportoRefereeBookingIcons.chevronRight,
                          width: 7,
                          height: 11,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (referees.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No previously assigned referees yet.',
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
          )
        else
          for (var i = 0; i < referees.length; i++) ...[
            PfRefereeCard(
              referee: referees[i],
              showDistance: false,
              onTap: () => onRefereeTap(referees[i]),
            ),
            if (i != referees.length - 1) SizedBox(height: layout.space10),
          ],
      ],
    );
  }
}
