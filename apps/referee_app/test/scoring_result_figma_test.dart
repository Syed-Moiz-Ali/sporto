import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/matches/application/conduct_toss_bloc.dart';
import 'package:referee_app/features/matches/presentation/screens/conduct_toss_wizard.dart';
import 'package:referee_app/features/matches/presentation/screens/full_scorecard_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/live_scoring_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/match_result_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/match_summary_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/referee_match_history_screen.dart';
import 'package:referee_app/features/matches/presentation/widgets/match_live_score.dart';
import 'package:referee_app/features/matches/presentation/widgets/scoring_redesign_widgets.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import 'fake_score.dart';

// ---------------------------------------------------------------------------
// Fixtures (real-shaped, no UI fabrication)
// ---------------------------------------------------------------------------

const _dummyMatch = RefereeMatchResponse(
  id: 20481,
  tournamentName: 'Hyderabad Super Cup',
  roundName: 'Round 1',
  teamA: RefereeMatchTeam(id: 1, name: 'Delhi Warriors'),
  teamB: RefereeMatchTeam(id: 2, name: 'Hyd Highlanders'),
);

ConductTossBloc _tossBloc({TossCoinSide? forcedCoinSide}) {
  return ConductTossBloc(
    matchId: '20481',
    team1: const TossTeam(id: '1', name: 'Delhi Warriors', players: [
      TossPlayer(id: '11', name: 'Shrvn Prajapati', captain: true),
      TossPlayer(id: '12', name: 'Amit Kumar'),
      TossPlayer(id: '13', name: 'R. Sharma'),
    ]),
    team2: const TossTeam(id: '2', name: 'Hyd Highlanders', players: [
      TossPlayer(id: '21', name: 'Dev Kumar'),
      TossPlayer(id: '22', name: 'Vikram Reddy'),
    ]),
    callerTeamId: '1',
    callerChoice: TossCoinSide.heads,
    forcedCoinSide: forcedCoinSide,
    hasSelectedCaller: false,
  );
}

Widget _tossApp({TossCoinSide? forcedCoinSide}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: Scaffold(
      body: ConductTossWizard(
        bloc: _tossBloc(forcedCoinSide: forcedCoinSide),
        initialMatch: _dummyMatch,
        matchCode: 'SPT-20481',
      ),
    ),
  );
}

const _teamA = RefereeScoreTeamResponse(
  id: 1,
  name: 'Hyd Highlanders',
  players: [
    RefereeScorePlayerResponse(userId: 7, name: 'Vikram Reddy'),
    RefereeScorePlayerResponse(userId: 8, name: 'Dev Kumar'),
    RefereeScorePlayerResponse(userId: 9, name: 'Pankaj S'),
  ],
);

const _teamB = RefereeScoreTeamResponse(
  id: 2,
  name: 'Delhi Warriors',
  players: [
    RefereeScorePlayerResponse(userId: 3, name: 'Amit Kumar'),
    RefereeScorePlayerResponse(userId: 4, name: 'Rohan A'),
    RefereeScorePlayerResponse(userId: 5, name: 'Vinayak L'),
  ],
);

const _availableEvents = [
  RefereeScoreEventResponse(
    code: 'RUN',
    label: 'Run',
    allowedValues: [0, 1, 2, 4, 6],
  ),
  RefereeScoreEventResponse(code: 'WICKET', label: 'Wicket'),
  RefereeScoreEventResponse(code: 'WIDE', label: 'Wide'),
  RefereeScoreEventResponse(code: 'NO_BALL', label: 'No Ball'),
];

RefereeScoreResponse _scoreResponse({
  required RefereeScoreRuntimeResponse runtime,
  required Map<String, dynamic> score,
  int matchStatus = 2,
  List<String> allowedActions = const [
    'START',
    'SET_BATTERS',
    'SET_BOWLER',
    'ADD_EVENT',
  ],
}) {
  return RefereeScoreResponse(
    matchId: 1,
    matchStatus: matchStatus,
    matchNumber: 10245,
    sportName: 'Cricket',
    formatName: 'Quarter Final',
    tournamentName: 'Asia Cup 2026',
    venueName: 'Hyderabad',
    teams: const [_teamA, _teamB],
    scoring: RefereeScoreStateResponse(
      enabled: true,
      oversPerInnings: 5,
      runtime: runtime,
      allowedActions: allowedActions,
      availableEvents: _availableEvents,
      score: score,
    ),
    raw: const {'booking_source': 'PARTNER'},
  );
}

