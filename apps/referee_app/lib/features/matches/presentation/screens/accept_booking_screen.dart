// Figma 09_Incoming-Requests-Details — accept booking confirmation step.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../../../core/match_request/match_request_refresh.dart';
import '../widgets/referee_request_widgets.dart';
import '../widgets/requests/request_flow_helpers.dart';
import '../widgets/requests/request_state_views.dart';
import '../widgets/requests/request_tokens.dart';
import '../widgets/requests/requests_regions.dart';

class AcceptBookingScreen extends StatefulWidget {
  final RefereeMatchRequestResponse? request;
  final String? requestId;

  const AcceptBookingScreen({
    super.key,
    this.request,
    this.requestId,
  });

  @override
  State<AcceptBookingScreen> createState() => _AcceptBookingScreenState();
}

class _AcceptBookingScreenState extends State<AcceptBookingScreen> {
  late Future<RefereeMatchRequestResponse?> _future;
  bool _submitting = false;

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
    for (final request in requests) {
      if ('${request.assignmentId ?? request.id}' == '${widget.requestId}') {
        return request;
      }
    }
    return null;
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _confirm(RefereeMatchRequestResponse request) async {
    setState(() => _submitting = true);
    try {
      final id = request.assignmentId ?? request.id;
      if (request.isBooking) {
        await _remote.acceptBookingRequest(id);
      } else {
        await _remote.acceptMatchRequest(id);
      }
      // Re-hit requests on every screen showing requests/assigned matches.
      MatchRequestRefresh.bump();
      if (!mounted) return;
      context.pushReplacement(
        '${AppRouter.bookingConfirmedRoute}?requestId=${request.assignmentId ?? request.id}',
        extra: request,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to accept booking. Please try again.'),
        ),
      );
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Scaffold(
      backgroundColor: RequestTokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            RequestHeader(
              scale: scale,
              title: '',
              onBack: () => context.pop(),
            ),
            Expanded(
              child: FutureBuilder<RefereeMatchRequestResponse?>(
                future: _future,
                builder: (context, snapshot) {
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
                  final request = snapshot.data;
                  if (request == null) {
                    return RequestMissingState(
                      scale: scale,
                      title: 'Request not found',
                      message: 'This request is no longer available.',
                    );
                  }
                  return _AcceptBody(
                    scale: scale,
                    request: request,
                    submitting: _submitting,
                    onConfirm: () => _confirm(request),
                    onCancel: () => context.pop(),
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

class _AcceptBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;
  final bool submitting;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const _AcceptBody({
    required this.scale,
    required this.request,
    required this.submitting,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('accept_booking_scroll'),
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
          RefereeGradientText(
            'ACCEPT BOOKING?',
            gradient: RequestTokens.blueGradient,
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 18,
              weight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 10 * scale),
          Text(
            'You are accepting:',
            textAlign: TextAlign.center,
            style: requestText(
              scale: scale,
              size: 14,
              weight: FontWeight.w400,
              color: RequestTokens.textMuted,
            ),
          ),
          SizedBox(height: 20 * scale),
          RequestSportHeader(
            scale: scale,
            sport: requestSportLabel(request),
            code: requestCodeLabel(request),
            sourceLabel: requestSourceLabelStrict(request),
            clock: requestClockLabel(request),
          ),
          SizedBox(height: 10 * scale),
          RequestSummaryCard(
            scale: scale,
            tournament: requestTournamentLabel(request),
            venue: requestVenueLabel(request),
            date: requestDateLabel(request),
            timeRange: requestTimeRangeLabel(request),
            fee: requestFeeLabel(request),
          ),
          SizedBox(height: 10 * scale),
          RequestLocationSummaryCard(
            scale: scale,
            venue: requestVenueLabel(request),
            location: requestLocationLabel(request),
          ),
          SizedBox(height: 20 * scale),
          RequestActionButtons(
            scale: scale,
            primaryLabel: submitting ? 'Accepting…' : 'Confirm Accept',
            onPrimary: submitting ? null : onConfirm,
            primaryKey: const ValueKey('accept_booking_confirm'),
            secondaryLabel: 'Cancel',
            onSecondary: submitting ? null : onCancel,
            secondaryKey: const ValueKey('accept_booking_cancel'),
          ),
        ],
      ),
    );
  }
}
