import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../application/booking_bloc.dart';
import '../../application/booking_models.dart';
import '../widgets/location/booking_location_service.dart';

/// Screens 4-7 - the Game Location screen (Figma E1-04 -> E1-07).
///
/// ONE route (`/book-referee/location`) driven by [BookingState.locationStep]:
/// search -> detected -> venue -> bookingType.
class BookingLocationScreen extends StatelessWidget {
  const BookingLocationScreen({
    super.key,
    this.locationService = const GoogleMapsBookingLocationService(),
  });

  /// GPS + place-search source; tests inject a fake so they never touch
  /// real geolocator or Google Maps.
  final BookingLocationService locationService;

  // No fabricated fallback venue: states that need a selected location
  // render the search/entry state until the user actually picks or
  // enters one (the backend has no partner venue catalogue — venue is
  // free text on quote/create).

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return MediaQuery.withNoTextScaling(
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          return Scaffold(
            backgroundColor: tokens.canvas,
            appBar: SportoBookingAppBar(
              // Figma 06 titles this state "Game Location"; 07-09 use
              // "Book A Referee" (subtitle stays "Book A Referee").
              title: state.locationStep == LocationStep.search
                  ? 'Game Location'
                  : 'Book A Referee',
              subtitle: 'Book A Referee',
              onBack: () => context.canPop() ? context.pop() : context.go('/'),
            ),
            body: SafeArea(top: false, child: _stateBody(context, state)),
          );
        },
      ),
    );
  }

  Widget _stateBody(BuildContext context, BookingState state) {
    final location = state.confirmedLocation ?? state.selectedLocation;
    switch (state.locationStep) {
      case LocationStep.search:
        return _SearchState(service: locationService);
      case LocationStep.detected:
        return location == null
            ? _SearchState(service: locationService)
            : _DetectedState(location: location, service: locationService);
      case LocationStep.venue:
        return location == null
            ? _SearchState(service: locationService)
            : _VenueState(location: location, service: locationService);
      case LocationStep.bookingType:
        return location == null
            ? _SearchState(service: locationService)
            : _BookingTypeState(
                sport: state.selectedSport?.name ?? '',
                location: location,
              );
    }
  }
}

// ---------------------------------------------------------------------------
// State 0 - search (E1-04)
// ---------------------------------------------------------------------------

class _SearchState extends StatelessWidget {
  final BookingLocationService service;
  const _SearchState({required this.service});