RefereeScoreResponse _liveScoringScore({bool bowlerSelected = true}) {
  return _scoreResponse(
    runtime: RefereeScoreRuntimeResponse(
      state: 'LIVE',
      currentOver: 0,
      currentBall: 0,
      currentInning: 1,
      currentBattingTeamId: 1,
      currentBowlingTeamId: 2,
      currentStriker: const RefereeScorePlayerRuntime(
        userId: 7,
        name: 'Vikram Reddy',
      ),
      currentNonStriker: const RefereeScorePlayerRuntime(
        userId: 8,
        name: 'Dev Kumar',
      ),
      currentBowler: bowlerSelected
          ? const RefereeScorePlayerRuntime(userId: 3, name: 'Amit Kumar')
          : const RefereeScorePlayerRuntime(),
      awaitingBowler: !bowlerSelected,
    ),
    score: const {},
  );
}

RefereeScoreResponse _completedInningsScore() {
  return _scoreResponse(
    runtime: const RefereeScoreRuntimeResponse(
      state: 'LIVE',
      currentOver: 4,
      currentBall: 6,
      currentInning: 2,
      currentBattingTeamId: 2,
      currentBowlingTeamId: 1,
      inningsComplete: true,
      currentStriker: RefereeScorePlayerRuntime(
        userId: 3,
        name: 'Amit Kumar',
      ),
      currentNonStriker: RefereeScorePlayerRuntime(
        userId: 4,
        name: 'Rohan A',
      ),
      currentBowler: RefereeScorePlayerRuntime(
        userId: 7,
        name: 'Vikram Reddy',
      ),
    ),
    allowedActions: const ['COMPLETE'],
    score: const {
      'teams': {
        '1': {'score': 90, 'wickets': 2},
        '2': {'score': 85, 'wickets': 3},
      },
    },
  );
}

RefereeScoreResponse _tiedScore() {
  return _scoreResponse(
    runtime: const RefereeScoreRuntimeResponse(
      state: 'LIVE',
      currentOver: 4,
      currentBall: 6,
      currentInning: 2,
      currentBattingTeamId: 2,
      currentBowlingTeamId: 1,
      inningsComplete: true,
      currentStriker: RefereeScorePlayerRuntime(
        userId: 3,
        name: 'Amit Kumar',
      ),
      currentNonStriker: RefereeScorePlayerRuntime(
        userId: 4,
        name: 'Rohan A',
      ),
      currentBowler: RefereeScorePlayerRuntime(
        userId: 7,
        name: 'Vikram Reddy',
      ),
    ),
    allowedActions: const ['START_SUPER_OVER'],
    score: const {
      'teams': {
        '1': {'score': 90, 'wickets': 2},
        '2': {'score': 90, 'wickets': 4},
      },
    },
  );
}

RefereeScoreResponse _superOverBowlerScore() {
  return _scoreResponse(
    runtime: const RefereeScoreRuntimeResponse(
      state: 'LIVE',
      currentOver: 0,
      currentBall: 0,
      currentInning: 1,
      isSuperOver: true,
      superOverRound: 1,
      currentBattingTeamId: 1,
      currentBowlingTeamId: 2,
      currentStriker:
          RefereeScorePlayerRuntime(userId: 7, name: 'Vikram Reddy'),
      currentNonStriker:
          RefereeScorePlayerRuntime(userId: 8, name: 'Dev Kumar'),
      currentBowler: RefereeScorePlayerRuntime(),
      awaitingBowler: true,
    ),
    allowedActions: const ['START_SUPER_OVER'],
    score: const {
      'teams': {
        '1': {'score': 0, 'wickets': 0},
        '2': {'score': 9, 'wickets': 0},
      },
      'super_over': {
        'regulation_teams': {
          '1': {'score': 90},
          '2': {'score': 90},
        },
      },
    },
  );
}

