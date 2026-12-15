import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/discovery/pf_booking_status_section.dart';
import '../widgets/discovery/pf_last_assigned.dart';
import '../widgets/discovery/pf_overview_banner.dart';

/// Book A Referee overview (Figma 04 / 38 / 45 / 55).
///
/// Rebuilt to the 04 geometry: dark canvas, tournament banner
/// (350x65.5 r20), Upcoming/Ongoing/Completed status card with booking
/// rows, then Last Assigned referees. Bookings come from
/// [BookingState.bookings] (`ApiBookingRepository.listPartnerBookings`);
/// last-assigned referees come from `BookingRepository.fetchReferees()`.
/// No hardcoded names/prices. Route `/book-referee/overview`.
class BookingOverviewScreen extends StatefulWidget {
  const BookingOverviewScreen({super.key});

  @override
  State<BookingOverviewScreen> createState() => _BookingOverviewScreenState();
}

class _BookingOverviewScreenState extends State<BookingOverviewScreen> {
  BookingStatus _tab = BookingStatus.upcoming;
  late final Future<List<Referee>> _referees;

  @override
  void initState() {
    super.initState();
    _referees = context.read<BookingBloc>().repository.fetchReferees();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Book A Referee',
          subtitle: 'Certified officials for your next match.',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              if (state.isLoading && state.bookings.isEmpty) {
                return ListView(
                  padding:
                      EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                  children: [
                    const SkeletonLine(width: 350, height: 66, radius: 20),
                    SizedBox(height: gap.space20),
                    const SportoSkeletonList(
                      itemCount: 3,
                      itemBuilder: _bookingSkeleton,
                    ),
                  ],
                );
              }
              if (state.hasError && state.bookings.isEmpty) {
                return SportoErrorView(
                  headline: 'Could not load your bookings',
                  description: state.error?.message,
                  onRetry: () =>
                      context.read<BookingBloc>().add(const BookingRetry()),
                );
              }
              return ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  PfOverviewBanner(
                    onBookNow: () => context.go('/book-referee/sport'),
                  ),
                  SizedBox(height: gap.space20),
                  PfBookingStatusSection(
                    bookings: state.bookings,
                    selected: _tab,
                    onSelect: (t) => setState(() => _tab = t),
                  ),
                  SizedBox(height: gap.space20),
                  FutureBuilder<List<Referee>>(
                    future: _referees,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const SkeletonLine(width: 350, height: 22);
                      }
                      final referees = snapshot.data ?? const <Referee>[];
                      return PfLastAssigned(
                        referees: referees.take(5).toList(),
                        onViewAll: () => context.go('/book-referee/referee'),
                        onRefereeTap: (ref) {
                          context
                              .read<BookingBloc>()
                              .add(BookingSelectReferee(ref));
                          context.go('/book-referee/referee/${ref.id}');
                        },
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

Widget _bookingSkeleton(BuildContext context) =>
    const BookingListItemSkeleton();
