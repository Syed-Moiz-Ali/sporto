import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';

/// Select Sport (Figma 05 / 16).
///
/// Two-column grid of 167x91 r14 cards (gap 16): centred 50px icon tile
/// over a centred 12px label. Selected card uses [SportoDesignTokens.gradientBlue].
/// The selectable sport list is the one the previous implementation
/// defined (the bloc state exposes no sports catalogue); marked as a gap
/// in the rebuild report. Selecting a sport persists it via
/// [BookingSelectSport] and continues to `/book-referee/location`.
class SelectSportScreen extends StatelessWidget {
  const SelectSportScreen({super.key});

  /// (name, svg asset or null, emoji or null). Unchanged from the previous
  /// implementation; Figma reuses the football vector for "Darts".
  static const List<(String, String?, String?)> _sports = [
    ('Cricket', SportoRefereeBookingIcons.sportCricket, null),
    ('Football', SportoRefereeBookingIcons.sportFootball, null),
    ('Badminton', null, '\u{1F3F8}'),
    ('Basketball', null, '\u{1F3C0}'),
    ('Darts', null, '\u{1F3AF}'),
    ('Hockey', null, '\u{1F3D1}'),
    ('Kabaddi', null, '\u{1F93C}'),
    ('Kho Kho', null, '\u{1F3C3}'),
    ('Table Tennis', null, '\u{1F3D3}'),
    ('Throwball', null, '\u{1F3D0}'),
    ('Volleyball', null, '\u{1F3D0}'),
  ];

  @override
  Widget build(BuildContext context) {
    final gap = context.sportoLayout;
    final tokens = context.sporto;
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        appBar: SportoBookingAppBar(
          title: 'Select Sport',
          subtitle: 'Book A Referee',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        body: SafeArea(
          top: false,
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              final selectedName = state.selectedSport?.name;
              return ListView(
                padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
                children: [
                  Center(
                    child: SportoGradientText(
                      'Which sport needs an official?',
                      gradient: tokens.gradientBlue,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: gap.space20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cardWidth =
                          (constraints.maxWidth - gap.space16) / 2;
                      return Wrap(
                        spacing: gap.space16,
                        runSpacing: gap.space16,
                        children: [
                          for (final sport in _sports)
                            _SportCard(
                              width: cardWidth,
                              name: sport.$1,
                              asset: sport.$2,
                              emoji: sport.$3,
                              selected: selectedName == sport.$1,
                              onTap: () {
                                context.read<BookingBloc>().add(
                                      BookingSelectSport(
                                        Sport(
                                          id: sport.$1.toLowerCase(),
                                          name: sport.$1,
                                        ),
                                      ),
                                    );
                                context.go('/book-referee/location');
                              },
                            ),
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

class _SportCard extends StatelessWidget {
  final double width;
  final String name;
  final String? asset;
  final String? emoji;
  final bool selected;
  final VoidCallback onTap;

  const _SportCard({
    required this.width,
    required this.name,
    required this.asset,
    required this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          width: width,
          height: 91,
          radius: layout.radius14,
          gradient: selected ? tokens.gradientBlue : null,
          color: selected ? null : tokens.cardElevated.withValues(alpha: 0.3),
          borderColor: tokens.hairlineWarm.withValues(alpha: 0.08),
          padding: EdgeInsets.symmetric(
            horizontal: layout.space10,
            vertical: layout.space8,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _iconTile(context),
              SizedBox(height: layout.space10),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: selected
                      ? SportoTextStyles.semiBold
                      : SportoTextStyles.medium,
                  color: selected ? tokens.canvas : tokens.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconTile(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    if (asset != null) {
      return SportoGlassSurface(
        width: 50,
        height: 50,
        radius: layout.radius16,
        color: tokens.iconTile.withValues(alpha: selected ? 0.35 : 0.5),
        child: Center(child: SportoSvgIcon(asset!, width: 50, height: 50)),
      );
    }
    return SportoGlassSurface(
      width: 50,
      height: 50,
      radius: layout.radius16,
      blur: layout.glassBlur,
      color: tokens.iconTile.withValues(alpha: 0.5),
      borderColor: tokens.whiteOverlay10,
      child: Center(
        child: Text(
          emoji ?? '',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size28,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
