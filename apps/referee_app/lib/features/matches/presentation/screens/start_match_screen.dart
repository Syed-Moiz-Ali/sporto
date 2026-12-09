import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/before_toss_widgets.dart';
import '../widgets/referee_request_widgets.dart';

/// Figma `02_Incoming-Requests-Details` & `03_Incoming-Requests-Details` —
/// "Start Match" dual-player OTP verification gate.
class StartMatchScreen extends StatefulWidget {
  final BeforeTossMatch? match;
  final String? matchId;
  final String? bookingId;

  const StartMatchScreen({
    super.key,
    this.match,
    this.matchId,
    this.bookingId,
  });

  @override
  State<StartMatchScreen> createState() => _StartMatchScreenState();
}

class _StartMatchScreenState extends State<StartMatchScreen> {
  late Future<({BeforeTossMatch match, RefereeMatchSessionResponse? session})>
      _future;
  final TextEditingController _otp1Controller = TextEditingController();
  final TextEditingController _otp2Controller = TextEditingController();
  final FocusNode _otp1Focus = FocusNode();
  final FocusNode _otp2Focus = FocusNode();
  bool _submitting = false;

  bool get _player1Verified => _otp1Controller.text.trim().length == 6;
  bool get _player2Verified => _otp2Controller.text.trim().length == 6;
  bool get _bothVerified => _player1Verified && _player2Verified;
  bool _isPartnerBooking(BeforeTossMatch match) =>
      match.sourceLabel.trim().toLowerCase() == 'by partner';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<({BeforeTossMatch match, RefereeMatchSessionResponse? session})>
      _load() async {
    final id = (widget.match?.matchId ?? widget.matchId)?.trim();
    BeforeTossMatch match;
    if (widget.match != null) {
      match = widget.match!;
    } else {
      if (id == null || id.isEmpty) {
        throw const FormatException('Match id is missing.');
      }
      final response = await DependencyInjector.instance.refereeRemoteDataSource
          .showMyMatchData(id);
      match = BeforeTossMatch.fromResponse(response);
    }
    RefereeMatchSessionResponse? session;
    final bookingId = _effectiveBookingId(match);
    if (bookingId != null && bookingId.isNotEmpty) {
      try {
        final booking = await DependencyInjector
            .instance.refereeRemoteDataSource
            .getBookingSession(bookingId);
        session = RefereeMatchSessionResponse(
          matchId: booking.matchId ?? 0,
          sessionStatus: booking.sessionStatus,
          startedAt: booking.startedAt,
          endedAt: booking.endedAt,
          startedVia: 'otp',
          otpVerified: booking.isStarted || booking.isEnded,
          teamsVerified: true,
          groundReady: true,
          tossOtpVerified: booking.tossVerifiedAt != null,
        );
      } catch (_) {
        // The OTP gate can still fall back to the API error on submit.
      }
    } else if (widget.match == null && id != null && id.isNotEmpty) {
      try {
        session = await DependencyInjector.instance.refereeRemoteDataSource
            .getMatchSession(id);
      } catch (_) {
        // The OTP gate can still fall back to the API error on submit.
      }
    }
    return (match: match, session: session);
  }

  @override
  void dispose() {
    _otp1Controller.dispose();
    _otp2Controller.dispose();
    _otp1Focus.dispose();
    _otp2Focus.dispose();
    super.dispose();
  }

