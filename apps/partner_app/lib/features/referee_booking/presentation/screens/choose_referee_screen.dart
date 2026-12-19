import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/discovery/pf_referee_card.dart';
import '../widgets/discovery/pf_skeletons.dart';
import '../widgets/discovery/pf_venue_summary.dart';

/// Choose Referee (Figma 22). Referees come from the discover endpoint
/// (`BookingRepository.discoverReferees`) scoped to the bloc's sport /
/// date / time / duration / venue / city selection; venue/date/time
/// header also comes from bloc state. Sort chips reorder locally by
/// fields the model actually carries. Tapping a referee dispatches
/// [BookingSelectReferee] and opens its profile.
class ChooseRefereeScreen extends StatefulWidget {
  const ChooseRefereeScreen({super.key});

  @override
  State<ChooseRefereeScreen> createState() => _ChooseRefereeScreenState();
}

class _ChooseRefereeScreenState extends State<ChooseRefereeScreen> {
  static const _sorts = [
    'Best Match',
    'Top Rated',
    'Closest',
    'Lowest Price',
    'Most Experienced',
  ];

  String _sort = _sorts.first;
  late Future<List<Referee>> _referees;

  Future<List<Referee>> _discover() {
    final bloc = context.read<BookingBloc>();
    final state = bloc.state;
    final location = state.confirmedLocation ?? state.selectedLocation;
    return bloc.repository.discoverReferees(
      sportId: int.tryParse(state.selectedSport?.id ?? '1') ?? 1,
      bookingType:
          state.scheduleMode == ScheduleMode.daily ? 'DAILY' : 'HOURLY',
      bookingDate: BookingBloc.apiDate(state.selectedDate),
      startTime: BookingBloc.apiTime(state.selectedTime),
      durationMinutes: BookingBloc.durationMinutesFor(
        state.selectedDuration,
        state.scheduleMode,
      ),
      venueName: location?.venue ?? '',
      city: BookingBloc.cityOf(location?.area),
    );
  }

  @override
  void initState() {
    super.initState();
    _referees = _discover();
  }

  List<Referee> _sorted(List<Referee> input) {
    final list = List<Referee>.of(input);
    switch (_sort) {
      case 'Top Rated':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Closest':
        list.sort((a, b) {
          final da = a.distanceKm ?? double.infinity;
          final db = b.distanceKm ?? double.infinity;
          return da.compareTo(db);
        });
      case 'Lowest Price':
        list.sort((a, b) {
          final pa = a.pricePerMatch <= 0 ? double.infinity : a.pricePerMatch;
          final pb = b.pricePerMatch <= 0 ? double.infinity : b.pricePerMatch;
          return pa.compareTo(pb);
        });
      case 'Most Experienced':
        list.sort((a, b) => (b.experienceYears ?? b.matches)
            .compareTo(a.experienceYears ?? a.matches));
      default:
        break; // Best Match: repository order.
    }
    return list;
  }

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
              return ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  PfVenueSummary(
                    sport: state.selectedSport?.name,
                    venue: location?.venue,
                    area: location?.area,
                    meta: location == null
                        ? null
                        : '${state.selectedDate}   \u2022   ${state.selectedTime}',
                  ),
                  if (location != null || state.selectedSport != null)
                    SizedBox(height: gap.space20),
                  Center(
                    child: SportoGradientText(
                      'Choose Referee',
                      gradient: tokens.gradientBlue,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: gap.space10),
                  _SortRow(
                    sorts: _sorts,
                    selected: _sort,
                    onSelect: (s) => setState(() => _sort = s),
                  ),
                  SizedBox(height: gap.space16),
                  FutureBuilder<List<Referee>>(
                    future: _referees,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const PfRefereeCardSkeleton(),
                            SizedBox(height: gap.space10),
                            const PfRefereeCardSkeleton(),
                          ],
                        );
                      }
                      if (snapshot.hasError) {
                        return SportoErrorView(
                          headline: 'Could not load referees',
                          description: 'Check your connection and try again.',
                          onRetry: () => setState(() {
                            _referees = _discover();
                          }),
                        );
                      }
                      final referees = _sorted(
                        snapshot.data ?? const <Referee>[],
                      );
                      if (referees.isEmpty) {
                        return const SportoEmptyView(
                          headline: 'No referees available yet',
                          description:
                              'No eligible referees were returned for this booking. Please try again later.',
                        );
                      }
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < referees.length; i++) ...[
                            PfRefereeCard(
                              referee: referees[i],
                              onTap: () {
                                context
                                    .read<BookingBloc>()
                                    .add(BookingSelectReferee(referees[i]));
                                context.go(
                                  '/book-referee/referee/${referees[i].id}',
                                );
                              },
                            ),
                            if (i != referees.length - 1)
                              SizedBox(height: gap.space10),
                          ],
                        ],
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

class _SortRow extends StatelessWidget {
  final List<String> sorts;
  final String selected;
  final ValueChanged<String> onSelect;

  const _SortRow({
    required this.sorts,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return Row(
      children: [
        Text(
          'Sort By',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
          ),
        ),
        SizedBox(width: gap.space8),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < sorts.length; i++) ...[
                  Semantics(
                    button: true,
                    selected: selected == sorts[i],
                    label: sorts[i],
                    child: GestureDetector(
                      onTap: () => onSelect(sorts[i]),
                      behavior: HitTestBehavior.opaque,
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: SportoSortChip(
                            label: sorts[i],
                            selected: selected == sorts[i],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (i != sorts.length - 1) SizedBox(width: gap.space8),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
