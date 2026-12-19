import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../widgets/booking_time_format.dart';
import '../widgets/extension_success_regions.dart';
import '../widgets/payment_flow/pf_amounts.dart';

/// Figma 52 — extension success.
///
/// All values come from the real extension child booking stored in bloc
/// state ([BookingState.extensionBooking]) plus its parent; unknown
/// values render as `—`. Route: `/book-referee/extension-success`,
/// reached after the extension payment (`extend` + `pay-wallet`).
///
/// Buttons (node layout): `View My Bookings` `Controls` 270x48, r16,
/// transparent fill, `#ED7B00 -> #CF9E24` hairline + gradient label
/// 16/700; `Back to Home` 170x34, pad 16/10, r12, `#283040` @50% +
/// white hairline @40%, label 14/500 `#A0A0A0`, wrapped to a 44px
/// tap target. Column gap 20 throughout.
class ExtensionSuccessScreen extends StatelessWidget {
  const ExtensionSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return MediaQuery.withNoTextScaling(
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          final data = _dataFrom(state);
          return Scaffold(
            backgroundColor: tokens.canvas,
            appBar: SportoBookingAppBar(
              title: '',
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            body: SafeArea(
              top: false,
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  ExtensionAcceptedHero(data: data),
                  SizedBox(height: gap.space20),
                  ExtensionSessionCard(data: data),
                  SizedBox(height: gap.space20),
                  ExtensionRemainingCard(data: data),
                  SizedBox(height: gap.space20),
                  ExtensionScheduledDetails(data: data),
                  SizedBox(height: gap.space20),
                  Center(
                    child: _ViewBookingsButton(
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
          );
        },
      ),
    );
  }

  static ExtensionSuccessData _dataFrom(BookingState state) {
    final child = state.extensionBooking;
    final parent = state.bookingDetails;
    final refereeName = _knownName(child?.refereeName) ??
        _knownName(parent?.refereeName) ??
        'Your referee';
    final durationLabel = (int? minutes) {
      if (minutes == null || minutes <= 0) return '\u2014';
      if (minutes % 60 == 0) {
        final hours = minutes ~/ 60;
        return '$hours hour${hours == 1 ? '' : 's'}';
      }
      return '$minutes min';
    };
    final totalMinutes =
        (parent?.durationMinutes ?? 0) + (child?.durationMinutes ?? 0);
    final childMinutes = child?.durationMinutes;
    return ExtensionSuccessData(
      refereeName: refereeName,
      stayUntilLabel: bookingTimeLabel(child?.scheduledEndAt),
      originalEndLabel: bookingTimeLabel(parent?.scheduledEndAt) ??
          bookingTimeLabel(child?.scheduledStartAt),
      newEndLabel: bookingTimeLabel(child?.scheduledEndAt),
      remainingLabel: childMinutes == null
          ? null
          : '${(childMinutes ~/ 60).toString().padLeft(2, '0')}:${(childMinutes % 60).toString().padLeft(2, '0')}',
      extensionHoursLabel:
          childMinutes == null ? '\u2014' : '+${durationLabel(childMinutes)}',
      totalBookedLabel:
          totalMinutes > 0 ? durationLabel(totalMinutes) : '\u2014',
      amountPaidLabel: child == null ? '\u2014' : pfRupees(child.price),
      paidViaLabel: state.extensionPaidVia ?? '\u2014',
      extensionId: child?.id,
      bookingRef: parent != null
          ? 'REF-${parent.id}'
          : (child == null ? null : 'REF-${child.id}'),
      sport: child?.sport.isNotEmpty == true
          ? child!.sport
          : (parent?.sport ?? ''),
    );
  }

  static String? _knownName(String? name) {
    if (name == null || name.trim().isEmpty) return null;
    const placeholders = {'Awaiting referee', 'Assigned Referee'};
    if (placeholders.contains(name.trim())) return null;
    return name.trim();
  }
}

class _ViewBookingsButton extends StatelessWidget {
  final VoidCallback onTap;
  const _ViewBookingsButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: 'View My Bookings',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: 270,
          height: 48,
          radius: layout.radius16,
          borderGradient: tokens.primaryGradient,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            child: SportoGradientText(
              'View My Bookings',
              gradient: tokens.primaryGradient,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.bold,
                color: Colors.white,
                letterSpacing: 0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
