// Figma 10_BOOKING-CONFIRMED — rebuilt success screen.
// Behavior preserved: back/go-home via AppRouter.homePath.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/requests/request_flow_helpers.dart';
import '../widgets/requests/request_state_views.dart';
import '../widgets/requests/request_tokens.dart';
import '../widgets/requests/requests_regions.dart';

class BookingConfirmedScreen extends StatefulWidget {
  final RefereeMatchRequestResponse? request;
  final String? requestId;

  const BookingConfirmedScreen({
    super.key,
    this.request,
    this.requestId,
  });

  @override
  State<BookingConfirmedScreen> createState() => _BookingConfirmedScreenState();
}

class _BookingConfirmedScreenState extends State<BookingConfirmedScreen> {
  late Future<RefereeMatchRequestResponse?> _future;

  @override
  void initState() {
    super.initState();
    _future = Future.value(widget.request);
    if (widget.request == null && widget.requestId != null) {
      _future = _load();
    }
  }

  Future<RefereeMatchRequestResponse?> _load() async {
    final requests = await DependencyInjector.instance.refereeRemoteDataSource
        .listMatchRequestsData();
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
              onBack: () => context.go(AppRouter.homePath),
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
                      title: "Couldn't load booking",
                      message: 'Check your connection and try again.',
                      onRetry: widget.requestId != null ? _retry : null,
                    );
                  }
                  final request = snapshot.data;
                  if (request == null) {
                    return RequestMissingState(
                      scale: scale,
                      title: 'Booking not found',
                      message: 'This booking is no longer available.',
                    );
                  }
                  return _ConfirmedBody(scale: scale, request: request);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmedBody extends StatelessWidget {
  final double scale;
  final RefereeMatchRequestResponse request;

  const _ConfirmedBody({required this.scale, required this.request});

  @override
  Widget build(BuildContext context) {
    final fee = requestFeeLabel(request);
    return SingleChildScrollView(
      key: const ValueKey('booking_confirmed_scroll'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        0,
        20 * scale,
        10 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RequestConfirmedHeroCard(scale: scale),
          SizedBox(height: 20 * scale),
          RequestSportHeader(
            scale: scale,
            sport: requestSportLabel(request),
            code: requestCodeLabel(request),
            sourceLabel: requestSourceLabelStrict(request),
            clock: '',
            minHeight: 47,
          ),
          SizedBox(height: 10 * scale),
          RequestBookedByCard(
            scale: scale,
            customerName: requestCustomerLabel(request),
          ),
          SizedBox(height: 10 * scale),
          RequestConfirmedInfoCard(
            scale: scale,
            tournament: requestTournamentLabel(request),
            venue: requestVenueLabel(request),
            location: requestLocationLabel(request),
            distanceLabel: requestDistanceLabel(request),
            date: requestDateLabel(request),
            timeRange: requestTimeRangeLabel(request),
            duration: requestDurationHoursLabel(request),
          ),
          if (fee != null) ...[
            SizedBox(height: 10 * scale),
            RequestFeeCard(scale: scale, fee: fee),
          ],
          SizedBox(height: 20 * scale),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10 * scale),
            child: Center(
              child: RequestOutlinedGradientButton(
                scale: scale,
                label: 'View Upcoming',
                buttonKey: const ValueKey('booking_confirmed_view_upcoming'),
                onTap: () => context.go(AppRouter.homePath),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
