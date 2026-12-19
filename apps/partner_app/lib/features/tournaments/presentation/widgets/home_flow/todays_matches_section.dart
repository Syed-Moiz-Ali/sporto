import 'package:flutter/material.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

import 'home_formatters.dart';

/// Figma "Today's Matches (N)" section: grey 14px header with blue
/// "View All ›", then a horizontal carousel of 340x130 radius-16 cards
/// (#17191E, padding 10). Cards are built from the partner's upcoming
/// tournaments; team names / round labels from the Figma sample are not in
/// the API model, so real derived segments (date, sport, venue, team
/// counts, start-in) are shown instead and absent segments are omitted.
class PartnerHomeTodaysMatches extends StatelessWidget {
  final List<PartnerTournamentResponse> tournaments;
  final bool isLoading;
  final VoidCallback? onViewAll;
  final void Function(int tournamentId)? onOpenTournament;

  const PartnerHomeTodaysMatches({
    super.key,
    required this.tournaments,
    required this.isLoading,
    this.onViewAll,
    this.onOpenTournament,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final gutter = context.sportoResponsive.horizontalPadding;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 10 * scale, gutter, 4 * scale),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  isLoading
                      ? "Today's Matches"
                      : "Today's Matches (${tournaments.length})",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFFA0A0A0),
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: 'View all matches',
                child: InkWell(
                  onTap: onViewAll,
                  borderRadius: BorderRadius.circular(8 * scale),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: 44 * scale),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All',
                          style: TextStyle(
                            color: const Color(0xFF66C7F8),
                            fontSize: 12 * scale,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(width: 4 * scale),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: const Color(0xFF66C7F8),
                          size: 16 * scale,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 2 * scale),
        if (isLoading)
          Padding(
            padding: EdgeInsets.only(left: gutter),
            child: _ShimmerCard(scale: scale),
          )
        else if (tournaments.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                  vertical: 20 * scale, horizontal: 14 * scale),
              decoration: BoxDecoration(
                color: const Color(0xFF17191E),
                borderRadius: BorderRadius.circular(16 * scale),
              ),
              alignment: Alignment.center,
              child: Text(
                'No scheduled matches today',
                style: TextStyle(
                  color: const Color(0xFFA0A0A0),
                  fontSize: 13 * scale,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: 140 * scale,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.only(left: gutter),
              itemCount: tournaments.length,
              separatorBuilder: (_, __) => SizedBox(width: 12 * scale),
              itemBuilder: (context, index) {
                final t = tournaments[index];
                return SizedBox(
                  width: _cardWidth(context),
                  child: _MatchCard(
                    tournament: t,
                    onTap: onOpenTournament == null
                        ? null
                        : () => onOpenTournament!(t.id),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  double _cardWidth(BuildContext context) {
    final scale = context.sportoScale;
    final metrics = context.sportoResponsive;
    final available = metrics.contentMaxWidth - metrics.horizontalPadding * 2;
    return (available - 10 * scale).clamp(240.0, 340 * scale).toDouble();
  }
}

class _MatchCard extends StatelessWidget {
  final PartnerTournamentResponse tournament;
  final VoidCallback? onTap;

  const _MatchCard({required this.tournament, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final t = tournament;
    final dateLabel = matchDateTimeLabel(t);
    final startIn = startInLabel(t);
    final venue =
        t.tournamentVenues.isNotEmpty ? t.tournamentVenues.first : null;
    final sport = sportNameOf(t);
    final venueLabel = [
      venue?.venueName.trim(),
      venue?.location?.trim(),
    ].where((s) => s != null && s.isNotEmpty).cast<String>().join(' • ');
    final roundLabel = [
      venue?.roundName?.trim(),
      if (t.maximumTeams != null) '${t.maximumTeams} Teams',
    ].where((s) => s != null && s.isNotEmpty).cast<String>().join(' • ');
    final teams = teamsLabel(t);
    final startLabel = startIn == null
        ? null
        : (startIn == 'Started' ? 'Started' : 'Start in $startIn');

    return Semantics(
      button: onTap != null,
      label: '${t.name} tournament details',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16 * scale),
        child: Container(
          height: 140 * scale,
          padding: EdgeInsets.all(10 * scale),
          decoration: BoxDecoration(
            color: const Color(0xFF17191E),
            borderRadius: BorderRadius.circular(16 * scale),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      dateLabel ?? (sport ?? ''),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFFA0A0A0),
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (startLabel != null)
                    Text(
                      startLabel,
                      maxLines: 1,
                      style: TextStyle(
                        color: const Color(0xFF666666),
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6 * scale),
              Text(
                t.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF66C7F8),
                  fontSize: 12 * scale,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2 * scale),
              Text(
                [roundLabel, venueLabel]
                    .where((s) => s.isNotEmpty)
                    .join('  •  '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFFA0A0A0),
                  fontSize: 10 * scale,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 6 * scale),
              Container(height: 1, color: const Color(0x14FFFFFF)),
              SizedBox(height: 6 * scale),
              Row(
                children: [
                  if (teams != null)
                    Expanded(
                      child: Text(
                        teams,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  else if (sport != null)
                    Expanded(
                      child: Text(
                        sport,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6 * scale),
              Container(height: 1, color: const Color(0x14FFFFFF)),
              SizedBox(height: 6 * scale),
              Row(
                children: [
                  if (startLabel != null)
                    Expanded(
                      child: Text(
                        startLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF66C7F8),
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                  else
                    const Spacer(),
                  Text(
                    'View Tournament',
                    maxLines: 1,
                    style: TextStyle(
                      color: const Color(0xFF666666),
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 4 * scale),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: const Color(0xFF666666),
                    size: 14 * scale,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final double scale;
  const _ShimmerCard({required this.scale});

  @override
  Widget build(BuildContext context) {
    final metrics = context.sportoResponsive;
    final available = metrics.contentMaxWidth - metrics.horizontalPadding * 2;
    final width = (available - 10 * scale).clamp(240.0, 340 * scale).toDouble();
    return Container(
      width: width,
      height: 140 * scale,
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SportoShimmer(
              width: 180 * scale, height: 13 * scale, borderRadius: 4 * scale),
          SizedBox(height: 12 * scale),
          SportoShimmer(
              width: 200 * scale, height: 13 * scale, borderRadius: 4 * scale),
          SizedBox(height: 10 * scale),
          SportoShimmer(
              width: 140 * scale, height: 13 * scale, borderRadius: 4 * scale),
          SizedBox(height: 14 * scale),
          SportoShimmer(
              width: 220 * scale, height: 13 * scale, borderRadius: 4 * scale),
          SizedBox(height: 12 * scale),
          SportoShimmer(
              width: 160 * scale, height: 13 * scale, borderRadius: 4 * scale),
        ],
      ),
    );
  }
}
