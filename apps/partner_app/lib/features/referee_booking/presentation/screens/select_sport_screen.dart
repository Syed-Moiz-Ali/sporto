import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';

/// Select Sport (Figma 05 / 16).
///
/// Two-column grid of 167x91 r14 cards (gap 16): centred 50px icon tile
/// over a centred 12px label. Selected card uses [SportoDesignTokens.gradientBlue].
/// The sport list comes from the partner sports API via
/// [BookingState.sports] (`BookingLoadSports` is dispatched on entry);
/// loading, error-with-retry and empty states are shown instead of any
/// fabricated catalogue. Selecting a sport persists it (with its real
/// API id) via [BookingSelectSport] and continues to
/// `/book-referee/location`.
class SelectSportScreen extends StatefulWidget {
  const SelectSportScreen({super.key});

  @override
  State<SelectSportScreen> createState() => _SelectSportScreenState();
}

class _SelectSportScreenState extends State<SelectSportScreen> {
  /// Icon per sport name (lowercase); API sports without an entry fall
  /// back to a generic medal glyph. Cricket/Football use ui_kit vectors.
  static const Map<String, (String?, String?)> _sportIcons = {
    'cricket': (SportoRefereeBookingIcons.sportCricket, null),
    'football': (SportoRefereeBookingIcons.sportFootball, null),
    'badminton': (null, '\u{1F3F8}'),
    'basketball': (null, '\u{1F3C0}'),
    'darts': (null, '\u{1F3AF}'),
    'hockey': (null, '\u{1F3D1}'),
    'kabaddi': (null, '\u{1F93C}'),
    'kho kho': (null, '\u{1F3C3}'),
    'table tennis': (null, '\u{1F3D3}'),
    'throwball': (null, '\u{1F3D0}'),
    'volleyball': (null, '\u{1F3D0}'),
  };

  (String?, String?) _iconFor(String name) =>
      _sportIcons[name.trim().toLowerCase()] ?? (null, '\u{1F3C5}');

  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(const BookingLoadSports());
  }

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
              final selectedId = state.selectedSport?.id;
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
                  if (state.sportsLoading && state.sports.isEmpty)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cardWidth =
                            (constraints.maxWidth - gap.space16) / 2;
                        return Wrap(
                          spacing: gap.space16,
                          runSpacing: gap.space16,
                          children: [
                            for (var i = 0; i < 6; i++)
                              SkeletonLine(
                                width: cardWidth - 2,
                                height: 89,
                                radius: 14,
                              ),
                          ],
                        );
                      },
                    )
                  else if (state.sportsError != null && state.sports.isEmpty)
                    SportoErrorView(
                      headline: 'Could not load sports',
                      description: 'Check your connection and try again.',
                      onRetry: () => context
                          .read<BookingBloc>()
                          .add(const BookingLoadSports()),
                    )
                  else if (state.sports.isEmpty)
                    const SportoEmptyView(
                      headline: 'No sports available yet',
                      description:
                          'Sports you can book a referee for will appear here.',
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cardWidth =
                            (constraints.maxWidth - gap.space16) / 2;
                        return Wrap(
                          spacing: gap.space16,
                          runSpacing: gap.space16,
                          children: [
                            for (final sport in state.sports)
                              _SportCard(
                                width: cardWidth,
                                name: sport.name,
                                asset: _iconFor(sport.name).$1,
                                emoji: _iconFor(sport.name).$2,
                                selected: selectedId == sport.id,
                                onTap: () {
                                  context.read<BookingBloc>().add(
                                        BookingSelectSport(sport),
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
          // SportoGlassSurface's border adds 2px around the core, so
          // request 2px less to land on the Figma 167x91 card box.
          width: width - 2,
          height: 89,
          radius: layout.radius14,
          gradient: selected ? tokens.gradientBlue : null,
          color: selected ? null : tokens.cardElevated.withValues(alpha: 0.3),
          borderColor: tokens.hairlineWarm.withValues(alpha: 0.08),
          padding: EdgeInsets.symmetric(
            horizontal: layout.space10,
            vertical: layout.space6,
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
