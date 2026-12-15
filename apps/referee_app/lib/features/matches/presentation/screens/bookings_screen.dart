// Bookings tab (Figma Home-Schedule 06/15/27/29/33).
//
// Tabs: Requests / Live / Upcoming / Completed.
// This screen intentionally does NOT render the bottom navigation bar; the
// 5-tab shell owns it. Content adds 110px bottom padding so cards clear the
// 54px nav + safe area.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../../../core/match_request/match_request_refresh.dart';
import '../theme/referee_figma_theme.dart';
import '../widgets/bookings/bookings_common.dart';
import '../widgets/bookings/bookings_empty_state.dart';
import '../widgets/bookings/bookings_header.dart';
import '../widgets/bookings/bookings_match_card.dart';
import '../widgets/bookings/bookings_request_card.dart';
import '../widgets/referee_request_widgets.dart';

/// Combined payload for the Bookings tab.
class RefereeBookingsPayload {
  const RefereeBookingsPayload({
    this.requests = const [],
    this.matches = const [],
    this.bookings = const [],
    this.requestsFailed = false,
    this.matchesFailed = false,
    this.bookingsFailed = false,
  });

  final List<RefereeMatchRequestResponse> requests;
  final List<RefereeMatchResponse> matches;
  final List<RefereeMatchResponse> bookings;
  final bool requestsFailed;
  final bool matchesFailed;
  final bool bookingsFailed;
}

class _LoadResult<T> {
  const _LoadResult({this.value, this.error});

  final T? value;
  final Object? error;
}

Future<_LoadResult<T>> _attempt<T>(Future<T> Function() task) async {
  try {
    return _LoadResult(value: await task());
  } catch (error) {
    return _LoadResult(error: error);
  }
}

class RefereeBookingsScreen extends StatefulWidget {
  final Future<RefereeBookingsPayload>? payloadFuture;
  final Future<RefereeIncomingRequestsBundle> Function()? requestsLoader;
  final Future<List<RefereeMatchResponse>> Function()? matchesLoader;
  final Future<List<RefereeMatchResponse>> Function()? bookingsLoader;
  final Duration pollInterval;
  final DateTime Function()? clock;
  final int initialTab;

  final ValueChanged<RefereeMatchRequestResponse>? onOpenRequest;
  final ValueChanged<RefereeMatchRequestResponse>? onAcceptRequest;
  final Future<void> Function(RefereeMatchRequestResponse)? onDeclineRequest;
  final ValueChanged<RefereeMatchResponse>? onOpenMatch;
  final ValueChanged<RefereeMatchResponse>? onStartMatch;

  const RefereeBookingsScreen({
    super.key,
    this.payloadFuture,
    this.requestsLoader,
    this.matchesLoader,
    this.bookingsLoader,
    this.pollInterval = const Duration(seconds: 20),
    this.clock,
    this.initialTab = 0,
    this.onOpenRequest,
    this.onAcceptRequest,
    this.onDeclineRequest,
    this.onOpenMatch,
    this.onStartMatch,
  });

  @override
  State<RefereeBookingsScreen> createState() => _RefereeBookingsScreenState();
}

class _RefereeBookingsScreenState extends State<RefereeBookingsScreen> {
  final TextEditingController _searchController = TextEditingController();

  RefereeBookingsPayload _payload = const RefereeBookingsPayload();
  bool _loading = true;
  Object? _error;
  bool _refreshing = false;
  bool _polling = false;
  Timer? _pollTimer;
  int _tab = 0;
  String _query = '';
  int? _processingRequestId;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  bool get _hasInjectedLoaders =>
      widget.requestsLoader != null ||
      widget.matchesLoader != null ||
      widget.bookingsLoader != null;

