import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:shared_domain/shared_domain.dart';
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

/// Figma `18/21/28/32/50 Verify Teams – Start Match` and the session-details
/// variants. New structure built from `widgets/verify/` regions; every value
/// comes from the match/readiness/booking-session APIs (no sample timers,
/// names, distances or OTPs).
class MatchVerificationScreen extends StatefulWidget {
  final String? matchId;
  final CricketMatchEntity? match;

  /// Optional injection point for tests; production resolves DI.
  final RefereeRemoteDataSource? remoteDataSource;

  const MatchVerificationScreen({
    super.key,
    this.matchId,
    this.match,
    this.remoteDataSource,
  });

  @override
  State<MatchVerificationScreen> createState() =>
      _MatchVerificationScreenState();
}

class _MatchVerificationData {
  const _MatchVerificationData({
    required this.match,
    this.matchResponse,
    this.readiness,
    this.bookingSession,
    this.originalBookingSession,
  });

  final BeforeTossMatch match;
  final RefereeMatchResponse? matchResponse;
  final RefereeMatchSessionResponse? readiness;
  final RefereeBookingSessionResponse? bookingSession;
  final RefereeBookingSessionResponse? originalBookingSession;

  _MatchVerificationData copyWith({
    RefereeMatchSessionResponse? readiness,
    RefereeBookingSessionResponse? bookingSession,
  }) {
    return _MatchVerificationData(
      match: match,
      matchResponse: matchResponse,
      readiness: readiness ?? this.readiness,
      bookingSession: bookingSession ?? this.bookingSession,
      originalBookingSession: originalBookingSession,
    );
  }
}

class _MatchVerificationScreenState extends State<MatchVerificationScreen> {
  _MatchVerificationData? _data;
  bool _loading = true;
  Object? _error;

  bool _teamAConfirmed = false;
  bool _teamBConfirmed = false;
  bool _groundReady = false;
  bool _submitting = false;
  bool _startingExtension = false;
  String? _actionError;
  String? _extensionError;

  RefereeRemoteDataSource? get _injected => widget.remoteDataSource;
  RefereeRemoteDataSource get _remote =>
      _injected ?? DependencyInjector.instance.refereeRemoteDataSource;

  /// Entity-backed legacy/test flow can run without network calls.
  bool get _isOfflineEntityFlow =>
      widget.match != null && widget.remoteDataSource == null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<_MatchVerificationData> _fetch() async {
    if (_isOfflineEntityFlow) {
      return _MatchVerificationData(
        match: BeforeTossMatch.fromEntity(widget.match!),
      );
    }
    final id = (widget.match?.id ?? widget.matchId)?.trim() ?? '';
    if (id.isEmpty) {
      throw const FormatException('Match id is missing.');
    }
    final remote = _remote;
    RefereeMatchResponse? response;
    BeforeTossMatch match;
    if (widget.match != null && widget.remoteDataSource != null) {
      match = BeforeTossMatch.fromEntity(widget.match!);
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

    RefereeBookingSessionResponse? booking;
    final rawActiveBooking = response?.raw['active_service_booking_id'];
    final rawBooking = response?.raw['booking_id'];
    final bookingId = readiness?.activeServiceBookingId ??
        (rawActiveBooking is num ? rawActiveBooking.toInt() : null) ??
        int.tryParse(match.bookingId ?? '') ??
        (rawBooking is num ? rawBooking.toInt() : null) ??
        readiness?.originalBookingId;
    if (bookingId != null) {
      try {
        booking = await remote.getBookingSession(bookingId);
      } catch (_) {
        booking = null;
      }
    }

    RefereeBookingSessionResponse? originalBooking;
    final rootBookingId =
        booking?.rootOriginalBookingId ?? readiness?.originalBookingId;
    if (booking?.isChildExtension == true &&
        rootBookingId != null &&
        rootBookingId != bookingId) {
      try {
        originalBooking = await remote.getBookingSession(rootBookingId);
      } catch (_) {
        originalBooking = null;
      }
    }

    return _MatchVerificationData(
      match: match,
      matchResponse: response,
      readiness: readiness,
      bookingSession: booking,
      originalBookingSession: originalBooking,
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
        _loading = false;
        _error = null;
        _actionError = null;
        _extensionError = null;
        _syncSelections(data);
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

  void _syncSelections(_MatchVerificationData data) {
    if (_isOfflineEntityFlow) {
      _teamAConfirmed = true;
      _teamBConfirmed = true;
      _groundReady = true;
      return;
    }
    final readiness = data.readiness;
    final teamsVerified = readiness?.teamsVerified == true;
    _teamAConfirmed = teamsVerified;
    _teamBConfirmed = teamsVerified;
    _groundReady = readiness?.groundReady == true;
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startExtension(_MatchVerificationData data) async {
    final session = data.bookingSession;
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
        _data = _data?.copyWith(bookingSession: updated);
        _startingExtension = false;
      });
      _snack('Extended session started.');
      _load(silent: true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _startingExtension = false;
        _extensionError = verifyErrorMessage(error);
      });
      _snack('Unable to start extension: ${verifyErrorMessage(error)}');
    }
  }

