import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../widgets/booking_primary_button.dart';
import '../widgets/discovery/pf_venue_summary.dart';

/// Schedule selection (Figma 10 / 21 / 31 "Your Sponsorship").
///
/// Venue/sport header is read from bloc state (selected sport +
/// confirmed location) via [PfVenueSummary]; when absent the card is
/// omitted. Hourly/Daily segmented pill (248x46 r60) dispatches
/// [BookingSelectScheduleMode]; date/time/duration chips dispatch the
/// existing selection events. CTA keeps `/book-referee/confirm`.
class BookingScheduleScreen extends StatelessWidget {
  const BookingScheduleScreen({super.key});

  // Date options come from bloc state (next 7 days generated at bloc
  // creation — never a fixed calendar list). Time/duration chips are
  // slot choices the backend validates at quote/create time.
  static const List<String> _times = [
    '3:00 PM',
    '5:00 PM',
    '6:30 PM',
    '8:00 PM'
  ];
  static const List<String> _durations = ['1 Hour', '2 Hours'];

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Your Sponsorship',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              final location =
                  state.confirmedLocation ?? state.selectedLocation;
              final hasVenue = location != null ||
                  (state.selectedSport?.name.isNotEmpty ?? false);
              final ctaWidth =
                  (MediaQuery.sizeOf(context).width - 40).clamp(0.0, 350.0);
              return ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  if (hasVenue) ...[
                    PfVenueSummary(
                      sport: state.selectedSport?.name,
                      venue: location?.venue,
                      area: location?.area,
                    ),
                    SizedBox(height: gap.space20),
                  ],
                  Center(
                    child: SportoGradientText(
                      'Booking Type',
                      gradient: tokens.gradientBlue,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: gap.space10),
                  Center(
                    child: _Segmented(
                      selected: state.scheduleMode,
                      onChanged: (mode) => context
                          .read<BookingBloc>()
                          .add(BookingSelectScheduleMode(mode)),
                    ),
                  ),
                  SizedBox(height: gap.space20),
                  _ChipSection(
                    label: 'Date',
                    options: state.availableDates.isNotEmpty
                        ? state.availableDates
                        : [state.selectedDate],
                    selected: state.selectedDate,
                    onSelect: (v) =>
                        context.read<BookingBloc>().add(BookingSelectDate(v)),
                  ),
                  SizedBox(height: gap.space20),
                  _ChipSection(
                    label: 'Start Time',
                    options: _times,
                    selected: state.selectedTime,
                    onSelect: (v) =>
                        context.read<BookingBloc>().add(BookingSelectTime(v)),
                  ),
                  SizedBox(height: gap.space20),
                  _ChipSection(
                    label: 'Duration',
                    options: _durations,
                    selected: state.selectedDuration,
                    onSelect: (v) => context
                        .read<BookingBloc>()
                        .add(BookingSelectDuration(v)),
                  ),
                  SizedBox(height: gap.space30),
                  BookingPrimaryButton(
                    label: 'Register Individually',
                    width: ctaWidth,
                    onTap: () => context.go('/book-referee/confirm'),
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

class _Segmented extends StatelessWidget {
  final ScheduleMode selected;
  final ValueChanged<ScheduleMode> onChanged;

  const _Segmented({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final track = _alpha(tokens.gradientBlue, 0.1);
    return SportoGlassSurface(
      width: 248,
      height: 46,
      radius: 60,
      gradient: track,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      child: Row(
        children: [
          _seg(context, 'Hourly', ScheduleMode.hourly),
          const SizedBox(width: 10),
          _seg(context, 'Daily', ScheduleMode.daily),
        ],
      ),
    );
  }

  Widget _seg(BuildContext context, String label, ScheduleMode mode) {
    final tokens = context.sporto;
    final active = selected == mode;
    return Semantics(
      button: true,
      selected: active,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(mode),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 111,
          height: 44,
          child: Center(
            child: SportoGlassSurface(
              width: 111,
              height: 30,
              radius: 60,
              gradient: active ? tokens.gradientBlue : null,
              color: active ? null : tokens.canvas.withValues(alpha: 0.3),
              child: Center(
                child: Text(
                  label,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: active
                        ? SportoTextStyles.bold
                        : SportoTextStyles.medium,
                    color: active ? tokens.canvas : tokens.muted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChipSection extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelect;

  const _ChipSection({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
          ),
        ),
        SizedBox(height: gap.space10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < options.length; i++) ...[
                Semantics(
                  button: true,
                  selected: selected == options[i],
                  label: options[i],
                  child: GestureDetector(
                    onTap: () => onSelect(options[i]),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      height: 44,
                      child: Center(
                        child: SportoChoiceChip(
                          label: options[i],
                          selected: selected == options[i],
                        ),
                      ),
                    ),
                  ),
                ),
                if (i != options.length - 1) SizedBox(width: gap.space10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

LinearGradient _alpha(Gradient g, double a) {
  final lg = g is LinearGradient ? g : null;
  return LinearGradient(
    begin: lg?.begin ?? Alignment.topLeft,
    end: lg?.end ?? Alignment.bottomRight,
    colors: g.colors.map((c) => c.withValues(alpha: a)).toList(),
    stops: lg?.stops,
  );
}
