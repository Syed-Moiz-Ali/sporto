import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'verify_tokens.dart';

/// Figma header (screens 18/21/28/31/32/50/51/52): 36px back chip inside a
/// 44px touch target + title. The SafeArea above supplies the status-bar gap.
class VerifyHeader extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final double titleSize;

  const VerifyHeader({
    super.key,
    required this.title,
    required this.onBack,
    this.titleSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return SizedBox(
      height: 44 * scale,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16 * scale),
        child: Row(
          children: [
            Semantics(
              container: true,
              button: true,
              label: 'Back',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onBack,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 44 * scale,
                  height: 44 * scale,
                  child: Center(
                    child: Container(
                      width: 36 * scale,
                      height: 36 * scale,
                      decoration: BoxDecoration(
                        color: const Color(0x1AFFFFFF),
                        borderRadius: BorderRadius.circular(10 * scale),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x1F000000),
                            blurRadius: 4 * scale,
                            offset: Offset(0, 2 * scale),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SportoSvgIcon(
                          SportoRefereeBookingIcons.back,
                          width: 6 * scale,
                          height: 12 * scale,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 6 * scale),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: verifyText(
                  size: titleSize * scale,
                  weight: FontWeight.w700,
                  color: VerifyColors.white,
                  height: 20 / 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma 50/52 amber primary CTA (270×48, radius 16).
class VerifyPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final bool busy;
  final double width;

  const VerifyPrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.enabled = true,
    this.busy = false,
    this.width = 270,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final active = enabled && !busy && onTap != null;
    return Semantics(
      container: true,
      button: true,
      enabled: active,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: active ? onTap : null,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: width * scale,
          height: 48 * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16 * scale),
            color: active ? null : VerifyColors.disabledSurface,
            gradient: active ? VerifyGradients.primaryButton : null,
            boxShadow: [
              if (active)
                BoxShadow(
                  color: const Color(0x59ED7B00),
                  blurRadius: 30 * scale,
                  offset: Offset(2 * scale, 10 * scale),
                ),
              BoxShadow(
                color: const Color(0x1A000000),
                blurRadius: 8 * scale,
                offset: Offset(0, 2 * scale),
              ),
              BoxShadow(
                color: const Color(0x0F000000),
                blurRadius: 12 * scale,
                offset: Offset(2 * scale, 8 * scale),
              ),
            ],
          ),
          child: Text(
            busy ? 'Please wait…' : label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: verifyText(
              size: 16 * scale,
              weight: active ? FontWeight.w700 : FontWeight.w600,
              color: active ? VerifyColors.white : VerifyColors.disabledText,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma 31/51/52 info strip (350 wide, radius 14, #12161C66).
class VerifyInfoCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color iconColor;

  const VerifyInfoCard({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.info_outline_rounded,
    this.iconColor = VerifyColors.green,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        color: const Color(0x6612161C),
        borderRadius: BorderRadius.circular(14 * scale),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 0.5 * scale),
            child: Icon(icon, size: 18 * scale, color: iconColor),
          ),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.white,
                    height: 15 / 12,
                  ),
                ),
                SizedBox(height: 2 * scale),
                Text(
                  description,
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w400,
                    color: VerifyColors.muted,
                    height: 15 / 12,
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

/// Figma "Having trouble? Contact the teams" link with a 44px touch target.
class VerifyHelpLink extends StatelessWidget {
  final VoidCallback onTap;
  final String prefix;
  final String action;

  const VerifyHelpLink({
    super.key,
    required this.onTap,
    this.prefix = 'Having trouble?',
    this.action = 'Contact the teams',
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Semantics(
      container: true,
      button: true,
      label: '$prefix $action',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44 * scale,
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 4 * scale,
              children: [
                Text(
                  prefix,
                  style: verifyText(
                    size: 14 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.muted,
                  ),
                ),
                VerifyGradientText(
                  action,
                  gradient: VerifyGradients.blueText,
                  style: verifyText(size: 14 * scale, weight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Error view used when a screen's initial load fails. Scoped below the header.
class VerifyErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const VerifyErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24 * scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, color: VerifyColors.error),
            SizedBox(height: 12 * scale),
            Text(
              'Unable to load details',
              textAlign: TextAlign.center,
              style: verifyText(size: 16 * scale, weight: FontWeight.w600),
            ),
            SizedBox(height: 6 * scale),
            Text(
              message,
              textAlign: TextAlign.center,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w400,
                color: VerifyColors.muted,
              ),
            ),
            SizedBox(height: 16 * scale),
            SizedBox(
              height: 44 * scale,
              child: OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: VerifyColors.white,
                  side: const BorderSide(color: Color(0x4DFFFFFF)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14 * scale),
                  ),
                ),
                child: const Text('Retry'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading skeleton in the shape of the content cards. Honors
/// `MediaQuery.disableAnimations`.
class VerifySkeleton extends StatefulWidget {
  const VerifySkeleton({super.key});

  @override
  State<VerifySkeleton> createState() => _VerifySkeletonState();
}

class _VerifySkeletonState extends State<VerifySkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      if (_controller.isAnimating) _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.25 + 0.25 * _controller.value;
        final color = const Color(0xFF283040).withValues(alpha: alpha);
        Widget box(double height, {double radius = 16}) => Container(
              width: double.infinity,
              height: height * scale,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius * scale),
              ),
            );
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            20 * scale,
            10 * scale,
            20 * scale,
            40 * scale,
          ),
          child: Column(
            children: [
              box(47, radius: 16),
              SizedBox(height: 16 * scale),
              box(108, radius: 20),
              SizedBox(height: 16 * scale),
              box(68, radius: 16),
              SizedBox(height: 16 * scale),
              box(110, radius: 16),
              SizedBox(height: 16 * scale),
              box(82, radius: 16),
            ],
          ),
        );
      },
    );
  }
}

/// Bottom action row with Figma 50/52 spacing and safe area padding.
class VerifyBottomAction extends StatelessWidget {
  final Widget child;
  final bool pinned;

  const VerifyBottomAction({
    super.key,
    required this.child,
    this.pinned = true,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        8 * scale,
        20 * scale,
        12 * scale,
      ),
      child: Center(child: child),
    );
    if (!pinned) return content;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: 4 * scale),
      child: content,
    );
  }
}
