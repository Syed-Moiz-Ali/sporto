import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/before_toss_widgets.dart';
import '../widgets/verify/verify_captain_otp.dart';
import '../widgets/verify/verify_cards.dart';
import '../widgets/verify/verify_chrome.dart';
import '../widgets/verify/verify_match_mapper.dart';
import '../widgets/verify/verify_session.dart';
import '../widgets/verify/verify_tokens.dart';

enum _StartPhase {
  offline,
  extensionStart,
  bookingWaiting,
  bookingOtp,
  bookingInactive,
  captain,
  started,
  independent,
}

class _StartLoadData {
  const _StartLoadData({
    required this.match,
    this.matchResponse,
    this.readiness,
    this.bookingSession,
  });

  final BeforeTossMatch match;
  final RefereeMatchResponse? matchResponse;
  final RefereeMatchSessionResponse? readiness;
  final RefereeBookingSessionResponse? bookingSession;
}

class _PrimaryAction {
  const _PrimaryAction({
    required this.label,
    required this.enabled,
    this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback? onTap;
}

class _InfoCopy {
  const _InfoCopy({
    required this.title,
    required this.description,
    this.icon = Icons.info_outline_rounded,
    this.color = VerifyColors.green,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
}

/// Figma `51/52 Verify Teams – Start Match` (Captain OTP), `31 Verify Teams`
/// (original booking Start OTP) and the linked-extension Start gate.
///
/// Captain OTP is rendered only when the server returns
/// `captain_verification_required == true`; independent tournament matches
/// never show it (the backend returns 404 for `captains/verify` there).
class StartMatchScreen extends StatefulWidget {
  final BeforeTossMatch? match;
  final String? matchId;
  final String? bookingId;

  /// Explicit offline-entity mode (local match object, no server id).
  /// Tests set this; production always talks to the API via DI.
  final bool offline;

  /// Optional injection point for tests; production resolves DI.
  final RefereeRemoteDataSource? remoteDataSource;

  const StartMatchScreen({
    super.key,
    this.match,
    this.matchId,
    this.bookingId,
    this.offline = false,
    this.remoteDataSource,
  });

  @override
  State<StartMatchScreen> createState() => _StartMatchScreenState();
}

class _StartMatchScreenState extends State<StartMatchScreen> {
  final TextEditingController _otpAController = TextEditingController();
  final TextEditingController _otpBController = TextEditingController();
  final TextEditingController _bookingOtpController = TextEditingController();
  final FocusNode _otpAFocus = FocusNode();
  final FocusNode _otpBFocus = FocusNode();
  final FocusNode _bookingOtpFocus = FocusNode();

  _StartLoadData? _data;
  bool _loading = true;
  Object? _error;

  RefereeMatchSessionResponse? _readiness;
  RefereeBookingSessionResponse? _bookingSession;

  bool _verifyingA = false;
  bool _verifyingB = false;
  bool _verifyingBooking = false;
  bool _starting = false;
  bool _verifyingTeams = false;
  bool _startingExtension = false;

  String? _errorA;
  String? _errorB;
  String? _bookingOtpError;
  String? _actionError;
  String? _extensionError;

  RefereeRemoteDataSource get _remote =>
      widget.remoteDataSource ??
      DependencyInjector.instance.refereeRemoteDataSource;

  bool get _isOfflineEntityFlow => widget.offline;

  bool get _requiresCaptains => _readiness?.captainVerificationRequired == true;
  bool get _captainAVerified => _readiness?.captainA?.verified == true;
  bool get _captainBVerified => _readiness?.captainB?.verified == true;
  bool get _allCaptainsVerified => _captainAVerified && _captainBVerified;
  bool get _captainsComplete =>
      _allCaptainsVerified && _readiness?.captainVerificationComplete != false;

  String? get _matchId =>
      (_data?.match.matchId ?? widget.match?.matchId ?? widget.matchId)?.trim();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _otpAController.dispose();
    _otpBController.dispose();
    _bookingOtpController.dispose();
    _otpAFocus.dispose();
    _otpBFocus.dispose();
    _bookingOtpFocus.dispose();
    super.dispose();
  }

  Future<_StartLoadData> _fetch() async {
    if (_isOfflineEntityFlow) {
      return _StartLoadData(match: widget.match!);
    }
    final id = (widget.match?.matchId ?? widget.matchId)?.trim() ?? '';
    if (id.isEmpty) {
      throw const FormatException('Match id is missing.');
    }
    final remote = _remote;
    RefereeMatchResponse? response;
    BeforeTossMatch match;
    if (widget.match != null && widget.remoteDataSource != null) {
      match = widget.match!;
      try {
        response = await remote.showMyMatchData(id);
      } catch (_) {
        response = null;
      }
    } else {
      response = await remote.showMyMatchData(id);
      match = BeforeTossMatch.fromResponse(response);
    }

    RefereeMatchSessionResponse? readiness;
    try {
      readiness = await remote.getMatchReadiness(id);
    } catch (_) {
      try {
        readiness = await remote.getMatchSession(id);
      } catch (_) {
        readiness = null;
      }
    }

    final rawActive = response?.raw['active_service_booking_id'];
    final rawBooking = response?.raw['booking_id'];
    final bookingId = widget.bookingId?.trim().isNotEmpty == true
        ? widget.bookingId!.trim()
        : match.bookingId?.trim().isNotEmpty == true
            ? match.bookingId!.trim()
            : (rawActive is num ? rawActive.toInt().toString() : null) ??
                readiness?.activeServiceBookingId?.toString() ??
                readiness?.originalBookingId?.toString() ??
                (rawBooking is num ? rawBooking.toInt().toString() : null);

    RefereeBookingSessionResponse? booking;
    if (bookingId != null && bookingId.isNotEmpty) {
      try {
        booking = await remote.getBookingSession(bookingId);
      } catch (_) {
        booking = null;
      }
    }

    return _StartLoadData(
      match: match,
      matchResponse: response,
      readiness: readiness,
      bookingSession: booking,
    );
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await _fetch();
      if (!mounted) return;
      setState(() {
        _data = data;
        _readiness = data.readiness;
        _bookingSession = data.bookingSession;
        _loading = false;
        _error = null;
        _actionError = null;
        _extensionError = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (silent && _data != null) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  Future<void> _reloadReadinessSilently() async {
    final id = _matchId;
    if (id == null || id.isEmpty || _isOfflineEntityFlow) return;
    try {
      final updated = await _remote.getMatchReadiness(id);
      if (!mounted) return;
      setState(() => _readiness = updated);
    } catch (_) {
      // Keep the last server snapshot; the next action revalidates.
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _bookingIdForNavigation() {
    final fromBooking = _bookingSession?.bookingId.toString();
    if (fromBooking != null && fromBooking.isNotEmpty) return fromBooking;
    final fromWidget = widget.bookingId?.trim();
    if (fromWidget != null && fromWidget.isNotEmpty) return fromWidget;
    return _data?.match.bookingId?.trim();
  }

  void _openToss() {
    final id = _matchId;
    if (id == null || id.isEmpty) {
      _snack('Match id is missing.');
      return;
    }
    final bookingId = _bookingIdForNavigation();
    context.pushReplacement(
      '${AppRouter.conductTossRoute}?matchId=$id'
      '${bookingId == null || bookingId.isEmpty ? '' : '&bookingId=$bookingId'}',
    );
  }

  void _openScoring() {
    final id = _matchId;
    if (id == null || id.isEmpty) {
      _snack('Match id is missing.');
      return;
    }
    final bookingId = _bookingIdForNavigation();
    context.pushReplacement(
      '${AppRouter.liveScoringRoute}?matchId=$id'
      '${bookingId == null || bookingId.isEmpty ? '' : '&bookingId=$bookingId'}',
    );
  }

  Future<void> _verifyExtension() async {
    final session = _bookingSession;
    if (session == null || _startingExtension) return;
    if (session.canStartExtendedSession != true) return;
    setState(() {
      _startingExtension = true;
      _extensionError = null;
    });
    try {
      final updated = await _remote.startExtendedSession(session.bookingId);
      if (!mounted) return;
      setState(() {
        _bookingSession = updated;
        _startingExtension = false;
      });
      await _reloadReadinessSilently();
      if (mounted) _snack('Extended session started.');
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _startingExtension = false;
        _extensionError = verifyErrorMessage(error);
      });
      _snack('Unable to start extension: ${verifyErrorMessage(error)}');
    }
  }

  Future<void> _verifyBookingOtp() async {
    final booking = _bookingSession;
    if (booking == null || _verifyingBooking) return;
    final code = _bookingOtpController.text.trim();
    if (code.length != 6) {
      setState(() => _bookingOtpError = 'Enter the 6-digit Start OTP.');
      _bookingOtpFocus.requestFocus();
      return;
    }
    setState(() {
      _verifyingBooking = true;
      _bookingOtpError = null;
    });
    try {
      final updated = await _remote.verifyBookingStartOtp(
        booking.bookingId,
        otp: code,
      );
      if (!mounted) return;
      _bookingOtpController.clear();
      setState(() {
        _bookingSession = updated;
        _verifyingBooking = false;
        _bookingOtpError = null;
      });
      await _reloadReadinessSilently();
      if (mounted) _snack('Start OTP verified.');
    } catch (error) {
      if (!mounted) return;
      final message = verifyErrorMessage(error);
      setState(() {
        _verifyingBooking = false;
        _bookingOtpError = message;
      });
      _bookingOtpFocus.requestFocus();
    }
  }

  TextEditingController _captainController(String slot) =>
      slot == RefereeCaptainSlots.a ? _otpAController : _otpBController;

  FocusNode _captainFocus(String slot) =>
      slot == RefereeCaptainSlots.a ? _otpAFocus : _otpBFocus;

  void _setCaptainError(String slot, String? message) {
    if (slot == RefereeCaptainSlots.a) {
      _errorA = message;
    } else {
      _errorB = message;
    }
  }

  bool _captainVerifying(String slot) =>
      slot == RefereeCaptainSlots.a ? _verifyingA : _verifyingB;

  void _setCaptainVerifying(String slot, bool value) {
    if (slot == RefereeCaptainSlots.a) {
      _verifyingA = value;
    } else {
      _verifyingB = value;
    }
  }

  Future<void> _verifyCaptain(String slot) async {
    final id = _matchId;
    if (id == null || id.isEmpty) {
      _snack('Match id is missing.');
      return;
    }
    if (_isOfflineEntityFlow) return;
    if (_captainVerifying(slot)) return;
    final controller = _captainController(slot);
    final focus = _captainFocus(slot);
    final code = controller.text.trim();
    if (code.length != 6) {
      setState(() => _setCaptainError(slot, 'Enter the 6-digit OTP.'));
      focus.requestFocus();
      return;
    }
    setState(() {
      _setCaptainVerifying(slot, true);
      _setCaptainError(slot, null);
    });
    try {
      final updated = await _remote.verifyMatchCaptain(
        id,
        teamSlot: slot,
        otp: code,
      );
      if (!mounted) return;
      final verified = updated.captainForSlot(slot)?.verified == true;
      setState(() {
        _readiness = updated;
        _setCaptainVerifying(slot, false);
        if (verified) {
          controller.clear();
          _setCaptainError(slot, null);
        } else {
          _setCaptainError(slot, 'Captain verification was not confirmed.');
        }
      });
      if (verified) {
        focus.unfocus();
      }
    } catch (error) {
      if (!mounted) return;
      final message = verifyErrorMessage(error);
      setState(() {
        _setCaptainVerifying(slot, false);
        _setCaptainError(slot, message);
      });
    }
  }

  Future<void> _verifyTeamsAndGround() async {
    final id = _matchId;
    if (id == null || id.isEmpty || _verifyingTeams) return;
    setState(() {
      _verifyingTeams = true;
      _actionError = null;
    });
    try {
      final updated = await _remote.verifyMatchTeams(id);
      if (!mounted) return;
      setState(() {
        _readiness = updated;
        _verifyingTeams = false;
      });
      if (!updated.teamsVerified || !updated.groundReady) {
        setState(
            () => _actionError = 'The server did not confirm readiness yet.');
      }
    } catch (error) {
      if (!mounted) return;
      final message = verifyErrorMessage(error);
      setState(() {
        _verifyingTeams = false;
        _actionError = message;
      });
      _snack('Unable to verify teams: $message');
    }
  }

  Future<void> _startMatch() async {
    final id = _matchId;
    if (id == null || id.isEmpty || _starting) return;
    setState(() {
      _starting = true;
      _actionError = null;
    });
    try {
      final updated = await _remote.startMatchSession(id);
      if (!mounted) return;
      setState(() {
        _readiness = updated;
        _starting = false;
      });
      if (updated.isStarted) {
        _openScoring();
      } else {
        setState(() => _actionError =
            'Match did not start. Check readiness and try again.');
      }
    } catch (error) {
      if (!mounted) return;
      final message = verifyErrorMessage(error);
      setState(() {
        _starting = false;
        _actionError = message;
      });
      _snack('Unable to start match: $message');
    }
  }

  _StartPhase _resolvePhase() {
    if (_isOfflineEntityFlow) return _StartPhase.offline;
    final booking = _bookingSession;
    if (booking != null && booking.isChildExtension) {
      if (booking.isStarted || booking.isEnded) {
        return _StartPhase.started;
      }
      return _StartPhase.extensionStart;
    }
    if (booking != null &&
        !booking.isChildExtension &&
        !booking.isStarted &&
        !booking.isEnded) {
      final status = booking.bookingStatus?.toUpperCase();
      if (status == 'EXPIRED' || status == 'CANCELLED') {
        return _StartPhase.bookingInactive;
      }
      if (status == 'COMPLETED') return _StartPhase.started;
      return booking.canStartSession == true
          ? _StartPhase.bookingOtp
          : _StartPhase.bookingWaiting;
    }
    final matchStarted = _readiness?.isStarted == true ||
        _readiness?.isEnded == true ||
        _data?.matchResponse?.isCompleted == true;
    if (matchStarted) return _StartPhase.started;
    if (_requiresCaptains) return _StartPhase.captain;
    if (booking?.isStarted == true &&
        !_requiresCaptains &&
        _readiness == null) {
      return _StartPhase.started;
    }
    return _StartPhase.independent;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VerifyColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            VerifyHeader(
              title: 'Verify Teams',
              onBack: () {
                if (context.canPop()) context.pop();
              },
            ),
            Expanded(
              child: _loading
                  ? const VerifySkeleton()
                  : _error != null || _data == null
                      ? VerifyErrorView(
                          message: _error != null
                              ? verifyErrorMessage(_error!)
                              : 'Unable to load match details.',
                          onRetry: _load,
                        )
                      : _buildBody(context, _data!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, _StartLoadData data) {
    final scale = context.sportoScale;
    final phase = _resolvePhase();
    final match = data.match;
    final response = data.matchResponse;
    final booking = _bookingSession;
    final statusLabel = verifySessionStatusLabel(
      readiness: _readiness,
      bookingSession: booking,
      match: response,
    );
    final tournament = verifyTournamentTitle(response, match);
    final venue = verifyVenue(response, match);
    final customerName = verifyCustomerName(response, match);
    final ownerLabel = customerName ?? 'the booking owner';

    final children = <Widget>[
      VerifySportCard(
        sport: match.sport,
        code: match.code,
        sourceLabel: match.sourceLabel,
        statusLabel: statusLabel,
      ),
      SizedBox(height: 16 * scale),
    ];

    // Figma 51 (both captains pending) omits the match ticket; Figma 52
    // (one or both verified) includes it above the Start Session card.
    final showMatchTicket = (phase == _StartPhase.captain &&
            (_captainAVerified || _captainBVerified)) ||
        phase == _StartPhase.started ||
        phase == _StartPhase.independent ||
        phase == _StartPhase.offline ||
        phase == _StartPhase.bookingInactive;
    if (showMatchTicket && tournament != null) {
      children.add(
        VerifyMatchInfoCard(
          tournament: tournament,
          venue: venue ?? '',
          teamA: match.teamA,
          teamB: match.teamB,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    _PrimaryAction? action;
    _InfoCopy? info;

    switch (phase) {
      case _StartPhase.extensionStart:
        if (booking != null) {
          children.add(
            VerifyExtensionStartCard(
              canStart: booking.canStartExtendedSession == true,
              windowOpen: booking.extensionStartWindowOpen,
              windowExpired: booking.extensionStartWindowExpired,
              parentCompleted: booking.extensionParentServiceCompleted,
              reviewReason: booking.extensionStartReviewReason,
              deadlineAt: booking.extensionStartDeadlineAt,
              serverTime: booking.serverTime,
              busy: _startingExtension,
              actionError: _extensionError,
              onStart: booking.canStartExtendedSession == true
                  ? _verifyExtension
                  : null,
              onElapsed: () => _load(silent: true),
            ),
          );
        }
        break;

      case _StartPhase.bookingWaiting:
        children.add(
          VerifyStartSessionContainer(
            caption: 'Enter the 6-digit Start OTP shared by the booking owner.',
            cards: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14 * scale),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20 * scale),
                  gradient: const LinearGradient(
                    colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
                  ),
                  border: Border.all(
                    color: const Color(0x3364C6F7),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  'Waiting for the booking owner to issue a 6-digit Start OTP in their app.',
                  textAlign: TextAlign.center,
                  style: verifyText(
                    size: 13 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.muted,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        );
        info = const _InfoCopy(
          title: 'Waiting for Start OTP',
          description:
              'Reopen this screen after the owner issues and shares the Start OTP.',
          color: VerifyColors.amber,
        );
        action = const _PrimaryAction(
          label: 'Verify OTP & Continue',
          enabled: false,
        );
        break;

      case _StartPhase.bookingOtp:
        children.add(
          VerifyStartSessionContainer(
            caption: 'Enter the 6-digit Start OTP shared by the booking owner.',
            cards: [
              VerifyBookingOtpCard(
                ownerLabel: ownerLabel,
                controller: _bookingOtpController,
                focusNode: _bookingOtpFocus,
                errorText: _bookingOtpError,
                verifying: _verifyingBooking,
                enabled: booking?.canStartSession == true,
                onChanged: (_) => setState(() => _bookingOtpError = null),
                onSubmit: _verifyBookingOtp,
              ),
            ],
          ),
        );
        info = const _InfoCopy(
          title: 'OTPs required',
          description:
              'The Session can only start after OTP successfully verified.',
        );
        final digits = _bookingOtpController.text.trim().length == 6;
        action = _PrimaryAction(
          label: 'Verify OTP & Continue',
          enabled:
              digits && booking?.canStartSession == true && !_verifyingBooking,
          onTap: _verifyBookingOtp,
        );
        break;

      case _StartPhase.bookingInactive:
        info = _InfoCopy(
          title: 'Booking ${booking?.bookingStatus ?? 'inactive'}',
          description:
              'This booking can no longer be started from this screen.',
          color: VerifyColors.amber,
        );
        action = const _PrimaryAction(
          label: 'Verify OTP & Continue',
          enabled: false,
        );
        break;

      case _StartPhase.captain:
        final teamA = match.teamA;
        final teamB = match.teamB;
        final captainA = verifyCaptainName(
          response: response,
          display: match,
          slot: RefereeCaptainSlots.a,
        );
        final captainB = verifyCaptainName(
          response: response,
          display: match,
          slot: RefereeCaptainSlots.b,
        );
        children.add(
          VerifyStartSessionContainer(
            cards: [
              VerifyCaptainOtpCard(
                slot: RefereeCaptainSlots.a,
                teamName: teamA,
                captainName: captainA,
                controller: _otpAController,
                focusNode: _otpAFocus,
                verified: _captainAVerified,
                blockingReason: _readiness?.captainA?.blockingReason,
                errorText: _errorA,
                verifying: _verifyingA,
                onChanged: (_) => setState(() => _errorA = null),
                onSubmit: () => _verifyCaptain(RefereeCaptainSlots.a),
              ),
              VerifyCaptainOtpCard(
                slot: RefereeCaptainSlots.b,
                teamName: teamB,
                captainName: captainB,
                controller: _otpBController,
                focusNode: _otpBFocus,
                verified: _captainBVerified,
                blockingReason: _readiness?.captainB?.blockingReason,
                errorText: _errorB,
                verifying: _verifyingB,
                onChanged: (_) => setState(() => _errorB = null),
                onSubmit: () => _verifyCaptain(RefereeCaptainSlots.b),
              ),
            ],
          ),
        );
        final readiness = _readiness;
        final serviceBlocked = readiness?.serviceAuthorized == false;
        final teamsReady =
            readiness?.teamsVerified == true && readiness?.groundReady == true;
        final canStartMatch = readiness?.canStartMatch == true;
        final canStartToss = readiness?.canStartToss == true;

        info = _captainInfo(
          readiness: readiness,
          serviceBlocked: serviceBlocked,
          teamsReady: teamsReady,
          canStartMatch: canStartMatch,
          canStartToss: canStartToss,
        );

        if (_captainsComplete && teamsReady && !serviceBlocked) {
          if (canStartMatch) {
            action = _PrimaryAction(
              label: 'Verify OTP & Start Match',
              enabled: !_starting,
              onTap: _startMatch,
            );
          } else if (canStartToss) {
            action = _PrimaryAction(
              label: 'Continue to Toss',
              enabled: !_starting,
              onTap: _openToss,
            );
          } else {
            action = const _PrimaryAction(
              label: 'Verify OTP & Continue',
              enabled: false,
            );
          }
        } else {
          action = const _PrimaryAction(
            label: 'Verify OTP & Continue',
            enabled: false,
          );
        }
        break;

      case _StartPhase.started:
        info = _InfoCopy(
          title: (_readiness?.isEnded == true ||
                  _data?.matchResponse?.isCompleted == true)
              ? 'Session ended'
              : 'Session already started',
          description: 'Continue to scoring to use the live match state.',
        );
        action = _PrimaryAction(
          label: 'CONTINUE TO SCORING',
          enabled: _matchId != null && _matchId!.isNotEmpty,
          onTap: _openScoring,
        );
        break;

      case _StartPhase.independent:
        final readiness = _readiness;
        if (readiness == null) {
          info = const _InfoCopy(
            title: 'Readiness unavailable',
            description:
                'Match readiness could not be loaded from the server. Return to Verify Teams and retry.',
            color: VerifyColors.amber,
          );
          action = const _PrimaryAction(
            label: 'START MATCH',
            enabled: false,
          );
        } else if (!readiness.teamsVerified || !readiness.groundReady) {
          info = const _InfoCopy(
            title: 'Teams & ground not verified',
            description:
                'Confirm both team rosters and ground readiness before starting the match.',
            color: VerifyColors.amber,
          );
          action = _PrimaryAction(
            label: 'Verify Teams & Ground',
            enabled: !_verifyingTeams,
            onTap: _verifyTeamsAndGround,
          );
        } else if (readiness.serviceAuthorized == false) {
          info = const _InfoCopy(
            title: 'Service not active',
            description:
                'The booked service is not authorized right now. Start or resume the service before continuing.',
            icon: Icons.pause_circle_outline_rounded,
            color: VerifyColors.amber,
          );
          action = const _PrimaryAction(
            label: 'START MATCH',
            enabled: false,
          );
        } else if (readiness.canStartMatch == true) {
          info = const _InfoCopy(
            title: 'Ready to start',
            description:
                'Teams, ground and toss requirements are complete. Start the match when ready.',
          );
          action = _PrimaryAction(
            label: 'START MATCH',
            enabled: !_starting,
            onTap: _startMatch,
          );
        } else if (readiness.canStartToss == true) {
          info = const _InfoCopy(
            title: 'Toss required',
            description: 'Conduct the toss before starting the match.',
          );
          action = _PrimaryAction(
            label: 'Continue to Toss',
            enabled: !_starting,
            onTap: _openToss,
          );
        } else if (readiness.canStartMatch == false &&
            readiness.canStartToss == false) {
          info = const _InfoCopy(
            title: 'Start not available',
            description:
                'Match Start is not allowed yet. Complete the remaining readiness steps first.',
            color: VerifyColors.amber,
          );
          action = const _PrimaryAction(
            label: 'START MATCH',
            enabled: false,
          );
        } else {
          // Independent match contract: no can_start_* flags returned.
          final tossDone =
              readiness.tossOtpVerified || readiness.tossVerifiedAt != null;
          if (tossDone) {
            info = const _InfoCopy(
              title: 'Ready to start',
              description: 'Toss is complete. Start the match when ready.',
            );
            action = _PrimaryAction(
              label: 'START MATCH',
              enabled: !_starting,
              onTap: _startMatch,
            );
          } else {
            info = const _InfoCopy(
              title: 'Toss required',
              description: 'Conduct the toss before starting the match.',
            );
            action = _PrimaryAction(
              label: 'Conduct Toss',
              enabled: !_starting,
              onTap: _openToss,
            );
          }
        }
        break;

      case _StartPhase.offline:
        info = const _InfoCopy(
          title: 'Readiness unavailable',
          description:
              'This match was opened without a live API session. Load the match from the server to start it.',
          color: VerifyColors.amber,
        );
        action = const _PrimaryAction(
          label: 'START MATCH',
          enabled: false,
        );
        break;
    }

    if (info != null) {
      children.add(SizedBox(height: 16 * scale));
      children.add(
        VerifyInfoCard(
          title: info.title,
          description: info.description,
          icon: info.icon,
          iconColor: info.color,
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20 * scale,
              10 * scale,
              20 * scale,
              16 * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
        _buildBottomArea(context, phase, action),
      ],
    );
  }

  _InfoCopy _captainInfo({
    required RefereeMatchSessionResponse? readiness,
    required bool serviceBlocked,
    required bool teamsReady,
    required bool canStartMatch,
    required bool canStartToss,
  }) {
    if (serviceBlocked) {
      return const _InfoCopy(
        title: 'Service not active',
        description:
            'The booked service is not authorized right now. Start or resume the service before continuing.',
        icon: Icons.pause_circle_outline_rounded,
        color: VerifyColors.amber,
      );
    }
    if (!teamsReady) {
      return const _InfoCopy(
        title: 'Teams & ground not verified',
        description:
            'Verify teams and ground readiness before verifying the captains.',
        color: VerifyColors.amber,
      );
    }
    if (!_captainsComplete) {
      if (!_captainAVerified && !_captainBVerified) {
        return const _InfoCopy(
          title: 'Both OTPs are required',
          description:
              'The match can only start after both teams are successfully verified.',
        );
      }
      if (_allCaptainsVerified) {
        return const _InfoCopy(
          title: 'Captain verification incomplete',
          description:
              'The server has not marked both captain verifications complete yet.',
          color: VerifyColors.amber,
        );
      }
      return const _InfoCopy(
        title: "Haven't received the OTP?",
        description:
            'Ask the team captain to request a new code in the Sporto User app.',
      );
    }
    if (canStartMatch) {
      return const _InfoCopy(
        title: 'Ready to start',
        description: 'Both captains are verified. Start the match when ready.',
      );
    }
    if (canStartToss) {
      return const _InfoCopy(
        title: 'Toss required',
        description:
            'Both captains are verified. Conduct the toss to continue.',
      );
    }
    return const _InfoCopy(
      title: 'Match Start locked',
      description:
          'Captain verification is complete, but Toss and Match Start are not allowed by the server yet.',
      color: VerifyColors.amber,
    );
  }

  Widget _buildBottomArea(
    BuildContext context,
    _StartPhase phase,
    _PrimaryAction? action,
  ) {
    final scale = context.sportoScale;
    final isBusy = _starting ||
        _verifyingTeams ||
        (phase == _StartPhase.bookingOtp && _verifyingBooking);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: 4 * scale),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          8 * scale,
          20 * scale,
          4 * scale,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_actionError != null) ...[
              Text(
                _actionError!,
                textAlign: TextAlign.center,
                style: verifyText(
                  size: 12 * scale,
                  weight: FontWeight.w500,
                  color: VerifyColors.error,
                ),
              ),
              SizedBox(height: 6 * scale),
            ],
            if (action != null) ...[
              VerifyPrimaryButton(
                label: action.label,
                enabled: action.enabled,
                busy: isBusy && action.enabled,
                onTap: action.enabled ? action.onTap : null,
              ),
              SizedBox(height: 4 * scale),
            ],
            VerifyHelpLink(
              onTap: () => _showHelp(phase),
            ),
          ],
        ),
      ),
    );
  }

  void _showHelp(_StartPhase phase) {
    final content = switch (phase) {
      _StartPhase.captain =>
        'Ask each team captain to open their Sporto User app and request the '
            'captain OTP, or contact the organiser who booked the match. Each '
            'code expires after 10 minutes and allows five attempts.',
      _StartPhase.bookingOtp ||
      _StartPhase.bookingWaiting =>
        'Ask the booking owner to open their booking in the app and share the '
            '6-digit Start OTP. Referees cannot generate or read this code.',
      _StartPhase.extensionStart =>
        'Extended sessions start without an OTP. The child booking must be '
            'paid, accepted and inside its Start window with the original '
            'session completed.',
      _ => 'Contact the teams or the organiser for help with this match.',
    };
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: VerifyColors.cardRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Having trouble?',
          style: verifyText(size: 18, weight: FontWeight.w700),
        ),
        content: Text(
          content,
          style: verifyText(
            size: 13,
            weight: FontWeight.w400,
            color: VerifyColors.muted,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}
