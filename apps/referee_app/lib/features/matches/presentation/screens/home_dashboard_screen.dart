import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../../../core/match_action/match_action_resolver.dart';
import '../../../../core/match_request/match_request_refresh.dart';
import '../widgets/home/home_ads_banner.dart';
import '../widgets/home/home_empty_state.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/home_incoming_request_card.dart';
import '../widgets/home/home_match_cards.dart';
import '../widgets/home/home_search_bar.dart';
import '../widgets/home/home_stats_section.dart';
import '../widgets/home/home_status_card.dart';
import '../widgets/home/home_tokens.dart';
import '../widgets/home/home_wallet_card.dart';
import '../widgets/referee_request_widgets.dart';

/// Payload injected by the 5-tab shell (or tests) to render Home without
/// coupling to the old mixed Home/Bookings screen.
class RefereeHomeDashboardPayload {
  const RefereeHomeDashboardPayload({
    this.matches = const [],
    this.requests = const [],
    this.dashboard,
    this.requestsFailed = false,
    this.dashboardFailed = false,
  });

  final List<RefereeMatchResponse> matches;
  final List<RefereeMatchRequestResponse> requests;
  final RefereeDashboardResponse? dashboard;
  final bool requestsFailed;
  final bool dashboardFailed;
}

class _FetchResult<T> {
  const _FetchResult({this.value, this.error});

  final T? value;
  final Object? error;
}

Future<_FetchResult<T>> _fetch<T>(Future<T> Function() task) async {
  try {
    return _FetchResult(value: await task());
  } catch (error) {
    return _FetchResult(error: error);
  }
}

/// New 5-tab Home dashboard matching `redesign/full_refree_figma/screens`
/// 01_Home (empty) and 02/03/04_Home-Today-s-Match (live/upcoming/booking).
class RefereeHomeDashboardScreen extends StatefulWidget {
  final VoidCallback? onBookingsTap;
  final VoidCallback? onAvailability;
  final VoidCallback? onWalletTap;
  final VoidCallback? onNotificationsTap;
  final Future<RefereeHomeDashboardPayload>? payloadFuture;
  final Future<List<RefereeMatchResponse>>? matchesFuture;
  final Future<RefereeIncomingRequestsBundle> Function()?
      incomingRequestsLoader;
  final Future<bool> Function(bool)? availabilityUpdater;
  final Duration pollInterval;
  final DateTime Function()? now;

  const RefereeHomeDashboardScreen({
    super.key,
    this.onBookingsTap,
    this.onAvailability,
    this.onWalletTap,
    this.onNotificationsTap,
    this.payloadFuture,
    this.matchesFuture,
    this.incomingRequestsLoader,
    this.availabilityUpdater,
    this.pollInterval = const Duration(seconds: 20),
    this.now,
  });

  @override
  State<RefereeHomeDashboardScreen> createState() =>
      _RefereeHomeDashboardScreenState();
}

