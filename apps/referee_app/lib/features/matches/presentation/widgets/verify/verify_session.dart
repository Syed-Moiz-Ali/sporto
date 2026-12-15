import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import 'verify_chrome.dart';
import 'verify_tokens.dart';

/// Data-driven countdown. Counts down one second per tick from the returned
/// server snapshot, clamps at 0, cancels the timer on dispose and re-syncs when
/// a new server snapshot arrives. Used only to display time; API action flags
/// remain the authority for enabling actions.
class VerifyCountdown extends StatefulWidget {
  final int? initialSeconds;
  final Widget Function(BuildContext context, int? seconds) builder;
  final VoidCallback? onElapsed;

  const VerifyCountdown({
    super.key,
    required this.initialSeconds,
    required this.builder,
    this.onElapsed,
  });

  @override
  State<VerifyCountdown> createState() => _VerifyCountdownState();
}

class _VerifyCountdownState extends State<VerifyCountdown> {
  Timer? _timer;
  late int? _remaining;
  bool _elapsedReported = false;

  @override
  void initState() {
    super.initState();
    _remaining = _clamp(widget.initialSeconds);
    _start();
  }

  @override
  void didUpdateWidget(covariant VerifyCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSeconds != widget.initialSeconds) {
      _timer?.cancel();
      _remaining = _clamp(widget.initialSeconds);
      _elapsedReported = _remaining == 0;
      _start();
    }
  }

  int? _clamp(int? value) {
    if (value == null) return null;
    return value < 0 ? 0 : value;
  }

  void _start() {
    final current = _remaining;
    if (current == null || current <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = (_remaining ?? 0) - 1;
      setState(() => _remaining = next <= 0 ? 0 : next);
      if (next <= 0) {
        _timer?.cancel();
        _timer = null;
        if (!_elapsedReported) {
          _elapsedReported = true;
          widget.onElapsed?.call();
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _remaining);
}

/// Figma 18/21/28/32 session banner + countdown card.
///
/// [extended] true renders the 18/21 extended layout (header 47, red timer
/// 189, duration rows). Otherwise the 32/28 layout (header 70, green timer
/// 108) is rendered.
class VerifySessionBanner extends StatelessWidget {
  final bool extended;
  final int? remainingSeconds;
  final String? endsAtText;
  final String? currentDurationLabel;
  final String? totalDurationLabel;
  final VoidCallback? onElapsed;

  const VerifySessionBanner({
    super.key,
    required this.extended,
    required this.remainingSeconds,
    this.endsAtText,
    this.currentDurationLabel,
    this.totalDurationLabel,
    this.onElapsed,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return VerifyCountdown(
      initialSeconds: remainingSeconds,
      onElapsed: onElapsed,
      builder: (context, remaining) {
        if (extended) {
          return _buildExtended(context, scale, remaining ?? 0);
        }
        return _buildNormal(context, scale, remaining ?? 0);
      },
    );
  }

  Widget _header(
    BuildContext context,
    double scale, {
    required bool extended,
    required String title,
    String? subtitle,
  }) {
    final radius = extended
        ? const BorderRadius.vertical(top: Radius.circular(20))
        : BorderRadius.circular(20);
    return Container(
      width: double.infinity,
      height: (extended ? 47 : 70) * scale,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          colors: [Color(0x0F7AD3FF), Color(0x004FBAF0)],
        ),
        border: Border.all(color: const Color(0x337AD3FF), width: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          VerifyGradientText(
            title,
            gradient: VerifyGradients.greenText,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: verifyText(
              size: 18 * scale,
              weight: FontWeight.w700,
              height: 23 / 18,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 8 * scale),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w500,
                color: VerifyColors.muted,
                height: 15 / 12,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNormal(BuildContext context, double scale, int remaining) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          context,
          scale,
          extended: false,
          title: 'Your Session has been started',
          subtitle: 'Your session is now active.',
        ),
        SizedBox(height: 16 * scale),
        Container(
          width: double.infinity,
          height: 108 * scale,
          decoration: BoxDecoration(
            color: const Color(0x0D2BB673),
            borderRadius: BorderRadius.circular(20 * scale),
            border: Border.all(color: const Color(0x802BB673)),
            boxShadow: [
              BoxShadow(
                color: const Color(0x1F2BB673),
                blurRadius: 6 * scale,
                offset: Offset(1 * scale, 4 * scale),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                formatCountdown(remaining),
                style: verifyText(
                  size: 36 * scale,
                  weight: FontWeight.w700,
                  color: VerifyColors.white,
                  height: 45 / 36,
                ),
              ),
              SizedBox(height: 2 * scale),
              VerifyGradientText(
                remaining <= 0 ? 'Session ended' : 'Remaining',
                gradient: VerifyGradients.blueText,
                style: verifyText(
                  size: 16 * scale,
                  weight: FontWeight.w500,
                  height: 20 / 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExtended(BuildContext context, double scale, int remaining) {
    final showRows = currentDurationLabel != null || totalDurationLabel != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(
          context,
          scale,
          extended: true,
          title: 'Your Extended Session Active',
        ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            15 * scale,
            20 * scale,
            15 * scale,
            21 * scale,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20 * scale),
            gradient: VerifyGradients.redWash,
            border: Border.all(color: const Color(0x80FE464B), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0x1FFE585B),
                blurRadius: 6 * scale,
                offset: Offset(1 * scale, 4 * scale),
              ),
            ],
          ),
          child: Column(
            children: [
              VerifyGradientText(
                'Time Remaining',
                gradient: VerifyGradients.blueText,
                style: verifyText(
                  size: 16 * scale,
                  weight: FontWeight.w500,
                  height: 20 / 16,
                ),
              ),
              SizedBox(height: 6 * scale),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: verifyText(
                    size: 40 * scale,
                    weight: FontWeight.w700,
                    color: VerifyColors.white,
                    height: 45 / 40,
                  ),
                  children: [
                    TextSpan(text: formatCountdown(remaining)),
                    TextSpan(
                      text: ' mins',
                      style: verifyText(
                        size: 14 * scale,
                        weight: FontWeight.w500,
                        color: VerifyColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (remaining <= 0) ...[
                SizedBox(height: 4 * scale),
                Text(
                  'Session time is up',
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.red,
                  ),
                ),
              ],
              if (endsAtText != null && endsAtText!.trim().isNotEmpty) ...[
                SizedBox(height: 6 * scale),
                VerifyGradientText(
                  'Session ends at $endsAtText',
                  gradient: VerifyGradients.redText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: verifyText(
                    size: 16 * scale,
                    weight: FontWeight.w500,
                    height: 20 / 16,
                  ),
                ),
              ],
              if (showRows) ...[
                SizedBox(height: 6 * scale),
                Container(
                  height: 0.5,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0x00FFFFFF),
                        Color(0x80FFFFFF),
                        Color(0x00FFFFFF)
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 6 * scale),
                if (currentDurationLabel != null)
                  _durationRow(
                    context,
                    'Current Session Duration',
                    currentDurationLabel!,
                    VerifyColors.faint,
                  ),
                if (currentDurationLabel != null && totalDurationLabel != null)
                  SizedBox(height: 2 * scale),
                if (totalDurationLabel != null)
                  _durationRow(
                    context,
                    'Total Session Duration',
                    totalDurationLabel!,
                    VerifyColors.muted,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _durationRow(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    final scale = context.sportoScale;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: verifyText(
              size: 14 * scale,
              weight: FontWeight.w500,
              color: color,
              height: 18 / 14,
            ),
          ),
        ),
        SizedBox(width: 8 * scale),
        Text(
          value,
          style: verifyText(
            size: 14 * scale,
            weight: FontWeight.w500,
            color: color,
            height: 18 / 14,
          ),
        ),
      ],
    );
  }
}

/// Honest disabled reason for the extension Start action. Returns `null` when
/// [canStart] is true; the server flag always wins over advisory fields.
String? extensionStartDisabledReason({
  required bool canStart,
  required bool? windowExpired,
  required String? reviewReason,
  required bool? windowOpen,
  required bool? parentCompleted,
  required int? countdownRemaining,
}) {
  if (canStart) return null;
  final review = extensionReviewMessage(reviewReason);
  if (review != null) return review;
  if (windowExpired == true ||
      (countdownRemaining != null && countdownRemaining <= 0)) {
    return 'The extension start window has expired.';
  }
  if (windowOpen == false) {
    return 'The extension start window is not open yet.';
  }
  if (parentCompleted == false) {
    return 'The parent session must be completed before this extension starts.';
  }
  return 'Extended session start is not available right now.';
}

/// Start Extended Session card for linked child bookings (Figma 18/22/23
/// visual language). Calls [onStart] only while the server allows it.
class VerifyExtensionStartCard extends StatelessWidget {
  final bool canStart;
  final bool? windowOpen;
  final bool? windowExpired;
  final bool? parentCompleted;
  final String? reviewReason;
  final String? deadlineAt;
  final String? serverTime;
  final bool busy;
  final String? actionError;
  final VoidCallback? onStart;
  final VoidCallback? onElapsed;

  const VerifyExtensionStartCard({
    super.key,
    required this.canStart,
    this.windowOpen,
    this.windowExpired,
    this.parentCompleted,
    this.reviewReason,
    this.deadlineAt,
    this.serverTime,
    this.busy = false,
    this.actionError,
    this.onStart,
    this.onElapsed,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final initial = secondsUntilIso(deadlineAt, serverTime);
    return VerifyCountdown(
      initialSeconds: initial,
      onElapsed: onElapsed,
      builder: (context, remaining) {
        final effectiveExpired =
            windowExpired == true || (remaining != null && remaining <= 0);
        final reason = extensionStartDisabledReason(
          canStart: canStart,
          windowExpired: effectiveExpired ? true : windowExpired,
          reviewReason: reviewReason,
          windowOpen: windowOpen,
          parentCompleted: parentCompleted,
          countdownRemaining: remaining,
        );
        final enabled = canStart && reason == null && !busy && onStart != null;
        final deadlineLabel = formatIsoTime(null, localIso: deadlineAt);
        return Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            15 * scale,
            16 * scale,
            15 * scale,
            16 * scale,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20 * scale),
            gradient: const LinearGradient(
              colors: [Color(0x0F7AD3FF), Color(0x004FBAF0)],
            ),
            border: Border.all(color: const Color(0x337AD3FF), width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: VerifyGradientText(
                      'Extension Session',
                      gradient: VerifyGradients.greenText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: verifyText(
                        size: 18 * scale,
                        weight: FontWeight.w700,
                        height: 23 / 18,
                      ),
                    ),
                  ),
                  if (remaining != null) ...[
                    SizedBox(width: 8 * scale),
                    Text(
                      remaining <= 0
                          ? 'Window closed'
                          : formatCountdown(remaining),
                      style: verifyText(
                        size: 18 * scale,
                        weight: FontWeight.w700,
                        color: remaining <= 0
                            ? VerifyColors.red
                            : VerifyColors.white,
                      ),
                    ),
                  ],
                ],
              ),
              if (remaining != null && remaining > 0) ...[
                SizedBox(height: 4 * scale),
                Text(
                  'Start window closes in',
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.muted,
                  ),
                ),
              ] else if (deadlineLabel != null && !effectiveExpired) ...[
                SizedBox(height: 4 * scale),
                Text(
                  'Start window closes at $deadlineLabel',
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.muted,
                  ),
                ),
              ],
              SizedBox(height: 12 * scale),
              Center(
                child: VerifyPrimaryButton(
                  label: 'Start Extended Session',
                  enabled: enabled,
                  busy: busy,
                  onTap: enabled ? onStart : null,
                ),
              ),
              SizedBox(height: 8 * scale),
              Text(
                reason ?? 'No OTP is required to start the extension.',
                textAlign: TextAlign.center,
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w400,
                  color: reason == null ? VerifyColors.muted : VerifyColors.red,
                  height: 15 / 12,
                ),
              ),
              if (actionError != null && actionError!.trim().isNotEmpty) ...[
                SizedBox(height: 6 * scale),
                Text(
                  actionError!,
                  textAlign: TextAlign.center,
                  style: verifyText(
                    size: 12 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.error,
                    height: 15 / 12,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
