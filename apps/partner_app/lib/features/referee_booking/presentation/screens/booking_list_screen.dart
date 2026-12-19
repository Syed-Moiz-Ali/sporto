import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_list_header_banner.dart';
import '../widgets/booking_list_last_assigned.dart';
import '../widgets/booking_list_status_section.dart';

/// Figma 01 / 07 / 15 — Referees (booking list).
///
/// Rebuilt (not restyled): banner region + 3-tab status section region +
/// last-assigned region. Filtering is local UI state; [Booking.status] and
/// the bloc/route invariants are untouched.
class BookingListScreen extends StatefulWidget {
  const BookingListScreen({super.key});

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  BookingStatus _tab = BookingStatus.upcoming;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: context.sporto.canvas,
        appBar: SportoBookingAppBar(
          title: 'Book A Referee',
          subtitle: 'Certified officials for your next match.',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SportoBlocStateView<BookingBloc, BookingState, List<Booking>>(
          bloc: context.read<BookingBloc>(),
          statusOf: (s) => s.isLoading
              ? SportoUiStatus.loading
              : s.hasError
                  ? SportoUiStatus.error
                  : s.bookings.isEmpty
                      ? SportoUiStatus.empty
                      : SportoUiStatus.data,
          dataOf: (s) => s.bookings,
          errorOf: (s) => s.error,
          onRetry: () => context.read<BookingBloc>().add(const BookingRetry()),
          skeleton: const Padding(
            padding: EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: SportoSkeletonList(
              itemCount: 3,
              itemBuilder: _bookingSkeleton,
            ),
          ),
          empty: SportoEmptyView(
            headline: 'No referee bookings yet',
            action: 'Book Now',
            onAction: () => context.go('/book-referee/sport'),
          ),
          builder: (bookings) => _Body(
            bookings: bookings,
            tab: _tab,
            onTab: (t) => setState(() => _tab = t),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final List<Booking> bookings;
  final BookingStatus tab;
  final ValueChanged<BookingStatus> onTab;

  const _Body({
    required this.bookings,
    required this.tab,
    required this.onTab,
  });

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<BookingBloc>();
    bloc.add(const BookingRetry());
    await bloc.stream
        .firstWhere((state) => !state.isLoading)
        .timeout(const Duration(seconds: 10), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return RefreshIndicator(
      color: tokens.accentGreen,
      backgroundColor: tokens.cardElevated,
      onRefresh: () => _refresh(context),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
        children: [
          const BookingListHeaderBanner(),
          SizedBox(height: gap.space20),
          BookingListStatusSection(
            bookings: bookings,
            selected: tab,
            onSelect: onTab,
          ),
          SizedBox(height: gap.space20),
          const BookingListLastAssigned(),
        ],
      ),
    );
  }
}

Widget _bookingSkeleton(BuildContext context) =>
    const BookingListItemSkeleton();
