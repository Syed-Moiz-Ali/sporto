// Empty / error / loading-skeleton states for the Bookings tab.
import 'package:flutter/material.dart';

import 'bookings_common.dart';

/// Designed empty state (not a blank canvas).
class BookingsEmptyState extends StatelessWidget {
  final double scale;
  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  const BookingsEmptyState({
    super.key,
    required this.scale,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.actionKey,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24 * scale,
        48 * scale,
        24 * scale,
        24 * scale,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88 * scale,
            height: 88 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1C2026), Color(0xFF12161C)],
              ),
              border: Border.all(color: const Color(0x33F4B41A), width: 1),
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 36 * scale,
              color: const Color(0xFFF4B41A),
            ),
          ),
          SizedBox(height: 18 * scale),
          Text(
            title,
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 16,
              weight: FontWeight.w700,
              color: const Color(0xFFFFFFFF),
              lineHeight: 22,
            ),
          ),
          SizedBox(height: 6 * scale),
          Text(
            message,
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: const Color(0xFFA0A0A0),
              lineHeight: 18,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 18 * scale),
            _StateActionPill(
              scale: scale,
              label: actionLabel!,
              onTap: onAction!,
              buttonKey: actionKey,
            ),
          ],
        ],
      ),
    );
  }
}

/// Scoped error card with a Retry action.
class BookingsErrorCard extends StatelessWidget {
  final double scale;
  final VoidCallback onRetry;

  const BookingsErrorCard({
    super.key,
    required this.scale,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x33F4B41A), width: 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44 * scale,
            height: 44 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1AF4B41A),
              border: Border.all(color: const Color(0x33F4B41A), width: 1),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.cloud_off_rounded,
              size: 22 * scale,
              color: const Color(0xFFF4B41A),
            ),
          ),
          SizedBox(height: 12 * scale),
          Text(
            "Couldn't load bookings",
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 15,
              weight: FontWeight.w700,
              color: const Color(0xFFFFFFFF),
              lineHeight: 20,
            ),
          ),
          SizedBox(height: 4 * scale),
          Text(
            'Check your connection and try again.',
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: const Color(0xFFA0A0A0),
              lineHeight: 18,
            ),
          ),
          SizedBox(height: 14 * scale),
          _StateActionPill(
            scale: scale,
            label: 'Retry',
            onTap: onRetry,
            buttonKey: const ValueKey('bookings_retry_button'),
            semanticsLabel: 'Retry loading bookings',
          ),
        ],
      ),
    );
  }
}

class _StateActionPill extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback onTap;
  final Key? buttonKey;
  final String? semanticsLabel;

  const _StateActionPill({
    required this.scale,
    required this.label,
    required this.onTap,
    this.buttonKey,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel ?? label,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 44 * scale,
          constraints: BoxConstraints(minWidth: 120 * scale),
          padding: EdgeInsets.symmetric(horizontal: 24 * scale),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFF4B41A),
            borderRadius: BorderRadius.circular(14 * scale),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: bookingStyle(
              scale: scale,
              size: 14,
              weight: FontWeight.w700,
              color: const Color(0xFF0E0C08),
              lineHeight: 18,
            ),
          ),
        ),
      ),
    );
  }
}

/// Static loading skeleton shaped like the tab's cards (no infinite
/// animation, so widget tests and reduced-motion users stay stable).
class BookingsSkeleton extends StatelessWidget {
  final double scale;
  final int tabIndex;

  const BookingsSkeleton({
    super.key,
    required this.scale,
    required this.tabIndex,
  });

  @override
  Widget build(BuildContext context) {
    final isRequests = tabIndex == 0;
    final isLive = tabIndex == 1;
    final isUpcoming = tabIndex == 2;
    final cardHeight = isRequests
        ? 170.0
        : isLive
            ? 167.0
            : isUpcoming
                ? 193.0
                : 169.0;
    final left = 20.0;
    final right = (tabIndex >= 2) ? 30.0 : 20.0;
    final top = isRequests ? 4.0 : 8.0;
    final gap = isRequests ? 10.0 : 14.0;

    return Semantics(
      container: true,
      label: 'Loading bookings',
      child: ListView.separated(
        key: const ValueKey('bookings_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          left * scale,
          top * scale,
          right * scale,
          110 * scale,
        ),
        itemCount: isRequests ? 2 : 1,
        separatorBuilder: (_, __) => SizedBox(height: gap * scale),
        itemBuilder: (_, __) => _SkeletonCard(
          scale: scale,
          height: cardHeight,
          radius: isRequests || isLive ? 16 : 14,
          tinted: isRequests || isLive,
          widthFraction: isRequests ? 1.0 : 1.0,
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double scale;
  final double height;
  final double radius;
  final bool tinted;
  final double widthFraction;

  const _SkeletonCard({
    required this.scale,
    required this.height,
    required this.radius,
    required this.tinted,
    required this.widthFraction,
  });

  Widget _bar(double width, double barHeight) {
    return Container(
      width: width * scale,
      height: barHeight * scale,
      decoration: BoxDecoration(
        color: const Color(0x33283040),
        borderRadius: BorderRadius.circular(6 * scale),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height * scale,
      decoration: BoxDecoration(
        color: tinted ? const Color(0xFF12181E) : const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(radius * scale),
        border: tinted
            ? Border.all(color: const Color(0x1AFEBD38), width: 0.5)
            : null,
      ),
      padding: EdgeInsets.all(10 * scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _bar(110, 12),
              const Spacer(),
              _bar(56, 16),
            ],
          ),
          SizedBox(height: 12 * scale),
          _bar(150, 14),
          SizedBox(height: 8 * scale),
          _bar(220, 12),
          SizedBox(height: 8 * scale),
          _bar(190, 12),
          const Spacer(),
          Row(
            children: [
              _bar(84, 20),
              const Spacer(),
              _bar(87, 30),
              SizedBox(width: 10 * scale),
              _bar(89, 30),
            ],
          ),
        ],
      ),
    );
  }
}
