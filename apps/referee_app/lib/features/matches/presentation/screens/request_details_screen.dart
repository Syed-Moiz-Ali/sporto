// Figma Incoming Requests Details (08) + state variants (14/16/17/107/109).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../../../core/match_request/match_request_refresh.dart';
import '../widgets/requests/decline_request_sheet.dart';
import '../widgets/requests/request_flow_helpers.dart';
import '../widgets/requests/request_state_views.dart';
import '../widgets/requests/request_tokens.dart';
import '../widgets/requests/requests_regions.dart';

class RequestDetailsScreen extends StatefulWidget {
  final RefereeMatchRequestResponse? request;
  final String? requestId;
  final Future<void> Function(
    RefereeMatchRequestResponse request,
    String reason,
  )? declineRequest;
  final VoidCallback? onStartExtendedSession;

  const RequestDetailsScreen({
    super.key,
    this.request,
    this.requestId,
    this.declineRequest,
    this.onStartExtendedSession,
  });

  @override
  State<RequestDetailsScreen> createState() => _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends State<RequestDetailsScreen> {
  late Future<RefereeMatchRequestResponse?> _future;
  bool _declining = false;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _future = Future.value(widget.request);
    if (widget.request == null && widget.requestId != null) {
      _future = _load();
    }
  }

