import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/matches/presentation/screens/booking_confirmed_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/match_verification_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/home_dashboard_screen.dart';
import 'package:referee_app/features/matches/presentation/widgets/match_live_score.dart';
import 'package:referee_data/referee_data.dart';
import 'package:shared_domain/shared_domain.dart';
import 'package:ui_kit/ui_kit.dart';

import 'fake_score.dart';

/// Real-glyph screenshot capture for the referee redesign.
///
/// Fonts are loaded globally via `test/flutter_test_config.dart` (same
/// Quicksand-from-ui_kit pattern as partner_app), so every pump below renders
/// real text instead of Ahem blocks. Run with `--update-goldens` to
/// re-capture; run normally to verify the shots stay deterministic.
///
/// Viewport is fixed at 390x844 (dpr 1.0) to match the Figma frame.
/// No behavior/routes change: fixtures mirror the existing widget tests.
void main() {
  setUp(() {
    // Live cards render the authoritative GET /score — fake it here.
    MatchLiveScore.debugFetchOverride = (matchId) async =>
        fakeLiveScoreResponse(matchId: matchId, oversPerInnings: 6);
  });

  tearDown(() {
    MatchLiveScore.debugFetchOverride = null;
  });

  RefereeMatchResponse liveMatch() {
    return RefereeMatchResponse(
      id: 101,
      tournamentName: 'Jaipur Super Over',
      roundName: 'Match 1',
      matchDate: '2026-09-19',
      startTime: '06:30 PM',
      venueName: 'SMS Stadium, Jaipur',
      status: 1,
      statusLabel: 'Live',
      teamA: const RefereeMatchTeam(id: 1, name: 'Thunder Titans'),
      teamB: const RefereeMatchTeam(id: 2, name: 'Royal Strikers'),
      raw: const {
        'team_a_score': '28/1',
        'team_b_score': 'Waiting to Bat',
        'current_batter': 'Rahul',
        'current_bowler': 'Amit',
        'overs_text': 'Over - 2.1/6',
      },
    );
  }

  RefereeMatchResponse upcomingMatch() {
    return RefereeMatchResponse(
      id: 102,
      tournamentName: 'Asia Cup 2026',
      roundName: 'Quarter Final',
      scheduledAt:
          DateTime.now().add(const Duration(hours: 2)).toIso8601String(),
      venueName: 'Gachibowli Stadium, Hyderabad',
      status: 0,
      statusLabel: 'Scheduled',
      teamA: const RefereeMatchTeam(id: 3, name: 'Thunder Titans'),
      teamB: const RefereeMatchTeam(id: 4, name: 'Royal Smashers'),
      canOfficiate: true,
    );
  }

  RefereeMatchRequestResponse confirmedRequest() {
    return RefereeMatchRequestResponse(
      id: 55,
      assignmentId: 550,
      tournamentName: 'Hyderabad Corporate Cricket Tournament',
      matchNumber: 'SP-10245',
      matchDate: '2026-10-12',
      startTime: '17:00:00',
      venueName: 'KPHB Indoor Stadium',
      location: 'ABC Sports Arena, Madhapur, Hyderabad',
      statusLabel: 'Scheduled',
      teamA: const RefereeMatchTeam(id: 7, name: 'Rahul Kumar'),
      teamB: const RefereeMatchTeam(id: 8, name: 'Royal Strikers'),
      raw: const {
        'booked_by': 'Rahul Kumar',
        'booked_by_type': 'user',
        'fee': 900,
        'distance_km': 8.4,
        'duration_hours': 2,
      },
    );
  }

  CricketMatchEntity verificationMatch() {
    // Pinned wall-clock (not DateTime.now()): the details screen formats
    // this into date/start-time strings, so a fixed value keeps the golden
    // byte-stable across runs. App code is untouched.
    return CricketMatchEntity(
      id: '20481',
      tournamentName: 'Asia Cup 2026',
      teamA: const TeamEntity(
        id: '1',
        name: 'Delhi Warriors',
        logoEmoji: '',
        players: [],
      ),
      teamB: const TeamEntity(
        id: '2',
        name: 'Hyd Highlanders',
        logoEmoji: '',
        players: [],
      ),
      venue: 'Hyderabad',
      scheduledTime: DateTime(2026, 12, 12, 18, 30),
      status: MatchStatus.upcoming,
      refereeName: 'Official Umpire',
    );
  }

  Future<void> pump390x844(WidgetTester tester, Widget home) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
    // Raster avatars (ui_kit PNGs) resolve asynchronously; without an
    // explicit precache the golden sometimes captures the empty frame and
    // sometimes the photo. Same pattern as partner_app figma goldens.
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage(
          'assets/referee_booking/images/avatar_referee.png',
          package: 'ui_kit',
        ),
        tester.element(find.byType(MaterialApp)),
      );
    });
    await tester.pump();
    expect(tester.takeException(), isNull);
  }

  testWidgets('shot 01 home schedule at 390x844', (tester) async {
    await pump390x844(
      tester,
      RefereeHomeDashboardScreen(
        pollInterval: Duration.zero,
        payloadFuture: Future.value(
          RefereeHomeDashboardPayload(
            dashboard: RefereeDashboardResponse(
              profile: const RefereeDashboardProfile(id: 1, name: 'Moiz Ali'),
              availability: const RefereeAvailabilityStatusResponse(
                isAvailable: true,
                acceptingMatches: true,
              ),
              statistics: const RefereeStatistics(
                liveMatches: 2,
                upcomingMatches: 3,
                completedMatches: 7,
                pendingRequests: 2,
              ),
              wallet: const RefereeWalletSummary(
                balance: 3650,
                totalEarned: 5150,
                pendingEarnings: 1200,
              ),
              raw: {
                'profile': {'name': 'Moiz Ali'},
                'stats': {'pending_requests': 2},
              },
            ),
            matches: [liveMatch(), upcomingMatch()],
            requests: [confirmedRequest()],
          ),
        ),
      ),
    );
    expect(find.text('Moiz Ali'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01_home_schedule_390.png'),
    );
  });

  testWidgets('shot 05 booking confirmed at 390x844', (tester) async {
    await pump390x844(
      tester,
      BookingConfirmedScreen(request: confirmedRequest()),
    );
    expect(find.text('BOOKING CONFIRMED'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05_booking_confirmed_390.png'),
    );
  });

  testWidgets('shot 13 verify teams start match at 390x844', (tester) async {
    final match = verificationMatch();
    await pump390x844(
      tester,
      MatchVerificationScreen(match: match, matchId: match.id),
    );
    expect(find.text('Match Details'), findsOneWidget);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/13_verify_teams_390.png'),
    );
  });
}
