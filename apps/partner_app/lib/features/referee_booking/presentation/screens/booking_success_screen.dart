import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/payment_flow/pf_details_card.dart';
import '../widgets/payment_flow/pf_gradient_cta.dart';

/// Booking success — Figma 13 (quick, `REFEREE FOUND!`) /
/// 26 (direct, `BOOKING CONFIRMED!`).
///
/// Geometry (390 canvas, 20 gutters, gap 20): hero DocCard 350x280/298
/// r30 pad 20/40/20/30 with a 120x120 r40 party tile, ref strip 350x56,
/// referee card 350x77, compact details section, outlined
/// `View My Bookings` 270x48 + `Back to Home` 170x34 pill.
///
/// Every value comes from bloc state (created booking, selected referee,
/// confirmed location, schedule selections). Missing pieces are omitted
/// rather than filled with demo data: no ref strip without a booking, no
/// referee card while the booking is still unassigned.
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    final state = context.watch<BookingBloc>().state;
    final isReferee = state.bookingMode == BookingMode.choose;
    final booking = state.bookingDetails;
    final referee = state.selectedReferee;
    final refereeName = _knownRefereeName(state);
    final sport = booking?.sport ??
        referee?.sport ??
        state.selectedSport?.name ??
        'Cricket';
    final venue = state.confirmedLocation?.venue ??
        state.selectedLocation?.venue ??
        booking?.venue;
    final area = state.confirmedLocation?.area ?? state.selectedLocation?.area;
    final bookingType =
        state.scheduleMode == ScheduleMode.daily ? 'Daily' : 'Hourly';

    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: '',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            children: [
              _SuccessHero(
                title: isReferee ? 'BOOKING CONFIRMED!' : 'REFEREE FOUND!',
                subtitleName: isReferee ? refereeName : null,
                subtitleText: _subtitle(
                  isReferee: isReferee,
                  hasName: refereeName != null,
                  sport: sport,
                ),
              ),
              if (booking != null) ...[
                SizedBox(height: gap.space20),
                _RefStrip(refId: booking.id, sport: booking.sport),
              ],
              if (refereeName != null) ...[
                SizedBox(height: gap.space20),
                _RefereeCard(
                  name: refereeName,
                  rating: referee?.rating,
                  level: referee?.level ?? booking?.level,
                  matches: referee?.matches,
                  distanceKm: referee?.distanceKm,
                  sport: sport,
                ),
              ],
              SizedBox(height: gap.space20),
              PfDetailsCard(
                compact: true,
                venue: isReferee ? venue : null,
                location: area ?? venue,
                date: state.selectedDate,
                time: state.selectedTime,
                duration: state.selectedDuration,
                bookingType: bookingType,
              ),
              SizedBox(height: gap.space20),
              Center(
                child: PfOutlinedCta(
                  label: 'View My Bookings',
                  onTap: () => context.go('/book-referee/bookings'),
                ),
              ),
              SizedBox(height: gap.space20),
              Center(
                child: SizedBox(
                  height: 44,
                  child: Center(
                    child: _BackHomePill(
                      onTap: () => context.go('/'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(
      {required bool isReferee, required bool hasName, required String sport}) {
    if (isReferee) {
      return hasName
          ? ' is confirmed for your match.'
          : 'Your booking is confirmed.';
    }
    return 'Your registration for SPOTO Random $sport is confirmed.';
  }

  String? _knownRefereeName(BookingState state) {
    final selected = state.selectedReferee?.name;
    if (selected != null && selected.isNotEmpty) return selected;
    final booked = state.bookingDetails?.refereeName;
    if (booked == null || booked.isEmpty) return null;
    const placeholders = {'Awaiting referee', 'Assigned Referee'};
    if (placeholders.contains(booked)) return null;
    return booked;
  }
}

class _SuccessHero extends StatelessWidget {
  final String title;
  final String? subtitleName;
  final String subtitleText;
  const _SuccessHero({
    required this.title,
    required this.subtitleText,
    this.subtitleName,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius30,
      color: tokens.cardElevated,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: tokens.iconTile,
              borderRadius: BorderRadius.circular(layout.radius30 + 10),
            ),
            child: const Center(
              child: Text('\u{1F389}', style: TextStyle(fontSize: 64)),
            ),
          ),
          SizedBox(height: layout.space30),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size24,
              weight: SportoTextStyles.bold,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 0,
            ),
          ),
          SizedBox(height: layout.space12),
          Text.rich(
            TextSpan(
              children: [
                if (subtitleName != null)
                  TextSpan(
                    text: subtitleName,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size16,
                      weight: SportoTextStyles.semiBold,
                      color: tokens.gold,
                      letterSpacing: 0,
                    ),
                  ),
                TextSpan(
                  text: subtitleText,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size16,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Ref strip (Figma 13/26 `DocCard` 350x56, r16, pad 12): booking ref +
/// green `Booking Confirmed` on line 1, sport in green on line 2.
class _RefStrip extends StatelessWidget {
  final String refId;
  final String sport;
  const _RefStrip({required this.refId, required this.sport});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius16,
      blur: layout.glassBlur,
      color: tokens.card,
      borderGradient: SportoGlassBorders.green,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  refId,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size10,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                    letterSpacing: 0,
                  ),
                ),
              ),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tokens.accentGreen,
                ),
              ),
              SizedBox(width: layout.space4),
              Text(
                'Booking Confirmed',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size10,
                  weight: SportoTextStyles.medium,
                  color: tokens.accentGreen,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            sport,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.semiBold,
              color: tokens.accentGreen,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

/// Referee card (Figma 13/26 `DocCard` 350x77, r16, pad 12): 50x50 avatar
/// (r13.16) + name, rating/level line, matches/distance line. Only fields
/// present in state render.
class _RefereeCard extends StatelessWidget {
  final String name;
  final double? rating;
  final int? level;
  final int? matches;
  final double? distanceKm;
  final String sport;

  const _RefereeCard({
    required this.name,
    required this.sport,
    this.rating,
    this.level,
    this.matches,
    this.distanceKm,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final meta = <Widget>[];
    if (rating != null) {
      meta.add(const SportoSvgIcon(SportoRefereeBookingIcons.starGold,
          width: 12, height: 12));
      meta.add(SizedBox(width: layout.space4));
      meta.add(Text(
        rating!.toStringAsFixed(1),
        style: _metaStyle(context),
      ));
      meta.add(SizedBox(width: layout.space4));
      meta.add(_dot(context));
      meta.add(SizedBox(width: layout.space4));
    }
    if (level != null) {
      meta.add(Text('$level Level', style: _metaStyle(context)));
    }
    final sub = <Widget>[];
    if (matches != null) {
      sub.add(Text('$matches matches', style: _metaStyle(context)));
      if (distanceKm != null) {
        sub.add(SizedBox(width: layout.space6));
        sub.add(_dot(context));
        sub.add(SizedBox(width: layout.space6));
      }
    }
    if (distanceKm != null) {
      sub.add(Text('${distanceKm!.toStringAsFixed(1)} km',
          style: _metaStyle(context)));
    }

    return SportoGlassSurface(
      radius: layout.radius16,
      blur: layout.glassBlur,
      color: tokens.card,
      padding: const EdgeInsets.all(12),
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
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size16,
                    weight: SportoTextStyles.semiBold,
                    color: Theme.of(context).colorScheme.onSurface,
                    letterSpacing: 0,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  SizedBox(height: layout.space2),
                  Row(children: meta),
                ],
                if (sub.isNotEmpty) ...[
                  SizedBox(height: layout.space2),
                  Row(children: sub),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.sporto.muted,
      ),
    );
  }

  TextStyle _metaStyle(BuildContext context) {
    return SportoTextStyles.text(
      size: SportoTextStyles.size12,
      weight: SportoTextStyles.medium,
      color: context.sporto.muted,
      letterSpacing: 0,
    );
  }
}

/// `Back to Home` pill (Figma 13/26: 170x34, r12, `#283040` @50% + white
/// hairline, label 14/500 muted), wrapped to a 44px tap target by caller.
class _BackHomePill extends StatelessWidget {
  final VoidCallback onTap;
  const _BackHomePill({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: 'Back to Home',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: 170,
          height: 34,
          radius: layout.radius12,
          color: tokens.border.withValues(alpha: 0.5),
          borderGradient: const LinearGradient(
            colors: [
              Color(0x14FFFFFF),
              Color(0x0AFFFFFF),
              Color(0x14FFFFFF),
            ],
            stops: [0, 0.475, 1],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Center(
            child: Text(
              'Back to Home',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size14,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