  Future<void> _continueToStartMatch(_MatchVerificationData data) async {
    if (_submitting) return;
    final id = data.match.matchId ?? widget.matchId ?? '';
    if (id.isEmpty) {
      _snack('Match id is missing.');
      return;
    }
    if (_isOfflineEntityFlow) {
      _openStartMatch(data);
      return;
    }
    final readiness = data.readiness;
    final alreadyVerified =
        readiness?.teamsVerified == true && readiness?.groundReady == true;
    if (!alreadyVerified) {
      setState(() {
        _submitting = true;
        _actionError = null;
      });
      try {
        final updated = await _remote.verifyMatchTeams(
          id,
          teamsVerified: true,
          groundReady: _groundReady,
        );
        if (!mounted) return;
        setState(() {
          _data = _data?.copyWith(readiness: updated);
          _syncSelections(_data!);
        });
        if (!updated.teamsVerified || !updated.groundReady) {
          setState(() {
            _actionError =
                'The server did not confirm teams and ground readiness.';
          });
          return;
        }
      } catch (error) {
        if (!mounted) return;
        final message = verifyErrorMessage(error);
        setState(() => _actionError = message);
        _snack('Unable to verify teams: $message');
        return;
      } finally {
        if (mounted) setState(() => _submitting = false);
      }
    }
    if (!mounted) return;
    _openStartMatch(_data ?? data);
  }

  void _openStartMatch(_MatchVerificationData data) {
    final id = data.match.matchId ?? widget.matchId ?? '';
    final bookingId = data.bookingSession?.bookingId.toString() ??
        data.match.bookingId?.trim();
    context.push(
      '${AppRouter.startMatchRoute}?matchId=$id'
      '${bookingId == null || bookingId.isEmpty ? '' : '&bookingId=$bookingId'}',
      extra: data.match,
    );
  }

