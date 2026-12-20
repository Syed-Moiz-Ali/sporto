import 'package:flutter/material.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../../core/match_action/match_action_resolver.dart';
import '../match_live_score.dart';
import '../referee_request_widgets.dart';
import 'home_format.dart';
import 'home_tokens.dart';

enum HomeMatchTab { live, today, booking }

/// Figma tab row. Figma 02/03/04: height 20, three labels 20px apart,
/// live dot 10px. Tabs are interactive when [onSelected] is provided; tabs
/// with no data are disabled.
class HomeMatchTabs extends StatelessWidget {
  final double scale;
  final HomeMatchTab active;
  final ValueChanged<HomeMatchTab>? onSelected;
  final Set<HomeMatchTab> enabledTabs;

  const HomeMatchTabs({
    super.key,
    required this.scale,
    required this.active,
    this.onSelected,
    this.enabledTabs = const {
      HomeMatchTab.live,
      HomeMatchTab.today,
      HomeMatchTab.booking,
    },
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20 * scale,
      child: Row(
        children: [
          _tab(
            tab: HomeMatchTab.live,
            label: 'Live Now',
            active: active == HomeMatchTab.live,
            gradient: HomeTokens.gradientRedText,
            showDot: true,
          ),
          SizedBox(width: 20 * scale),
          _tab(
            tab: HomeMatchTab.today,
            label: "Today's Match",
            active: active == HomeMatchTab.today,
            gradient: HomeTokens.gradientOrangeText,
          ),
          SizedBox(width: 20 * scale),
          _tab(
            tab: HomeMatchTab.booking,
            label: "Today's Booking",
            active: active == HomeMatchTab.booking,
            gradient: HomeTokens.gradientOrangeText,
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required HomeMatchTab tab,
    required String label,
    required bool active,
    required Gradient gradient,
    bool showDot = false,
  }) {
    final enabled = enabledTabs.contains(tab) && onSelected != null;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDot) ...[
          Container(
            width: 10 * scale,
            height: 10 * scale,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: HomeTokens.gradientLiveDot,
            ),
          ),
          SizedBox(width: 6 * scale),
        ],
        if (active)
          RefereeGradientText(
            label,
            gradient: gradient,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w600,
              height: 1.0,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          )
        else
          Text(
            label,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w500,
              color: enabled ? HomeTokens.textMuted : HomeTokens.textFaint,
              height: 1.0,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          ),
      ],
    );
    if (onSelected == null) return row;
    return Semantics(
      button: true,
      selected: active,
      enabled: enabled,
      label: '$label tab',
      child: GestureDetector(
        key: ValueKey('home_match_tab_${tab.name}'),
        onTap: enabled ? () => onSelected!(tab) : null,
        behavior: HitTestBehavior.opaque,
        child: row,
      ),
    );
  }
}

/// Interactive Figma 02 (live), 03 (upcoming) or 04 (booking) match carousel.
/// Tabs switch the visible group and every match in that group is reachable.
class HomeMatchSection extends StatefulWidget {
  final double scale;
  final List<RefereeMatchResponse> matches;
  final DateTime now;
  final ValueChanged<RefereeMatchResponse> onOpenLive;
  final ValueChanged<RefereeMatchResponse> onStartMatch;
  final ValueChanged<RefereeMatchResponse> onOpenDetails;

  const HomeMatchSection({
    super.key,
    required this.scale,
    required this.matches,
    required this.now,
    required this.onOpenLive,
    required this.onStartMatch,
    required this.onOpenDetails,
  });

  @override
  State<HomeMatchSection> createState() => _HomeMatchSectionState();
}

class _HomeMatchSectionState extends State<HomeMatchSection> {
  HomeMatchTab? _selected;

  List<RefereeMatchResponse> _group(HomeMatchTab tab) {
    switch (tab) {
      case HomeMatchTab.live:
        return widget.matches.where((m) => m.isLive).toList();
      case HomeMatchTab.today:
        return widget.matches
            .where((m) => !m.isBooking && m.isUpcoming)
            .toList();
      case HomeMatchTab.booking:
        return widget.matches
            .where((m) => m.isBooking && m.isUpcoming)
            .toList();
    }
  }

