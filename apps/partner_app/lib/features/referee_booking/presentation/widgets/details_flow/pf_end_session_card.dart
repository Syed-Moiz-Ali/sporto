import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// `#FE6C6C -> #FE464B` @4% fill.
const _redFill4 = LinearGradient(
  colors: [Color(0x0AFE6C6C), Color(0x0AFE464B)],
);

/// `#FE6C6C -> #FE464B` @6% fill.
const _redFill6 = LinearGradient(
  colors: [Color(0x0FFE6C6C), Color(0x0FFE464B)],
);

/// `#FE6C6C -> #FE464B` @20% hairline.
const _redBorder20 = LinearGradient(
  colors: [Color(0x33FE6C6C), Color(0x33FE464B)],
);

/// `#FE6C6C -> #FE464B` @50% hairline.
const _redBorder50 = LinearGradient(
  colors: [Color(0x80FE6C6C), Color(0x80FE464B)],
);

/// `mm:ss` under one hour, `h:mm:ss` at or above one hour.
String pfFormatCountdown(int totalSeconds) {
  final clamped = totalSeconds < 0 ? 0 : totalSeconds;
  final hours = clamped ~/ 3600;
  final minutes = (clamped % 3600) ~/ 60;
  final seconds = clamped % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  return hours > 0 ? '$hours:$mm:$ss' : '$mm:$ss';
}

/// Figma 42 "End This Session?" card (350 wide, pad 20, gap 14, r20,
/// red-gradient @4% fill + hairline @50%).
///
/// The countdown is only ever derived from real API fields: when
/// [remainingSeconds] is present the deadline is `serverTime +
/// remainingSeconds` (or device-now + remaining when the API sent no
/// server/ clock), ticking once per second. When it is absent no timer box
/// is rendered at all — a fake countdown is worse than none. The footer
/// shows the real session start time only when [startedAtLabel] is given.
class PFEndSessionCard extends StatefulWidget {
  final VoidCallback? onEnd;
  final String? startedAtLabel;
  final int? remainingSeconds;
  final DateTime? serverTime;

  const PFEndSessionCard({
    super.key,
    this.onEnd,
    this.startedAtLabel,
    this.remainingSeconds,
    this.serverTime,
  });

  @override
  State<PFEndSessionCard> createState() => _PFEndSessionCardState();
}

class _PFEndSessionCardState extends State<PFEndSessionCard> {
  Timer? _timer;
  DateTime? _deadline;
  int? _remaining;

  @override
  void initState() {
    super.initState();
    _syncDeadline();
  }

  @override
  void didUpdateWidget(PFEndSessionCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.remainingSeconds != widget.remainingSeconds ||
        oldWidget.serverTime != widget.serverTime) {
      _syncDeadline();
    }
  }

  void _syncDeadline() {
    _timer?.cancel();
    _timer = null;
    final remaining = widget.remainingSeconds;
    if (remaining == null) {
      _deadline = null;
      _remaining = null;
      return;
    }
    _deadline =
        (widget.serverTime ?? DateTime.now()).add(Duration(seconds: remaining));
    _remaining = remaining;
    if (remaining > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        final left = _deadline!.difference(DateTime.now()).inSeconds;
        setState(() => _remaining = left < 0 ? 0 : left);
        if (left <= 0) {
          _timer?.cancel();
          _timer = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final remaining = _remaining;
    return SportoGlassSurface(
      radius: layout.radius20,
      gradient: _redFill4,
      borderGradient: _redBorder50,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'End This Session?',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size16,
              weight: SportoTextStyles.bold,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
          SizedBox(height: layout.space10),
          Text(
            'Are you sure you want to end the current match session?',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
              letterSpacing: 0,
            ),
          ),
          if (remaining != null) ...[
            SizedBox(height: layout.space14),
            SportoGlassSurface(
              radius: layout.radius14,
              gradient: _redFill4,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SportoGradientText(
                      pfFormatCountdown(remaining),
                      gradient: tokens.gradientRed,
                      textAlign: TextAlign.center,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size20,
                        weight: SportoTextStyles.medium,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      'Session end in',
                      textAlign: TextAlign.center,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size12,
                        weight: SportoTextStyles.medium,
                        color: tokens.textTertiary,
                        letterSpacing: 0.72,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: layout.space14),
          Center(child: _YesEndButton(onTap: widget.onEnd)),
          if (widget.startedAtLabel != null &&
              widget.startedAtLabel!.isNotEmpty) ...[
            SizedBox(height: layout.space14),
            Center(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Session Started At  ',
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size12,
                        weight: SportoTextStyles.medium,
                        color: tokens.muted,
                        letterSpacing: 0,
                      ),
                    ),
                    TextSpan(
                      text: widget.startedAtLabel,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size12,
                        weight: SportoTextStyles.medium,
                        color: Colors.white,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _YesEndButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _YesEndButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: 'Yes, End Session',
      child: SizedBox(
        height: 44,
        child: Center(
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: SportoGlassSurface(
              width: 144,
              height: 41,
              radius: layout.radius14,
              gradient: _redFill6,
              borderGradient: _redBorder20,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                child: SportoGradientText(
                  'Yes, End Session',
                  gradient: tokens.gradientRed,
                  textAlign: TextAlign.center,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
