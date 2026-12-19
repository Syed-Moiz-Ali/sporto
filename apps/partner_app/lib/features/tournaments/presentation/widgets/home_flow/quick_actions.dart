import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma quick actions: 44x44 tinted icon box (radius 14) over an 11px
/// white label, tile height 66, gap 12. The Figma "Earnings" tile is
/// omitted by the caller: no earnings/wallet route exists in the partner
/// router, so three real actions are shown in equal expanded slots.
class PartnerHomeQuickActions extends StatelessWidget {
  final VoidCallback? onCreate;
  final VoidCallback? onBookReferee;
  final VoidCallback? onAssign;

  const PartnerHomeQuickActions({
    super.key,
    this.onCreate,
    this.onBookReferee,
    this.onAssign,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            icon: Icons.add_rounded,
            iconColor: const Color(0xFFF4B41A),
            boxColor: const Color(0x24F4B41A),
            label: 'Create',
            semanticLabel: 'Create tournament',
            onTap: onCreate,
          ),
        ),
        SizedBox(width: 12 * context.sportoScale),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.person_add_alt_1_rounded,
            iconColor: const Color(0xFF66C7F8),
            boxColor: const Color(0x244FBAF0),
            label: 'Book Referee',
            semanticLabel: 'Book Referee',
            onTap: onBookReferee,
          ),
        ),
        SizedBox(width: 12 * context.sportoScale),
        Expanded(
          child: _QuickActionTile(
            icon: Icons.group_rounded,
            iconColor: const Color(0xFF2BB673),
            boxColor: const Color(0x242BB673),
            label: 'Assign',
            semanticLabel: 'Assign referee',
            onTap: onAssign,
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color boxColor;
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;

  const _QuickActionTile({
    required this.icon,
    required this.iconColor,
    required this.boxColor,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14 * scale),
        child: SizedBox(
          height: 66 * scale,
          child: Column(
            children: [
              Container(
                width: 44 * scale,
                height: 44 * scale,
                decoration: BoxDecoration(
                  color: boxColor,
                  borderRadius: BorderRadius.circular(14 * scale),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconColor, size: 22 * scale),
              ),
              SizedBox(height: 6 * scale),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11 * scale,
                  fontWeight: FontWeight.w500,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