  HomeMatchTab _defaultTab() {
    if (_group(HomeMatchTab.live).isNotEmpty) return HomeMatchTab.live;
    if (_group(HomeMatchTab.today).isNotEmpty) return HomeMatchTab.today;
    return HomeMatchTab.booking;
  }

  HomeMatchTab get _active {
    final selected = _selected;
    if (selected != null && _group(selected).isNotEmpty) return selected;
    return _defaultTab();
  }

  @override
  void didUpdateWidget(covariant HomeMatchSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    final selected = _selected;
    if (selected != null && _group(selected).isEmpty) {
      _selected = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scale = widget.scale;
    final live = _group(HomeMatchTab.live);
    final today = _group(HomeMatchTab.today);
    final booking = _group(HomeMatchTab.booking);
    final enabled = <HomeMatchTab>{
      if (live.isNotEmpty) HomeMatchTab.live,
      if (today.isNotEmpty) HomeMatchTab.today,
      if (booking.isNotEmpty) HomeMatchTab.booking,
    };
    if (enabled.isEmpty) return const SizedBox.shrink();
    final tab = _active;
    final items = _group(tab);
    final height = switch (tab) {
      HomeMatchTab.live => 179 * scale,
      HomeMatchTab.today => 213 * scale,
      HomeMatchTab.booking => 174 * scale,
    };

    Widget cardFor(RefereeMatchResponse match) {
      switch (tab) {
        case HomeMatchTab.live:
          return _LiveMatchCard(
            scale: scale,
            match: match,
            onOpen: () => widget.onOpenLive(match),
            onTap: () => widget.onOpenDetails(match),
          );
        case HomeMatchTab.today:
          return _UpcomingMatchCard(
            scale: scale,
            match: match,
            now: widget.now,
            onStart: () => widget.onStartMatch(match),
            onTap: () => widget.onOpenDetails(match),
          );
        case HomeMatchTab.booking:
          return _BookingMatchCard(
            scale: scale,
            match: match,
            onStart: () => widget.onStartMatch(match),
            onTap: () => widget.onOpenDetails(match),
          );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeMatchTabs(
          scale: scale,
          active: tab,
          enabledTabs: enabled,
          onSelected: (next) => setState(() => _selected = next),
        ),
        SizedBox(height: 10 * scale),
        if (items.length == 1)
          cardFor(items.first)
        else
          SizedBox(
            height: height,
            child: ListView.separated(
              key: const ValueKey('home_match_carousel'),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => SizedBox(width: 16 * scale),
              itemBuilder: (_, index) => cardFor(items[index]),
            ),
          ),
      ],
    );
  }
}

// =============================================================================
// Figma 02 — live match card 350x179
// =============================================================================
class _LiveMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final VoidCallback onOpen;
  final VoidCallback onTap;