RefereeScoreResponse _resultSubmittedScore() {
  return _scoreResponse(
    matchStatus: 3,
    runtime: const RefereeScoreRuntimeResponse(
      state: 'COMPLETED',
      currentOver: 4,
      currentBall: 6,
      currentInning: 2,
      currentBattingTeamId: 2,
      currentBowlingTeamId: 1,
      inningsComplete: true,
      currentStriker: RefereeScorePlayerRuntime(
        userId: 3,
        name: 'Amit Kumar',
      ),
      currentNonStriker: RefereeScorePlayerRuntime(
        userId: 4,
        name: 'Rohan A',
      ),
      currentBowler: RefereeScorePlayerRuntime(
        userId: 7,
        name: 'Vikram Reddy',
      ),
    ),
    allowedActions: const [],
    score: const {
      'teams': {
        '1': {'score': 90, 'wickets': 2},
        '2': {'score': 85, 'wickets': 3},
      },
    },
  );
}

Widget _scoringApp({Key? key}) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: LiveScoringScreen(
      key: key,
      matchId: '1',
      matchCode: 'SP-10245',
    ),
  );
}

RefereeScorecardResponse _scorecard() => const RefereeScorecardResponse(
      match: RefereeScorecardMatch(
        id: 10245,
        status: 3,
        winnerTeamId: 1,
        teams: [
          RefereeScorecardTeam(id: 1, name: 'Hyd Highlanders'),
          RefereeScorecardTeam(id: 2, name: 'Delhi Warriors'),
        ],
      ),
      matchCode: 'SP-10245',
      dataAvailability: RefereeScorecardAvailability(status: 'COMPLETE'),
      teamTotals: {
        '1': RefereeScorecardTotals(
          runs: 90,
          wickets: 2,
          legalBalls: 30,
          overs: '5.0',
        ),
        '2': RefereeScorecardTotals(
          runs: 85,
          wickets: 3,
          legalBalls: 30,
          overs: '5.0',
        ),
      },
      winnerTeamName: 'Hyd Highlanders',
      playerOfMatch: 'Vikram Reddy',
      result: {
        'winner_team_name': 'Hyd Highlanders',
        'margin': '5 runs',
      },
      innings: [
        RefereeScorecardInnings(
          inningsNumber: 1,
          battingTeamId: 1,
          battingTeamName: 'Hyd Highlanders',
          bowlingTeamId: 2,
          bowlingTeamName: 'Delhi Warriors',
          totals: RefereeScorecardTotals(
            runs: 90,
            wickets: 2,
            legalBalls: 30,
            overs: '5.0',
            extras: {'w': 2},
          ),
          batting: [
            RefereeScorecardBatting(
              playerId: 7,
              name: 'Vikram Reddy',
              runs: 52,
              ballsFaced: 20,
              fours: 5,
              sixes: 2,
              strikeRate: '260',
              status: 'not out',
            ),
            RefereeScorecardBatting(
              playerId: 8,
              name: 'Dev Kumar',
              runs: 38,
              ballsFaced: 10,
              fours: 3,
              sixes: 2,
              strikeRate: '380',
              status: 'not out',
            ),
          ],
          bowling: [
            RefereeScorecardBowling(
              playerId: 3,
              name: 'Amit Kumar',
              legalBalls: 30,
              overs: '5.0',
              runsConceded: 90,
              wickets: 2,
              economyRate: '18.00',
            ),
          ],
          fallOfWickets: [
            RefereeScorecardFallOfWicket(wicketNumber: 1, score: '61'),
          ],
        ),
        RefereeScorecardInnings(
          inningsNumber: 2,
          battingTeamId: 2,
          battingTeamName: 'Delhi Warriors',
          bowlingTeamId: 1,
          bowlingTeamName: 'Hyd Highlanders',
          totals: RefereeScorecardTotals(
            runs: 85,
            wickets: 3,
            legalBalls: 30,
            overs: '5.0',
            extras: {'lb': 1, 'w': 1},
          ),
          batting: [
            RefereeScorecardBatting(
              playerId: 3,
              name: 'Amit Kumar',
              runs: 45,
              ballsFaced: 18,
              fours: 4,
              sixes: 2,
              strikeRate: '250',
              dismissal: 'c Vikram b Dev',
            ),
            RefereeScorecardBatting(
              playerId: 4,
              name: 'Rohan A',
              runs: 28,
              ballsFaced: 10,
              fours: 2,
              sixes: 2,
              strikeRate: '280',
              dismissal: 'b Dev',
            ),
          ],
          bowling: [
            RefereeScorecardBowling(
              playerId: 8,
              name: 'Dev Kumar',
              legalBalls: 30,
              overs: '5.0',
              runsConceded: 85,
              wickets: 3,
              economyRate: '17.00',
            ),
          ],
        ),
      ],
    );

