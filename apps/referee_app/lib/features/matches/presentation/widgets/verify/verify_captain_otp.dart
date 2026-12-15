import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ui_kit/ui_kit.dart';

import 'verify_tokens.dart';

/// Six 44×46 rounded OTP boxes backed by one hidden numeric TextField.
class VerifyOtpBoxes extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final bool enabled;
  final bool hasError;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final String semanticsLabel;
  final Key? fieldKey;

  const VerifyOtpBoxes({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.semanticsLabel,
    this.fieldKey,
    this.autofocus = false,
    this.enabled = true,
    this.hasError = false,
    this.textInputAction = TextInputAction.done,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final text = controller.text;
    final focused = focusNode.hasFocus;
    final activeIndex = text.isEmpty
        ? 0
        : text.length >= 6
            ? 5
            : text.length - 1;
    return SizedBox(
      height: 46 * scale,
      child: Stack(
        children: [
          Row(
            children: List.generate(6, (index) {
              final hasDigit = index < text.length;
              final active = focused && index == activeIndex;
              final showCursorBar =
                  focused && index == text.length && text.length < 6;
              final char = hasDigit
                  ? text[index]
                  : showCursorBar
                      ? '|'
                      : '';
              final emptyDim = !focused && !hasDigit;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: index == 5 ? 0 : 6 * scale),
                  child: Container(
                    height: 46 * scale,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14 * scale),
                      color: active || hasDigit || !emptyDim
                          ? VerifyColors.cardRaised
                          : const Color(0x331C2026),
                      gradient: active
                          ? const LinearGradient(
                              colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
                            )
                          : null,
                      border: Border.all(
                        color: active
                            ? VerifyColors.blue
                            : hasError
                                ? VerifyColors.error
                                : const Color(0x80666666),
                        width: 0.5,
                      ),
                    ),
                    child: char.isEmpty
                        ? const SizedBox.shrink()
                        : Text(
                            char,
                            style: verifyText(
                              size: 16 * scale,
                              weight: FontWeight.w700,
                              color: active
                                  ? VerifyColors.white
                                  : hasDigit
                                      ? VerifyColors.muted
                                      : VerifyColors.muted,
                              height: 20 / 16,
                            ),
                          ),
                  ),
                ),
              );
            }),
          ),
          if (enabled)
            Positioned.fill(
              child: Semantics(
                textField: true,
                label: semanticsLabel,
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    key: fieldKey,
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: autofocus,
                    showCursor: false,
                    enableInteractiveSelection: false,
                    keyboardType: TextInputType.number,
                    textInputAction: textInputAction,
                    maxLength: 6,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    style: const TextStyle(
                      color: Colors.transparent,
                      fontSize: 1,
                      height: 1,
                    ),
                    cursorColor: Colors.transparent,
                    decoration: const InputDecoration(
                      filled: false,
                      fillColor: Colors.transparent,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      counterText: '',
                      contentPadding: EdgeInsets.zero,
                      isCollapsed: true,
                    ),
                    onTap: () => onChanged?.call(controller.text),
                    onChanged: (value) => onChanged?.call(value),
                    onSubmitted: (_) => onSubmitted?.call(),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma 31 single Start OTP card (322×144): owner-issued Start OTP for an
/// original booking. Never used for linked extension children.
class VerifyBookingOtpCard extends StatelessWidget {
  final String ownerLabel;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? errorText;
  final bool verifying;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  const VerifyBookingOtpCard({
    super.key,
    required this.ownerLabel,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmit,
    this.errorText,
    this.verifying = false,
    this.enabled = true,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final digits = controller.text.trim();
    final canSubmit = enabled && !verifying && digits.length == 6;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        14 * scale,
        14 * scale,
        8 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * scale),
        gradient: const LinearGradient(
          colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
        ),
        border: Border.all(color: const Color(0x3364C6F7), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 15 * scale,
            child: Text(
              'Enter OTP shared by $ownerLabel',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w500,
                color: VerifyColors.white,
                height: 15 / 12,
              ),
            ),
          ),
          SizedBox(height: 12 * scale),
          VerifyOtpBoxes(
            controller: controller,
            focusNode: focusNode,
            fieldKey: const ValueKey('booking_start_otp'),
            semanticsLabel: 'Booking Start OTP',
            autofocus: autofocus,
            enabled: enabled,
            hasError: errorText != null,
            onChanged: onChanged,
            onSubmitted: canSubmit ? onSubmit : null,
          ),
          if (errorText != null && errorText!.trim().isNotEmpty) ...[
            SizedBox(height: 6 * scale),
            Text(
              errorText!,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w500,
                color: VerifyColors.error,
                height: 15 / 12,
              ),
            ),
          ],
          SizedBox(height: 5 * scale),
          Align(
            alignment: Alignment.centerRight,
            child: Semantics(
              container: true,
              button: true,
              enabled: canSubmit && !verifying,
              label: canSubmit ? 'Verify Start OTP' : 'Enter OTP to verify',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: canSubmit ? onSubmit : null,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  height: 44 * scale,
                  child: Center(
                    child: Container(
                      height: 30 * scale,
                      padding: EdgeInsets.symmetric(horizontal: 11 * scale),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: canSubmit
                            ? const Color(0x1F7AD3FF)
                            : const Color(0x0F666666),
                        borderRadius: BorderRadius.circular(16 * scale),
                        border: canSubmit
                            ? Border.all(
                                color: const Color(0x807AD3FF),
                                width: 0.5,
                              )
                            : null,
                      ),
                      child: verifying
                          ? Text(
                              'Verifying…',
                              style: verifyText(
                                size: 14 * scale,
                                weight: FontWeight.w500,
                                color: VerifyColors.muted,
                                height: 15 / 14,
                              ),
                            )
                          : canSubmit
                              ? VerifyGradientText(
                                  'Verify OTP',
                                  gradient: VerifyGradients.blueText,
                                  style: verifyText(
                                    size: 14 * scale,
                                    weight: FontWeight.w500,
                                    height: 15 / 14,
                                  ),
                                )
                              : Text(
                                  'Enter Otp to verify',
                                  style: verifyText(
                                    size: 14 * scale,
                                    weight: FontWeight.w500,
                                    color: VerifyColors.faint,
                                    height: 15 / 14,
                                  ),
                                ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma 51/52 team captain OTP card (322×162 when no error/captain extra).
class VerifyCaptainOtpCard extends StatelessWidget {
  final String slot;
  final String teamName;
  final String? captainName;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool verified;
  final String? blockingReason;
  final String? errorText;
  final bool verifying;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  const VerifyCaptainOtpCard({
    super.key,
    required this.slot,
    required this.teamName,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmit,
    this.captainName,
    this.verified = false,
    this.blockingReason,
    this.errorText,
    this.verifying = false,
    this.enabled = true,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final digits = controller.text.trim();
    final canSubmit = enabled && !verified && !verifying && digits.length == 6;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Team $slot captain verification',
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
          14 * scale,
          14 * scale,
          14 * scale,
          8 * scale,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20 * scale),
          color: verified ? const Color(0x0D2BB673) : null,
          gradient: verified
              ? null
              : const LinearGradient(
                  colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
                ),
          border: Border.all(
            color: verified ? const Color(0x802BB673) : const Color(0x3364C6F7),
            width: verified ? 1 : 0.5,
          ),
          boxShadow: verified
              ? [
                  BoxShadow(
                    color: const Color(0x1F2BB673),
                    blurRadius: 6 * scale,
                    offset: Offset(1 * scale, 4 * scale),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: 33 * scale),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    teamName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: verifyText(
                      size: 14 * scale,
                      weight: FontWeight.w600,
                      color: VerifyColors.white,
                      height: 18 / 14,
                    ),
                  ),
                  Text.rich(
                    TextSpan(
                      style: verifyText(
                        size: 12 * scale,
                        weight: FontWeight.w500,
                        color: VerifyColors.faint,
                        height: 15 / 12,
                      ),
                      children: [
                        const TextSpan(text: 'Enter OTP shared by '),
                        TextSpan(
                          text: captainName != null &&
                                  captainName!.trim().isNotEmpty
                              ? captainName!.trim()
                              : 'Team $slot captain',
                          style: verifyText(
                            size: 12 * scale,
                            weight: FontWeight.w500,
                            color: VerifyColors.muted,
                            height: 15 / 12,
                          ),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (blockingReason != null &&
                blockingReason!.trim().isNotEmpty) ...[
              SizedBox(height: 4 * scale),
              Text(
                blockingReason!.trim(),
                style: verifyText(
                  size: 11 * scale,
                  weight: FontWeight.w500,
                  color: VerifyColors.amber,
                  height: 14 / 11,
                ),
              ),
            ],
            SizedBox(height: 12 * scale),
            VerifyOtpBoxes(
              controller: controller,
              focusNode: focusNode,
              fieldKey: ValueKey('captain_otp_$slot'),
              semanticsLabel: 'Team $slot captain OTP',
              autofocus: autofocus,
              enabled: enabled && !verified,
              hasError: errorText != null,
              onChanged: onChanged,
              onSubmitted: canSubmit ? onSubmit : null,
            ),
            if (errorText != null && errorText!.trim().isNotEmpty) ...[
              SizedBox(height: 6 * scale),
              Text(
                errorText!,
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w500,
                  color: VerifyColors.error,
                  height: 15 / 12,
                ),
              ),
            ],
            SizedBox(height: 5 * scale),
            Align(
              alignment: Alignment.centerRight,
              child: verified
                  ? _verifiedPill(context)
                  : _verifyAction(context, canSubmit),
            ),
          ],
        ),
      ),
    );
  }

  Widget _verifiedPill(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      height: 30 * scale,
      padding: EdgeInsets.symmetric(horizontal: 11 * scale),
      decoration: BoxDecoration(
        color: const Color(0x0F2BB673),
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14 * scale,
            height: 14 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: VerifyColors.green, width: 1.2),
            ),
            child: Center(
              child: Icon(
                Icons.check_rounded,
                size: 9 * scale,
                color: VerifyColors.green,
              ),
            ),
          ),
          SizedBox(width: 5 * scale),
          Text(
            'Otp Verified',
            style: verifyText(
              size: 14 * scale,
              weight: FontWeight.w500,
              color: VerifyColors.green,
              height: 15 / 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _verifyAction(BuildContext context, bool canSubmit) {
    final scale = context.sportoScale;
    final pill = Container(
      height: 30 * scale,
      padding: EdgeInsets.symmetric(horizontal: 11 * scale),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: canSubmit ? const Color(0x1F7AD3FF) : const Color(0x0F666666),
        borderRadius: BorderRadius.circular(16 * scale),
        border: canSubmit
            ? Border.all(color: const Color(0x807AD3FF), width: 0.5)
            : null,
      ),
      child: verifying
          ? Text(
              'Verifying…',
              style: verifyText(
                size: 14 * scale,
                weight: FontWeight.w500,
                color: VerifyColors.muted,
                height: 15 / 14,
              ),
            )
          : canSubmit
              ? VerifyGradientText(
                  'Verify OTP',
                  gradient: VerifyGradients.blueText,
                  style: verifyText(
                    size: 14 * scale,
                    weight: FontWeight.w500,
                    height: 15 / 14,
                  ),
                )
              : Text(
                  'Enter Otp to verify',
                  style: verifyText(
                    size: 14 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.faint,
                    height: 15 / 14,
                  ),
                ),
    );
    return Semantics(
      container: true,
      button: true,
      enabled: canSubmit && !verifying,
      label: 'Verify Team $slot OTP',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: canSubmit ? onSubmit : null,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44 * scale,
          child: Center(child: pill),
        ),
      ),
    );
  }
}

/// Figma 51/52 "Start Session?" wrapper containing both captain cards.
class VerifyStartSessionContainer extends StatelessWidget {
  final String caption;
  final List<Widget> cards;

  const VerifyStartSessionContainer({
    super.key,
    required this.cards,
    this.caption =
        "Collect the 6-digit OTP from each team's representative and enter it below.",
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        14 * scale,
        14 * scale,
        9 * scale,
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
          VerifyGradientText(
            'Start Session?',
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
          SizedBox(height: 8 * scale),
          SizedBox(
            height: 30 * scale,
            child: Text(
              caption,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w500,
                color: VerifyColors.muted,
                height: 15 / 12,
              ),
            ),
          ),
          SizedBox(height: 16 * scale),
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) SizedBox(height: 16 * scale),
            cards[i],
          ],
        ],
      ),
    );
  }
}

