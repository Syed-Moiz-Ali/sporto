import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma 01_Home header (390x94 frame): partner name (18 w700 white),
/// time-aware greeting (14 gold), megaphone + bell actions on the right.
/// The two icon buttons keep a 44px touch target while the glyphs stay at
/// the Figma size (~22-25px). No announcements/notifications destination is
/// routed in the partner app, so the callbacks surface an honest notice.
class PartnerHomeHeader extends StatelessWidget {
  final String? displayName;
  final String greeting;
  final bool isLoading;
  final VoidCallback? onAnnouncements;
  final VoidCallback? onNotifications;

  const PartnerHomeHeader({
    super.key,
    required this.displayName,
    required this.greeting,
    required this.isLoading,
    this.onAnnouncements,
    this.onNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final cs = Theme.of(context).colorScheme;
    return Container(
      color: const Color(0xFF0A0E12),
      padding:
          EdgeInsets.fromLTRB(20 * scale, 4 * scale, 20 * scale, 10 * scale),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isLoading && displayName != null)
                  Text(
                    displayName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18 * scale,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 3 * scale),
                    child: SportoShimmer(
                      width: 140 * scale,
                      height: 18 * scale,
                      borderRadius: 4 * scale,
                    ),
                  ),
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cs.tertiary,
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8 * scale),
          _HeaderIconButton(
            icon: Icons.campaign_rounded,
            tooltip: 'Announcements',
            onPressed: onAnnouncements,
          ),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            onPressed: onNotifications,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints:
          BoxConstraints.tightFor(width: 44 * scale, height: 44 * scale),
      iconSize: 24 * scale,
      icon: Icon(icon, color: Colors.white, size: 24 * scale),
      onPressed: onPressed,
    );
  }
}