const _match = RefereeMatchResponse(
  id: 10245,
  tournamentName: 'Hyderabad Super Cup',
  roundName: 'Quarter Final',
  matchNumber: 'SP-10245',
  startTime: '10:30 AM',
  matchDate: '2026-08-08',
  venueName: 'Kompally Turf Arena',
  location: 'Hyderabad',
  statusLabel: 'Completed',
  teamA: RefereeMatchTeam(id: 1, name: 'Hyd Highlanders', score: '90/2'),
  teamB: RefereeMatchTeam(id: 2, name: 'Delhi Warriors', score: '85/3'),
  raw: {
    'sport_name': 'Cricket',
    'booking_source': 'partner',
    'winner_team_name': 'Hyd Highlanders',
    'margin': '5 runs',
  },
);

const _result = RefereeMatchResultResponse(
  matchId: 10245,
  matchCode: 'SP-10245',
  matchStatus: 3,
  status: 'WIN',
  winnerTeamId: 1,
  winnerTeamName: 'Hyd Highlanders',
  margin: '5 runs',
  message: 'Hyd Highlanders won by 5 runs',
);

const _events = RefereeScoreEventsPage(
  total: 2,
  items: [
    RefereeScoreEventLedgerItem(
      id: 2,
      eventType: 'WICKET',
      inningsNumber: 2,
      overNumber: 4,
      ballNumber: 6,
      scoreValue: 0,
      eventData: {'wicket_type': 'caught'},
    ),
    RefereeScoreEventLedgerItem(
      id: 1,
      eventType: 'RUN',
      inningsNumber: 2,
      overNumber: 4,
      ballNumber: 5,
      scoreValue: 4,
      isLegalDelivery: true,
    ),
  ],
);

Widget _resultApp({Key? key}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      home: MatchResultScreen(key: key, matchId: '10245'),
    );

Widget _historyApp({bool loading = false}) {
  final future = loading
      ? Future<List<RefereeMatchResponse>>.delayed(
          const Duration(seconds: 5),
          () => const [],
        )
      : Future.value(const [
          RefereeMatchResponse(
            id: 101,
            tournamentName: 'Jaipur Super Over',
            roundName: 'Final',
            scheduledAt: '2026-09-19T18:30:00.000000Z',
            venueName: 'Hyderabad Stadium',
            status: 3,
            statusLabel: 'Completed',
            teamA: RefereeMatchTeam(id: 1, name: 'Delhi Warriors'),
            teamB: RefereeMatchTeam(id: 2, name: 'Hyd Highlanders'),
            canOfficiate: true,
          ),
        ]);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: RefereeMatchHistoryScreen(initialTab: 2, matchesFuture: future),
  );
}