/// Roster player row model for Figma 50 Verify Player.
class VerifyRosterPlayer {
  final String name;
  final bool isCaptain;
  final bool isLibero;

  const VerifyRosterPlayer(
    this.name, {
    this.isCaptain = false,
    this.isLibero = false,
  });
}

/// Figma 50 Verify Player roster card with Roster Confirmed control.
class VerifyTeamRosterCard extends StatelessWidget {
  final String teamName;
  final List<VerifyRosterPlayer> players;
  final bool confirmed;
  final bool locked;
  final VoidCallback? onToggle;

  const VerifyTeamRosterCard({
    super.key,
    required this.teamName,
    required this.players,
    required this.confirmed,
    this.locked = false,
    this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        14 * scale,
        14 * scale,
        10 * scale,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20 * scale),
        gradient: const LinearGradient(
          colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
        ),
        border: Border.all(color: const Color(0x3364C6F7), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            teamName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: verifyText(
              size: 16 * scale,
              weight: FontWeight.w600,
              color: VerifyColors.white,
              height: 20 / 16,
            ),
          ),
          SizedBox(height: 8 * scale),
          Container(
            height: 0.5,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0x80FFFFFF), Color(0x00FFFFFF)],
              ),
            ),
          ),
          SizedBox(height: 8 * scale),
          if (players.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8 * scale),
              child: Text(
                'Roster not provided by the server.',
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w500,
                  color: VerifyColors.muted,
                ),
              ),
            )
          else
            for (var i = 0; i < players.length; i++)
              Padding(
                padding: EdgeInsets.only(bottom: 6 * scale),
                child: _playerRow(context, i + 1, players[i]),
              ),
          SizedBox(height: 4 * scale),
          Align(
            alignment: Alignment.centerRight,
            child: _confirmButton(context),
          ),
        ],
      ),
    );
  }

  Widget _playerRow(
      BuildContext context, int index, VerifyRosterPlayer player) {
    final scale = context.sportoScale;
    final suffix = player.isCaptain
        ? ' (Captain)'
        : player.isLibero
            ? ' (Libero)'
            : '';
    return Text.rich(
      TextSpan(
        style: verifyText(
          size: 14 * scale,
          weight: FontWeight.w600,
          color: VerifyColors.muted,
          height: 18 / 14,
        ),
        children: [
          TextSpan(text: '$index. ${player.name}'),
          if (suffix.isNotEmpty)
            TextSpan(
              text: suffix,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w500,
                color: VerifyColors.green,
                height: 18 / 12,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _confirmButton(BuildContext context) {
    final scale = context.sportoScale;
    final active = confirmed;
    final radius = BorderRadius.circular(16 * scale);
    final visual = Container(
      height: 40 * scale,
      padding: EdgeInsets.symmetric(horizontal: 14 * scale),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: active
            ? const LinearGradient(
                colors: [VerifyColors.blue, VerifyColors.blueEnd],
              )
            : null,
        color: active ? null : const Color(0x80283040),
        border: active ? null : Border.all(color: const Color(0xFF283040)),
        boxShadow: active
            ? [
                BoxShadow(
                  color: const Color(0x1A64C6F7),
                  blurRadius: 8 * scale,
                  offset: Offset(1 * scale, 3 * scale),
                ),
                BoxShadow(
                  color: const Color(0x1A000000),
                  blurRadius: 8 * scale,
                  offset: Offset(0, 2 * scale),
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active)
            Container(
              width: 16 * scale,
              height: 16 * scale,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 11 * scale,
                color: VerifyColors.blueEnd,
              ),
            )
          else
            Container(
              width: 16 * scale,
              height: 16 * scale,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: VerifyColors.faint, width: 1),
              ),
            ),
          SizedBox(width: 8 * scale),
          Text(
            'Roster Confirmed',
            style: verifyText(
              size: 16 * scale,
              weight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? VerifyColors.white : VerifyColors.muted,
              height: 20 / 16,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      container: true,
      button: true,
      toggled: active,
      enabled: !locked,
      label: 'Roster Confirmed for $teamName',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: locked ? null : onToggle,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 44 * scale,
          child: Center(child: visual),
        ),
      ),
    );
  }
}