class _RefereeHomeDashboardScreenState extends State<RefereeHomeDashboardScreen>
    with WidgetsBindingObserver {
  late Future<RefereeHomeDashboardPayload> _future;
  final List<RefereeMatchRequestResponse> _requests = [];
  bool _requestsLoaded = false;
  Object? _requestsError;
  bool _syncNoticeShown = false;
  Timer? _pollTimer;
  bool _polling = false;
  bool _statusEnabled = false;
  bool _statusInitialised = false;
  bool _refreshing = false;
  RefereeHomeDashboardPayload? _lastPayload;
  String? _authName;
  int? _processingRequestId;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    MatchRequestRefresh.revision.addListener(_onRequestsChanged);
    _loadAuthName();
    final initial = _reload();
    _future = initial;
    initial.then<void>((payload) {
      if (!mounted) return;
      setState(() {
        _lastPayload = payload;
        _applyPayload(payload);
      });
      _startPolling();
    }).catchError((Object _) {
      if (!mounted) return;
      _startPolling();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    MatchRequestRefresh.revision.removeListener(_onRequestsChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadAuthName() async {
    try {
      final user = await AuthRepositoryImpl().getCurrentUser();
      final name = user?.name.trim() ?? '';
      if (!mounted || name.isEmpty) return;
      setState(() => _authName = name);
    } catch (_) {
      // Hive not ready in widget tests — the header falls back to Referee.
    }
  }

  Future<RefereeHomeDashboardPayload> _reload() {
    if (widget.payloadFuture != null) return widget.payloadFuture!;
    if (widget.matchesFuture != null) {
      return _loadFromMatches(widget.matchesFuture!);
    }
    return _load();
  }

  void _applyPayload(RefereeHomeDashboardPayload payload) {
    _requests
      ..clear()
      ..addAll(payload.requests);
    _requestsLoaded = true;
    if (payload.requestsFailed) {
      _requestsError ??= const SportoApiException(
        'Unable to refresh incoming requests.',
      );
    } else {
      _requestsError = null;
    }
    final dashboard = payload.dashboard;
    if (dashboard != null) {
      _statusInitialised = true;
      _statusEnabled = dashboard.availability.isAvailable;
    } else if (!_statusInitialised) {
      _statusInitialised = true;
      _statusEnabled = payload.matches.isNotEmpty;
    }
  }

  void _onRequestsChanged() {
    if (mounted) refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refresh();
      _pollRequests();
    }
  }

  /// Public so the shell can refresh Home whenever it becomes visible.
  Future<void> refresh() => _refresh();

  void _startPolling() {
    final interval = widget.pollInterval;
    if (interval <= Duration.zero) return;
    final injected =
        widget.payloadFuture != null || widget.matchesFuture != null;
    if (injected && widget.incomingRequestsLoader == null) return;
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(interval, (_) => _pollRequests());
  }

  Future<RefereeIncomingRequestsBundle> _loadIncomingRequests() {
    final loader = widget.incomingRequestsLoader;
    if (loader != null) return loader();
    return _remote.listIncomingRequestsData(
      retryOnEmpty: widget.pollInterval > Duration.zero,
    );
  }

  Future<void> _pollRequests() async {
    if (_polling || !mounted) return;
    _polling = true;
    try {
      final bundle = await _loadIncomingRequests();
      if (!mounted) return;
      final next = bundle.requests;
      final changed = !_sameRequestIds(_requests, next);
      if (changed || _requestsError != null) {
        setState(() {
          if (changed) {
            _requests
              ..clear()
              ..addAll(next);
            _requestsLoaded = true;
          }
          _requestsError = null;
        });
      }
      _syncNoticeShown = false;
    } catch (error) {
      if (!mounted) return;
      setState(() => _requestsError = error);
      _showRequestsSyncMessage();
    } finally {
      _polling = false;
    }
  }

  void _showRequestsSyncMessage() {
    if (_syncNoticeShown || !mounted) return;
    _syncNoticeShown = true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not refresh requests. Showing the latest list.'),
      ),
    );
  }

  bool _sameRequestIds(
    List<RefereeMatchRequestResponse> a,
    List<RefereeMatchRequestResponse> b,
  ) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id ||
          a[i].assignmentId != b[i].assignmentId ||
          a[i].isBooking != b[i].isBooking) {
        return false;
      }
    }
    return true;
  }

  Future<RefereeHomeDashboardPayload> _loadFromMatches(
    Future<List<RefereeMatchResponse>> source,
  ) async {
    final matches = await source;
    unawaited(_refreshStatus());
    if (!_statusInitialised) {
      _statusInitialised = true;
      _statusEnabled = matches.isNotEmpty;
    }
    return RefereeHomeDashboardPayload(matches: matches);
  }

  Future<RefereeHomeDashboardPayload> _load() async {
    final dashboardFuture = _fetch(_remote.getDashboardData);
    final matchesFuture = _fetch(() => _remote.listMyMatchesData(perPage: 50));
    final requestsFuture = _fetch(_loadIncomingRequests);

    final dashboardResult = await dashboardFuture;
    final matchesResult = await matchesFuture;
    final requestsResult = await requestsFuture;

    final dashboard = dashboardResult.value;
    if (dashboard == null && matchesResult.value == null) {
      throw dashboardResult.error ??
          matchesResult.error ??
          const SportoApiException('Unable to load home data.');
    }

    var matches = matchesResult.value ?? const <RefereeMatchResponse>[];
    if (matches.isEmpty && dashboard != null) {
      final seen = <String>{};
      matches = [
        for (final match in [
          ...dashboard.todayMatches.items,
          ...dashboard.todayBookings.items,
        ])
          if (seen.add('${match.isBooking}:${match.id}')) match,
      ];
    }

    final bundle = requestsResult.value;
    final requests = bundle?.requests ?? List.of(_requests);
    _requests
      ..clear()
      ..addAll(requests);
    _requestsLoaded = true;
    _requestsError = requestsResult.error;

    if (dashboard != null) {
      _statusInitialised = true;
      _statusEnabled = dashboard.availability.isAvailable;
    } else {
      await _refreshStatus();
    }
    return RefereeHomeDashboardPayload(
      matches: matches,
      requests: requests,
      dashboard: dashboard,
      requestsFailed: requestsResult.error != null,
      dashboardFailed: dashboardResult.error != null && dashboard == null,
    );
  }

  Future<void> _refreshStatus() async {
    try {
      final status = await _remote.getAvailabilityStatus();
      _statusInitialised = true;
      _statusEnabled = status.isAvailable;
      if (mounted) setState(() {});
    } catch (_) {
      // Fall back to the match/request heuristic when the status API fails.
    }
  }

  Future<void> _setStatus(bool value) async {
    final previous = _statusEnabled;
    setState(() {
      _statusEnabled = value;
      _statusInitialised = true;
    });
    try {
      final updater = widget.availabilityUpdater;
      final next = updater != null
          ? await updater(value)
          : (await _remote.updateAvailabilityStatus(value)).isAvailable;
      if (!mounted) return;
      setState(() => _statusEnabled = next);
    } catch (error) {
      if (!mounted) return;
      setState(() => _statusEnabled = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update status: $error')),
      );
    }
  }

  Future<void> _refresh() async {
    if (_refreshing || !mounted) return;
    _refreshing = true;
    try {
      final next = _reload();
      setState(() {
        _future = next;
      });
      try {
        await next;
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not refresh home.')),
          );
        }
      }
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _accept(RefereeMatchRequestResponse request) async {
    await context.push(
      '${AppRouter.acceptBookingRoute}?requestId=${request.assignmentId ?? request.id}',
      extra: request,
    );
    if (mounted) await _refresh();
  }

  Future<void> _decline(RefereeMatchRequestResponse request) async {
    final id = request.assignmentId ?? request.id;
    setState(() => _processingRequestId = id);
    try {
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
      await _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to decline request: $error')),
      );
    } finally {
      if (mounted) setState(() => _processingRequestId = null);
    }
  }

  Future<void> _openRequestDetails(
    RefereeMatchRequestResponse request,
  ) async {
    await context.push(
      '${AppRouter.requestDetailsRoute}?requestId=${request.assignmentId ?? request.id}',
      extra: request,
    );
    if (mounted) await _refresh();
  }

  Future<void> _openIncomingRequests() async {
    await context.push(AppRouter.incomingRequestsRoute);
    if (mounted) await _refresh();
  }

  void _showVoiceUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Voice search is not available yet.')),
    );
  }

  Map<String, dynamic> _adMap(RefereeDashboardResponse? dashboard) {
    if (dashboard == null) return const {};
    for (final key in const [
      'ad_banner',
      'ads_banner',
      'advertisement',
      'ad',
    ]) {
      final value = dashboard.raw[key];
      if (value is Map) return Map<String, dynamic>.from(value);
    }
    return const {};
  }

  String _adTitle(RefereeDashboardResponse? dashboard) {
    final ad = _adMap(dashboard);
    for (final value in [
      ad['title'],
      ad['heading'],
      ad['text'],
      dashboard?.raw['ad_banner_title'],
    ]) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty && text.toLowerCase() != 'null') return text;
    }
    return '';
  }

  String _adRoute(RefereeDashboardResponse? dashboard) {
    final ad = _adMap(dashboard);
    for (final value in [ad['route'], ad['path'], ad['url']]) {
      final text = value?.toString().trim() ?? '';
      if (text.startsWith('/')) return text;
    }
    return '';
  }

  void _openLive(RefereeMatchResponse match) {
    context.push(
      '${AppRouter.liveScoringRoute}?matchId=${match.id}&matchCode=SPT-${match.id}',
    );
  }

  void _startMatch(RefereeMatchResponse match) {
    if (match.isBooking) {
      final matchId = match.bookingMatchId;
      context.push(
        '${AppRouter.bookingSessionRoute}?bookingId=${match.id}'
        '${matchId == null ? '' : '&matchId=$matchId'}',
      );
      return;
    }
    final resolved = resolveMatchAction(match);
    switch (resolved.action) {
      case MatchAction.continueScoring:
      case MatchAction.startScoring:
        context.push(
          '${AppRouter.liveScoringRoute}?matchId=${match.id}&matchCode=SPT-${match.id}',
        );
      case MatchAction.viewReport:
        context.push(
          '${AppRouter.matchSummaryRoute}?matchId=${match.id}',
          extra: match,
        );
      case MatchAction.toss:
        context.push('${AppRouter.conductTossRoute}?matchId=${match.id}');
      case MatchAction.verify:
        context.push('${AppRouter.matchVerificationRoute}?matchId=${match.id}');
      case MatchAction.blocked:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(resolved.blockedReason ?? 'Unavailable')),
        );
    }
  }

  String? _dashboardDisplayName(RefereeDashboardResponse? dashboard) {
    if (dashboard == null) return null;
    final rawProfile = dashboard.raw['profile'];
    if (rawProfile is Map) {
      final rawName = rawProfile['name']?.toString().trim() ?? '';
      if (rawName.isNotEmpty) return rawName;
    }
    final name = dashboard.profile.name.trim();
    if (name.isEmpty || name == 'Referee') return null;
    return name;
  }

  String _earningsText(List<RefereeMatchResponse> completed) {
    if (completed.isEmpty) return _formatCurrency(0);
    num total = 0;
    for (final match in completed) {
      final value =
          match.raw['earnings'] ?? match.raw['fee'] ?? match.raw['referee_fee'];
      final parsed =
          value is num ? value : num.tryParse(value?.toString() ?? '');
      total += parsed ?? 0;
    }
    return _formatCurrency(total);
  }

  /// Indian-grouped amount without the currency symbol.
  String _formatAmount(num? value) {
    final amount = (value ?? 0).round();
    final negative = amount < 0;
    final digits = amount.abs().toString();
    String grouped;
    if (digits.length <= 3) {
      grouped = digits;
    } else {
      final lastThree = digits.substring(digits.length - 3);
      var rest = digits.substring(0, digits.length - 3);
      final parts = <String>[];
      while (rest.length > 2) {
        parts.insert(0, rest.substring(rest.length - 2));
        rest = rest.substring(0, rest.length - 2);
      }
      if (rest.isNotEmpty) parts.insert(0, rest);
      grouped = '${parts.join(',')},$lastThree';
    }
    return negative ? '-$grouped' : grouped;
  }

  String _formatCurrency(num? value) => '₹${_formatAmount(value)}';

  String _greeting() {
    final hour = _now.hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final now = _now;

    return Scaffold(
      backgroundColor: HomeTokens.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<RefereeHomeDashboardPayload>(
          future: _future,
          builder: (context, snapshot) {
            final waiting = snapshot.connectionState == ConnectionState.waiting;
            if (waiting && _lastPayload == null) {
              return HomeDashboardSkeleton(scale: scale);
            }
            if (snapshot.hasError && _lastPayload == null) {
              return _buildError(context, scale, snapshot.error);
            }
            if (snapshot.hasData) _lastPayload = snapshot.data;

            final payload = snapshot.data ??
                _lastPayload ??
                const RefereeHomeDashboardPayload();
            final dashboard = payload.dashboard;
            final dashboardUnavailable =
                dashboard == null && payload.dashboardFailed;
            final wallet = dashboard?.wallet;
            final stats = dashboard?.statistics;
            final matches = payload.matches;
            final requests = _requestsLoaded
                ? List<RefereeMatchRequestResponse>.of(_requests)
                : payload.requests;
            final requestList = requests;

            final liveMatches = matches.where((m) => m.isLive).toList();
            final upcomingMatches = matches.where((m) => m.isUpcoming).toList();
            final completed = matches.where((m) => m.isCompleted).toList();

            final liveCount = dashboard != null
                ? stats?.liveMatches ?? 0
                : liveMatches.length;
            final upcomingCount = dashboard != null
                ? stats?.upcomingMatches ?? 0
                : upcomingMatches.length;
            final completedCount = dashboard != null
                ? stats?.completedMatches ?? 0
                : completed.length;
            final earnings = dashboard != null
                ? _formatCurrency(wallet?.totalEarned)
                : _earningsText(completed);
            final balanceLabel =
                dashboardUnavailable ? '—' : _formatCurrency(wallet?.balance);
            final totalEarnedLabel = dashboardUnavailable
                ? '—'
                : _formatCurrency(wallet?.totalEarned);
            final pendingLabel = dashboardUnavailable
                ? '—'
                : _formatCurrency(wallet?.pendingEarnings);
            final walletChipLabel =
                dashboardUnavailable ? '—' : _formatAmount(wallet?.balance);
            final adTitle = _adTitle(dashboard);
            final adRoute = _adRoute(dashboard);
            final onSearch = widget.onBookingsTap ?? _openIncomingRequests;

            final active = matches.isNotEmpty || requests.isNotEmpty;
            final attentionCount = _requestsLoaded
                ? requestList.length
                : (dashboard?.statistics.pendingRequests ?? 0);
            final displayName = _dashboardDisplayName(dashboard) ?? _authName;

            final onWallet =
                widget.onWalletTap ?? () => context.push(AppRouter.walletRoute);
            final onBell = widget.onNotificationsTap ??
                () => context.push(AppRouter.notificationSettingsRoute);
            final onAvailability = widget.onAvailability ??
                () => context.push(AppRouter.availabilityPath);
            final onHistory = () => context.push(AppRouter.bookingHistoryPath);

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: EdgeInsets.zero,
                children: [
                  HomeHeader(
                    scale: scale,
                    greeting: _greeting(),
                    displayName: displayName,
                    walletAmount: walletChipLabel,
                    onWalletTap: onWallet,
                    onBellTap: onBell,
                  ),
                  HomeSearchBar(
                    scale: scale,
                    onTap: onSearch,
                    onMicTap: _showVoiceUnavailable,
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      20 * scale,
                      10 * scale,
                      20 * scale,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HomeStatusCard(
                          scale: scale,
                          enabled: _statusEnabled,
                          onChanged: _setStatus,
                          onAvailability: onAvailability,
                        ),
                        if (_requestsError != null) ...[
                          SizedBox(height: 8 * scale),
                          _RequestsSyncBanner(
                            scale: scale,
                            onRetry: _pollRequests,
                          ),
                        ],
                        SizedBox(height: 20 * scale),
                        HomeWalletCard(
                          scale: scale,
                          balance: balanceLabel,
                          totalEarned: totalEarnedLabel,
                          pending: pendingLabel,
                          onWithdraw: onWallet,
                        ),
                        if (active) ...[
                          SizedBox(height: 14 * scale),
                          HomeQuickActions(
                            scale: scale,
                            showAttention: attentionCount > 0,
                            onNeedsAttention: _openIncomingRequests,
                            onBookingHistory: onHistory,
                          ),
                          SizedBox(height: 14 * scale),
                          HomeStatsRow(
                            scale: scale,
                            liveCount: liveCount,
                            upcomingCount: upcomingCount,
                            completedCount: completedCount,
                            earnings: earnings,
                            available: !dashboardUnavailable,
                          ),
                          if (matches.isNotEmpty) ...[
                            SizedBox(height: 20 * scale),
                            HomeMatchSection(
                              scale: scale,
                              matches: matches,
                              now: now,
                              onOpenLive: _openLive,
                              onStartMatch: _startMatch,
                              onOpenDetails: (match) => match.isLive
                                  ? _openLive(match)
                                  : _startMatch(match),
                            ),
                          ],
                          if (requestList.isNotEmpty) ...[
                            SizedBox(height: 20 * scale),
                            SizedBox(
                              height: 20 * scale,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: RefereeGradientText(
                                  'Incoming Requests',
                                  gradient: HomeTokens.gradientGreenText,
                                  style: TextStyle(
                                    fontSize: 16 * scale,
                                    fontWeight: FontWeight.w600,
                                    height: 1.0,
                                    fontFamily: 'packages/ui_kit/Quicksand',
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 10 * scale),
                            HomeIncomingRequestCard(
                              scale: scale,
                              request: requestList.first,
                              isProcessing: _processingRequestId ==
                                  (requestList.first.assignmentId ??
                                      requestList.first.id),
                              onTap: () =>
                                  _openRequestDetails(requestList.first),
                              onAccept: () => _accept(requestList.first),
                              onDecline: () => _decline(requestList.first),
                            ),
                          ],
                          if (adTitle.isNotEmpty) ...[
                            SizedBox(height: 20 * scale),
                            HomeAdsBanner(
                              scale: scale,
                              title: adTitle,
                              onTap: adRoute.isEmpty
                                  ? null
                                  : () => context.push(adRoute),
                            ),
                          ],
                        ] else ...[
                          SizedBox(height: 20 * scale),
                          HomeEmptyAssignedCard(scale: scale),
                          if (adTitle.isNotEmpty) ...[
                            SizedBox(height: 20 * scale),
                            HomeAdsBanner(
                              scale: scale,
                              title: adTitle,
                              onTap: adRoute.isEmpty
                                  ? null
                                  : () => context.push(adRoute),
                            ),
                          ],
                        ],
                        SizedBox(height: 90 * scale),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, double scale, Object? error) {
    final onWallet =
        widget.onWalletTap ?? () => context.push(AppRouter.walletRoute);
    final onBell = widget.onNotificationsTap ??
        () => context.push(AppRouter.notificationSettingsRoute);
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          HomeHeader(
            scale: scale,
            greeting: _greeting(),
            displayName: _authName,
            walletAmount: _formatAmount(null),
            onWalletTap: onWallet,
            onBellTap: onBell,
          ),
          HomeSearchBar(
            scale: scale,
            onTap: widget.onBookingsTap ?? _openIncomingRequests,
            onMicTap: _showVoiceUnavailable,
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20 * scale,
              10 * scale,
              20 * scale,
              120 * scale,
            ),
            child: _HomeErrorCard(
              scale: scale,
              message: error?.toString() ?? 'Unable to load home data.',
              onRetry: _refresh,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Scoped sync banner + error card + skeleton
// =============================================================================
class _RequestsSyncBanner extends StatelessWidget {
  final double scale;
  final VoidCallback onRetry;

  const _RequestsSyncBanner({required this.scale, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: 10 * scale, right: 4 * scale),
      decoration: BoxDecoration(
        color: const Color(0x1AFFB020),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: const Color(0x33F4B41A)),
      ),
      child: Row(
        children: [
          SportoSvgIcon(
            SportoHomeRedesignIcons.danger,
            size: 16 * scale,
          ),
          SizedBox(width: 6 * scale),
          Expanded(
            child: Text(
              'Requests may be out of date',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12 * scale,
                fontWeight: FontWeight.w500,
                color: HomeTokens.textMuted,
                fontFamily: 'packages/ui_kit/Quicksand',
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Retry loading incoming requests',
            child: GestureDetector(
              onTap: onRetry,
              behavior: HitTestBehavior.opaque,
              child: SizedBox(
                height: 44 * scale,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8 * scale),
                    child: Text(
                      'Retry',
                      style: TextStyle(
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w700,
                        color: HomeTokens.amber,
                        fontFamily: 'packages/ui_kit/Quicksand',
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

class _HomeErrorCard extends StatelessWidget {
  final double scale;
  final String message;
  final VoidCallback onRetry;

  const _HomeErrorCard({
    required this.scale,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18 * scale),
      decoration: BoxDecoration(
        color: HomeTokens.surface,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x66FE464B)),
      ),
      child: Column(
        children: [
          Text(
            'Unable to load home',
            style: TextStyle(
              fontSize: 15 * scale,
              fontWeight: FontWeight.w700,
              color: HomeTokens.textPrimary,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          ),
          SizedBox(height: 8 * scale),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12 * scale,
              color: HomeTokens.textMuted,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          ),
          SizedBox(height: 14 * scale),
          Semantics(
            button: true,
            label: 'Retry loading home',
            child: GestureDetector(
              key: const ValueKey('home_retry_button'),
              onTap: onRetry,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 44 * scale,
                constraints: BoxConstraints(minWidth: 120 * scale),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                decoration: BoxDecoration(
                  color: HomeTokens.green,
                  borderRadius: BorderRadius.circular(12 * scale),
                ),
                child: Text(
                  'Retry',
                  style: TextStyle(
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w700,
                    color: HomeTokens.background,
                    fontFamily: 'packages/ui_kit/Quicksand',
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

/// Static skeleton shaped like the final 390x844 layout.
class HomeDashboardSkeleton extends StatelessWidget {
  final double scale;

  const HomeDashboardSkeleton({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    final s = scale;
    Widget box({double? width, required double height, double radius = 8}) {
      return Container(
        width: width == null ? double.infinity : width * s,
        height: height * s,
        decoration: BoxDecoration(
          color: const Color(0xFF283040),
          borderRadius: BorderRadius.circular(radius * s),
        ),
      );
    }

    return Semantics(
      label: 'Loading home dashboard',
      child: ListView(
        key: const ValueKey('home_dashboard_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 49 * s,
            child: Padding(
              padding: EdgeInsets.only(left: 20 * s, right: 20 * s),
              child: Row(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      box(width: 80, height: 12),
                      SizedBox(height: 6 * s),
                      box(width: 120, height: 18),
                    ],
                  ),
                  const Spacer(),
                  box(width: 85, height: 24, radius: 6),
                  SizedBox(width: 10 * s),
                  box(width: 24, height: 24, radius: 12),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * s,
              vertical: 10 * s,
            ),
            child: box(height: 50, radius: 16),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20 * s),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10 * s),
                box(height: 81, radius: 16),
                SizedBox(height: 20 * s),
                box(height: 124, radius: 18),
                SizedBox(height: 14 * s),
                Row(
                  children: [
                    Expanded(flex: 182, child: box(height: 40, radius: 12)),
                    SizedBox(width: 12 * s),
                    Expanded(flex: 156, child: box(height: 40, radius: 12)),
                  ],
                ),
                SizedBox(height: 14 * s),
                Row(
                  children: [
                    Expanded(flex: 75, child: box(height: 54, radius: 14)),
                    SizedBox(width: 10 * s),
                    Expanded(flex: 71, child: box(height: 54, radius: 14)),
                    SizedBox(width: 10 * s),
                    Expanded(flex: 75, child: box(height: 54, radius: 14)),
                    SizedBox(width: 10 * s),
                    Expanded(flex: 99, child: box(height: 54, radius: 14)),
                  ],
                ),
                SizedBox(height: 20 * s),
                box(width: 150, height: 20, radius: 10),
                SizedBox(height: 10 * s),
                box(height: 193, radius: 14),
                SizedBox(height: 20 * s),
                box(width: 150, height: 20, radius: 10),
                SizedBox(height: 10 * s),
                box(height: 170, radius: 16),
                SizedBox(height: 20 * s),
                box(height: 60, radius: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
