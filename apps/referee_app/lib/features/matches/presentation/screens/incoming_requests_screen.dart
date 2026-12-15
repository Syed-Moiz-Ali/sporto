// Figma 07_Incoming-Requests — rebuilt request list.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../../../core/match_request/match_request_refresh.dart';
import '../widgets/bookings/bookings_request_card.dart';
import '../widgets/referee_request_widgets.dart';
import '../widgets/requests/decline_request_sheet.dart';
import '../widgets/requests/request_flow_helpers.dart';
import '../widgets/requests/request_state_views.dart';
import '../widgets/requests/request_tokens.dart';
import '../widgets/requests/requests_regions.dart';

class IncomingRequestsScreen extends StatefulWidget {
  final Future<List<RefereeMatchRequestResponse>>? requestsFuture;
  final Future<List<RefereeMatchRequestResponse>> Function()? requestsLoader;
  final Future<void> Function(
    RefereeMatchRequestResponse request,
    String reason,
  )? declineRequest;

  const IncomingRequestsScreen({
    super.key,
    this.requestsFuture,
    this.requestsLoader,
    this.declineRequest,
  });

  @override
  State<IncomingRequestsScreen> createState() => _IncomingRequestsScreenState();
}

class _IncomingRequestsScreenState extends State<IncomingRequestsScreen> {
  late Future<List<RefereeMatchRequestResponse>> _future;
  int? _processingId;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    MatchRequestRefresh.revision.addListener(_onRequestsChanged);
    _future = widget.requestsFuture ?? _load();
  }

  @override
  void dispose() {
    MatchRequestRefresh.revision.removeListener(_onRequestsChanged);
    super.dispose();
  }

  void _onRequestsChanged() {
    if (mounted) _retry();
  }

  Future<List<RefereeMatchRequestResponse>> _load() async {
    final loader = widget.requestsLoader;
    if (loader != null) return loader();
    final injected = widget.requestsFuture;
    if (injected != null) return injected;
    final bundle = await _remote.listIncomingRequestsData(retryOnEmpty: true);
    final merged = List<RefereeMatchRequestResponse>.of(bundle.requests);
    merged.sort((a, b) {
      final aDate = requestDateTime(a);
      final bDate = requestDateTime(b);
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return aDate.compareTo(bDate);
    });
    return merged;
  }

  void _retry() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _refresh() async {
    _retry();
    try {
      await _future;
    } catch (_) {
      // FutureBuilder renders the scoped error state.
    }
  }

  Future<void> _openAccept(RefereeMatchRequestResponse request) async {
    await context.push(
      '${AppRouter.acceptBookingRoute}?requestId=${request.assignmentId ?? request.id}',
      extra: request,
    );
    if (mounted) await _refresh();
  }

  Future<void> _openDetails(RefereeMatchRequestResponse request) async {
    await context.push(
      '${AppRouter.requestDetailsRoute}?requestId=${request.assignmentId ?? request.id}',
      extra: request,
    );
    if (mounted) await _refresh();
  }

  Future<void> _decline(RefereeMatchRequestResponse request) async {
    final result = await showDeclineRequestSheet(context, request: request);
    if (result == null || !mounted) return;
    final id = request.assignmentId ?? request.id;
    setState(() => _processingId = id);
    try {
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
      await _refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to decline request. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _processingId = null);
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
              title: 'Incoming Requests',
              titleSize: 18,
              bottomInset: 4,
              onBack: () => context.pop(),
            ),
            Expanded(
              child: FutureBuilder<List<RefereeMatchRequestResponse>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return RequestListSkeleton(scale: scale);
                  }
                  if (snapshot.hasError) {
                    return RequestErrorState(
                      scale: scale,
                      onRetry: _retry,
                    );
                  }
                  final requests =
                      snapshot.data ?? const <RefereeMatchRequestResponse>[];
                  if (requests.isEmpty) {
                    return RequestEmptyState(
                      scale: scale,
                      onRefresh: _refresh,
                    );
                  }
                  return RefreshIndicator(
                    color: RequestTokens.amber,
                    backgroundColor: RequestTokens.cardBase,
                    onRefresh: _refresh,
                    child: ListView.separated(
                      key: const ValueKey('incoming_requests_list'),
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(
                        20 * scale,
                        6 * scale,
                        20 * scale,
                        40 * scale,
                      ),
                      itemCount: requests.length,
                      separatorBuilder: (_, __) => SizedBox(height: 12 * scale),
                      itemBuilder: (context, index) {
                        final request = requests[index];
                        final info = RequestFlowInfo.from(request);
                        final processing = _processingId ==
                            (request.assignmentId ?? request.id);
                        return BookingsRequestCard(
                          scale: scale,
                          request: request,
                          isProcessing: processing,
                          onTap: () => _openDetails(request),
                          onAccept: info.canAccept == false
                              ? null
                              : () => _openAccept(request),
                          onDecline: info.canReject == false
                              ? null
                              : () => _decline(request),
                        );
                      },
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
