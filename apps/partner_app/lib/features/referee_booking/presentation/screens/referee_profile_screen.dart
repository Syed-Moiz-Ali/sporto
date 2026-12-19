import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/booking_primary_button.dart';
import '../widgets/discovery/pf_venue_summary.dart';

/// Referee Profile (Figma 23).
///
/// Header/stats/pricing are built only from the selected [Referee] in
/// bloc state. The model carries no bio, review list, availability, or
/// hourly/daily price split, so those Figma sections are omitted (gap
/// reported) instead of showing invented copy. With no selection the
/// screen shows a designed empty state; booking still routes to
/// `/book-referee/summary` when a referee is selected.
class RefereeProfileScreen extends StatelessWidget {
  const RefereeProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Referee Profile',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              final ref = state.selectedReferee;
              if (ref == null) {
                return const SportoEmptyView(
                  headline: 'No referee selected',
                  description:
                      'Choose a referee from the list to view their profile.',
                );
              }
              final location =
                  state.confirmedLocation ?? state.selectedLocation;
              return ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  _RefereeHeader(referee: ref),
                  if (_hasStats(ref)) ...[
                    SizedBox(height: gap.space20),
                    _StatsRow(referee: ref),
                  ],
                  if (ref.pricePerMatch > 0) ...[
                    SizedBox(height: gap.space20),
                    Text(
                      'Pricing',
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.semiBold,
                        color: tokens.muted,
                        letterSpacing: 0,
                      ),
                    ),
                    SizedBox(height: gap.space10),
                    _PricingRow(referee: ref),
                  ],
                  if (location != null || state.selectedSport != null) ...[
                    SizedBox(height: gap.space20),
                    PfVenueSummary(
                      sport: ref.sport.isNotEmpty
                          ? ref.sport
                          : state.selectedSport?.name,
                      venue: location?.venue,
                      area: location?.area,
                    ),
                  ],
                  SizedBox(height: gap.space20),
                  BookingPrimaryButton(
                    label: 'Book This Referee',
                    onTap: () => context.go('/book-referee/summary'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  bool _hasStats(Referee r) =>
      r.rating > 0 || r.matches > 0 || r.distanceKm != null;
}

class _RefereeHeader extends StatelessWidget {
  final Referee referee;

  const _RefereeHeader({required this.referee});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius16,
      color: tokens.card,
      borderGradient: SportoGlassBorders.green,
      padding: const EdgeInsets.all(10),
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
              SportoRefereeBookingIcons.avatarRefereePhoto,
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
                Text(
                  referee.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size15,
                    weight: SportoTextStyles.semiBold,
                    color: Colors.white,
                    letterSpacing: 0,
                  ),
                ),
                SizedBox(height: layout.space2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        referee.sport,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.semiBold,
                          color: tokens.accentGreen,
                          letterSpacing: 0,
                        ),
                      ),
                    ),
                    if (referee.level > 0) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        child: SportoSvgIcon(
                          SportoRefereeBookingIcons.dotSeparator,
                          size: 3,
                        ),
                      ),
                      Text(
                        '${referee.level} Level',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.muted,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                    if (referee.experienceYears != null &&
                        referee.experienceYears! > 0) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        child: SportoSvgIcon(
                          SportoRefereeBookingIcons.dotSeparator,
                          size: 3,
                        ),
                      ),
                      Text(
                        '${referee.experienceYears} yrs',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size12,
                          weight: SportoTextStyles.medium,
                          color: tokens.muted,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final Referee referee;

  const _StatsRow({required this.referee});

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    if (referee.rating > 0) {
      chips.add(
        Expanded(
          child: SportoStatChip(
            value: referee.rating.toStringAsFixed(1),
            label: 'Rating',
            icon: const SportoSvgIcon(
              SportoRefereeBookingIcons.starGold,
              size: 14,
            ),
          ),
        ),
      );
    }
    if (referee.matches > 0) {
      if (chips.isNotEmpty) chips.add(const SizedBox(width: 14));
      chips.add(
        Expanded(
          child: SportoStatChip(
            value: '${referee.matches}',
            label: 'Matches',
          ),
        ),
      );
    }
    if (referee.distanceKm != null) {
      if (chips.isNotEmpty) chips.add(const SizedBox(width: 14));
      chips.add(
        Expanded(
          child: SportoStatChip(
            value: '${referee.distanceKm!.toStringAsFixed(1)} km',
            label: 'Distance',
          ),
        ),
      );
    }
    return Row(children: chips);
  }
}

class _PricingRow extends StatelessWidget {
  final Referee referee;

  const _PricingRow({required this.referee});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final pink = LinearGradient(
      colors: tokens.gradientPink.colors
          .map((c) => c.withValues(alpha: 0.1))
          .toList(),
    );
    final price = referee.pricePerMatch;
    final priceLabel =
        price == price.roundToDouble() ? '₹${price.toInt()}' : '₹$price';
    return SportoGlassSurface(
      radius: layout.radius16,
      gradient: pink,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Text(
            'Per Match',
            style: SportoTextStyles.text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.semiBold,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
          const Spacer(),
          Text(
            priceLabel,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.semiBold,
              color: Colors.white,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}
