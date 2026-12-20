import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../../app/router/app_router.dart';
import 'referee_tab_data.dart';
import 'referee_tab_widgets.dart';

/// Referee assigned success (`redesign/refree_standalone_tab` screen 03).
///
/// Every value comes from [RefereeAssignmentResult] (the match that was
/// assigned, the picked referee and, when the flow started from a booking,
/// that booking). Segments the API did not provide are omitted, never filled
/// with sample copy.
class RefereeAssignedSuccessScreen extends StatelessWidget {
  final RefereeAssignmentResult result;
  final VoidCallback? onBackToHome;

  const RefereeAssignedSuccessScreen({
    super.key,
    required this.result,
    this.onBackToHome,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final metrics = context.sportoResponsive;
    final match = result.match;

    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: const Color(0xFF090C10),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(onBack: () => Navigator.maybePop(context)),
              Expanded(
                child: SportoResponsiveContent(
                  applyHorizontalPadding: false,
                  child: ListView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20 * scale,
                      10 * scale,
                      20 * scale,
                      metrics.bottomContentPadding(context) + 24 * scale,
                    ),
                    children: [
                      _HeroCard(result: result),
                      const SizedBox(height: 20),
                      _BookingCard(result: result),
                      const SizedBox(height: 20),
                      _AssignedRefereeCard(result: result),
                      const SizedBox(height: 20),
                      _MatchDetailsCard(result: result),
                      const SizedBox(height: 20),
                      _ViewMatchDetails(
                        onTap: () =>
                            _viewMatchDetails(context, match.tournamentId),
                      ),
                      const SizedBox(height: 14),
                      Center(
                        child: Semantics(
                          button: true,
                          label: 'Back to Home',
                          child: GestureDetector(
                            onTap: () => _backToHome(context),
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              height: 34,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: const Color(0xFF283040)
                                    .withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0x66FFFFFF),
                                  width: 0.5,
                                ),
                              ),
                              child: Text(
                                'Back to Home',
                                style: SportoTextStyles.text(
                                  size: SportoTextStyles.size14,
                                  weight: SportoTextStyles.medium,
                                  color: context.sporto.muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _backToHome(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    onBackToHome?.call();
  }

  void _viewMatchDetails(BuildContext context, int? tournamentId) {
    if (tournamentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Match details are not available for this match.'),
        ),
      );
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Match details are not available here.')),
      );
      return;
    }
    router.push(AppRouter.tournamentDetailRoute('$tournamentId'));
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;

  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final horizontal = context.sportoResponsive.horizontalPadding;
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 10),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: GestureDetector(
              onTap: onBack,
              behavior: HitTestBehavior.opaque,
              child: SportoGlassSurface(
                width: 36,
                height: 36,
                radius: 10,
                color: context.sporto.whiteOverlay10,
                shadows: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
                child: const Center(
                  child: SportoSvgIcon(
                    SportoRefereeBookingIcons.back,
                    height: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 350x310 hero: 🎉 medallion + "REFEREE ASSIGNED SUCCESSFULLY!" + name line.
class _HeroCard extends StatelessWidget {
  final RefereeAssignmentResult result;

  const _HeroCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return SportoGlassSurface(
      radius: 30,
      color: const Color(0xFF1C2026),
      borderGradient: SportoGlassBorders.green,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 30),
      child: Column(
        children: [
          Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE5F4D9).withValues(alpha: 0.12),
                  const Color(0xFFE5F4D9).withValues(alpha: 0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(40),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x05FFFFFF),
                  blurRadius: 4,
                  offset: Offset(3, 4),
                ),
              ],
            ),
            // Figma uses the 🎉 emoji; a Material celebration glyph renders
            // identically everywhere (emoji fonts are not available in the
            // golden environment) and carries no data.
            child: Icon(
              Icons.celebration_rounded,
              size: 64,
              color: context.sporto.gold,
            ),
          ),
          const SizedBox(height: 30),
          Text(
            'REFEREE ASSIGNED SUCCESSFULLY!',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size24,
              weight: SportoTextStyles.bold,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${result.refereeName} is now assigned to this match.',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.medium,
              color: context.sporto.muted,
            ),
          ),
        ],
      ),
    );
  }
}

/// 350x127 pink glass booking summary.
class _BookingCard extends StatelessWidget {
  final RefereeAssignmentResult result;

