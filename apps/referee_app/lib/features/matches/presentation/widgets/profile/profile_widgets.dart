import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// Figma-backed header used by the secondary Profile screens
/// (`98_My-Achievements`, `133_My-Sports`).
///
/// Back visual is 36x36 at x=20 on the 390 canvas while the touch target stays
/// 44x44. Title sits at x=66 to match the Figma frame.
class ProfilePageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onBack;
  final double titleFontSize;
  final bool showDivider;

  const ProfilePageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onBack,
    this.titleFontSize = 16,
    this.showDivider = false,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final tokens = context.sporto;
    final hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    final titleStyle = TextStyle(
      fontSize: titleFontSize * scale,
      fontWeight: FontWeight.w700,
      color: Colors.white,
      height: 1.2,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.canvas,
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: tokens.border.withValues(alpha: 0.55),
                ),
              )
            : null,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: 16 * scale,
          right: 20 * scale,
        ),
        child: SizedBox(
          height: (hasSubtitle ? 48 : 44) * scale,
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Back',
                child: SizedBox(
                  width: 44 * scale,
                  height: 44 * scale,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const ValueKey('profile_page_back'),
                      onTap: onBack ?? () => Navigator.of(context).maybePop(),
                      borderRadius: BorderRadius.circular(12 * scale),
                      child: Center(
                        child: Container(
                          width: 36 * scale,
                          height: 36 * scale,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10 * scale),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18 * scale,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6 * scale),
              Expanded(
                child: hasSubtitle
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: titleStyle,
                          ),
                          SizedBox(height: 2 * scale),
                          Text(
                            subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12 * scale,
                              fontWeight: FontWeight.w500,
                              color: tokens.muted,
                              height: 1.2,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: titleStyle,
                      ),
              ),
              if (trailing != null) ...[
                SizedBox(width: 8 * scale),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Honest empty / unavailable / error panel for the Profile screens.
class ProfileStatePanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool cardStyle;

  const ProfileStatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.cardStyle = true,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final tokens = context.sporto;
    final content = Semantics(
      container: true,
      label: '$title. $message',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64 * scale,
            height: 64 * scale,
            decoration: BoxDecoration(
              color: tokens.gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20 * scale),
              border: Border.all(
                color: tokens.gold.withValues(alpha: 0.28),
              ),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 30 * scale,
              color: tokens.gold,
            ),
          ),
          SizedBox(height: 16 * scale),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16 * scale,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          SizedBox(height: 8 * scale),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 300 * scale),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13 * scale,
                fontWeight: FontWeight.w500,
                color: tokens.muted,
                height: 1.45,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 18 * scale),
            Semantics(
              button: true,
              label: actionLabel,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: ValueKey('profile_state_$actionLabel'),
                  onTap: onAction,
                  borderRadius: BorderRadius.circular(14 * scale),
                  child: Container(
                    height: 44 * scale,
                    constraints: BoxConstraints(minWidth: 132 * scale),
                    padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                    decoration: BoxDecoration(
                      gradient: tokens.gradientBlue,
                      borderRadius: BorderRadius.circular(14 * scale),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      actionLabel!,
                      style: TextStyle(
                        fontSize: 14 * scale,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (!cardStyle) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(24 * scale),
          child: content,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 20 * scale,
        vertical: 32 * scale,
      ),
      decoration: BoxDecoration(
        color: tokens.card,
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: content,
    );
  }
}