  void _callCustomer(String? phone, String? name) {
    if (phone != null && phone.trim().isNotEmpty) {
      _snack('Call ${name ?? 'customer'}: ${phone.trim()}');
    } else {
      _snack('Phone number is not available for this booking.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isOfflineEntityFlow && widget.match != null
        ? 'Match Details'
        : 'Verify Teams';
    return Scaffold(
      backgroundColor: VerifyColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            VerifyHeader(
              title: title,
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

  Widget _buildBody(BuildContext context, _MatchVerificationData data) {
    final scale = context.sportoScale;
    final match = data.match;
    final response = data.matchResponse;
    final readiness = data.readiness;
    final booking = data.bookingSession;
    final originalBooking = data.originalBookingSession;

    final sessionStarted = readiness?.isStarted == true ||
        booking?.isStarted == true ||
        booking?.bookingStatus == 'ONGOING';
    final readinessRemaining =
        readiness?.serviceRemainingSeconds ?? readiness?.remainingSeconds;
    final remaining = booking?.remainingSeconds ?? readinessRemaining;
    final hasActiveSession = sessionStarted || remaining != null;
    final extended = booking?.isChildExtension == true ||
        readiness?.activeServiceIsExtension == true ||
        booking?.startAuthorizationMethod == 'LINKED_EXTENSION_START';

    final sourceLabel = match.sourceLabel;
    final statusLabel = verifySessionStatusLabel(
      readiness: readiness,
      bookingSession: booking,
      match: response,
    );
    final customerName = verifyCustomerName(response, match);
    final customerPhone = verifyCustomerPhone(response);
    final tournament = verifyTournamentTitle(
      response,
      match,
      allowDisplayFallback: _isOfflineEntityFlow,
    );
    final venue = verifyVenue(
      response,
      match,
      allowDisplayFallback: _isOfflineEntityFlow,
    );
    final location = verifyLocation(
      response,
      match,
      allowDisplayFallback: _isOfflineEntityFlow,
    );
    final distanceLabel = verifyDistanceLabel(response);

    final currentMinutes = minutesBetweenIso(
          booking?.scheduledStartAt,
          booking?.scheduledEndAt,
        ) ??
        booking?.durationMinutes;
    final originalMinutes = minutesBetweenIso(
          originalBooking?.scheduledStartAt,
          originalBooking?.scheduledEndAt,
        ) ??
        originalBooking?.durationMinutes;
    final currentDurationLabel = formatDurationHrCompact(
      extended ? (originalMinutes ?? currentMinutes) : currentMinutes,
    );
    final totalMinutes = extended && originalMinutes != null
        ? (currentMinutes ?? 0) + originalMinutes
        : currentMinutes;
    final totalDurationLabel = formatTotalDurationMinutes(totalMinutes);

    final endsAtText = _endsAtText(booking, readiness, remaining);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              20 * scale,
              10 * scale,
              20 * scale,
              24 * scale,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VerifySportCard(
                  sport: match.sport,
                  code: match.code,
                  sourceLabel: sourceLabel,
                  statusLabel: statusLabel,
                ),
                SizedBox(height: 16 * scale),
                if (hasActiveSession)
                  ..._activeSessionChildren(
                    context,
                    data,
                    extended: extended,
                    remaining: remaining,
                    sessionStarted: sessionStarted,
                    endsAtText: endsAtText,
                    currentDurationLabel: currentDurationLabel,
                    totalDurationLabel: totalDurationLabel,
                    venue: venue,
                    location: location,
                    distanceLabel: distanceLabel,
                    customerName: customerName,
                    customerPhone: customerPhone,
                  )
                else
                  ..._verificationChildren(
                    context,
                    data,
                    tournament: tournament,
                    venue: venue,
                    teamA: match.teamA,
                    teamB: match.teamB,
                  ),
              ],
            ),
          ),
        ),
        if (!hasActiveSession) _buildBottomAction(context, data),
      ],
    );
  }

  String? _endsAtText(
    RefereeBookingSessionResponse? booking,
    RefereeMatchSessionResponse? readiness,
    int? remaining,
  ) {
    final direct = formatIsoTime(
      booking?.scheduledEndAt,
      localIso: booking?.scheduledEndLocal,
    );
    if (direct != null) return direct;
    final server = booking?.serverTime ?? readiness?.serverTime;
    final parsedServer = DateTime.tryParse(server?.trim() ?? '');
    if (parsedServer != null && remaining != null) {
      final end = parsedServer.toUtc().add(Duration(seconds: remaining));
      return formatIsoTime(end.toIso8601String());
    }
    return null;
  }

  List<Widget> _activeSessionChildren(
    BuildContext context,
    _MatchVerificationData data, {
    required bool extended,
    required int? remaining,
    required bool sessionStarted,
    required String? endsAtText,
    required String? currentDurationLabel,
    required String? totalDurationLabel,
    required String? venue,
    required String? location,
    required String? distanceLabel,
    required String? customerName,
    required String? customerPhone,
  }) {
    final scale = context.sportoScale;
    final children = <Widget>[];
    if (remaining != null) {
      children.add(
        VerifySessionBanner(
          extended: extended,
          remainingSeconds: remaining,
          endsAtText: endsAtText,
          currentDurationLabel: currentDurationLabel,
          totalDurationLabel: totalDurationLabel,
          onElapsed: () => _load(silent: true),
        ),
      );
    } else {
      children.add(
        VerifyInfoCard(
          title: extended
              ? 'Your Extended Session Active'
              : 'Your Session has been started',
          description: 'Remaining time is not reported by the server.',
          icon: Icons.play_circle_fill_rounded,
        ),
      );
    }
    if (data.readiness?.serviceAuthorized == false) {
      children.add(SizedBox(height: 16 * scale));
      children.add(
        const VerifyInfoCard(
          title: 'Service not active',
          description:
              'The booked service is not authorized right now. Scoring is paused until an active service resumes.',
          icon: Icons.pause_circle_outline_rounded,
          iconColor: VerifyColors.amber,
        ),
      );
    }
    if (customerName != null && customerName.trim().isNotEmpty) {
      children.add(SizedBox(height: 16 * scale));
      children.add(
        VerifyBookedByCard(
          customerName: customerName.trim(),
          onCall: () => _callCustomer(customerPhone, customerName),
        ),
      );
    }
    final hasVenue = venue != null && venue.trim().isNotEmpty;
    final hasLocation = location != null && location.trim().isNotEmpty;
    if (hasVenue || hasLocation) {
      children.add(SizedBox(height: 16 * scale));
      children.add(
        VerifyLocationCard(
          venue: venue ?? '',
          location: location ?? '',
          distanceLabel: distanceLabel,
        ),
      );
    }
    final match = data.match;
    children.add(SizedBox(height: 16 * scale));
    children.add(
      VerifyBookingDetailsCard(
        date: match.dateText,
        startTime: match.startTimeText,
        duration: match.durationText,
      ),
    );
    return children;
  }

  List<Widget> _verificationChildren(
    BuildContext context,
    _MatchVerificationData data, {
    required String? tournament,
    required String? venue,
    required String teamA,
    required String teamB,
  }) {
    final scale = context.sportoScale;
    final children = <Widget>[];
    if (tournament != null && tournament.trim().isNotEmpty) {
      children.add(
        VerifyMatchInfoCard(
          tournament: tournament,
          venue: venue ?? '',
          teamA: teamA,
          teamB: teamB,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    final booking = data.bookingSession;
    if (booking != null &&
        booking.isChildExtension &&
        !booking.isStarted &&
        booking.bookingStatus != 'CANCELLED') {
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
              ? () => _startExtension(data)
              : null,
          onElapsed: () => _load(silent: true),
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    final readiness = data.readiness;
    final serviceBlocked = readiness?.serviceAuthorized == false;
    if (serviceBlocked) {
      children.add(
        const VerifyInfoCard(
          title: 'Service not active',
          description:
              'Start the booking service session before verifying teams and starting the match.',
          icon: Icons.pause_circle_outline_rounded,
          iconColor: VerifyColors.amber,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    if (!_isOfflineEntityFlow) {
      final serverVerified = readiness?.teamsVerified == true;
      final rosterA = verifyRosterForSlot(data.matchResponse, 'A');
      final rosterB = verifyRosterForSlot(data.matchResponse, 'B');
      final captainA = verifyCaptainName(
        response: data.matchResponse,
        display: data.match,
        slot: 'A',
      );
      final captainB = verifyCaptainName(
        response: data.matchResponse,
        display: data.match,
        slot: 'B',
      );
      final playersA = rosterA.isNotEmpty
          ? rosterA
          : (captainA != null
              ? [VerifyRosterPlayer(captainA, isCaptain: true)]
              : const <VerifyRosterPlayer>[]);
      final playersB = rosterB.isNotEmpty
          ? rosterB
          : (captainB != null
              ? [VerifyRosterPlayer(captainB, isCaptain: true)]
              : const <VerifyRosterPlayer>[]);
      children.add(
        VerifyTeamRosterCard(
          teamName: teamA,
          players: playersA,
          confirmed: _teamAConfirmed,
          locked: serverVerified,
          onToggle: () => setState(() => _teamAConfirmed = !_teamAConfirmed),
        ),
      );
      children.add(SizedBox(height: 16 * scale));
      children.add(
        VerifyTeamRosterCard(
          teamName: teamB,
          players: playersB,
          confirmed: _teamBConfirmed,
          locked: serverVerified,
          onToggle: () => setState(() => _teamBConfirmed = !_teamBConfirmed),
        ),
      );
      if (readiness?.groundReady != true) {
        children.add(SizedBox(height: 12 * scale));
        children.add(_GroundReadyToggle(
          value: _groundReady,
          onChanged: (value) => setState(() => _groundReady = value),
        ));
      }
    }

    if (_actionError != null) {
      children.add(SizedBox(height: 12 * scale));
      children.add(
        Text(
          _actionError!,
          textAlign: TextAlign.center,
          style: verifyText(
            size: 12 * scale,
            weight: FontWeight.w500,
            color: VerifyColors.error,
          ),
        ),
      );
    }
    return children;
  }

  Widget _buildBottomAction(
    BuildContext context,
    _MatchVerificationData data,
  ) {
    final scale = context.sportoScale;
    final readiness = data.readiness;
    final serverVerified =
        readiness?.teamsVerified == true && readiness?.groundReady == true;
    final serviceBlocked = readiness?.serviceAuthorized == false;
    final rostersReady =
        serverVerified || (_teamAConfirmed && _teamBConfirmed && _groundReady);
    final canContinue = _isOfflineEntityFlow ||
        (!serviceBlocked && rostersReady && !_submitting);
    String? reason;
    if (!_isOfflineEntityFlow && !canContinue && !_submitting) {
      if (serviceBlocked) {
        reason = 'Start the booking service session before continuing.';
      } else if (!_teamAConfirmed || !_teamBConfirmed) {
        reason = 'Confirm both team rosters to continue.';
      } else if (!_groundReady && readiness?.groundReady != true) {
        reason = 'Mark the ground ready to continue.';
      }
    }
    final label = _isOfflineEntityFlow || serverVerified
        ? 'START MATCH'
        : 'Teams Ready, Continue';
    return VerifyBottomAction(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (reason != null) ...[
            Text(
              reason,
              textAlign: TextAlign.center,
              style: verifyText(
                size: 12 * scale,
                weight: FontWeight.w400,
                color: VerifyColors.muted,
              ),
            ),
            SizedBox(height: 6 * scale),
          ],
          VerifyPrimaryButton(
            label: label,
            enabled: canContinue,
            busy: _submitting,
            onTap: canContinue ? () => _continueToStartMatch(data) : null,
          ),
        ],
      ),
    );
  }
}

class _GroundReadyToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _GroundReadyToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Semantics(
      container: true,
      button: true,
      toggled: value,
      label: 'Ground ready',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44 * scale,
          padding: EdgeInsets.symmetric(horizontal: 12 * scale),
          decoration: BoxDecoration(
            color: const Color(0x6612161C),
            borderRadius: BorderRadius.circular(14 * scale),
          ),
          child: Row(
            children: [
              Container(
                width: 18 * scale,
                height: 18 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: value ? VerifyColors.green : Colors.transparent,
                  border: value
                      ? null
                      : Border.all(color: VerifyColors.faint, width: 1),
                ),
                child: value
                    ? Icon(
                        Icons.check_rounded,
                        size: 12 * scale,
                        color: VerifyColors.background,
                      )
                    : null,
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: Text(
                  'Ground ready',
                  style: verifyText(
                    size: 13 * scale,
                    weight: FontWeight.w500,
                    color: VerifyColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