// ---------------------------------------------------------------------------
// Test helper
// ---------------------------------------------------------------------------

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> _openOpeners(WidgetTester tester) async {
  await tester.tap(find.text('Enter Result'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Delhi Warriors').last);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Bat First'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Confirm & Select Openers'));
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() {
    LiveScoringScreen.debugFetchOverride = null;
    MatchLiveScore.debugFetchOverride = null;
    MatchResultScreen.debugResultOverride = null;
    MatchResultScreen.debugScorecardOverride = null;
    MatchResultScreen.debugEventsOverride = null;
  });

  group('Toss Figma parity', () {
    testWidgets('Figma 53 who-is-calling renders at 390 and 360',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        await _setSize(tester, size);
        await tester.pumpWidget(_tossApp());
        await tester.pumpAndSettle();
        expect(find.text('Conduct Toss'), findsOneWidget);
        expect(find.text('Who is calling?'), findsOneWidget);
        expect(find.text('Flip Coin'), findsOneWidget);
        expect(find.text('Enter Result'), findsOneWidget);
        final back = tester.getSize(find.bySemanticsLabel('Back'));
        expect(back.width, greaterThanOrEqualTo(44));
        expect(back.height, greaterThanOrEqualTo(44));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Figma 53 golden', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_tossApp());
      await _shot(tester, '53_toss_390');
    });

    testWidgets('Figma 59 openers renders real roster lists and 44px targets',
        (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_tossApp());
      await tester.pumpAndSettle();
      await _openOpeners(tester);

      expect(find.text('Striker'), findsWidgets);
      expect(find.text('Non - Striker'), findsWidgets);
      expect(find.text('Opening Bowler'), findsWidgets);
      expect(find.text('Start Scoring'), findsOneWidget);
      expect(find.text('(Captain)'), findsWidgets);
      expect(find.text('R. Sharma'), findsWidgets);
      final scoringButton =
          tester.getSize(find.bySemanticsLabel('Start Scoring'));
      expect(scoringButton.height, greaterThanOrEqualTo(44));
      // Row selection keeps the mutual-exclusion rule from the bloc.
      await tester.tap(find.text('R. Sharma').first);
      await tester.pumpAndSettle();
      expect(find.text('R. Sharma'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Figma 59 golden', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_tossApp());
      await tester.pumpAndSettle();
      await _openOpeners(tester);
      await _shot(tester, '59_toss_openers_390');
    });

    testWidgets('Figma 60 match ready renders and 360 has no overflow',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        await _setSize(tester, size);
        await tester.pumpWidget(_tossApp());
        await tester.pumpAndSettle();
        await _openOpeners(tester);
        await tester.tap(find.text('Start Scoring'));
        await tester.pumpAndSettle();
        expect(find.text('Match Ready'), findsOneWidget);
        expect(find.text('Innings Set'), findsOneWidget);
        expect(find.text('On the Field'), findsOneWidget);
        expect(find.text('Let’s Begin First Over'), findsOneWidget);
        final actionSize =
            tester.getSize(find.bySemanticsLabel('Let’s Begin First Over'));
        expect(actionSize.height, greaterThanOrEqualTo(44));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Figma 60 golden', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_tossApp());
      await tester.pumpAndSettle();
      await _openOpeners(tester);
      await tester.tap(find.text('Start Scoring'));
      await tester.pumpAndSettle();
      await _shot(tester, '60_toss_ready_390');
    });

    testWidgets('Figma 56 coin result uses bloc flip result', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_tossApp(forcedCoinSide: TossCoinSide.tails));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delhi Warriors').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tails'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Flip Coin'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pumpAndSettle();
      expect(find.text('TAILS'), findsOneWidget);
      expect(
          find.textContaining('Delhi Warriors Won The Toss'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Live scoring Figma parity', () {
    testWidgets('Figma 41 scoring entry renders and 360 has no overflow',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        LiveScoringScreen.debugFetchOverride =
            (matchId) async => _liveScoringScore(bowlerSelected: true);
        await _setSize(tester, size);
        await tester.pumpWidget(_scoringApp(key: ValueKey(size)));
        await tester.pumpAndSettle();
        expect(find.text('Cricket Score Entry'), findsOneWidget);
        expect(find.text('Cricket'), findsOneWidget);
        expect(find.text('SP-10245'), findsOneWidget);
        expect(find.text('by Partner'), findsOneWidget);
        expect(find.text('Ongoing'), findsOneWidget);
        expect(find.text('This Over — Amit Kumar'), findsOneWidget);
        expect(find.text('WKT'), findsOneWidget);
        expect(find.text('Wide'), findsOneWidget);
        expect(find.text('No Ball'), findsOneWidget);
        final run = tester.getSize(find.bySemanticsLabel('4'));
        expect(run.height, greaterThanOrEqualTo(44));
        expect(tester.getSize(find.bySemanticsLabel('Back')).width, 44);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Figma 41 golden', (tester) async {
      LiveScoringScreen.debugFetchOverride =
          (matchId) async => _liveScoringScore(bowlerSelected: true);
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp());
      await _shot(tester, '41_live_scoring_390');
    });

    testWidgets('Figma 61 select bowler keeps API-derived bowlers',
        (tester) async {
      LiveScoringScreen.debugFetchOverride =
          (matchId) async => _liveScoringScore(bowlerSelected: false);
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp());
      await tester.pumpAndSettle();
      expect(find.text('Select Bowler for — Over 1'), findsOneWidget);
      expect(find.text('Amit Kumar'), findsOneWidget);
      expect(find.text('Rohan A'), findsOneWidget);
      expect(find.text('Start Over 1'), findsOneWidget);
      expect(tester.getSize(find.bySemanticsLabel('Amit Kumar')).height,
          greaterThanOrEqualTo(44));
      await _shot(tester, '61_live_select_bowler_390');
    });

    testWidgets('Figma 43/45 final result, submitted and 360 overflow checks',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        LiveScoringScreen.debugFetchOverride =
            (matchId) async => _completedInningsScore();
        await _setSize(tester, size);
        await tester.pumpWidget(_scoringApp(key: ValueKey('final-$size')));
        await tester.pumpAndSettle();
        expect(find.text('Innings Completed'), findsOneWidget);
        expect(find.text('Proceed to Submit Result'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Proceed to Submit Result'));
        await tester.pumpAndSettle();
        expect(find.text('Final Result'), findsOneWidget);
        expect(find.text('Submit Final Result'), findsOneWidget);
        expect(find.text('Winner'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      LiveScoringScreen.debugFetchOverride =
          (matchId) async => _resultSubmittedScore();
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp(key: const ValueKey('submitted')));
      await tester.pumpAndSettle();
      expect(find.text('RESULT SUBMITTED'), findsOneWidget);
      expect(find.text('View Match History'), findsOneWidget);
      expect(find.text('Cricket Score Entry'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Figma 43 golden', (tester) async {
      LiveScoringScreen.debugFetchOverride =
          (matchId) async => _completedInningsScore();
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Proceed to Submit Result'));
      await _shot(tester, '43_result_390');
    });

    testWidgets('Figma 45 golden', (tester) async {
      LiveScoringScreen.debugFetchOverride =
          (matchId) async => _resultSubmittedScore();
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp());
      await _shot(tester, '45_result_submitted_390');
    });

    testWidgets('Figma 42 tie -> super over required (390 and 360)',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        LiveScoringScreen.debugFetchOverride = (matchId) async => _tiedScore();
        await _setSize(tester, size);
        await tester.pumpWidget(_scoringApp(key: ValueKey('tie-$size')));
        await tester.pumpAndSettle();
        expect(find.text('Tied 90–90 — Super Over required.'), findsOneWidget);
        expect(find.text('Start Super Over'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Figma 42 golden', (tester) async {
      LiveScoringScreen.debugFetchOverride = (matchId) async => _tiedScore();
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp());
      await _shot(tester, '42_tied_390');
    });

    testWidgets('Figma 78 super-over bowler selection (390 and 360)',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        LiveScoringScreen.debugFetchOverride =
            (matchId) async => _superOverBowlerScore();
        await _setSize(tester, size);
        await tester.pumpWidget(_scoringApp(key: ValueKey('so-$size')));
        await tester.pumpAndSettle();
        expect(find.text('Tie - Breaker'), findsOneWidget);
        expect(find.text('Super Over - Hyd Highlanders'), findsOneWidget);
        expect(find.text('Select Super Over Bowler'), findsOneWidget);
        expect(find.text('Ball 0/6'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('Figma 78 golden', (tester) async {
      LiveScoringScreen.debugFetchOverride =
          (matchId) async => _superOverBowlerScore();
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_scoringApp());
      await _shot(tester, '78_super_over_bowler_390');
    });

    testWidgets('Figma 81/82 super-over final flow renders both tickets + OTP',
        (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          home: Scaffold(
            backgroundColor: const Color(0xFF090C10),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ScoringRedesignFinalFlow(
                  scale: 1,
                  sport: 'Cricket',
                  code: 'SP-10245',
                  stage: 'Quarter Final',
                  tournament: 'Asia Cup 2026',
                  venue: 'Hyderabad',
                  leftTeam: 'Hyd Highlanders',
                  rightTeam: 'Delhi Warriors',
                  leftScore: '90/2',
                  rightScore: '85/3',
                  winner: 'Hyd Highlanders',
                  scoreOverText: 'Over 1/1',
                  scoreBallText: 'Ball 6/6',
                  sessionStartedText: 'Session Started via OTP at 5:00 PM',
                  expectedOtp: null,
                  superOverLeftTeam: 'Hyd Highlanders',
                  superOverRightTeam: 'Delhi Warriors',
                  superOverLeftScore: '10/0',
                  superOverRightScore: '9/0',
                  onSubmit: () async => true,
                  onComplete: (otp) async => true,
                  onHeaderTitle: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Proceed to Submit Result'), findsOneWidget);
      await tester.tap(find.text('Proceed to Submit Result'));
      await tester.pumpAndSettle();
      expect(find.text('Regulation'), findsOneWidget);
      expect(find.text('Super Over Innings Completed'), findsOneWidget);
      expect(find.text('10/0'), findsOneWidget);
      expect(find.text('9/0'), findsOneWidget);
      expect(find.text('Submit Final Result'), findsOneWidget);
      await tester.tap(find.text('Submit Final Result'));
      await tester.pumpAndSettle();
      expect(find.text('End Match?'), findsOneWidget);
      expect(find.text('Enter 6-digit match OTP'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Match result (Figma 43/87/104 data surface)', () {
    void seedResultOverrides() {
      MatchResultScreen.debugResultOverride = (matchId) async => _result;
      MatchResultScreen.debugScorecardOverride =
          (matchId) async => _scorecard();
      MatchResultScreen.debugEventsOverride = (matchId) async => _events;
    }

    testWidgets('renders result, scorecard tables and events at 390/360',
        (tester) async {
      seedResultOverrides();
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        await _setSize(tester, size);
        await tester.pumpWidget(_resultApp(key: ValueKey(size)));
        await tester.pumpAndSettle();
        expect(find.text('Match Result'), findsOneWidget);
        expect(find.textContaining('Hyd Highlanders'), findsWidgets);
        expect(find.textContaining('Delhi Warriors'), findsWidgets);
        expect(find.textContaining('5 runs'), findsWidgets);
        expect(find.text('Batting'), findsWidgets);
        expect(find.text('Bowling'), findsWidgets);
        await tester.scrollUntilVisible(
          find.text('Player of the Match'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Player of the Match'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Ball-by-Ball'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Ball-by-Ball'), findsOneWidget);
        expect(find.textContaining('Vikram Reddy'), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('golden', (tester) async {
      seedResultOverrides();
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_resultApp());
      await _shot(tester, 'match_result_390');
    });

    testWidgets('failure shows scoped error with Retry', (tester) async {
      var calls = 0;
      MatchResultScreen.debugResultOverride = (matchId) async {
        calls++;
        return calls == 1 ? null : _result;
      };
      MatchResultScreen.debugScorecardOverride = (matchId) async => null;
      MatchResultScreen.debugEventsOverride = (matchId) async => null;
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_resultApp());
      await tester.pumpAndSettle();
      expect(find.text('Unable to load the match result.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(calls, 2);
      expect(find.textContaining('Hyd Highlanders'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('Match summary + full scorecard (Figma 87/104)', () {
    testWidgets('goldens', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          home: MatchSummaryScreen(
            matchId: '10245',
            match: _match,
            scorecardFuture: Future.value(_scorecard()),
            resultFuture: Future.value(_result),
          ),
        ),
      );
      await _shot(tester, '87_match_summary_390');

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          home: FullScorecardScreen(
            key: const ValueKey('scorecard'),
            matchId: '10245',
            match: _match,
            scorecardFuture: Future.value(_scorecard()),
          ),
        ),
      );
      await _shot(tester, '104_full_scorecard_390');
    });
  });

  group('Match history Figma parity', () {
    setUp(() {
      MatchLiveScore.debugFetchOverride =
          (matchId) async => fakeCompletedScoreResponse(
                matchId: matchId,
                teamAId: 1,
                teamBId: 2,
                teamAName: 'Delhi Warriors',
                teamBName: 'Hyd Highlanders',
              );
    });

    testWidgets('renders real final scores and 44px controls at 390/360',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        await _setSize(tester, size);
        await tester.pumpWidget(_historyApp());
        await tester.pumpAndSettle();
        expect(find.text('Match History'), findsOneWidget);
        expect(find.text('Jaipur Super Over'), findsOneWidget);
        expect(find.text('90/2'), findsOneWidget);
        expect(find.text('85/3'), findsOneWidget);
        expect(find.text('Delhi Warriors Won'), findsOneWidget);
        expect(find.text('Sort By: Popularity'), findsOneWidget);
        expect(find.text('Filter'), findsOneWidget);
        expect(tester.getSize(find.bySemanticsLabel('Back')).width,
            greaterThanOrEqualTo(44));
        expect(tester.getSize(find.bySemanticsLabel('All Matches')).height,
            greaterThanOrEqualTo(44));
        expect(
            tester.getSize(find.bySemanticsLabel('Sort By: Popularity')).height,
            greaterThanOrEqualTo(44));
        expect(tester.getSize(find.bySemanticsLabel('Filter')).height,
            greaterThanOrEqualTo(44));
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('golden', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_historyApp());
      await _shot(tester, '104_match_history_390');
    });
  });
}
