// Loading / empty / error states for the request flow.
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'request_tokens.dart';

class RequestListSkeleton extends StatelessWidget {
  final double scale;
  final int count;

  const RequestListSkeleton({
    super.key,
    required this.scale,
    this.count = 2,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading requests',
      child: ListView(
        key: const ValueKey('requests_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          6 * scale,
          20 * scale,
          40 * scale,
        ),
        children: [
          for (var i = 0; i < count; i++) ...[
            Container(
              height: 170 * scale,
              padding: EdgeInsets.all(12 * scale),
              decoration: BoxDecoration(
                color: RequestTokens.cardFill40,
                borderRadius: BorderRadius.circular(16 * scale),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(width: 120, height: 12),
                  SizedBox(height: 12 * scale),
                  _bar(width: 150, height: 14),
                  SizedBox(height: 8 * scale),
                  _bar(width: 220, height: 11),
                  SizedBox(height: 8 * scale),
                  _bar(width: 180, height: 11),
                  const Spacer(),
                  Row(
                    children: [
                      _bar(width: 70, height: 16),
                      const Spacer(),
                      _bar(width: 80, height: 28, radius: 14),
                      SizedBox(width: 10 * scale),
                      _bar(width: 82, height: 28, radius: 14),
                    ],
                  ),
                ],
              ),
            ),
            if (i < count - 1) SizedBox(height: 12 * scale),
          ],
        ],
      ),
    );
  }

  Widget _bar({
    required double width,
    required double height,
    double radius = 6,
  }) {
    return Container(
      width: width * scale,
      height: height * scale,
      decoration: BoxDecoration(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(radius * scale),
      ),
    );
  }
}

class RequestDetailsSkeleton extends StatelessWidget {
  final double scale;

  const RequestDetailsSkeleton({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading request details',
      child: ListView(
        key: const ValueKey('request_details_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          10 * scale,
          20 * scale,
          40 * scale,
        ),
        children: [
          _block(height: 49, radius: 16),
          SizedBox(height: 20 * scale),
          _block(height: 69, radius: 16),
          SizedBox(height: 20 * scale),
          _block(height: 133, radius: 16),
          SizedBox(height: 20 * scale),
          _block(height: 82, radius: 16),
          SizedBox(height: 20 * scale),
          _block(height: 81, radius: 16),
          SizedBox(height: 10 * scale),
          _block(height: 97, radius: 16),
          SizedBox(height: 10 * scale),
          _block(height: 70, radius: 16),
        ],
      ),
    );
  }

  Widget _block({required double height, required double radius}) {
    return Container(
      height: height * scale,
      decoration: BoxDecoration(
        color: RequestTokens.cardFill40,
        borderRadius: BorderRadius.circular(radius * scale),
      ),
    );
  }
}

class RequestEmptyState extends StatelessWidget {
  final double scale;
  final VoidCallback? onRefresh;

  const RequestEmptyState({super.key, required this.scale, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding:
            EdgeInsets.symmetric(horizontal: 32 * scale, vertical: 24 * scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84 * scale,
              height: 84 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x1A2BB673),
                border: Border.all(color: const Color(0x332BB673)),
              ),
              child: Center(
                child: SportoSvgIcon(
                  SportoHomeRedesignIcons.navBookingsInactive,
                  size: 36 * scale,
                ),
              ),
            ),
            SizedBox(height: 20 * scale),
            Text(
              'No incoming requests',
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8 * scale),
            Text(
              'New booking and match requests will appear here.',
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 13,
                color: RequestTokens.textMuted,
                height: 1.35,
              ),
            ),
            if (onRefresh != null) ...[
              SizedBox(height: 20 * scale),
              _StateActionButton(
                scale: scale,
                label: 'Refresh',
                buttonKey: const ValueKey('requests_empty_refresh'),
                onTap: onRefresh!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class RequestErrorState extends StatelessWidget {
  final double scale;
  final VoidCallback onRetry;

  const RequestErrorState({
    super.key,
    required this.scale,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding:
            EdgeInsets.symmetric(horizontal: 32 * scale, vertical: 24 * scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84 * scale,
              height: 84 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x1AFE464B),
                border: Border.all(color: const Color(0x33FE464B)),
              ),
              child: Center(
                child: SportoSvgIcon(
                  SportoHomeRedesignIcons.danger,
                  size: 34 * scale,
                ),
              ),
            ),
            SizedBox(height: 20 * scale),
            Text(
              "Couldn't load requests",
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8 * scale),
            Text(
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 13,
                color: RequestTokens.textMuted,
                height: 1.35,
              ),
            ),
            SizedBox(height: 20 * scale),
            _StateActionButton(
              scale: scale,
              label: 'Retry',
              buttonKey: const ValueKey('requests_retry_button'),
              onTap: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class RequestMissingState extends StatelessWidget {
  final double scale;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const RequestMissingState({
    super.key,
    required this.scale,
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding:
            EdgeInsets.symmetric(horizontal: 32 * scale, vertical: 24 * scale),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84 * scale,
              height: 84 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x1AFE464B),
                border: Border.all(color: const Color(0x33FE464B)),
              ),
              child: Center(
                child: SportoSvgIcon(
                  SportoHomeRedesignIcons.danger,
                  size: 34 * scale,
                ),
              ),
            ),
            SizedBox(height: 20 * scale),
            Text(
              title,
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 18,
                weight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8 * scale),
            Text(
              message,
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 13,
                color: RequestTokens.textMuted,
                height: 1.35,
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 20 * scale),
              _StateActionButton(
                scale: scale,
                label: 'Retry',
                buttonKey: const ValueKey('request_details_retry'),
                onTap: onRetry!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StateActionButton extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback onTap;
  final Key? buttonKey;

  const _StateActionButton({
    required this.scale,
    required this.label,
    required this.onTap,
    this.buttonKey,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        key: buttonKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints:
              BoxConstraints(minWidth: 132 * scale, minHeight: 44 * scale),
          padding: EdgeInsets.symmetric(horizontal: 24 * scale),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: RequestTokens.amber,
            borderRadius: BorderRadius.circular(14 * scale),
          ),
          child: Text(
            label,
            style: requestText(
              scale: scale,
              size: 14,
              weight: FontWeight.w700,
              color: RequestTokens.inkDark,
            ),
          ),
        ),
      ),
    );
  }
}
