import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_details_section.dart';
import '../widgets/booking_primary_button.dart';
import '../widgets/payment_flow/pf_amounts.dart';

/// Screen 15 - Booking Summary (Figma E1-15). Choose-referee branch.
///
/// Every value comes from bloc state: the selected referee header, the
/// confirmed location + schedule selection, and the live quote requested
/// on entry ([BookingLoadQuote]) via [pfAmountsFromState]. Nothing is
/// hardcoded sample copy; unknown amounts show `—`.
class BookingSummaryScreen extends StatefulWidget {
  const BookingSummaryScreen({super.key});

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(const BookingLoadQuote());
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Booking Summary',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              final referee = state.selectedReferee;
              final location =
                  state.confirmedLocation ?? state.selectedLocation;
              final amounts = pfAmountsFromState(state);
              return ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  _RefereeHeaderCard(referee: referee),
                  SizedBox(height: gap.space20),
                  BookingDetailsSection(
                    // A standalone referee booking has no tournament until
                    // a match is assigned later; the row is omitted.
                    tournament: '',
                    venue: location?.venue ?? '',
                    location: location?.area ?? '',
                    date: state.selectedDate,
                    time: state.selectedTime,
                    duration: state.selectedDuration,
                    bookingType: state.scheduleMode == ScheduleMode.daily
                        ? 'Daily'
                        : 'Hourly',
                  ),
                  SizedBox(height: gap.space20),
                  const _NoticeCard(),
                  SizedBox(height: gap.space20),
                  SportoPriceSummaryCard(
                    rows: [
                      SportoPriceRow(
                        'Referee Fee',
                        amounts?.refereeFeeLabel ?? '\u2014',
                      ),
                      SportoPriceRow(
                        'Platform Fee',
                        amounts?.platformFeeLabel ?? '\u2014',
                      ),
                    ],
                    totalLabel: 'Total Paid',
                    totalValue: amounts?.totalLabel ?? '\u2014',
                  ),
                  SizedBox(height: gap.space20),
                  BookingPrimaryButton(
                    label: amounts?.total != null
                        ? 'Confirm & Pay ${amounts!.totalLabel}'
                        : 'Confirm & Pay',
                    onTap: () => context.go('/book-referee/payment'),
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

class _RefereeHeaderCard extends StatelessWidget {
  final Referee? referee;

  const _RefereeHeaderCard({required this.referee});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final pink = LinearGradient(
      colors: tokens.gradientPink.colors
          .map((c) => c.withValues(alpha: 0.2))
          .toList(),
    );
    final meta = <String>[
      if (referee?.sport.isNotEmpty ?? false) referee!.sport,
      if (referee?.experienceYears != null && referee!.experienceYears! > 0)
        '${referee!.experienceYears} yrs',
      if ((referee?.level ?? 0) > 0) '${referee!.level} Level',
    ].join('  \u2022  ');
    return SportoGlassSurface(
      radius: layout.radius20,
      blur: layout.glassBlur,
      gradient: pink,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: tokens.avatarGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(13.16),
            ),
            clipBehavior: Clip.antiAlias,
            child: const SportoAssetIcon(
              SportoRefereeBookingIcons.avatarReferee,
              size: 50,
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: layout.space10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        referee?.name ?? 'Referee',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size16,
                          weight: SportoTextStyles.semiBold,
                          color: onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (referee?.available ?? true)
                      Text(
                        'Available',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.statusGreen,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: layout.space2),
                if (meta.isNotEmpty)
                  Text(
                    meta,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size12,
                      weight: SportoTextStyles.medium,
                      color: tokens.accentGreen,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final goldFill = LinearGradient(
      colors: tokens.gradientGold.colors
          .map((c) => c.withValues(alpha: 0.06))
          .toList(),
    );
    final goldBorder = LinearGradient(
      colors: tokens.gradientGold.colors
          .map((c) => c.withValues(alpha: 0.5))
          .toList(),
    );
    return SportoGlassSurface(
      radius: layout.radius16,
      blur: layout.glassBlur,
      gradient: goldFill,
      borderGradient: goldBorder,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Container(
              width: 6,
              height: 6,
              decoration:
                  BoxDecoration(shape: BoxShape.circle, color: tokens.gold),
            ),
          ),
          SizedBox(width: layout.space6),
          Expanded(
            child: SportoGradientText(
              'This is a Quick Booking - your request goes out to eligible nearby referees after payment. The first to accept is assigned.',
              gradient: tokens.gradientGold,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.medium,
                color: Colors.white,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