  DateTime get _now => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 3);
    MatchRequestRefresh.revision.addListener(_onRefreshSignal);
    _load(initial: true);
    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    MatchRequestRefresh.revision.removeListener(_onRefreshSignal);
    _searchController.dispose();
    super.dispose();
  }

  void _onRefreshSignal() {
    if (mounted) _reload(silent: true);
  }

  void _startPolling() {
    if (widget.pollInterval <= Duration.zero) return;
    if (widget.payloadFuture != null && !_hasInjectedLoaders) return;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(widget.pollInterval, (_) => _poll());
  }

  Future<void> _poll() async {
    if (!mounted || _refreshing || _polling || _loading) return;
    _polling = true;
    try {
      await _reload(silent: true);
    } finally {
      _polling = false;
    }
  }

  Future<RefereeBookingsPayload> _fetchPayload({required bool initial}) {
    if (widget.payloadFuture != null && (initial || !_hasInjectedLoaders)) {
      return widget.payloadFuture!;
    }
    if (_hasInjectedLoaders) {
      return _loadFromLoaders(
        requestsLoader: widget.requestsLoader ??
            () async => const RefereeIncomingRequestsBundle(),
        matchesLoader: widget.matchesLoader ?? () async => const [],
        bookingsLoader: widget.bookingsLoader ?? () async => const [],
      );
    }
    return _loadFromLoaders(
      requestsLoader: () => _remote.listIncomingRequestsData(
        retryOnEmpty: widget.pollInterval > Duration.zero,
      ),
      matchesLoader: () => _remote.listMyMatchesData(perPage: 50),
      bookingsLoader: () => _remote.listAllBookingsData(perPage: 50),
    );
  }

  Future<RefereeBookingsPayload> _loadFromLoaders({
    required Future<RefereeIncomingRequestsBundle> Function() requestsLoader,
    required Future<List<RefereeMatchResponse>> Function() matchesLoader,
    required Future<List<RefereeMatchResponse>> Function() bookingsLoader,
  }) async {
    final requestsFuture = _attempt(requestsLoader);
    final matchesFuture = _attempt(matchesLoader);
    final bookingsFuture = _attempt(bookingsLoader);
    final requestsResult = await requestsFuture;
    final matchesResult = await matchesFuture;
    final bookingsResult = await bookingsFuture;
    final allFailed = requestsResult.error != null &&
        matchesResult.error != null &&
        bookingsResult.error != null;
    if (allFailed) {
      throw requestsResult.error ??
          matchesResult.error ??
          bookingsResult.error!;
    }
    return RefereeBookingsPayload(
      requests: requestsResult.value?.requests ?? const [],
      matches: matchesResult.value ?? const [],
      bookings: bookingsResult.value ?? const [],
      requestsFailed: requestsResult.error != null,
      matchesFailed: matchesResult.error != null,
      bookingsFailed: bookingsResult.error != null,
    );
  }

  Future<void> _load({required bool initial}) async {
    try {
      final payload = await _fetchPayload(initial: initial);
      if (!mounted) return;
      setState(() {
        _payload = payload;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  Future<void> _retry() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    await _load(initial: false);
  }

  Future<void> _reload({required bool silent}) async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      final payload = await _fetchPayload(initial: false);
      if (!mounted) return;
      setState(() {
        _payload = payload;
        _loading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (silent) return;
      if (_isEmptyPayload(_payload)) {
        setState(() {
          _loading = false;
          _error = error;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not refresh bookings. Showing latest data.'),
          ),
        );
      }
    } finally {
      _refreshing = false;
    }
  }

  bool _isEmptyPayload(RefereeBookingsPayload payload) =>
      payload.requests.isEmpty &&
      payload.matches.isEmpty &&
      payload.bookings.isEmpty;

  List<RefereeMatchResponse> _combinedMatches() {
    final seen = <String>{};
    final combined = <RefereeMatchResponse>[];
    for (final item in [..._payload.bookings, ..._payload.matches]) {
      if (seen.add('${item.isBooking}:${item.id}')) combined.add(item);
    }
    return combined;
  }

  List<RefereeMatchRequestResponse> _visibleRequests() {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _payload.requests;
    return _payload.requests.where((request) {
      final haystack = [
        bookingSport(request),
        bookingCode(request),
        bookingCustomerName(request),
        bookingTournamentName(request),
        bookingAddressText(request),
        bookingVenueTitle(request),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  Future<void> _openRequest(RefereeMatchRequestResponse request) async {
    final callback = widget.onOpenRequest;
    if (callback != null) {
      callback(request);
      return;
    }
    await context.push(
      '${AppRouter.requestDetailsRoute}?requestId='
      '${request.assignmentId ?? request.id}',
      extra: request,
    );
    if (mounted) await _reload(silent: true);
  }

  Future<void> _acceptRequest(RefereeMatchRequestResponse request) async {
    final callback = widget.onAcceptRequest;
    if (callback != null) {
      callback(request);
      return;
    }
    await context.push(
      '${AppRouter.acceptBookingRoute}?requestId='
      '${request.assignmentId ?? request.id}',
      extra: request,
    );
    if (mounted) await _reload(silent: true);
  }

  Future<void> _declineRequest(RefereeMatchRequestResponse request) async {
    final id = request.assignmentId ?? request.id;
    setState(() => _processingRequestId = id);
    try {
      final callback = widget.onDeclineRequest;
      if (callback != null) {
        await callback(request);
      } else {
        if (request.isBooking) {
          await _remote.rejectBookingRequest(
            id,
            reason: 'Unavailable for this request',
          );
        } else {
          await _remote.rejectMatchRequest(id);
        }
        MatchRequestRefresh.bump();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request declined.')),
        );
      }
      if (mounted) await _reload(silent: true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to decline request. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _processingRequestId = null);
    }
  }

  Future<void> _openMatch(RefereeMatchResponse match) async {
    final callback = widget.onOpenMatch;
    if (callback != null) {
      callback(match);
      return;
    }
    final route = _detailsRouteFor(match);
    if (route == null) return;
    await context.push(route);
    if (mounted) await _reload(silent: true);
  }

  Future<void> _startMatch(RefereeMatchResponse match) async {
    final callback = widget.onStartMatch;
    if (callback != null) {
      callback(match);
      return;
    }
    final route = match.isBooking
        ? _detailsRouteFor(match)
        : '${AppRouter.matchVerificationRoute}?matchId=${match.id}';
    if (route == null) return;
    await context.push(route);
    if (mounted) await _reload(silent: true);
  }

  String? _detailsRouteFor(RefereeMatchResponse match) {
    if (match.isBooking) {
      final matchId = match.bookingMatchId;
      return '${AppRouter.bookingSessionRoute}?bookingId=${match.id}'
          '${matchId == null ? '' : '&matchId=$matchId'}';
    }
    if (bookingIsCompleted(match)) {
      return '${AppRouter.matchSummaryRoute}?matchId=${match.id}';
    }
    if (bookingIsLive(match)) {
      return '${AppRouter.liveScoringRoute}?matchId=${match.id}'
          '&matchCode=${Uri.encodeComponent(requestCode(match))}';
    }
    return '${AppRouter.matchVerificationRoute}?matchId=${match.id}';
  }

  void _showVoiceUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice search is not available yet.')),
    );
  }

  EdgeInsets _listPadding(int tab) {
    final scale = context.sportoScale;
    return switch (tab) {
      0 => EdgeInsets.fromLTRB(
          20 * scale,
          4 * scale,
          20 * scale,
          110 * scale,
        ),
      1 => EdgeInsets.fromLTRB(
          20 * scale,
          8 * scale,
          20 * scale,
          110 * scale,
        ),
      _ => EdgeInsets.fromLTRB(
          20 * scale,
          8 * scale,
          30 * scale,
          110 * scale,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final now = _now;

    final combined = _combinedMatches();
    final liveItems = <RefereeMatchResponse>[];
    final upcomingItems = <RefereeMatchResponse>[];
    final completedItems = <RefereeMatchResponse>[];
    for (final match in combined) {
      if (bookingIsCancelled(match)) continue;
      if (bookingIsLive(match)) {
        liveItems.add(match);
      } else if (bookingIsCompleted(match)) {
        completedItems.add(match);
      } else {
        upcomingItems.add(match);
      }
    }

    return Scaffold(
      backgroundColor: RefereeFigmaTheme.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BookingsHeader(
              scale: scale,
              greeting: bookingsGreetingFor(now),
              showSearch: _tab == 0,
              selectedIndex: _tab,
              hasLive: liveItems.isNotEmpty,
              onTabSelected: (index) {
                FocusScope.of(context).unfocus();
                setState(() => _tab = index);
              },
              searchController: _searchController,
              onSearchChanged: (value) => setState(() => _query = value),
              onMicTap: _showVoiceUnavailable,
            ),
            Expanded(
              child: _buildBody(
                context,
                scale: scale,
                now: now,
                liveItems: liveItems,
                upcomingItems: upcomingItems,
                completedItems: completedItems,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required double scale,
    required DateTime now,
    required List<RefereeMatchResponse> liveItems,
    required List<RefereeMatchResponse> upcomingItems,
    required List<RefereeMatchResponse> completedItems,
  }) {
    if (_loading) {
      return BookingsSkeleton(scale: scale, tabIndex: _tab);
    }
    if (_error != null) {
      return RefreshIndicator(
        color: const Color(0xFFF4B41A),
        backgroundColor: const Color(0xFF1C2026),
        onRefresh: () => _reload(silent: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            20 * scale,
            24 * scale,
            20 * scale,
            110 * scale,
          ),
          children: [
            BookingsErrorCard(scale: scale, onRetry: _retry),
          ],
        ),
      );
    }

    switch (_tab) {
      case 0:
        final requests = _visibleRequests();
        if (requests.isEmpty) {
          if (_payload.requestsFailed && _query.trim().isEmpty) {
            return _scrollableState(
              scale: scale,
              horizontalPadding: 20,
              topPadding: 16,
              child: BookingsErrorCard(scale: scale, onRetry: _retry),
            );
          }
          final query = _query.trim();
          return _scrollableState(
            scale: scale,
            horizontalPadding: 20,
            topPadding: 0,
            child: query.isNotEmpty
                ? BookingsEmptyState(
                    scale: scale,
                    icon: Icons.search_off_rounded,
                    title: 'No requests match "$query"',
                    message: 'Try a different sport, code, customer or venue.',
                    actionLabel: 'Clear search',
                    onAction: _clearSearch,
                  )
                : BookingsEmptyState(
                    scale: scale,
                    icon: Icons.inbox_outlined,
                    title: 'No booking requests yet',
                    message:
                        'New requests from users and partners will appear here.',
                    actionLabel: 'Refresh',
                    onAction: () => _reload(silent: false),
                  ),
          );
        }
        return RefreshIndicator(
          color: const Color(0xFFF4B41A),
          backgroundColor: const Color(0xFF1C2026),
          onRefresh: () => _reload(silent: false),
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: _listPadding(0),
            itemCount: requests.length,
            separatorBuilder: (_, __) => SizedBox(height: 10 * scale),
            itemBuilder: (context, index) {
              final request = requests[index];
              final processing =
                  _processingRequestId == (request.assignmentId ?? request.id);
              return BookingsRequestCard(
                scale: scale,
                request: request,
                isProcessing: processing,
                onTap: () => _openRequest(request),
                onAccept: () => _acceptRequest(request),
                onDecline: () => _declineRequest(request),
              );
            },
          ),
        );
      case 1:
        return _matchTabBody(
          scale: scale,
          variant: BookingsMatchVariant.live,
          items: liveItems,
          now: now,
          emptyIcon: Icons.play_circle_outline_rounded,
          emptyTitle: 'No live sessions',
          emptyMessage: 'Ongoing sessions and matches will appear here.',
        );
      case 2:
        return _matchTabBody(
          scale: scale,
          variant: BookingsMatchVariant.upcoming,
          items: upcomingItems,
          now: now,
          emptyIcon: Icons.event_available_rounded,
          emptyTitle: 'No upcoming bookings',
          emptyMessage:
              'Accepted sessions and scheduled matches will show up here.',
        );
      default:
        return _matchTabBody(
          scale: scale,
          variant: BookingsMatchVariant.completed,
          items: completedItems,
          now: now,
          emptyIcon: Icons.task_alt_rounded,
          emptyTitle: 'No completed bookings yet',
          emptyMessage: 'Finished sessions and matches will appear here.',
        );
    }
  }

  Widget _matchTabBody({
    required double scale,
    required BookingsMatchVariant variant,
    required List<RefereeMatchResponse> items,
    required DateTime now,
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptyMessage,
  }) {
    if (items.isEmpty) {
      return _scrollableState(
        scale: scale,
        horizontalPadding: variant == BookingsMatchVariant.live ? 20 : 20,
        topPadding: 0,
        rightPadding: variant == BookingsMatchVariant.live ? 20 : 30,
        child: BookingsEmptyState(
          scale: scale,
          icon: emptyIcon,
          title: emptyTitle,
          message: emptyMessage,
          actionLabel: 'Refresh',
          onAction: () => _reload(silent: false),
        ),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFFF4B41A),
      backgroundColor: const Color(0xFF1C2026),
      onRefresh: () => _reload(silent: false),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: _listPadding(
          variant == BookingsMatchVariant.live
              ? 1
              : variant == BookingsMatchVariant.upcoming
                  ? 2
                  : 3,
        ),
        itemCount: items.length,
        separatorBuilder: (_, __) => SizedBox(height: 14 * scale),
        itemBuilder: (context, index) {
          final match = items[index];
          return BookingsMatchCard(
            scale: scale,
            match: match,
            variant: variant,
            now: now,
            onViewDetails: () => _openMatch(match),
            onStart: () => _startMatch(match),
          );
        },
      ),
    );
  }

  Widget _scrollableState({
    required double scale,
    required Widget child,
    required double horizontalPadding,
    required double topPadding,
    double? rightPadding,
  }) {
    return RefreshIndicator(
      color: const Color(0xFFF4B41A),
      backgroundColor: const Color(0xFF1C2026),
      onRefresh: () => _reload(silent: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          horizontalPadding * scale,
          topPadding * scale,
          (rightPadding ?? horizontalPadding) * scale,
          110 * scale,
        ),
        children: [child],
      ),
    );
  }
}
