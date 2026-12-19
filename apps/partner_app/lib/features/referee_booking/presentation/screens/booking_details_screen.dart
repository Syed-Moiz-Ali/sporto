import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../widgets/booking_details_payment_block.dart';
import '../widgets/booking_details_referee_header.dart';
import '../widgets/booking_details_schedule_card.dart';
import '../widgets/booking_details_session_actions.dart';
import '../widgets/booking_details_ticket_card.dart';
import '../widgets/details_flow/pf_session_ended_banner.dart';
import 'partner_live_booking_details.dart';

/// Figma 02/03/04/10/11/14 (upcoming), 05/08/16 (ongoing), 06/09 (completed).
///
/// ONE screen driven by [BookingBloc.detailsStatus]. Live bookings with an
/// id still route to [PartnerLiveBookingDetails] so the OTP start/finish
/// flow and cancel dialog stay intact.
class BookingDetailsScreen extends StatelessWidget {
  final String? bookingId;

  const BookingDetailsScreen({super.key, this.bookingId});

  @override
  Widget build(BuildContext context) {
    if (bookingId != null && bookingId!.trim().isNotEmpty) {
      return PartnerLiveBookingDetails(bookingId: bookingId!.trim());
    }
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    final status = context.watch<BookingBloc>().state.detailsStatus;
    final d = _DetailsData.of(status);

    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Booking Details',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
            children: [
              BookingDetailsRefereeHeader(
                referee: d.referee,
                sport: d.sport,
                status: status,
              ),
              if (status == BookingDetailsStatus.completed) ...[
                SizedBox(height: gap.space20),
                PFSessionEndedBanner(
                  startedAtLabel: d.sessionStartedTime,
                  endedAtLabel: d.sessionEndedTime,
                ),
              ],
              SizedBox(height: gap.space20),
              BookingDetailsScheduleCard(
                refId: d.refId,
                date: '13 Oct 2026',
                startTime: '5:00 PM',
                bookingLabel: d.bookingLabel,
                bookingValue: d.bookingValue,
                actualStart: d.actualStart,
              ),
              SizedBox(height: gap.space20),
              BookingDetailsTicketCard(
                tournament: 'Tournament',
                tournamentDate: '24 Aug 2026',
                venue: 'Kompally Turf Arena',
                team: 'Smash Arena',
                location: d.location,
              ),
              SizedBox(height: gap.space20),
              // Payment block lives inside details (Figma 02/05) — never
              // rendered on the rate-review screen.
              BookingDetailsPaymentBlock(
                refereeFee: d.refereeFee,
                platformFee: d.platformFee,
                totalPaid: d.totalPaid,
              ),
              SizedBox(height: gap.space20),
              BookingDetailsSessionActions(
                isUpcoming: status == BookingDetailsStatus.upcoming,
                isOngoing: status == BookingDetailsStatus.ongoing,
                // Designer query (flag COMPLETED_CANCEL_QUERY): Figma 06/09
                // shows "Cancel Booking" even on completed screens. Hidden
                // until confirmed — cancelling a completed booking makes no
                // sense and the live API would reject it.
                showCancel: status != BookingDetailsStatus.completed,
                onStartSession: () {},
                onEndSession: () {},
                sessionStartedAtLabel: d.actualStart?.replaceFirst(
                  'Today, ',
                  '',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailsData {
  final String referee;
  final String sport;
  final String refId;
  final String bookingLabel;
  final String bookingValue;
  final String location;
  final String? actualStart;
  final String? sessionStartedTime;
  final String? sessionEndedTime;
  final String refereeFee;
  final String platformFee;
  final String totalPaid;

  const _DetailsData({
    required this.referee,
    required this.sport,
    required this.refId,
    required this.bookingLabel,
    required this.bookingValue,
    required this.location,
    required this.refereeFee,
    required this.platformFee,
    required this.totalPaid,
    this.actualStart,
    this.sessionStartedTime,
    this.sessionEndedTime,
  });

  factory _DetailsData.of(BookingDetailsStatus status) => switch (status) {
        BookingDetailsStatus.upcoming => const _DetailsData(
            referee: 'Suresh Reddy',
            sport: 'Cricket',
            refId: 'REF-71910900',
            bookingLabel: 'Booking',
            bookingValue: 'Full Day',
            location: 'Kondapur, Hyderabad',
            refereeFee: '\u20B92500',
            platformFee: '\u20B9250',
            totalPaid: '\u20B92750',
          ),
        BookingDetailsStatus.ongoing => const _DetailsData(
            referee: 'Vijay Mohan',
            sport: 'Cricket',
            refId: 'REF-71858723',
            bookingLabel: 'Booking',
            bookingValue: 'Full Day',
            location: 'Kompally, Hyderabad',
            actualStart: 'Today, 5:00 PM',
            refereeFee: '\u20B92600',
            platformFee: '\u20B9260',
            totalPaid: '\u20B92860',
          ),
        BookingDetailsStatus.completed => const _DetailsData(
            referee: 'Vijay Mohan',
            sport: 'Cricket',
            refId: 'REF-71858723',
            bookingLabel: 'Duration',
            bookingValue: '2 Hours',
            location: 'Kompally, Hyderabad',
            actualStart: 'Today, 5:00 PM',
            sessionStartedTime: '6:00 PM',
            sessionEndedTime: '8:00 PM',
            refereeFee: '\u20B91350',
            platformFee: '\u20B9135',
            totalPaid: '\u20B91485',
          ),
      };
}