  Future<RefereeMatchRequestResponse?> _load() async {
    try {
      return await _remote.getBookingRequestData(widget.requestId!);
    } catch (_) {}
    final requests = await _remote.listMatchRequestsData();
    final id = widget.requestId;
    for (final request in requests) {
      if ('${request.assignmentId ?? request.id}' == '$id') return request;
    }
    return null;
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _accept(RefereeMatchRequestResponse request) async {
    await context.push(
      '${AppRouter.acceptBookingRoute}?requestId=${request.assignmentId ?? request.id}',
      extra: request,
    );
  }

  Future<void> _decline(RefereeMatchRequestResponse request) async {
    final result = await showDeclineRequestSheet(context, request: request);
    if (result == null || !mounted) return;
    setState(() => _declining = true);
    try {
      final id = request.assignmentId ?? request.id;
      final callback = widget.declineRequest;
      if (callback != null) {
        await callback(request, result.reason);
      } else if (request.isBooking) {
        await _remote.rejectBookingRequest(id, reason: result.reason);
      } else {
        await _remote.rejectMatchRequest(id, reason: result.reason);
      }
      MatchRequestRefresh.bump();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request declined.')),
      );
      if (context.canPop()) context.pop();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to decline request. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _declining = false);
    }
  }

  Future<void> _startExtended(RefereeMatchRequestResponse request) async {
    final callback = widget.onStartExtendedSession;
    if (callback != null) {
      callback();
      return;
    }
    final raw = request.raw;
    final bookingId = raw['booking_id'] ?? request.id;
    final matchId = request.bookingMatchId;
    await context.push(
      '${AppRouter.bookingSessionRoute}?bookingId=$bookingId'
      '${matchId == null || matchId.isEmpty ? '' : '&matchId=$matchId'}',
    );
  }

  String _titleFor(RefereeMatchRequestResponse? request) {
    if (request == null) return 'Request Details';
    final info = RequestFlowInfo.from(request);
    switch (info.state) {
      case RequestFlowState.pending:
        return 'Request Details';
      case RequestFlowState.extensionPending:
      case RequestFlowState.expired:
      case RequestFlowState.declined:
      case RequestFlowState.cancelled:
        return 'Booking Details';
      case RequestFlowState.extensionAccepted:
        return 'Match Details';
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Scaffold(
      backgroundColor: RequestTokens.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<RefereeMatchRequestResponse?>(
          future: _future,
          builder: (context, snapshot) {
            final request = snapshot.data;
            return Column(
              children: [
                RequestHeader(
                  scale: scale,
                  title: _titleFor(request),
                  onBack: () => context.pop(),
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return RequestDetailsSkeleton(scale: scale);
                      }
                      if (snapshot.hasError) {
                        return RequestMissingState(
                          scale: scale,
                          title: "Couldn't load request",
                          message: 'Check your connection and try again.',
                          onRetry: widget.requestId != null ? _retry : null,
                        );
                      }
                      if (request == null) {
                        return RequestMissingState(
                          scale: scale,
                          title: 'Request not found',
                          message: 'This request is no longer available.',
                        );
                      }
                      return _RequestDetailsBody(
                        scale: scale,
                        request: request,
                        declining: _declining,
                        onAccept: () => _accept(request),
                        onDecline: () => _decline(request),
                        onStartExtended: () => _startExtended(request),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RequestDetailsBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final bool declining;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onStartExtended;

  const _RequestDetailsBody({
    required this.scale,
    required this.request,
    required this.declining,
    required this.onAccept,
    required this.onDecline,
    required this.onStartExtended,
  });

  @override
  Widget build(BuildContext context) {
    final info = RequestFlowInfo.from(request);
    switch (info.state) {
      case RequestFlowState.pending:
        return _PendingDetailsBody(
          scale: scale,
          request: request,
          info: info,
          declining: declining,
          onAccept: onAccept,
          onDecline: onDecline,
        );
      case RequestFlowState.extensionPending:
        return _ExtensionPendingBody(
          scale: scale,
          request: request,
          info: info,
          declining: declining,
          onAccept: onAccept,
          onDecline: onDecline,
        );
      case RequestFlowState.extensionAccepted:
        return _ExtensionAcceptedBody(
          scale: scale,
          request: request,
          info: info,
          onStartExtended: onStartExtended,
        );
      case RequestFlowState.expired:
      case RequestFlowState.declined:
      case RequestFlowState.cancelled:
        return _TerminalDetailsBody(
          scale: scale,
          request: request,
          info: info,
        );
    }
  }
}

class _PendingDetailsBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final RequestFlowInfo info;
  final bool declining;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _PendingDetailsBody({
    required this.scale,
    required this.request,
    required this.info,
    required this.declining,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final showActions = info.showAccept || info.showDecline;
    return SingleChildScrollView(
      key: const ValueKey('request_details_scroll'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        10 * scale,
        20 * scale,
        40 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RequestSportHeader(
            scale: scale,
            sport: requestSportLabel(request),
            code: requestCodeLabel(request),
            sourceLabel: requestSourceLabelStrict(request),
            clock: requestClockLabel(request),
          ),
          SizedBox(height: 20 * scale),
          RequestBookedByCard(
            scale: scale,
            customerName: requestCustomerLabel(request),
            statusText: info.statusLabel,
          ),
          SizedBox(height: 20 * scale),
          if (requestTournamentLabel(request).isNotEmpty ||
              requestVenueLabel(request).isNotEmpty ||
              requestLocationLabel(request).isNotEmpty)
            RequestVenueLocationCard(
              scale: scale,
              tournament: requestTournamentLabel(request),
              venue: requestVenueLabel(request),
              location: requestLocationLabel(request),
              distanceLabel: requestDistanceLabel(request),
            ),
          if (requestTournamentLabel(request).isNotEmpty ||
              requestVenueLabel(request).isNotEmpty ||
              requestLocationLabel(request).isNotEmpty)
            SizedBox(height: 20 * scale),
          RequestBookingDetailsCard(
            scale: scale,
            date: requestDateLabel(request),
            startTime: requestStartTimeLabel(request),
            duration: requestDurationLabel(request),
          ),
          SizedBox(height: 20 * scale),
          RequestStatusEarningsCard(
            scale: scale,
            status: info.statusLabel,
            earnings: requestFeeLabel(request),
          ),
          SizedBox(height: 10 * scale),
          RequestResponsibilitiesCard(scale: scale),
          SizedBox(height: 10 * scale),
          RequestPaymentNoteCard(scale: scale),
          if (showActions) ...[
            SizedBox(height: 20 * scale),
            RequestActionButtons(
              scale: scale,
              primaryLabel: info.showAccept ? 'Accept' : null,
              onPrimary: info.showAccept ? onAccept : null,
              primaryKey: const ValueKey('request_details_accept'),
              secondaryLabel: info.showDecline ? 'Decline' : null,
              onSecondary: info.showDecline ? onDecline : null,
              secondaryKey: const ValueKey('request_details_decline'),
              busy: declining,
            ),
          ],
        ],
      ),
    );
  }
}

class _ExtensionPendingBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final RequestFlowInfo info;
  final bool declining;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _ExtensionPendingBody({
    required this.scale,
    required this.request,
    required this.info,
    required this.declining,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final durationValue = formatExtensionMinutesLabel(info.extensionMinutes);
    final currentSession = formatCurrentSessionLabel(
      info.currentSessionMinutes,
    );
    final totalSession = formatTotalSessionLabel(info.totalSessionMinutes);
    final showActions = info.showAccept || info.showDecline;
    return SingleChildScrollView(
      key: const ValueKey('request_details_scroll'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        10 * scale,
        20 * scale,
        40 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RequestSportHeader(
            scale: scale,
            sport: requestSportLabel(request),
            code: requestCodeLabel(request),
            sourceLabel: requestSourceLabelStrict(request),
            clock: requestClockLabel(request),
          ),
          SizedBox(height: 16 * scale),
          RequestBookedByCard(
            scale: scale,
            customerName: requestCustomerLabel(request),
          ),
          SizedBox(height: 16 * scale),
          RequestExtensionDurationCard(
            scale: scale,
            durationValue: durationValue,
            currentSession: currentSession,
            totalSession: totalSession,
          ),
          SizedBox(height: 16 * scale),
          RequestLocationCard(
            scale: scale,
            title: 'Booking Location',
            venue: requestVenueLabel(request),
            location: requestLocationLabel(request),
            distanceLabel: requestDistanceLabel(request),
          ),
          SizedBox(height: 16 * scale),
          RequestBookingDetailsCard(
            scale: scale,
            date: requestDateLabel(request),
            startTime: requestStartTimeLabel(request),
            duration: requestDurationLabel(request),
          ),
          SizedBox(height: 16 * scale),
          RequestStatusEarningsCard(
            scale: scale,
            status: info.statusLabel,
            earnings: requestFeeLabel(request),
          ),
          SizedBox(height: 10 * scale),
          RequestResponsibilitiesCard(scale: scale),
          SizedBox(height: 10 * scale),
          RequestPaymentNoteCard(scale: scale),
          if (showActions) ...[
            SizedBox(height: 16 * scale),
            RequestActionButtons(
              scale: scale,
              primaryLabel: info.showAccept ? 'Accept Extended Session' : null,
              onPrimary: info.showAccept ? onAccept : null,
              primaryKey: const ValueKey('request_details_accept_extension'),
              secondaryLabel: info.showDecline ? 'Decline' : null,
              onSecondary: info.showDecline ? onDecline : null,
              secondaryKey: const ValueKey('request_details_decline'),
              busy: declining,
            ),
          ],
        ],
      ),
    );
  }
}

class _ExtensionAcceptedBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final RequestFlowInfo info;
  final VoidCallback onStartExtended;

  const _ExtensionAcceptedBody({
    required this.scale,
    required this.request,
    required this.info,
    required this.onStartExtended,
  });

  @override
  Widget build(BuildContext context) {
    final durationValue = formatExtensionMinutesLabel(info.extensionMinutes);
    final currentSession = formatCurrentSessionLabel(
      info.currentSessionMinutes,
    );
    final totalSession = formatTotalSessionLabel(info.totalSessionMinutes);
    final endTime = info.extensionEndTime;
    final message = endTime == null
        ? "You've successfully accepted the extension request."
        : "You've successfully accepted the extension request. "
            'Your session is now scheduled until $endTime.';
    final deadlineLabel = formatDeadlineLabel(info.extensionStartDeadlineAt);
    final status =
        info.statusLabel == 'Request Received' ? 'Upcoming' : info.statusLabel;
    final isUpcoming = status.toLowerCase() == 'upcoming';
    return SingleChildScrollView(
      key: const ValueKey('request_details_scroll'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        10 * scale,
        20 * scale,
        40 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RequestSportHeader(
            scale: scale,
            sport: requestSportLabel(request),
            code: requestCodeLabel(request),
            sourceLabel: requestSourceLabelStrict(request),
            clock: '',
            statusLabel: status,
            statusColorA:
                isUpcoming ? RequestTokens.orange : RequestTokens.blue,
            statusColorB:
                isUpcoming ? RequestTokens.orangeDeep : RequestTokens.blueDeep,
            minHeight: 47,
          ),
          SizedBox(height: 16 * scale),
          RequestBookedByCard(
            scale: scale,
            customerName: requestCustomerLabel(request),
          ),
          SizedBox(height: 16 * scale),
          RequestExtensionAcceptedCard(scale: scale, message: message),
          SizedBox(height: 8 * scale),
          RequestExtensionDurationCard(
            scale: scale,
            accepted: true,
            durationValue: durationValue,
            currentSession: currentSession,
            totalSession: totalSession,
          ),
          SizedBox(height: 16 * scale),
          RequestLocationCard(
            scale: scale,
            title: 'Booking Location',
            venue: requestVenueLabel(request),
            location: requestLocationLabel(request),
            distanceLabel: requestDistanceLabel(request),
          ),
          SizedBox(height: 16 * scale),
          RequestBookingDetailsCard(
            scale: scale,
            date: requestDateLabel(request),
            startTime: requestStartTimeLabel(request),
            duration: requestDurationLabel(request),
          ),
          if (deadlineLabel != null) ...[
            SizedBox(height: 12 * scale),
            Text(
              'Start window closes at $deadlineLabel',
              textAlign: TextAlign.center,
              style: requestText(
                scale: scale,
                size: 12,
                color: RequestTokens.textMuted,
              ),
            ),
          ],
          if (info.showStartExtended) ...[
            SizedBox(height: 8 * scale),
            RequestActionButtons(
              scale: scale,
              primaryLabel: 'Start Extended Session',
              primaryStyle: RequestPrimaryButtonStyle.orangeGradient,
              onPrimary: onStartExtended,
              primaryKey: const ValueKey('request_details_start_extended'),
              secondaryLabel: null,
            ),
          ],
        ],
      ),
    );
  }
}

class _TerminalDetailsBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final RequestFlowInfo info;

  const _TerminalDetailsBody({
    required this.scale,
    required this.request,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    final isExpired = info.state == RequestFlowState.expired;
    final isDeclined = info.state == RequestFlowState.declined;
    final statusPill = isExpired
        ? 'Expired'
        : isDeclined
            ? 'Declined'
            : 'Cancelled';
    final heroTitle = isExpired
        ? 'Booking Expired'
        : isDeclined
            ? 'Decline Booking'
            : 'Booking Cancelled';
    final messageLabel = isExpired
        ? 'Request Expired'
        : isDeclined
            ? 'Declined Reason by Referee'
            : 'Request Cancelled';
    final message = isExpired
        ? "This request expired because it wasn't accepted within the response time."
        : isDeclined
            ? (info.declineReason ?? '')
            : 'This request was cancelled.';
    final note = isExpired
        ? '*The acceptance window for this booking has ended. You can no '
            'longer accept this request.'
        : isDeclined
            ? null
            : '*This request has been cancelled. You can no longer accept '
                'this request.';
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RequestSportHeader(
          scale: scale,
          sport: requestSportLabel(request),
          code: requestCodeLabel(request),
          sourceLabel: requestSourceLabelStrict(request),
          clock: '',
          statusLabel: statusPill,
          statusColorA: RequestTokens.redLight,
          statusColorB: RequestTokens.red,
          minHeight: 43,
        ),
        SizedBox(height: 16 * scale),
        RequestTerminalHeroCard(scale: scale, title: heroTitle),
        if (message.isNotEmpty) ...[
          SizedBox(height: 16 * scale),
          RequestTerminalMessageCard(
            scale: scale,
            label: messageLabel,
            message: message,
          ),
        ],
        SizedBox(height: 16 * scale),
        RequestTerminalSummaryCard(
          scale: scale,
          tournament: requestTournamentLabel(request),
          venue: requestVenueLabel(request),
          date: requestDateLabel(request),
          timeRange: requestTimeRangeLabel(request),
          fee: requestFeeLabel(request),
        ),
        SizedBox(height: 10 * scale),
        RequestLocationCard(
          scale: scale,
          terminalStyle: true,
          venue: requestVenueLabel(request),
          location: requestLocationLabel(request),
        ),
      ],
    );
    if (note == null) {
      return SingleChildScrollView(
        key: const ValueKey('request_details_scroll'),
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          10 * scale,
          20 * scale,
          40 * scale,
        ),
        child: summary,
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          key: const ValueKey('request_details_scroll'),
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            20 * scale,
            10 * scale,
            20 * scale,
            10 * scale,
          ),
          child: ConstrainedBox(
            constraints:
                BoxConstraints(minHeight: constraints.maxHeight - 20 * scale),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  summary,
                  const Spacer(),
                  SizedBox(height: 24 * scale),
                  RequestTerminalNoteCard(scale: scale, message: note),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