  @override
  Widget build(BuildContext context) {
    final gap = context.sportoLayout;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
      children: [
        const _SportSummaryCard(),
        SizedBox(height: gap.space20),
        _PromptAndFields(service: service),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// State 1 - detected (E1-05)
// ---------------------------------------------------------------------------

class _DetectedState extends StatelessWidget {
  final Location location;
  final BookingLocationService service;
  const _DetectedState({required this.location, required this.service});

  @override
  Widget build(BuildContext context) {
    final gap = context.sportoLayout;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
      children: [
        const _SportSummaryCard(),
        SizedBox(height: gap.space20),
        _PromptAndFields(service: service),
        SizedBox(height: gap.space30),
        _GameLocationSection(
          label: 'Current Location',
          venue: null,
          area: location.area,
        ),
        SizedBox(height: gap.space30),
        Row(
          children: [
            Expanded(
              flex: 140,
              child: _Button(
                label: 'Change Location',
                color: context.sporto.border,
                onTap: () => context
                    .read<BookingBloc>()
                    .add(const BookingResetLocation()),
              ),
            ),
            SizedBox(width: gap.space14),
            Expanded(
              flex: 196,
              child: _Button(
                label: 'Confirm & Continue',
                gradient: context.sporto.primaryGradient,
                onTap: () => context
                    .read<BookingBloc>()
                    .add(const BookingConfirmLocation()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// State 2 - venue (E1-06)
// ---------------------------------------------------------------------------

class _VenueState extends StatelessWidget {
  final Location location;
  final BookingLocationService service;
  const _VenueState({required this.location, required this.service});

  @override
  Widget build(BuildContext context) {
    final gap = context.sportoLayout;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
      children: [
        const _SportSummaryCard(),
        SizedBox(height: gap.space20),
        _PromptAndFields(service: service),
        SizedBox(height: gap.space20),
        _GameLocationSection(
          label: 'Current Location',
          venue: location.venue,
          area: location.area,
        ),
        SizedBox(height: gap.space20),
        _Button(
          label: 'Confirm & Continue',
          gradient: context.sporto.primaryGradient,
          onTap: () =>
              context.read<BookingBloc>().add(const BookingSelectBookingType()),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// State 3 - booking type (E1-07)
// ---------------------------------------------------------------------------

class _BookingTypeState extends StatelessWidget {
  final String sport;
  final Location location;
  const _BookingTypeState({required this.sport, required this.location});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, gap.space10, 20, gap.space20),
      children: [
        _VenueHeaderCard(sport: sport, location: location),
        SizedBox(height: gap.space20),
        Center(
          child: SportoGradientText(
            'How would you like to book?',
            gradient: tokens.gradientBlue,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.semiBold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(height: gap.space20),
        _BookingModeCard(
          icon: const SportoSvgIcon(SportoRefereeBookingIcons.flashGreen,
              size: 20),
          title: 'Find Me a Referee',
          description:
              "Send your request to available referees nearby. SPOTO automatically finds a suitable match \u2014 you don't pick a specific referee.",
          bullets: const [
            'Faster booking',
            'Nearby, eligible referees',
            'First valid acceptance wins',
          ],
          cardGradient:
              _flatGradient(tokens.accentGreen.withValues(alpha: 0.06)),
          cardBorder: tokens.accentGreen.withValues(alpha: 0.2),
          buttonColor: tokens.accentGreen,
          buttonLabel: 'Quick Book',
          bulletIcon: SportoRefereeBookingIcons.checkGreen,
          onTap: () {
            context
                .read<BookingBloc>()
                .add(const BookingChooseMode(BookingMode.quick));
            context.go('/book-referee/schedule');
          },
        ),
        SizedBox(height: gap.space20),
        _BookingModeCard(
          icon: const SportoSvgIcon(SportoRefereeBookingIcons.profileTwoUser,
              size: 20),
          title: 'Choose Your Referee',
          description:
              'Browse referee profiles and pick the one you want. Compare rating, experience, distance and price.',
          bullets: const [
            'Compare ratings & reviews',
            'See distance & pricing upfront',
            'Pick exactly who you want',
          ],
          // Figma: gradientBlue at 6% alpha, 20%-alpha gradient hairline.
          cardGradient: _alphaGradient(tokens.gradientBlue, 0.06),
          cardBorderGradient: _alphaGradient(tokens.gradientBlue, 0.2),
          cardBorder: null,
          buttonColor: null,
          buttonGradient: tokens.gradientBlue,
          buttonLabel: 'Browse Referees',
          bulletIcon: SportoRefereeBookingIcons.checkBlue,
          onTap: () {
            context
                .read<BookingBloc>()
                .add(const BookingChooseMode(BookingMode.choose));
            context.go('/book-referee/referee');
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Shared pieces
// ---------------------------------------------------------------------------

class _SportSummaryCard extends StatelessWidget {
  const _SportSummaryCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        final sport = state.selectedSport?.name ?? 'Cricket';
        final pink = LinearGradient(
          colors: tokens.gradientPink.colors
              .map((c) => c.withValues(alpha: 0.1))
              .toList(),
        );
        return SportoGlassSurface(
          radius: layout.radius16,
          gradient: pink,
          blur: layout.glassBlur,
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Text(
                'Sport',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                ),
              ),
              const Spacer(),
              const SportoSvgIcon(SportoRefereeBookingIcons.sport,
                  width: 17, height: 16),
              SizedBox(width: layout.space8),
              Text(
                sport,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.bold,
                  color: tokens.accentGreen,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PromptAndFields extends StatefulWidget {
  final BookingLocationService service;
  const _PromptAndFields({required this.service});

  @override
  State<_PromptAndFields> createState() => _PromptAndFieldsState();
}

class _PromptAndFieldsState extends State<_PromptAndFields> {
  bool _resolvingGps = false;

  Future<void> _useCurrentLocation() async {
    if (_resolvingGps) return;
    setState(() => _resolvingGps = true);
    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<BookingBloc>();
    Location? location;
    try {
      location = await widget.service.currentLocation();
    } catch (_) {
      if (!mounted) return;
      setState(() => _resolvingGps = false);
      messenger.showSnackBar(
        const SnackBar(
          content:
              Text('Could not get your current location. Please try again.'),
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _resolvingGps = false);
    if (location == null) {
      // Permission denied (or unavailable): say so and never set a fake
      // location.
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Location permission is required to use your current location.',
          ),
        ),
      );
      return;
    }
    bloc.add(BookingSelectLocation(location));
  }

  Future<void> _searchPlaces() async {
    final bloc = context.read<BookingBloc>();
    final location = await widget.service.searchPlaces(context);
    if (!mounted || location == null) return;
    bloc.add(BookingSelectLocation(location));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final gap = context.sportoLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Figma 06: heading + supporting line are centred (20,164 350 wide).
        Center(
          child: SportoGradientText(
            'Where is your game?',
            gradient: tokens.gradientBlue,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.semiBold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(height: gap.space10),
        Text(
          "The referee needs to know exactly where they're expected to report.",
          textAlign: TextAlign.center,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.regular,
            color: tokens.muted,
            height: 1.3,
          ),
        ),
        SizedBox(height: gap.space20),
        _Field(
          leading: const SportoSvgIcon(SportoRefereeBookingIcons.gps, size: 24),
          text: 'Use My Current Location',
          textColor: Theme.of(context).colorScheme.onSurface,
          trailing: _resolvingGps
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: tokens.accentGreen,
                  ),
                )
              : null,
          onTap: _resolvingGps ? null : _useCurrentLocation,
        ),
        SizedBox(height: gap.space20),
        Text(
          'Or search venue, area or address',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: tokens.muted,
          ),
        ),
        SizedBox(height: gap.space8),
        _Field(
          text: 'Select Current Location',
          textColor: tokens.muted,
          trailing: SportoSvgIcon(
            SportoRefereeBookingIcons.search,
            width: 19.5,
            height: 20,
          ),
          onTap: _searchPlaces,
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  final Widget? leading;
  final String text;
  final Color textColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _Field({
    this.leading,
    required this.text,
    required this.textColor,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Semantics(
      button: true,
      label: text,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SportoGlassSurface(
          height: 48,
          radius: layout.radius14,
          blur: layout.glassBlur,
          color: tokens.cardElevated,
          borderGradient: SportoGlassBorders.white,
          padding: EdgeInsets.symmetric(
              horizontal: layout.space16, vertical: layout.space6),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: layout.space10),
              ],
              Expanded(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.medium,
                    color: textColor,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

class _GameLocationSection extends StatelessWidget {
  final String label;
  final String? venue;
  final String area;

  const _GameLocationSection({
    required this.label,
    required this.venue,
    required this.area,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Your Game Location',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.medium,
            color: tokens.accentGreen,
          ),
        ),
        SizedBox(height: layout.space10),
        SportoGlassSurface(
          radius: layout.radius16,
          blur: layout.glassBlur,
          gradient: _flatGradient(tokens.accentGreen.withValues(alpha: 0.06)),
          borderColor: tokens.accentGreen.withValues(alpha: 0.2),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.medium,
                  color: tokens.muted,
                  letterSpacing: 0,
                ),
              ),
              SizedBox(height: layout.space4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SportoSvgIcon(SportoRefereeBookingIcons.pinGreen,
                      width: 11, height: 12),
                  SizedBox(width: layout.space4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (venue != null)
                          Text(
                            venue!,
                            style: SportoTextStyles.text(
                              size: SportoTextStyles.size14,
                              weight: SportoTextStyles.medium,
                              color: Theme.of(context).colorScheme.onSurface,
                              letterSpacing: 0,
                            ),
                          ),
                        Text(
                          area,
                          style: SportoTextStyles.text(
                            size: venue != null
                                ? SportoTextStyles.size12
                                : SportoTextStyles.size14,
                            weight: venue != null
                                ? SportoTextStyles.regular
                                : SportoTextStyles.medium,
                            color: venue != null
                                ? tokens.muted
                                : Theme.of(context).colorScheme.onSurface,
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SizedBox(height: layout.space8),
        Text(
          'This is where your referee will be required to report.',
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.regular,
            color: tokens.muted,
            letterSpacing: 0,
          ),
        ),
      ],
    );
  }
}

class _VenueHeaderCard extends StatelessWidget {
  final String sport;
  final Location location;
  const _VenueHeaderCard({required this.sport, required this.location});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final pink = LinearGradient(
      colors: tokens.gradientPink.colors
          .map((c) => c.withValues(alpha: 0.2))
          .toList(),
    );
    return SportoGlassSurface(
      radius: layout.radius20,
      gradient: pink,
      blur: layout.glassBlur,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const SportoSvgIcon(SportoRefereeBookingIcons.sport,
                  width: 17, height: 16),
              SizedBox(width: layout.space8),
              Text(
                sport,
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.bold,
                  color: tokens.accentGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: layout.space6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SportoSvgIcon(SportoRefereeBookingIcons.pinGreen,
                  width: 11, height: 12),
              SizedBox(width: layout.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      location.venue,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.medium,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      location.area,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size12,
                        weight: SportoTextStyles.regular,
                        color: tokens.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookingModeCard extends StatelessWidget {
  final Widget icon;
  final String title;
  final String description;
  final List<String> bullets;
  final Gradient cardGradient;
  final Color? cardBorder;
  final Gradient? cardBorderGradient;
  final Color? buttonColor;
  final Gradient? buttonGradient;
  final String buttonLabel;
  final String bulletIcon;
  final VoidCallback onTap;

  const _BookingModeCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.bullets,
    required this.cardGradient,
    required this.cardBorder,
    required this.buttonLabel,
    required this.bulletIcon,
    required this.onTap,
    this.cardBorderGradient,
    this.buttonColor,
    this.buttonGradient,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return SportoGlassSurface(
      radius: layout.radius20,
      gradient: cardGradient,
      blur: layout.glassBlur,
      borderColor: cardBorder,
      borderGradient: cardBorderGradient,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              icon,
              SizedBox(width: layout.space4),
              Expanded(
                child: Text(
                  title,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size16,
                    weight: SportoTextStyles.semiBold,
                    color: onSurface,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: layout.space8),
          Text(
            description,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
              height: 1.5,
            ),
          ),
          SizedBox(height: layout.space12),
          for (final bullet in bullets) ...[
            Row(
              children: [
                SportoSvgIcon(bulletIcon, width: 8.7, height: 6),
                SizedBox(width: layout.space6),
                Expanded(
                  child: Text(
                    bullet,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size11,
                      weight: SportoTextStyles.medium,
                      color: tokens.muted,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: layout.space4),
          ],
          SizedBox(height: layout.space12),
          Center(
            child: SizedBox(
              width: 270,
              height: 48,
              child: _Button(
                label: buttonLabel,
                color: buttonColor,
                gradient: buttonGradient,
                textColor: tokens.canvas,
                weight: SportoTextStyles.bold,
                onTap: onTap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Button extends StatelessWidget {
  final String label;
  final Color? color;
  final Gradient? gradient;
  final Color? textColor;
  final FontWeight weight;
  final VoidCallback onTap;

  const _Button({
    required this.label,
    this.color,
    this.gradient,
    this.textColor,
    this.weight = SportoTextStyles.semiBold,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final base = gradient?.colors.first ?? color ?? tokens.cardElevated;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        height: 48,
        child: SportoGlassSurface(
          radius: layout.radius16,
          color: gradient == null ? color : null,
          gradient: gradient,
          shadows: layout.buttonShadow(base),
          child: Center(
            child: Text(
              label,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size14,
                weight: weight,
                color: textColor ?? Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Applies [alpha] to every stop of [g] (used for the Figma 6%-alpha cards).
LinearGradient _alphaGradient(Gradient g, double alpha) {
  final lg = g is LinearGradient ? g : null;
  return LinearGradient(
    begin: lg?.begin ?? Alignment.topLeft,
    end: lg?.end ?? Alignment.bottomRight,
    colors: g.colors.map((c) => c.withValues(alpha: alpha)).toList(),
    stops: lg?.stops,
  );
}

/// Flat single-colour fill expressed as a gradient (Figma solid card fills).
LinearGradient _flatGradient(Color c) => LinearGradient(colors: [c, c]);