  const _LiveMatchCard({
    required this.scale,
    required this.match,
    required this.onOpen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MatchLiveScore(
      matchId: match.id,
      builder: (context, score, isLoading) {
        final teamAId = match.teamA?.id;
        final teamBId = match.teamB?.id;
        final team1Score = isLoading
            ? '…'
            : (teamAId == null
                ? '—'
                : (liveTeamScore(score, teamAId) ?? 'Yet to Bat'));
        final team2Score = isLoading
            ? '…'
            : (teamBId == null
                ? '—'
                : (liveTeamScore(score, teamBId) ?? 'Waiting to Bat'));

        final overs = _oversPill(score);
        final round = match.roundName?.trim() ?? '';
        final striker = _strikerName(score, match);
        final bowler = _bowlerName(score, match);
        final need = _needText(score);
        final hasMidRow = striker.isNotEmpty || bowler.isNotEmpty;

        return SizedBox(
          width: 350 * scale,
          height: 179 * scale,
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16 * scale),
                    gradient: HomeTokens.gradientLiveWash,
                    border: Border.all(
                      color: const Color(0x4DF53E02),
                      width: 0.8 * scale,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0x80512813),
                        blurRadius: 8 * scale,
                        offset: Offset(0, 1 * scale),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(16 * scale),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        12 * scale,
                        10 * scale,
                        12 * scale,
                        10 * scale,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 24 * scale,
                            child: Row(
                              children: [
                                _LivePill(scale: scale),
                                if (round.isNotEmpty) ...[
                                  SizedBox(width: 12 * scale),
                                  Flexible(
                                    child: Text(
                                      round,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12 * scale,
                                        fontWeight: FontWeight.w600,
                                        color: HomeTokens.green,
                                        fontFamily: 'packages/ui_kit/Quicksand',
                                      ),
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                if (overs.isNotEmpty)
                                  Container(
                                    width: 66 * scale,
                                    height: 24 * scale,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: HomeTokens.background,
                                      borderRadius:
                                          BorderRadius.circular(10 * scale),
                                    ),
                                    child: Text(
                                      overs,
                                      style: TextStyle(
                                        fontSize: 14 * scale,
                                        fontWeight: FontWeight.w600,
                                        color: HomeTokens.textPrimary,
                                        height: 1.0,
                                        fontFamily: 'packages/ui_kit/Quicksand',
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8 * scale),
                          SizedBox(
                            height: 18 * scale,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                match.tournamentName?.trim() ?? '',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 16 * scale,
                                  fontWeight: FontWeight.w600,
                                  color: HomeTokens.textPrimary,
                                  height: 1.0,
                                  fontFamily: 'packages/ui_kit/Quicksand',
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8 * scale),
                          SizedBox(
                            height: 30 * scale,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _team(
                                    name: _teamName(match.teamA, fallback: '—'),
                                    score: team1Score,
                                    scoreColor: HomeTokens.green,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10 * scale,
                                  ),
                                  child: Text(
                                    'Vs',
                                    style: TextStyle(
                                      fontSize: 12 * scale,
                                      fontWeight: FontWeight.w700,
                                      color: HomeTokens.textDim,
                                      height: 1.0,
                                      fontFamily: 'packages/ui_kit/Quicksand',
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _team(
                                    name: _teamName(match.teamB, fallback: '—'),
                                    score: team2Score,
                                    scoreColor: HomeTokens.textPrimary,
                                    alignEnd: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 8 * scale),
                          _hairline(scale),
                          SizedBox(height: 6 * scale),
                          if (hasMidRow)
                            SizedBox(
                              height: 15 * scale,
                              child: Row(
                                children: [
                                  if (striker.isNotEmpty)
                                    Expanded(
                                      child: _runtimeValue(
                                        'Current Batter',
                                        striker,
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                  if (bowler.isNotEmpty)
                                    Expanded(
                                      child: _runtimeValue(
                                        'Current Bowler',
                                        bowler,
                                        alignEnd: true,
                                      ),
                                    )
                                  else
                                    const Spacer(),
                                ],
                              ),
                            ),
                          SizedBox(height: 6 * scale),
                          _hairline(scale),
                          const Spacer(),
                          SizedBox(
                            height: 28 * scale,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    need,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12 * scale,
                                      fontWeight: FontWeight.w500,
                                      color: HomeTokens.textDim,
                                      height: 1.0,
                                      fontFamily: 'packages/ui_kit/Quicksand',
                                    ),
                                  ),
                                ),
                                IgnorePointer(
                                  child: Container(
                                    width: 128 * scale,
                                    height: 28 * scale,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      gradient: HomeTokens.gradientActionOrange,
                                      borderRadius:
                                          BorderRadius.circular(10 * scale),
                                    ),
                                    child: Text(
                                      'Open Live Match',
                                      style: TextStyle(
                                        fontSize: 14 * scale,
                                        fontWeight: FontWeight.w600,
                                        color: HomeTokens.textPrimary,
                                        height: 1.0,
                                        fontFamily: 'packages/ui_kit/Quicksand',
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12 * scale,
                bottom: 2 * scale,
                width: 128 * scale,
                height: 44 * scale,
                child: Semantics(
                  button: true,
                  label: 'Open live match',
                  child: GestureDetector(
                    key: const ValueKey('home_open_live_match'),
                    onTap: onOpen,
                    behavior: HitTestBehavior.opaque,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _team({
    required String name,
    required String score,
    required Color scoreColor,
    bool alignEnd = false,
  }) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: TextStyle(
            fontSize: 12 * scale,
            fontWeight: FontWeight.w400,
            color: HomeTokens.textMuted,
            height: 13 / 12,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
        Text(
          score,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: alignEnd ? TextAlign.end : TextAlign.start,
          style: TextStyle(
            fontSize: 12 * scale,
            fontWeight: FontWeight.w600,
            color: scoreColor,
            height: 15 / 12,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
      ],
    );
  }

  Widget _runtimeValue(String label, String value, {bool alignEnd = false}) {
    return Row(
      mainAxisAlignment:
          alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12 * scale,
            fontWeight: FontWeight.w500,
            color: HomeTokens.textMuted,
            height: 1.0,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
        SizedBox(width: 8 * scale),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w600,
              color: HomeTokens.textPrimary,
              height: 1.0,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          ),
        ),
      ],
    );
  }
}

class _LivePill extends StatelessWidget {
  final double scale;

  const _LivePill({required this.scale});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22 * scale,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      decoration: BoxDecoration(
        gradient: HomeTokens.gradientOrangeText,
        borderRadius: BorderRadius.circular(80 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8 * scale,
            height: 8 * scale,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: HomeTokens.gradientLiveDot,
            ),
          ),
          SizedBox(width: 4 * scale),
          Text(
            'Live',
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w600,
              color: HomeTokens.textPrimary,
              height: 1.0,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Figma 03 — upcoming card 340x193
// =============================================================================
class _UpcomingMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final DateTime now;
  final VoidCallback onStart;
  final VoidCallback onTap;

  const _UpcomingMatchCard({
    required this.scale,
    required this.match,
    required this.now,
    required this.onStart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final start = parseMatchStart(match) ?? requestDateTime(match);
    final schedule = start == null ? '' : _scheduleLabel(start, now);
    final source = _capitalizedSource(match);
    final location = requestLocationText(match);
    final distance = requestDistanceText(match);
    final countdown = start == null ? '' : _countdownLabel(start, now);
    final timeRange = _timeRangeLabel(match, start);

    return SizedBox(
      width: 340 * scale,
      height: 193 * scale,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: HomeTokens.surface,
                borderRadius: BorderRadius.circular(14 * scale),
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(14 * scale),
                child: Padding(
                  padding: EdgeInsets.all(10 * scale),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 19 * scale,
                        child: Row(
                          children: [
                            _SoftPill(
                              scale: scale,
                              label: 'Upcoming',
                              fill: const LinearGradient(
                                colors: [Color(0x1AFF9364), Color(0x1AF25F33)],
                              ),
                              textGradient: HomeTokens.gradientOrangeText,
                            ),
                            if (source.isNotEmpty) ...[
                              SizedBox(width: 8 * scale),
                              _SoftPill(
                                scale: scale,
                                label: source,
                                fill: const LinearGradient(
                                  colors: [
                                    Color(0x1AFF58DD),
                                    Color(0x1ADC65AC)
                                  ],
                                ),
                                textGradient: HomeTokens.gradientPinkText,
                              ),
                            ],
                            const Spacer(),
                            if (schedule.isNotEmpty)
                              Text(
                                schedule,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12 * scale,
                                  fontWeight: FontWeight.w600,
                                  color: HomeTokens.textDim,
                                  height: 1.0,
                                  fontFamily: 'packages/ui_kit/Quicksand',
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10 * scale),
                      SizedBox(
                        height: 15 * scale,
                        child: _sportCodeRow(scale, match),
                      ),
                      SizedBox(height: 2 * scale),
                      SizedBox(
                        height: 18 * scale,
                        child: (match.tournamentName?.trim() ?? '').isEmpty
                            ? const SizedBox.shrink()
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  match.tournamentName!.trim(),
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 16 * scale,
                                    fontWeight: FontWeight.w600,
                                    color: HomeTokens.textPrimary,
                                    height: 1.0,
                                    fontFamily: 'packages/ui_kit/Quicksand',
                                  ),
                                ),
                              ),
                      ),
                      SizedBox(height: 10 * scale),
                      _hairline(scale),
                      SizedBox(height: 3.2 * scale),
                      SizedBox(
                        height: 23 * scale,
                        child: _locationRow(scale, location, distance),
                      ),
                      SizedBox(height: 14 * scale),
                      SizedBox(
                        height: 18 * scale,
                        child: Row(
                          children: [
                            Expanded(
                              child: countdown.isEmpty
                                  ? const SizedBox.shrink()
                                  : _countdownText(scale, countdown),
                            ),
                            if (timeRange.isNotEmpty)
                              Text(
                                timeRange,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12 * scale,
                                  fontWeight: FontWeight.w500,
                                  color: HomeTokens.textPrimary,
                                  height: 1.0,
                                  fontFamily: 'packages/ui_kit/Quicksand',
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6 * scale),
                      IgnorePointer(
                        child: _StartButton(
                          scale: scale,
                          label: 'START MATCH',
                          gradient: const LinearGradient(
                            colors: [HomeTokens.green, HomeTokens.green],
                          ),
                          textColor: HomeTokens.background,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 10 * scale,
            right: 10 * scale,
            bottom: 5 * scale,
            height: 44 * scale,
            child: Semantics(
              button: true,
              label: 'Start match',
              child: GestureDetector(
                key: const ValueKey('home_start_match'),
                onTap: onStart,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// Figma 04 — booking card 350x174
// =============================================================================
class _BookingMatchCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final VoidCallback onStart;
  final VoidCallback onTap;

  const _BookingMatchCard({
    required this.scale,
    required this.match,
    required this.onStart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final source = _capitalizedSource(match);
    final customer = requestCustomerName(match).isNotEmpty
        ? requestCustomerName(match)
        : (match.teamA?.name.trim() ?? '');
    final tournament = match.tournamentName?.trim() ?? '';
    final date = _dateLabel(match);
    final rawRange = _timeRangeLabel(match, requestDateTime(match));
    final range = rawRange.startsWith('At ') ? rawRange.substring(3) : rawRange;
    final schedule = [date, range].where((v) => v.isNotEmpty).join('  ·  ');
    final clock = _clockLabel(match);
    final location = requestLocationText(match);
    final distance = requestDistanceText(match);

    return SizedBox(
      width: 350 * scale,
      height: 174 * scale,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: HomeTokens.surface,
                gradient: HomeTokens.gradientRequestWash,
                borderRadius: BorderRadius.circular(16 * scale),
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16 * scale),
                child: Padding(
                  padding: EdgeInsets.all(10 * scale),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 19 * scale,
                        child: Row(
                          children: [
                            Expanded(child: _sportCodeRow(scale, match)),
                            if (source.isNotEmpty) ...[
                              _SoftPill(
                                scale: scale,
                                label: source,
                                fill: const LinearGradient(
                                  colors: [
                                    Color(0x1A7AD3FF),
                                    Color(0x1A4FBAF0)
                                  ],
                                ),
                                textGradient: HomeTokens.gradientBlueText,
                              ),
                              SizedBox(width: 10 * scale),
                            ],
                            if (clock.isNotEmpty)
                              RefereeGradientText(
                                clock,
                                gradient: HomeTokens.gradientOrange,
                                style: TextStyle(
                                  fontSize: 15 * scale,
                                  fontWeight: FontWeight.w700,
                                  height: 1.0,
                                  fontFamily: 'packages/ui_kit/Quicksand',
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6 * scale),
                      if (customer.isNotEmpty)
                        SizedBox(
                          height: 18 * scale,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: RefereeGradientText(
                              customer,
                              gradient: HomeTokens.gradientBlueText,
                              style: TextStyle(
                                fontSize: 15 * scale,
                                fontWeight: FontWeight.w600,
                                height: 1.0,
                                fontFamily: 'packages/ui_kit/Quicksand',
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 2 * scale),
                      if (tournament.isNotEmpty)
                        SizedBox(
                          height: 15 * scale,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              tournament,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13 * scale,
                                fontWeight: FontWeight.w500,
                                color: HomeTokens.textMuted,
                                height: 1.0,
                                fontFamily: 'packages/ui_kit/Quicksand',
                              ),
                            ),
                          ),
                        ),
                      if (schedule.isNotEmpty) ...[
                        SizedBox(height: 2 * scale),
                        SizedBox(
                          height: 15 * scale,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: RefereeGradientText(
                              schedule,
                              gradient: HomeTokens.gradientGoldText,
                              style: TextStyle(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w600,
                                height: 1.0,
                                fontFamily: 'packages/ui_kit/Quicksand',
                              ),
                            ),
                          ),
                        ),
                      ],
                      SizedBox(height: 6 * scale),
                      _hairline(scale),
                      SizedBox(height: 3.2 * scale),
                      SizedBox(
                        height: 23 * scale,
                        child: _locationRow(scale, location, distance),
                      ),
                      const Spacer(),
                      IgnorePointer(
                        child: _StartButton(
                          scale: scale,
                          label: 'START SESSION',
                          gradient: const LinearGradient(
                            colors: [HomeTokens.blue, HomeTokens.blueDeep],
                          ),
                          textColor: HomeTokens.background,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 10 * scale,
            right: 10 * scale,
            bottom: 7 * scale,
            height: 44 * scale,
            child: Semantics(
              button: true,
              label: 'Start booking session',
              child: GestureDetector(
                key: const ValueKey('home_start_session'),
                onTap: onStart,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  final double scale;
  final String label;
  final Gradient gradient;
  final Color textColor;

  const _StartButton({
    required this.scale,
    required this.label,
    required this.gradient,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 34 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(10 * scale),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 14 * scale,
          fontWeight: FontWeight.w700,
          color: textColor,
          height: 1.0,
          fontFamily: 'packages/ui_kit/Quicksand',
        ),
      ),
    );
  }
}

class _SoftPill extends StatelessWidget {
  final double scale;
  final String label;
  final Gradient fill;
  final Gradient textGradient;

  const _SoftPill({
    required this.scale,
    required this.label,
    required this.fill,
    required this.textGradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 19 * scale,
      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: fill,
        borderRadius: BorderRadius.circular(10 * scale),
      ),
      child: RefereeGradientText(
        label,
        gradient: textGradient,
        style: TextStyle(
          fontSize: 12 * scale,
          fontWeight: FontWeight.w500,
          height: 1.0,
          fontFamily: 'packages/ui_kit/Quicksand',
        ),
      ),
    );
  }
}

Widget _sportCodeRow(double scale, RefereeMatchResponse match) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(
        child: Text(
          homeSport(match),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12 * scale,
            fontWeight: FontWeight.w600,
            color: HomeTokens.green,
            height: 1.0,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 6 * scale),
        child: Container(
          width: 2 * scale,
          height: 2 * scale,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: HomeTokens.textMuted,
          ),
        ),
      ),
      Flexible(
        child: Text(
          homeCode(match),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12 * scale,
            fontWeight: FontWeight.w500,
            color: HomeTokens.textFaint,
            height: 1.0,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
      ),
    ],
  );
}

Widget _locationRow(double scale, String location, String? distance) {
  if (location.isEmpty && distance == null) {
    return const SizedBox.shrink();
  }
  return Row(
    children: [
      if (location.isNotEmpty)
        Expanded(
          child: Row(
            children: [
              SportoSvgIcon(
                SportoRefereeBookingIcons.pinGreenSmall,
                size: 16 * scale,
              ),
              SizedBox(width: 4 * scale),
              Expanded(
                child: Text(
                  location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w500,
                    color: HomeTokens.textMuted,
                    height: 1.0,
                    fontFamily: 'packages/ui_kit/Quicksand',
                  ),
                ),
              ),
            ],
          ),
        )
      else
        const Spacer(),
      if (distance != null) ...[
        SizedBox(width: 6 * scale),
        _DistancePill(scale: scale, label: distance),
      ],
    ],
  );
}

class _DistancePill extends StatelessWidget {
  final double scale;
  final String label;

  const _DistancePill({required this.scale, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 23 * scale,
      padding: EdgeInsets.fromLTRB(
        4 * scale,
        3.5 * scale,
        3 * scale,
        3 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0x1AF4B41A),
        borderRadius: BorderRadius.circular(10 * scale),
        border: Border.all(
          color: const Color(0x33F4B41A),
          width: 0.6 * scale,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SportoSvgIcon(
            SportoRefereeBookingIcons.pinGreenSmall,
            size: 16 * scale,
          ),
          SizedBox(width: 1 * scale),
          Text(
            label,
            style: TextStyle(
              fontSize: 12 * scale,
              fontWeight: FontWeight.w500,
              color: HomeTokens.textPrimary,
              height: 1.0,
              fontFamily: 'packages/ui_kit/Quicksand',
            ),
          ),
          SizedBox(width: 2 * scale),
          SportoSvgIcon(
            SportoHomeRedesignIcons.navigation,
            size: 17 * scale,
          ),
        ],
      ),
    );
  }
}

Widget _hairline(double scale) {
  return Container(
    height: 0.8 * scale,
    decoration: const BoxDecoration(gradient: HomeTokens.gradientHairline),
  );
}

Widget _countdownText(double scale, String countdown) {
  return Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: 'Starts in ',
          style: TextStyle(
            fontSize: 14 * scale,
            fontWeight: FontWeight.w500,
            color: HomeTokens.textPrimary,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
        TextSpan(
          text: countdown,
          style: TextStyle(
            fontSize: 14 * scale,
            fontWeight: FontWeight.w700,
            color: HomeTokens.green,
            fontFamily: 'packages/ui_kit/Quicksand',
          ),
        ),
      ],
    ),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}

// =============================================================================
// Real-data formatting helpers
// =============================================================================
String _oversPill(RefereeScoreResponse? score) {
  final text = liveOversText(score);
  if (text == null) return '';
  final value = text.replaceFirst('Over - ', '').split('/').first.trim();
  if (value.isEmpty || value == '0.0') return '';
  return '$value Over';
}

String _strikerName(RefereeScoreResponse? score, RefereeMatchResponse match) {
  final fromScore = score?.scoring.runtime.currentStriker.name?.trim() ?? '';
  if (fromScore.isNotEmpty) return fromScore;
  return match.raw['current_batter']?.toString().trim() ?? '';
}

String _bowlerName(RefereeScoreResponse? score, RefereeMatchResponse match) {
  final fromScore = score?.scoring.runtime.currentBowler.name?.trim() ?? '';
  if (fromScore.isNotEmpty) return fromScore;
  return match.raw['current_bowler']?.toString().trim() ?? '';
}

String _needText(RefereeScoreResponse? score) {
  final runtime = score?.scoring.runtime;
  final runs = runtime?.runsRequired;
  if (runs == null) return '';
  final overs = score?.scoring.oversPerInnings;
  final over = runtime?.currentOver;
  final ball = runtime?.currentBall;
  if (overs != null && over != null && ball != null) {
    final left = overs * 6 - (over * 6 + ball);
    if (left >= 0) {
      return 'Need $runs Runs in $left Ball${left == 1 ? '' : 's'} Left';
    }
  }
  return 'Need $runs Runs';
}

String _teamName(RefereeMatchTeam? team, {required String fallback}) {
  final name = team?.name.trim() ?? '';
  return name.isEmpty ? fallback : name;
}

String _capitalizedSource(RefereeMatchResponse match) {
  final label = requestSourceLabel(match);
  if (label.isEmpty) return '';
  if (label.startsWith('by ')) return 'By ${label.substring(3)}';
  return label;
}

String _twoDigit12(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${hour.toString().padLeft(2, '0')}:$minute $period';
}

String _twelve(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $period';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _scheduleLabel(DateTime start, DateTime now) {
  final isToday = start.year == now.year &&
      start.month == now.month &&
      start.day == now.day;
  final time = _twoDigit12(start);
  if (isToday) return 'Today, $time';
  return '${_weekdays[start.weekday - 1]}, $time';
}

String _countdownLabel(DateTime start, DateTime now) {
  final diff = start.difference(now);
  if (diff.isNegative) return '';
  final hours = diff.inHours;
  final minutes = diff.inMinutes % 60;
  final seconds = diff.inSeconds % 60;
  final hh = hours.toString().padLeft(2, '0');
  final mm = minutes.toString().padLeft(2, '0');
  final ss = seconds.toString().padLeft(2, '0');
  return '$hh:$mm:$ss';
}

String _timeRangeLabel(RefereeMatchResponse match, DateTime? start) {
  if (start == null) return '';
  final end = _endTime(match, start);
  if (end == null) return 'At ${_twelve(start)}';
  return 'At ${_twelve(start)} – ${_twelve(end)}';
}

DateTime? _endTime(RefereeMatchResponse match, DateTime start) {
  String? rawEnd;
  final schedule = match.raw['schedule'];
  if (schedule is Map) {
    rawEnd =
        (schedule['local_end_time'] ?? schedule['end_time'])?.toString().trim();
  }
  rawEnd ??=
      (match.raw['local_end_time'] ?? match.raw['end_time'])?.toString().trim();
  if (rawEnd != null && rawEnd.isNotEmpty) {
    final parsed = _parseClock(rawEnd);
    if (parsed != null) {
      return DateTime(
        start.year,
        start.month,
        start.day,
        parsed.$1,
        parsed.$2,
      );
    }
  }
  final minutes = _durationMinutes(match);
  if (minutes != null) return start.add(Duration(minutes: minutes));
  return null;
}

(int, int)? _parseClock(String value) {
  final text = value.trim().toUpperCase();
  final match =
      RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([AP]M)?$').firstMatch(text);
  if (match == null) return null;
  var hour = int.tryParse(match.group(1)!);
  final minute = int.tryParse(match.group(2)!);
  if (hour == null || minute == null) return null;
  final period = match.group(3);
  if (period == 'PM' && hour < 12) hour += 12;
  if (period == 'AM' && hour == 12) hour = 0;
  if (hour > 23 || minute > 59) return null;
  return (hour, minute);
}

int? _durationMinutes(RefereeMatchResponse match) {
  num? value;
  for (final key in ['duration_hours', 'duration', 'hours']) {
    final raw = match.raw[key];
    value = raw is num ? raw : num.tryParse(raw?.toString() ?? '');
    if (value != null && value > 0) return (value * 60).round();
  }
  final minutes = match.raw['duration_minutes'];
  value = minutes is num ? minutes : num.tryParse(minutes?.toString() ?? '');
  if (value != null && value > 0) return value.round();
  return null;
}

String _clockLabel(RefereeMatchResponse match) {
  final start = requestDateTime(match);
  if (start != null) {
    return '${start.hour.toString().padLeft(2, '0')}:'
        '${start.minute.toString().padLeft(2, '0')}';
  }
  final raw = match.raw['display_time']?.toString().trim() ?? '';
  return raw;
}

String _dateLabel(RefereeMatchResponse match) {
  final date = requestDateTime(match);
  if (date == null) return '';
  return '${_weekdays[date.weekday - 1]}, ${date.day} '
      '${_months[date.month - 1]}';
}
