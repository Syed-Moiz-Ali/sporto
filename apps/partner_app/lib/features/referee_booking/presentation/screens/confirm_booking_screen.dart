import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_venue_card.dart';
import '../widgets/payment_flow/pf_amounts.dart';
import '../widgets/payment_flow/pf_breakdown_card.dart';
import '../widgets/payment_flow/pf_details_card.dart';
import '../widgets/payment_flow/pf_gradient_cta.dart';
import '../widgets/payment_flow/pf_quick_notice.dart';
import '../widgets/payment_flow/pf_referee_header.dart';

/// Confirm Booking — Figma 11 (quick) / 33 (direct).
///
/// Geometry (390 canvas, 20 gutters, 350 cards, gap 20):
/// * quick: purple venue card (86h), Location section (173h), amber Quick
///   Booking note (87h), `Payment` heading + breakdown (106h), centred
///   gradient CTA 270x48 `Proceed To Booking`.
/// * direct (a referee is selected in state): referee header card (78.5h),
///   Venue/Location section, same note + breakdown, CTA
///   `Confirm & Pay ₹<total>`.
///
/// Amounts come from [pfAmountsFromState] only — created-booking total or
/// selected-referee fee. There is no quote endpoint in the repository, so
/// on the quick branch before creation the breakdown shows honest `—`
/// placeholders; the CTA still creates the booking (which is what produces
/// the priced booking consumed by Payment). Bloc event, listener
/// navigation and error snackbar are unchanged from the previous screen.
class ConfirmBookingScreen extends StatefulWidget {
  const ConfirmBookingScreen({super.key});

  @override
  State<ConfirmBookingScreen> createState() => _ConfirmBookingScreenState();
}

class _ConfirmBookingScreenState extends State<ConfirmBookingScreen> {
  bool _requested = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: BlocConsumer<BookingBloc, BookingState>(
        listener: (context, state) {
          if (!_requested) return;
          if (state.hasError) {
            setState(() => _requested = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.error?.message ?? 'Unable to create booking.',
                ),
              ),
            );
            return;
          }
          if (!state.isLoading && state.bookingDetails != null) {
            setState(() => _requested = false);
            context.go('/book-referee/payment');
          }
        },
        builder: (context, state) {
          final referee = state.selectedReferee;
          final isDirect = referee != null;
          final amounts = pfAmountsFromState(state);
          final sport = state.selectedSport?.name ??
              state.bookingDetails?.sport ??
              'Sport';
          final venue = state.confirmedLocation?.venue ??
              state.selectedLocation?.venue ??
              state.bookingDetails?.venue;
          final area =
              state.confirmedLocation?.area ?? state.selectedLocation?.area;
          final bookingType =
              state.scheduleMode == ScheduleMode.daily ? 'Daily' : 'Hourly';
          final ctaLabel = isDirect
              ? (amounts != null
                  ? 'Confirm & Pay ${amounts.totalLabel}'
                  : 'Confirm & Pay')
              : 'Proceed To Booking';

          return Scaffold(
            backgroundColor: tokens.canvas,
            appBar: SportoBookingAppBar(
              title: isDirect ? 'Booking Summary' : 'Confirm Booking',
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            body: SafeArea(
              top: false,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  if (isDirect)
                    PfRefereeHeaderCard(
                      name: referee.name,
                      sport: referee.sport,
                      meta: _refereeMeta(referee),
                      available: true,
                    )
                  else
                    BookingVenueCard(
                      sport: sport,
                      venue: venue ?? 'Venue to be confirmed',
                      area: area ?? '',
                    ),
                  SizedBox(height: gap.space20),
                  PfDetailsCard(
                    venue: isDirect ? venue : null,
                    location: area ?? venue,
                    date: state.selectedDate,
                    time: state.selectedTime,
                    duration: state.selectedDuration,
                    bookingType: bookingType,
                  ),
                  SizedBox(height: gap.space20),
                  const PfQuickNotice(text: pfQuickNoticeText),
                  SizedBox(height: gap.space20),
                  Text(
                    'Payment',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size14,
                      weight: SportoTextStyles.medium,
                      color: tokens.info,
                      letterSpacing: 0,
                    ),
                  ),
                  SizedBox(height: gap.space10),
                  PfBreakdownCard(
                    rows: [
                      ('Referee Fee', amounts?.refereeFeeLabel ?? '\u2014'),
                      ('Platform Fee', amounts?.platformFeeLabel ?? '\u2014'),
                    ],
                    totalLabel: 'Total Paid',
                    totalValue: amounts?.totalLabel ?? '\u2014',
                  ),
                  SizedBox(height: gap.space20),
                  Center(
                    child: PfGradientCta(
                      label: ctaLabel,
                      busyLabel: 'Creating booking\u2026',
                      busy: state.isLoading,
                      enabled: !state.isLoading,
                      onTap: () {
                        setState(() => _requested = true);
                        context.read<BookingBloc>().add(const BookingConfirm());
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _refereeMeta(Referee referee) {
    final parts = <String>[
      referee.sport,
      '${referee.level} Level',
    ];
    return parts.join(' \u2022 ');
  }
}
