// Booking History (Figma 100/101/103/106/108).
//
// Data comes only from the existing RefereeRemoteDataSource bookings API
// (`GET /bookings?filter=all`). Tests can inject a loader/future. Missing API
// fields are omitted; there is no static or demo data in this screen.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/booking_history/booking_history_helpers.dart';
import '../widgets/booking_history/booking_history_widgets.dart';
import 'booking_detail_screen.dart';

class BookingHistoryScreen extends StatefulWidget {
  static const String routePath = '/booking-history';

  final Future<List<RefereeMatchResponse>>? bookingsFuture;
  final Future<List<RefereeMatchResponse>> Function()? bookingsLoader;
  final DateTime Function()? clock;
  final BookingHistoryFilter initialFilter;
  final ValueChanged<RefereeMatchResponse>? onOpenBooking;
  final ValueChanged<RefereeMatchResponse>? onStartBooking;
  final VoidCallback? onBack;

  const BookingHistoryScreen({
    super.key,
    this.bookingsFuture,
    this.bookingsLoader,
    this.clock,
    this.initialFilter = BookingHistoryFilter.all,
    this.onOpenBooking,
    this.onStartBooking,
    this.onBack,
  });

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  late Future<List<RefereeMatchResponse>> _future;
  late BookingHistoryFilter _selectedFilter;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.initialFilter;
    _future = _load(refresh: false);
  }

  Future<List<RefereeMatchResponse>> _defaultLoad() {
    return _remote.listBookingsData(filter: 'all', perPage: 50);
  }

  Future<List<RefereeMatchResponse>> _load({required bool refresh}) {
    if (refresh) {
      final loader = widget.bookingsLoader;
      if (loader != null) return loader();
      return _defaultLoad();
    }
    return widget.bookingsFuture ??
        widget.bookingsLoader?.call() ??
        _defaultLoad();
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load(refresh: true);
    });
    await _future;
  }

  void _retry() {
    setState(() {
      _future = _load(refresh: true);
    });
  }

  void _openBooking(RefereeMatchResponse booking) {
    final callback = widget.onOpenBooking;
    if (callback != null) {
      callback(booking);
      return;
    }
    final matchId = booking.bookingMatchId;
    final uri = Uri(
      path: BookingDetailScreen.routePath,
      queryParameters: {
        'bookingId': '${booking.id}',
        if (matchId != null && matchId.isNotEmpty) 'matchId': matchId,
      },
    );
    context.push(uri.toString(), extra: booking);
  }

  void _startBooking(RefereeMatchResponse booking) {
    final callback = widget.onStartBooking;
    if (callback != null) {
      callback(booking);
      return;
    }
    final matchId = booking.bookingMatchId;
    final uri = Uri(
      path: AppRouter.bookingSessionRoute,
      queryParameters: {
        'bookingId': '${booking.id}',
        if (matchId != null && matchId.isNotEmpty) 'matchId': matchId,
      },
    );
    context.push(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final now = (widget.clock ?? DateTime.now)();
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: BookingHistoryColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BookingHistoryHeader(
              scale: scale,
              title: 'Booking History',
              backKey: const ValueKey('booking_history_back'),
              onBack: widget.onBack ?? (canPop ? () => context.pop() : null),
            ),
            Expanded(
              child: FutureBuilder<List<RefereeMatchResponse>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return BookingHistorySkeleton(scale: scale);
                  }
                  if (snapshot.hasError) {
                    return RefreshIndicator(
                      color: BookingHistoryColors.amber,
                      backgroundColor: BookingHistoryColors.cardRaised,
                      onRefresh: _refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          20 * scale,
                          24 * scale,
                          20 * scale,
                          32 * scale,
                        ),
                        children: [
                          BookingHistoryErrorCard(
                            scale: scale,
                            onRetry: _retry,
                          ),
                        ],
                      ),
                    );
                  }

                  final items = snapshot.data ?? const <RefereeMatchResponse>[];
                  final stats = computeHistoryStats(items);
                  final filtered = items
                      .where(
                          (item) => historyMatchesFilter(item, _selectedFilter))
                      .toList();

                  return Column(
                    children: [
                      BookingHistoryStatsRow(scale: scale, stats: stats),
                      BookingHistoryFilterTabs(
                        scale: scale,
                        selected: _selectedFilter,
                        onSelected: (filter) {
                          setState(() => _selectedFilter = filter);
                        },
                      ),
                      Expanded(
                        child: RefreshIndicator(
                          color: BookingHistoryColors.amber,
                          backgroundColor: BookingHistoryColors.cardRaised,
                          onRefresh: _refresh,
                          child: filtered.isEmpty
                              ? _buildEmpty(scale)
                              : _buildList(
                                  scale: scale,
                                  items: filtered,
                                  now: now,
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(double scale) {
    final (icon, title, message) = switch (_selectedFilter) {
      BookingHistoryFilter.all => (
          Icons.history_rounded,
          'No booking history yet',
          'Accepted, completed and closed bookings will appear here.',
        ),
      BookingHistoryFilter.accepted => (
          Icons.event_available_rounded,
          'No accepted bookings',
          'Confirmed bookings waiting to start will appear here.',
        ),
      BookingHistoryFilter.completed => (
          Icons.task_alt_rounded,
          'No completed bookings yet',
          'Finished bookings will appear here.',
        ),
      BookingHistoryFilter.declined => (
          Icons.event_busy_rounded,
          'No declined bookings',
          'Declined or cancelled bookings will appear here.',
        ),
      BookingHistoryFilter.expired => (
          Icons.timer_off_outlined,
          'No expired bookings',
          'Expired booking attempts will appear here.',
        ),
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        10 * scale,
        20 * scale,
        32 * scale,
      ),
      children: [
        BookingHistoryEmptyState(
          scale: scale,
          icon: icon,
          title: title,
          message: message,
          refreshKey: const ValueKey('booking_history_empty_refresh'),
          onRefresh: _retry,
        ),
      ],
    );
  }

  Widget _buildList({
    required double scale,
    required List<RefereeMatchResponse> items,
    required DateTime now,
  }) {
    final entries = buildHistoryEntries(items);
    final children = <Widget>[];
    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (i > 0) children.add(SizedBox(height: 14 * scale));
      final group = entry.group;
      if (group != null) {
        children.add(BookingGroupBanner(scale: scale, group: group));
        continue;
      }
      final booking = entry.booking!;
      children.add(
        BookingHistoryCard(
          scale: scale,
          match: booking,
          now: now,
          onTap: () => _openBooking(booking),
          onStart: () => _startBooking(booking),
        ),
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        10 * scale,
        20 * scale,
        32 * scale + MediaQuery.paddingOf(context).bottom,
      ),
      children: children,
    );
  }
}