  String? _effectiveBookingId(BeforeTossMatch? match) {
    final fromWidget = widget.bookingId?.trim();
    if (fromWidget != null && fromWidget.isNotEmpty) return fromWidget;
    final fromMatch = match?.bookingId?.trim();
    if (fromMatch != null && fromMatch.isNotEmpty) return fromMatch;
    return null;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onOtp1Changed() {
    setState(() {});
    if (_player1Verified && !_player2Verified) {
      _otp2Focus.requestFocus();
    }
  }

  Future<void> _verify(
    BeforeTossMatch match,
    RefereeMatchSessionResponse? session,
  ) async {
    final id = match.matchId ?? widget.matchId ?? '';
    if (id.isEmpty) {
      _snack('Match id is missing.');
      return;
    }
    if (_submitting) return;
    final bookingId = _effectiveBookingId(match);
    if (session?.sessionStatus == 'STARTED' || session?.isEnded == true) {
      _openScoring(id, bookingId: bookingId);
      return;
    }
    final isPartner = _isPartnerBooking(match);
    final otp1 = _otp1Controller.text.trim();
    final otp2 = _otp2Controller.text.trim();
    if (isPartner) {
      if (otp1.length != 6) {
        _snack('Enter the 6-digit match OTP.');
        _otp1Focus.requestFocus();
        return;
      }
    } else if (otp1.length != 6 || otp2.length != 6) {
      _snack('Enter the 6-digit OTP from both players.');
      if (otp1.length != 6) {
        _otp1Focus.requestFocus();
      } else {
        _otp2Focus.requestFocus();
      }
      return;
    }
    setState(() => _submitting = true);
    try {
      final remote = DependencyInjector.instance.refereeRemoteDataSource;
      if (bookingId != null && bookingId.isNotEmpty) {
        await remote.verifyBookingStartOtp(bookingId, otp: otp1);
      } else {
        await remote.startMatchSession(id, otp: otp1);
      }
      if (!mounted) return;
      if (bookingId != null &&
          bookingId.isNotEmpty &&
          session?.tossOtpVerified == true) {
        _openScoring(id, bookingId: bookingId);
      } else {
        _openToss(id, match, bookingId: bookingId);
      }
    } catch (error) {
      if (!mounted) return;
      _snack('Unable to start session: $error');
      _otp1Focus.requestFocus();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _openToss(String id, BeforeTossMatch match, {String? bookingId}) {
    final effectiveBookingId = bookingId ?? _effectiveBookingId(match);
    context.pushReplacement(
      '${AppRouter.conductTossRoute}?matchId=$id'
      '${effectiveBookingId == null || effectiveBookingId.isEmpty ? '' : '&bookingId=$effectiveBookingId'}',
      extra: match,
    );
  }

  void _openScoring(String id, {String? bookingId}) {
    final effectiveBookingId = bookingId ?? widget.bookingId?.trim();
    context.pushReplacement(
      '${AppRouter.liveScoringRoute}?matchId=$id'
      '${effectiveBookingId == null || effectiveBookingId.isEmpty ? '' : '&bookingId=$effectiveBookingId'}',
    );
  }

  void _showHelp() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1C2026),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Having trouble?',
          style: TextStyle(
            color: Color(0xFFFFFFFF),
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Ask both players or team captains to share their 6-digit Start '
          'OTP from the app, or contact the organiser in the partner app.',
          style: TextStyle(color: Color(0xFFA0A0A0), height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Scaffold(
      backgroundColor: const Color(0xFF090C10),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BeforeTossHeader(
              scale: scale,
              title: 'Start Match',
              subtitle: 'Match verification',
              onBack: () {
                if (context.canPop()) context.pop();
              },
            ),
            Expanded(
              child: FutureBuilder<
                  ({
                    BeforeTossMatch match,
                    RefereeMatchSessionResponse? session
                  })>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF2BB673),
                      ),
                    );
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return Center(
                      child: Padding(
                        padding: EdgeInsets.all(24 * scale),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Unable to load match details',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFFFFFFFF),
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 6 * scale),
                            Text(
                              snapshot.error?.toString() ?? '',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFFA0A0A0),
                                fontSize: 12 * scale,
                              ),
                            ),
                            SizedBox(height: 18 * scale),
                            FilledButton(
                              onPressed: () => setState(() {
                                _future = _load();
                              }),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final payload = snapshot.data!;
                  final match = payload.match;
                  final session = payload.session;
                  final alreadyStarted = session?.sessionStatus == 'STARTED' ||
                      session?.isEnded == true;
                  final skipOtp = alreadyStarted;
                  final isPartner = _isPartnerBooking(match);
                  return ScrollConfiguration(
                    behavior: ScrollConfiguration.of(context).copyWith(
                      scrollbars: false,
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        20 * scale,
                        10 * scale,
                        20 * scale,
                        40 * scale,
                      ),
                      child: Column(
                        children: [
                          BeforeTossSportCard(scale: scale, match: match),
                          SizedBox(height: 20 * scale),
                          BeforeTossMatchTicket(scale: scale, match: match),
                          SizedBox(height: 20 * scale),
                          if (!skipOtp && isPartner) ...[
                            _PartnerStartSessionCard(
                              scale: scale,
                              otpController: _otp1Controller,
                              otpFocus: _otp1Focus,
                              onChanged: () => setState(() {}),
                              onSubmitted: () => _verify(match, session),
                            ),
                            SizedBox(height: 20 * scale),
                            _PartnerOtpHelpCard(scale: scale),
                            SizedBox(height: 20 * scale),
                          ] else if (!skipOtp) ...[
                            _StartSessionCard(
                              scale: scale,
                              player1Name: match.displayPlayer1,
                              player2Name: match.displayPlayer2,
                              otp1Controller: _otp1Controller,
                              otp2Controller: _otp2Controller,
                              otp1Focus: _otp1Focus,
                              otp2Focus: _otp2Focus,
                              onOtp1Changed: _onOtp1Changed,
                              onOtp2Changed: () => setState(() {}),
                              onSubmitted: () => _verify(match, session),
                            ),
                            SizedBox(height: 20 * scale),
                            _OtpHelpCard(scale: scale),
                            SizedBox(height: 20 * scale),
                          ] else ...[
                            _StartedCard(
                              scale: scale,
                              isBooking: match.isBooking,
                              isEnded: session?.isEnded == true,
                            ),
                            SizedBox(height: 20 * scale),
                          ],
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10 * scale,
                              vertical: 10 * scale,
                            ),
                            child: skipOtp
                                ? BeforeTossPrimaryButton(
                                    scale: scale,
                                    label: _submitting
                                        ? 'Starting…'
                                        : 'CONTINUE TO SCORING',
                                    onTap: _submitting
                                        ? () {}
                                        : () => _verify(match, session),
                                  )
                                : isPartner
                                    ? BeforeTossPrimaryButton(
                                        scale: scale,
                                        label: _submitting
                                            ? 'Verifying…'
                                            : 'Verify OTP & Start Match',
                                        onTap: _submitting
                                            ? () {}
                                            : () => _verify(match, session),
                                      )
                                    : _bothVerified && !_submitting
                                        ? BeforeTossPrimaryButton(
                                            scale: scale,
                                            label: 'Verify OTP & Start Match',
                                            onTap: () =>
                                                _verify(match, session),
                                          )
                                        : _DisabledVerifyButton(
                                            scale: scale,
                                            label: _submitting
                                                ? 'Verifying…'
                                                : 'Verify OTP & Start Match',
                                            onTap: _submitting
                                                ? () {}
                                                : () =>
                                                    _verify(match, session),
                                          ),
                          ),
                          SizedBox(height: 16 * scale),
                          GestureDetector(
                            onTap: _showHelp,
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12 * scale,
                                vertical: 6 * scale,
                              ),
                              child: isPartner
                                  ? Text(
                                      'Having trouble?',
                                      style: TextStyle(
                                        fontSize: 14 * scale,
                                        fontWeight: FontWeight.w500,
                                        color: const Color(0xFFA0A0A0),
                                      ),
                                    )
                                  : Text.rich(
                                      TextSpan(
                                        text: 'Having trouble? ',
                                        style: TextStyle(
                                          fontSize: 14 * scale,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFFA0A0A0),
                                        ),
                                        children: const [
                                          TextSpan(
                                            text: 'Contact the teams',
                                            style: TextStyle(
                                              color: Color(0xFF4FBAF0),
                                            ),
                                          ),
                                        ],
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DisabledVerifyButton extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback onTap;

  const _DisabledVerifyButton({
    required this.scale,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48 * scale,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0x33373435),
          borderRadius: BorderRadius.circular(16 * scale),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0F000000),
              blurRadius: 12 * scale,
              offset: Offset(2 * scale, 8 * scale),
            ),
            BoxShadow(
              color: const Color(0x1A000000),
              blurRadius: 8 * scale,
              offset: Offset(0, 2 * scale),
            ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16 * scale,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF373435),
          ),
        ),
      ),
    );
  }
}

