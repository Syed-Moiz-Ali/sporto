import 'package:flutter/material.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

import 'home_formatters.dart';

/// Figma "Live Tournament" section: red dot + 14 w600 grey header, then a
/// 340x150 radius-16 card (padding 10, gap 8) in a horizontal carousel that
/// peeks at the next card. The sub-status strip shows the caller's real
/// status counts derived from the partner tournament list.
/// "Open Tournament" opens the tournament detail; "Monitor" opens the
/// routed live-tournaments screen. Pill visuals are 25px tall (Figma) but
/// sit inside 44px touch targets.
class PartnerHomeLiveSection extends StatelessWidget {
  final List<PartnerTournamentResponse> liveTournaments;
  final int upcomingCount;
  final int liveCount;
  final int completedCount;
  final bool isLoading;
  final void Function(int tournamentId)? onOpenTournament;
  final VoidCallback? onMonitor;

  const PartnerHomeLiveSection({
    super.key,
    required this.liveTournaments,
    required this.upcomingCount,
    required this.liveCount,
    required this.completedCount,
    required this.isLoading,
    this.onOpenTournament,
    this.onMonitor,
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
              Container(
                width: 8 * scale,
                height: 8 * scale,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFE464B),
                ),
              ),
              SizedBox(width: 6 * scale),
              Text(
                'Live Tournament',
                style: TextStyle(
                  color: const Color(0xFFA0A0A0),
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6 * scale),
        if (isLoading)
          Padding(
            padding: EdgeInsets.only(left: gutter),
            child: _LiveCardShell(
              scale: scale,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SportoShimmer(
                          width: 50 * scale,
                          height: 50 * scale,
                          borderRadius: 10 * scale),
                      SizedBox(width: 8 * scale),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SportoShimmer(
                                width: 150 * scale,
                                height: 14 * scale,
                                borderRadius: 4 * scale),
                            SizedBox(height: 8 * scale),
                            SportoShimmer(
                                width: 100 * scale,
                                height: 12 * scale,
                                borderRadius: 4 * scale),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12 * scale),
                  SportoShimmer(
                      width: double.infinity,
                      height: 39 * scale,
                      borderRadius: 10 * scale),
                  SizedBox(height: 10 * scale),
                  SportoShimmer(
                      width: 180 * scale,
                      height: 14 * scale,
                      borderRadius: 4 * scale),
                ],
              ),
            ),
          )
        else if (liveTournaments.isEmpty)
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
                'No live tournaments currently',
                style: TextStyle(
                  color: const Color(0xFFA0A0A0),
                  fontSize: 13 * scale,
                ),
              ),
            ),
          )
        else
          SizedBox(
            // Figma card is 150 tall; +16 accommodates the 44px pill touch
            // targets in the bottom row without overflowing the card.
            height: 168 * scale,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.only(left: gutter),
              itemCount: liveTournaments.length,
              separatorBuilder: (_, __) => SizedBox(width: 12 * scale),
              itemBuilder: (context, index) {
                final t = liveTournaments[index];
                return SizedBox(
                  width: _cardWidth(context),
                  child: _LiveTournamentCard(
                    tournament: t,
                    upcomingCount: upcomingCount,
                    liveCount: liveCount,
                    completedCount: completedCount,
                    onOpenTournament: onOpenTournament == null
                        ? null
                        : () => onOpenTournament!(t.id),
                    onMonitor: onMonitor,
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

class _LiveCardShell extends StatelessWidget {
  final double scale;
  final Widget child;
  const _LiveCardShell({required this.scale, required this.child});

  @override
  Widget build(BuildContext context) {
    final metrics = context.sportoResponsive;
    final available = metrics.contentMaxWidth - metrics.horizontalPadding * 2;
    return Container(
      width: (available - 10 * scale).clamp(240.0, 340 * scale).toDouble(),
      height: 168 * scale,
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1518),
        borderRadius: BorderRadius.circular(16 * scale),
      ),
      child: child,
    );
  }
}

class _LiveTournamentCard extends StatelessWidget {
  final PartnerTournamentResponse tournament;
  final int upcomingCount;
  final int liveCount;
  final int completedCount;
  final VoidCallback? onOpenTournament;
  final VoidCallback? onMonitor;

  const _LiveTournamentCard({
    required this.tournament,
    required this.upcomingCount,
    required this.liveCount,
    required this.completedCount,
    required this.onOpenTournament,
    required this.onMonitor,
  });

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final t = tournament;
    // Stage pill only when the venue actually carries a round name.
    String? stage;
    for (final v in t.tournamentVenues) {
      final r = v.roundName?.trim();
      if (r != null && r.isNotEmpty) {
        stage = r;
        break;
      }
    }
    final sport = sportNameOf(t);
    final teams = teamsLabel(t);
    final subline = [sport, teams].whereType<String>().join(' • ');

    return Container(
      height: 168 * scale,
      padding: EdgeInsets.all(10 * scale),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF33191D), Color(0xFF1C171A)],
        ),
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x29FE464B)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50 * scale,
                height: 50 * scale,
                decoration: BoxDecoration(
                  color: const Color(0x1A28A166),
                  borderRadius: BorderRadius.circular(10 * scale),
                ),
                alignment: Alignment.center,
                child: Text(
                  initialsOf(t.name),
                  style: TextStyle(
                    color: const Color(0xFF28A166),
                    fontSize: 26 * scale,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
              SizedBox(width: 8 * scale),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14 * scale,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (stage != null) ...[
                          SizedBox(width: 8 * scale),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8 * scale,
                              vertical: 3 * scale,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1F2BB673),
                              borderRadius: BorderRadius.circular(8 * scale),
                            ),
                            child: Text(
                              stage,
                              maxLines: 1,
                              style: TextStyle(
                                color: const Color(0xFF2BB673),
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subline.isNotEmpty) ...[
                      SizedBox(height: 4 * scale),
                      Text(
                        subline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFFF4B41A),
                          fontSize: 12 * scale,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8 * scale),
          Container(
            height: 39 * scale,
            padding: EdgeInsets.symmetric(
                horizontal: 10 * scale, vertical: 4 * scale),
            decoration: BoxDecoration(
              color: const Color(0x59000000),
              borderRadius: BorderRadius.circular(10 * scale),
            ),
            child: Row(
              children: [
                _SubStat(
                    value: '$upcomingCount',
                    label: 'Upcoming',
                    color: Colors.white,
                    scale: scale),
                _Divider(scale: scale),
                _SubStat(
                  value: '$liveCount',
                  label: 'Live',
                  color: const Color(0xFFFE6464),
                  scale: scale,
                ),
                _Divider(scale: scale),
                _SubStat(
                  value: '$completedCount',
                  label: 'Completed',
                  color: const Color(0xFF2BB673),
                  scale: scale,
                ),
              ],
            ),
          ),
          SizedBox(height: 4 * scale),
          Row(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6 * scale,
                    height: 6 * scale,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFE464B),
                    ),
                  ),
                  SizedBox(width: 5 * scale),
                  Text(
                    'Live Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _PillButton(
                label: 'Open Tournament',
                filled: false,
                onTap: onOpenTournament,
              ),
              SizedBox(width: 8 * scale),
              _PillButton(label: 'Monitor', filled: true, onTap: onMonitor),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final double scale;
  const _SubStat({
    required this.value,
    required this.label,
    required this.color,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: 14 * scale,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFFA0A0A0),
              fontSize: 10 * scale,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final double scale;
  const _Divider({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 31 * scale,
      color: const Color(0x1FFFFFFF),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final bool filled;
  final VoidCallback? onTap;
  const _PillButton(
      {required this.label, required this.filled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10 * scale),
        child: SizedBox(
          height: 44 * scale,
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: 12 * scale, vertical: 5 * scale),
              decoration: BoxDecoration(
                gradient: filled
                    ? const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Color(0xFFFFC533), Color(0xFFF4B41A)],
                      )
                    : null,
                color: filled ? null : const Color(0xFF1B233580),
                borderRadius: BorderRadius.circular(10 * scale),
              ),
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: filled
                      ? const Color(0xFF090C10)
                      : const Color(0xFFA0A0A0),
                  fontSize: 12 * scale,
                  fontWeight: filled ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
