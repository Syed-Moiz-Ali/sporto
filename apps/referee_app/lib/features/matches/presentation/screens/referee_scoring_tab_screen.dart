// Scoring Tab (Figma 39 Home-Schedule, Live Scoring state).
//
// Preserves the existing data wiring: `listMyMatchesData(perPage: 50)`, live
// filter, pull-to-refresh, loading skeleton, empty state and scoring
// navigation. The live card still reads the authoritative GET /score through
// MatchLiveScore; nothing here fabricates scores, batters or counts.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/match_live_score.dart';
import '../widgets/referee_request_widgets.dart';

class RefereeScoringTabScreen extends StatefulWidget {
  final Future<List<RefereeMatchResponse>>? payloadFuture;
  final void Function(String matchId, String matchCode)? onNavigateToScoring;
  final DateTime Function()? clock;

  const RefereeScoringTabScreen({
    super.key,
    this.payloadFuture,
    this.onNavigateToScoring,
    this.clock,
  });

  @override
  State<RefereeScoringTabScreen> createState() =>
      _RefereeScoringTabScreenState();
}

class _RefereeScoringTabScreenState extends State<RefereeScoringTabScreen> {
  late Future<List<RefereeMatchResponse>> _future;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _future = widget.payloadFuture ?? _load();
  }

  Future<List<RefereeMatchResponse>> _load() async {
    try {
      return await _remote.listMyMatchesData(perPage: 50);
    } catch (_) {
      return const [];
    }
  }

  void _refresh() {
    setState(() {
      _future = _load();
    });
  }

  void _navigateToScoring(RefereeMatchResponse match) {
    if (widget.onNavigateToScoring != null) {
      widget.onNavigateToScoring!(
        match.id.toString(),
        match.displayTournament,
      );
      return;
    }

    final path = Uri(
      path: AppRouter.liveScoringPath,
      queryParameters: {
        'matchId': match.id.toString(),
        'matchCode': match.raw['match_code']?.toString() ??
            match.matchNumber ??
            match.id.toString(),
      },
    ).toString();

    context.push(path);
  }

  String _greeting(DateTime now) {
    if (now.hour < 12) return 'Good Morning';
    if (now.hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final greeting = _greeting((widget.clock ?? DateTime.now)());

    return Scaffold(
      backgroundColor: const Color(0xFF090C10),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<RefereeMatchResponse>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _ScoringSkeleton(scale: scale);
            }

            final matches = snapshot.data ?? const <RefereeMatchResponse>[];
            // Live matches only — pending matches have no score yet and
            // belong on the Matches tab (verify → toss → start).
            final displayMatches = matches.where((m) => m.isLive).toList();

            return RefreshIndicator(
              color: const Color(0xFFF4B41A),
              backgroundColor: const Color(0xFF1C2026),
              onRefresh: () async => _refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                padding: EdgeInsets.fromLTRB(
                  20 * scale,
                  4 * scale,
                  20 * scale,
                  (54 + 24) * scale + bottomInset,
                ),
                children: [
                  _ScoringHeader(scale: scale, greeting: greeting),
                  SizedBox(height: 14 * scale),
                  if (displayMatches.isEmpty)
                    _ScoringEmptyCard(scale: scale, onRefresh: _refresh)
                  else
                    ...displayMatches.map((match) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: 14 * scale),
                        child: _ScoringLiveCard(
                          scale: scale,
                          match: match,
                          onOpenLiveMatch: () => _navigateToScoring(match),
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Figma 39 header: greeting (14/400 orange gradient) + red dot + Live Scoring
/// (18/700 white). Frame 1000003337 is 350x41 at x=20.
class _ScoringHeader extends StatelessWidget {
  final double scale;
  final String greeting;

  const _ScoringHeader({required this.scale, required this.greeting});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 41 * scale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 18 * scale,
            child: Align(
              alignment: Alignment.centerLeft,
              child: RefereeGradientText(
                greeting,
                gradient: const LinearGradient(
                  colors: [Color(0xFFED7B00), Color(0xFFCF9E24)],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w400,
                  height: 18 / 14,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 23 * scale,
            child: Row(
              children: [
                Container(
                  width: 8 * scale,
                  height: 8 * scale,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF4444), Color(0xFFFF1919)],
                    ),
                  ),
                ),
                SizedBox(width: 5 * scale),
                Expanded(
                  child: Text(
                    'Live Scoring',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 18 * scale,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFFFFFF),
                      height: 23 / 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma 39 Section card (350x179 at x=20, radius 16).
class _ScoringLiveCard extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;
  final VoidCallback onOpenLiveMatch;

  const _ScoringLiveCard({
    required this.scale,
    required this.match,
    required this.onOpenLiveMatch,
  });

  @override
  Widget build(BuildContext context) {
    return MatchLiveScore(
      matchId: match.id,
      builder: (context, score, isLoading) {
        final teamAId = match.teamA?.id;
        final teamBId = match.teamB?.id;
        final teamAScore = isLoading
            ? '\u2026'
            : (teamAId == null
                ? '\u2014'
                : (liveTeamScore(score, teamAId) ?? 'Yet to Bat'));
        final teamBScore = isLoading
            ? '\u2026'
            : (teamBId == null
                ? '\u2014'
                : (liveTeamScore(score, teamBId) ?? 'Yet to Bat'));
        final runtime = score?.scoring.runtime;
        final striker =
            isLoading ? '\u2026' : (runtime?.currentStriker.name?.trim() ?? '');
        final bowler =
            isLoading ? '\u2026' : (runtime?.currentBowler.name?.trim() ?? '');
        final batterName = striker.isEmpty ? '\u2014' : striker;
        final bowlerName = bowler.isEmpty ? '\u2014' : bowler;
        final over = runtime?.currentOver;
        final ball = runtime?.currentBall;
        final oversText = isLoading
            ? '\u2026'
            : (over == null ? 'Over - \u2014' : '$over.${ball ?? 0} Over');
        final runsRequired = runtime?.runsRequired;
        final ballsLeft = ball == null ? null : 6 - ball;
        final needText = runsRequired != null && ballsLeft != null
            ? 'Need $runsRequired Runs in $ballsLeft Ball Left'
            : 'Match in progress';

        return Container(
          key: ValueKey('scoring_live_card_${match.id}'),
          decoration: BoxDecoration(
            color: const Color(0x33B40003),
            gradient: const LinearGradient(
              colors: [Color(0x0AED7B00), Color(0x0ACF9E24)],
            ),
            borderRadius: BorderRadius.circular(16 * scale),
            border: Border.all(
              color: const Color(0x4DF53E02),
              width: 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x80512813),
                blurRadius: 8,
                offset: Offset(0, 1),
              ),
            ],
          ),
          padding: EdgeInsets.fromLTRB(
            12 * scale,
            10 * scale,
            12 * scale,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 24 * scale,
                child: Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            height: 22 * scale,
                            padding: EdgeInsets.symmetric(
                              horizontal: 8 * scale,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(80 * scale),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFF9364),
                                  Color(0xFFF25F33),
                                ],
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8 * scale,
                                  height: 8 * scale,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color(0xFFFF4444),
                                        Color(0xFFFF1919),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 4 * scale),
                                Text(
                                  'Live',
                                  style: TextStyle(
                                    fontSize: 12 * scale,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFFFFFFFF),
                                    height: 15 / 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6 * scale),
                          Flexible(
                            child: Container(
                              height: 19 * scale,
                              padding: EdgeInsets.symmetric(
                                horizontal: 6 * scale,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x0F2BB673),
                                borderRadius: BorderRadius.circular(10 * scale),
                              ),
                              child: Center(
                                widthFactor: 1,
                                child: Text(
                                  match.displayRound,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12 * scale,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF2BB673),
                                    height: 15 / 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 10 * scale),
                    Container(
                      height: 24 * scale,
                      padding: EdgeInsets.symmetric(horizontal: 8 * scale),
                      decoration: BoxDecoration(
                        color: const Color(0xFF090C10),
                        borderRadius: BorderRadius.circular(8 * scale),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        oversText,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 14 * scale,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFFFFFFFF),
                          height: 18 / 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8 * scale),
              SizedBox(
                height: 18 * scale,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    match.displayTournament,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14 * scale,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFFFFFFF),
                      height: 18 / 14,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8 * scale),
              SizedBox(
                height: 30 * scale,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 13 * scale,
                            child: Text(
                              match.displayTeamA,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10 * scale,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFA0A0A0),
                                height: 13 / 10,
                              ),
                            ),
                          ),
                          SizedBox(height: 2 * scale),
                          SizedBox(
                            height: 15 * scale,
                            child: Text(
                              teamAScore,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2BB673),
                                height: 15 / 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 12 * scale,
                      child: Center(
                        child: Text(
                          'Vs',
                          style: TextStyle(
                            fontSize: 10 * scale,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFAAAAAA),
                            height: 13 / 10,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 13 * scale,
                            child: Text(
                              match.displayTeamB,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 10 * scale,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFA0A0A0),
                                height: 13 / 10,
                              ),
                            ),
                          ),
                          SizedBox(height: 2 * scale),
                          SizedBox(
                            height: 15 * scale,
                            child: Text(
                              teamBScore,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 12 * scale,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFFFFFF),
                                height: 15 / 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 8 * scale),
              Container(height: 0.8 * scale, color: const Color(0xFF283040)),
              SizedBox(height: 6 * scale),
              SizedBox(
                height: 15 * scale,
                child: Row(
                  children: [
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 12 * scale,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFA0A0A0),
                            height: 15 / 12,
                          ),
                          children: [
                            const TextSpan(text: 'Current Batter '),
                            TextSpan(
                              text: batterName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFFFFFF),
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 8 * scale),
                    Expanded(
                      child: Text.rich(
                        textAlign: TextAlign.right,
                        TextSpan(
                          style: TextStyle(
                            fontSize: 12 * scale,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFA0A0A0),
                            height: 15 / 12,
                          ),
                          children: [
                            const TextSpan(text: 'Current Bowler '),
                            TextSpan(
                              text: bowlerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFFFFFF),
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 6 * scale),
              Container(height: 0.8 * scale, color: const Color(0xFF283040)),
              SizedBox(height: 8 * scale),
              SizedBox(
                height: math.max(44.0, 44 * scale),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 28 * scale,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            needText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12 * scale,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFFAAAAAA),
                              height: 15 / 12,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 6 * scale),
                    Semantics(
                      button: true,
                      label: 'Open live match',
                      excludeSemantics: true,
                      child: GestureDetector(
                        key: const ValueKey('open_live_match_btn'),
                        onTap: onOpenLiveMatch,
                        behavior: HitTestBehavior.opaque,
                        child: SizedBox(
                          width: 128 * scale,
                          height: math.max(44.0, 44 * scale),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              width: 128 * scale,
                              height: 28 * scale,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFDF3F00),
                                    Color(0xFFF65800),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(10 * scale),
                                border: Border.all(
                                  color: const Color(0x4DF53E02),
                                  width: 0.8,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x1A4F0E00),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                'Open Live Match',
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 14 * scale,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFFFFFFF),
                                  height: 18 / 14,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScoringSkeleton extends StatelessWidget {
  final double scale;

  const _ScoringSkeleton({required this.scale});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
          width: width * scale,
          height: height * scale,
          decoration: BoxDecoration(
            color: const Color(0x1F1B2335),
            borderRadius: BorderRadius.circular(6 * scale),
          ),
        );
    return Semantics(
      container: true,
      label: 'Loading live scoring',
      child: ListView(
        key: const ValueKey('scoring_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          4 * scale,
          20 * scale,
          90 * scale,
        ),
        children: [
          bar(100, 16),
          SizedBox(height: 6 * scale),
          bar(140, 22),
          SizedBox(height: 14 * scale),
          Container(
            height: 185 * scale,
            padding: EdgeInsets.all(12 * scale),
            decoration: BoxDecoration(
              color: const Color(0xFF1C2026),
              borderRadius: BorderRadius.circular(16 * scale),
              border: Border.all(color: const Color(0x1AFFFFFF), width: 0.8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [bar(72, 20), bar(60, 20)],
                ),
                SizedBox(height: 12 * scale),
                bar(200, 16),
                SizedBox(height: 12 * scale),
                bar(260, 26),
                const Spacer(),
                bar(280, 12),
                SizedBox(height: 12 * scale),
                bar(220, 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoringEmptyCard extends StatelessWidget {
  final double scale;
  final VoidCallback onRefresh;

  const _ScoringEmptyCard({required this.scale, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: 36 * scale,
        horizontal: 20 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(color: const Color(0x1AFFFFFF), width: 0.8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 50 * scale,
            height: 50 * scale,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0x1A7AD3FF),
            ),
            child: Center(
              child: SportoAssetIcon(
                SportoAssets.tournaments,
                size: 26 * scale,
                color: const Color(0xFF7AD3FF),
              ),
            ),
          ),
          SizedBox(height: 14 * scale),
          Text(
            'No Matches in Scoring',
            style: TextStyle(
              fontSize: 16 * scale,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFFFFFFF),
            ),
          ),
          SizedBox(height: 6 * scale),
          Text(
            'Live matches will appear here once scoring starts.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13 * scale,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFAAAAAA),
            ),
          ),
          SizedBox(height: 16 * scale),
          Semantics(
            button: true,
            label: 'Refresh live scoring',
            excludeSemantics: true,
            child: GestureDetector(
              key: const ValueKey('scoring_refresh_button'),
              onTap: onRefresh,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: math.max(44.0, 44 * scale),
                padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10 * scale),
                  border: Border.all(color: const Color(0x335C93FF)),
                ),
                child: Text(
                  'Refresh',
                  style: TextStyle(
                    fontSize: 13 * scale,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF7AD3FF),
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