  const _BookingCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final match = result.match;
    final sport =
        result.sportName ?? match.rawMatch?.raw['sport_name']?.toString();
    return SportoGlassSurface(
      radius: 20,
      gradient: const LinearGradient(
        colors: [Color(0x33FF58DD), Color(0x33DC65AC)],
      ),
      borderGradient: const LinearGradient(
        colors: [Color(0x33FF58DD), Color(0x33DC65AC)],
      ),
      borderWidth: 0.5,
      blur: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (result.bookingNumber != null)
                Expanded(
                  child: Text(
                    result.bookingNumber!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size10,
                      weight: SportoTextStyles.medium,
                      color: tokens.muted,
                    ),
                  ),
                )
              else
                const Spacer(),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: tokens.accentGreen,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: tokens.accentGreen.withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    result.bookingNumber != null
                        ? 'Booking Confirmed'
                        : 'Referee Assigned',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size10,
                      weight: SportoTextStyles.medium,
                      color: tokens.accentGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(height: 0.5, color: const Color(0x33FFFFFF)),
          const SizedBox(height: 6),
          MatchTeamsRow(teamA: match.teamA, teamB: match.teamB),
          const SizedBox(height: 6),
          Container(height: 0.5, color: const Color(0x33FFFFFF)),
          const SizedBox(height: 6),
          Text(
            match.tournamentName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size14,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              if (sport != null && sport.trim().isNotEmpty) ...[
                Flexible(
                  child: Text(
                    sport,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size12,
                      weight: SportoTextStyles.semiBold,
                      color: tokens.accentGreen,
                    ),
                  ),
                ),
                const _Dot(),
              ],
              Flexible(
                child: Text(
                  match.round,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.accentGreen,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 350x105 referee card: identity, schedule, then rating/experience/level and
/// matches/distance segments that only render when the data exists.
class _AssignedRefereeCard extends StatelessWidget {
  final RefereeAssignmentResult result;

  const _AssignedRefereeCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final match = result.match;
    final raw = match.rawMatch;
    final date = formatTabDate(raw?.matchDate);
    final time = formatTabTime(raw?.startTime);
    final left = <Widget>[
      if (result.rating != null && result.rating! > 0)
        _Stat(
          icon: Icons.star_rounded,
          iconColor: tokens.gold,
          label: result.rating!.toStringAsFixed(1),
        ),
      if (result.experienceYears != null)
        _Stat(label: '${result.experienceYears} yrs'),
      if (result.level != null && result.level! > 0)
        _Stat(label: '${result.level} Level'),
    ];
    final right = <Widget>[
      if (result.matches != null)
        _Stat(label: '${result.matches} matches', muted: true),
      if (result.distanceKm != null)
        _Stat(label: '${result.distanceKm} km', muted: true),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RefereeAvatar(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      result.refereeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SportoTextStyles.text(
                        size: SportoTextStyles.size14,
                        weight: SportoTextStyles.semiBold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RefereeSportVenueLine(
                      sport: result.sportName,
                      venue: match.ground,
                    ),
                    const SizedBox(height: 2),
                    RefereeScheduleLine(
                      duration: result.durationLabel,
                      date: date,
                      time: time,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (left.isNotEmpty || right.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(height: 0.5, color: const Color(0x1AFFFFFF)),
            const SizedBox(height: 8),
            Row(
              children: [
                ..._withDots(left),
                const Spacer(),
                ..._withDots(right),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static List<Widget> _withDots(List<Widget> items) {
    final out = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) out.add(const _Dot());
      out.add(items[i]);
    }
    return out;
  }
}

/// 350-wide details card: Tournament / Venue / Location + date strip.
class _MatchDetailsCard extends StatelessWidget {
  final RefereeAssignmentResult result;

  const _MatchDetailsCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final match = result.match;
    final raw = match.rawMatch;
    final location = raw?.location;
    final date = formatTabDate(raw?.matchDate);
    final time = formatTabTime(raw?.startTime);
    final rows = <Widget>[
      _DetailRow(label: 'Tournament', value: match.tournamentName),
      _DetailRow(label: 'Venue', value: match.ground),
      if (location != null && location.isNotEmpty)
        _DetailRow(label: 'Location', value: location),
    ];
    // Only segments the API provided are rendered (no placeholder dashes).
    final cells = <_StripCell>[
      if (date != null) _StripCell(label: 'Date', value: date),
      if (time != null) _StripCell(label: 'Start Time', value: time),
      if (result.durationLabel != null)
        _StripCell(
          label: 'Duration',
          value: result.durationLabel,
          alignEnd: true,
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF12161C),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 7),
            rows[i],
          ],
          if (cells.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF7AD3FF).withValues(alpha: 0.04),
                    const Color(0xFF4FBAF0).withValues(alpha: 0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < cells.length; i++) ...[
                    if (i > 0) const VerticalHairline(),
                    Expanded(child: cells[i]),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.regular,
            color: tokens.muted,
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _StripCell extends StatelessWidget {
  final String label;
  final String? value;
  final bool alignEnd;

  const _StripCell({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size10,
            weight: SportoTextStyles.medium,
            color: tokens.textTertiary,
          ),
        ),
        Text(
          value ?? '—',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _ViewMatchDetails extends StatelessWidget {
  final VoidCallback onTap;

  const _ViewMatchDetails({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        button: true,
        label: 'View Match Details',
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 270,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x1AED7B00)),
            ),
            child: SportoGradientText(
              'View Match Details',
              gradient: context.sporto.gradientGold,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size16,
                weight: SportoTextStyles.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final bool muted;

  const _Stat({
    required this.label,
    this.icon,
    this.iconColor,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 12, color: iconColor ?? tokens.muted),
          const SizedBox(width: 2),
        ],
        Text(
          label,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size12,
            weight: SportoTextStyles.medium,
            color: muted ? tokens.muted : Colors.white,
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 5),
        child: SportoSvgIcon(SportoRefereeBookingIcons.dotSeparator, size: 3),
      );
}