class _StartedCard extends StatelessWidget {
  final double scale;
  final bool isBooking;
  final bool isEnded;

  const _StartedCard({
    required this.scale,
    required this.isBooking,
    required this.isEnded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: const Color(0x0D2BB673),
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(color: const Color(0x802BB673), width: 0.8),
      ),
      child: Row(
        children: [
          Icon(
            isEnded ? Icons.flag_rounded : Icons.play_circle_fill_rounded,
            color: const Color(0xFF2BB673),
            size: 22 * scale,
          ),
          SizedBox(width: 10 * scale),
          Expanded(
            child: Text(
              isEnded
                  ? 'This session has ended. Open scoring for the result view.'
                  : isBooking
                      ? 'Standalone booking match — no session OTP required.'
                      : 'Session already started. Continue to scoring.',
              style: TextStyle(
                fontSize: 13 * scale,
                fontWeight: FontWeight.w500,
                color: const Color(0xFFA0A0A0),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PartnerStartSessionCard extends StatelessWidget {
  final double scale;
  final TextEditingController otpController;
  final FocusNode otpFocus;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _PartnerStartSessionCard({
    required this.scale,
    required this.otpController,
    required this.otpFocus,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        16 * scale,
        20 * scale,
        16 * scale,
        16 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0x0D2BB673),
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(color: const Color(0x802BB673), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0x332BB673),
            blurRadius: 10 * scale,
            offset: Offset(1 * scale, 4 * scale),
          ),
        ],
      ),
      child: Column(
        children: [
          RefereeGradientText(
            'Start Session?',
            gradient: const LinearGradient(
              colors: [Color(0xFF99FFA3), Color(0xFF68EE76)],
            ),
            style: TextStyle(
              fontSize: 18 * scale,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 10 * scale),
          Text(
            'Share this OTP with your referee to start the session.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w500,
              color: const Color(0xFFA0A0A0),
              height: 1.3,
            ),
          ),
          SizedBox(height: 24 * scale),
          RefereeGradientText(
            'Enter 6-digit match OTP',
            gradient: const LinearGradient(
              colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
            ),
            style: TextStyle(
              fontSize: 14 * scale,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 10 * scale),
          _OtpBoxes(
            scale: scale,
            controller: otpController,
            focusNode: otpFocus,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
        ],
      ),
    );
  }
}

class _PartnerOtpHelpCard extends StatelessWidget {
  final double scale;

  const _PartnerOtpHelpCard({required this.scale});

  @override
  Widget build(BuildContext context) {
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
          Icon(
            Icons.info_outline_rounded,
            size: 18 * scale,
            color: const Color(0xFF2BB673),
          ),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Haven't received the OTP?",
                  style: TextStyle(
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
                SizedBox(height: 4 * scale),
                Text(
                  'Ask the user or partner who booked you to open their '
                  'booking and show you the match OTP.',
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFA0A0A0),
                    height: 1.3,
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

class _StartSessionCard extends StatelessWidget {
  final double scale;
  final String player1Name;
  final String player2Name;
  final TextEditingController otp1Controller;
  final TextEditingController otp2Controller;
  final FocusNode otp1Focus;
  final FocusNode otp2Focus;
  final VoidCallback onOtp1Changed;
  final VoidCallback onOtp2Changed;
  final VoidCallback onSubmitted;

  const _StartSessionCard({
    required this.scale,
    required this.player1Name,
    required this.player2Name,
    required this.otp1Controller,
    required this.otp2Controller,
    required this.otp1Focus,
    required this.otp2Focus,
    required this.onOtp1Changed,
    required this.onOtp2Changed,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        14 * scale,
        14 * scale,
        14 * scale,
        10 * scale,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Color(0x0F7AD3FF), Color(0x004FBAF0)],
        ),
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(color: const Color(0x337AD3FF), width: 0.5 * scale),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14 * scale),
            child: Column(
              children: [
                RefereeGradientText(
                  'Start Session?',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF99FFA3), Color(0xFF68EE76)],
                  ),
                  style: TextStyle(
                    fontSize: 18 * scale,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8 * scale),
                Text(
                  'Collect the 6-digit OTP from both Player and enter it below.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFA0A0A0),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16 * scale),
          _PlayerOtpCard(
            scale: scale,
            playerName: player1Name,
            subtitle: 'Enter OTP shared by Player 1',
            controller: otp1Controller,
            focusNode: otp1Focus,
            autofocus: true,
            textInputAction: TextInputAction.next,
            onChanged: onOtp1Changed,
            onSubmitted: onSubmitted,
          ),
          SizedBox(height: 16 * scale),
          _PlayerOtpCard(
            scale: scale,
            playerName: player2Name,
            subtitle: 'Enter OTP shared by Player 2',
            controller: otp2Controller,
            focusNode: otp2Focus,
            autofocus: false,
            textInputAction: TextInputAction.done,
            onChanged: onOtp2Changed,
            onSubmitted: onSubmitted,
          ),
        ],
      ),
    );
  }
}

class _PlayerOtpCard extends StatelessWidget {
  final double scale;
  final String playerName;
  final String subtitle;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final TextInputAction textInputAction;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _PlayerOtpCard({
    required this.scale,
    required this.playerName,
    required this.subtitle,
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    required this.textInputAction,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final verified = controller.text.trim().length == 6;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: verified ? const Color(0x0D2BB673) : null,
        gradient: verified
            ? null
            : const LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
              ),
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: verified ? const Color(0x802BB673) : const Color(0x3364C6F7),
          width: (verified ? 1.0 : 0.5) * scale,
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
          Text(
            playerName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14 * scale,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFFFFFF),
            ),
          ),
          SizedBox(height: 2 * scale),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF666666),
            ),
          ),
          SizedBox(height: 12 * scale),
          _OtpBoxes(
            scale: scale,
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            textInputAction: textInputAction,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
          SizedBox(height: 12 * scale),
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 11 * scale,
                vertical: 6 * scale,
              ),
              decoration: BoxDecoration(
                color: verified
                    ? const Color(0x0F2BB673)
                    : const Color(0x0F666666),
                borderRadius: BorderRadius.circular(16 * scale),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (verified) ...[
                    Container(
                      width: 14 * scale,
                      height: 14 * scale,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF2BB673),
                          width: 1.2 * scale,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.check_rounded,
                          size: 9 * scale,
                          color: const Color(0xFF2BB673),
                        ),
                      ),
                    ),
                    SizedBox(width: 5 * scale),
                  ],
                  Flexible(
                    child: Text(
                      verified ? 'Otp Verified' : 'Enter Otp to verify',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14 * scale,
                        fontWeight: FontWeight.w500,
                        height: 1.15,
                        color: verified
                            ? const Color(0xFF2BB673)
                            : const Color(0xFF666666),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpBoxes extends StatelessWidget {
  final double scale;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final TextInputAction textInputAction;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _OtpBoxes({
    required this.scale,
    required this.controller,
    required this.focusNode,
    required this.autofocus,
    required this.textInputAction,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    final hasFocus = focusNode.hasFocus;
    final activeIndex = text.isEmpty ? 0 : (text.length - 1).clamp(0, 5);
    return SizedBox(
      height: 46 * scale,
      child: Stack(
        children: [
          Row(
            children: List.generate(6, (index) {
              final hasDigit = index < text.length;
              final active =
                  (hasFocus || text.isNotEmpty) && index == activeIndex;
              final showCursorBar =
                  hasFocus && index == text.length && text.length < 6;
              final char = hasDigit
                  ? text[index]
                  : showCursorBar
                      ? '|'
                      : '';
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index == 5 ? 0 : 8 * scale,
                  ),
                  child: Container(
                    height: 46 * scale,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14 * scale),
                      color: active
                          ? null
                          : hasDigit
                              ? const Color(0xFF1C2026)
                              : const Color(0x331C2026),
                      gradient: active
                          ? const LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
                            )
                          : null,
                      border: Border.all(
                        color: active
                            ? const Color(0xFF7AD3FF)
                            : const Color(0x80666666),
                        width: 0.5 * scale,
                      ),
                    ),
                    child: char.isEmpty
                        ? const SizedBox.shrink()
                        : Text(
                            char,
                            style: TextStyle(
                              fontSize: 16 * scale,
                              fontWeight: FontWeight.w700,
                              color: active && hasDigit
                                  ? const Color(0xFFFFFFFF)
                                  : const Color(0xFFA0A0A0),
                              height: 1.0,
                            ),
                          ),
                  ),
                ),
              );
            }),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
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
                onTap: onChanged,
                onChanged: (_) => onChanged(),
                onSubmitted: (_) => onSubmitted(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpHelpCard extends StatelessWidget {
  final double scale;

  const _OtpHelpCard({required this.scale});

  @override
  Widget build(BuildContext context) {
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
          Icon(
            Icons.info_outline_rounded,
            size: 18 * scale,
            color: const Color(0xFF2BB673),
          ),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Both OTPs are required',
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFFFFFF),
                  ),
                ),
                SizedBox(height: 2 * scale),
                Text(
                  'The match can only start after both teams are successfully verified.',
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFFA0A0A0),
                    height: 1.3,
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
