import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/matches/presentation/screens/home_dashboard_screen.dart';
import 'package:referee_app/features/matches/presentation/widgets/match_live_score.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

final DateTime _now = DateTime(2026, 12, 14, 19, 0);

RefereeScoreResponse _liveScore({int matchId = 101}) {
  return RefereeScoreResponse.fromJson({
    'match': {'id': matchId, 'status': 2},
    'teams': [
      {'id': 1, 'team_name': 'Thunder Titans', 'players': []},
      {'id': 2, 'team_name': 'Royal Strikers', 'players': []},
    ],
    'scoring': {
      'enabled': true,
      'method': 'BALL_BY_BALL',
      'overs_per_innings': 6,
      'allowed_actions': ['ADD_EVENT', 'UNDO_LAST'],
      'score': {
        'teams': {
          '1': {
            'score': 34,
            'wickets': 1,
            'legal_balls': 36,
            'overs': '6.0',
          },
          '2': {
            'score': 31,
            'wickets': 2,
            'legal_balls': 35,
            'overs': '5.5',
          },
        },
      },
      'runtime': {
        'state': 'LIVE',
        'current_over': 5,
        'current_ball': 5,
        'current_striker': {'user_id': 11, 'name': 'Rahul'},
        'current_bowler': {'user_id': 22, 'name': 'Amit'},
        'runs_required': 4,
      },
    },
  });
}

RefereeMatchResponse _liveMatch() {
  return RefereeMatchResponse(
    id: 101,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    roundName: 'Quarter Final',
    matchDate: '2026-12-14',
    startTime: '18:00',
    venueName: 'ABC Sports Arena, Madhapur, Hyderabad',
    status: 2,
    statusLabel: 'Live',
    teamA: const RefereeMatchTeam(id: 1, name: 'Thunder Titans'),
    teamB: const RefereeMatchTeam(id: 2, name: 'Royal Strikers'),
    raw: const {
      'sport_name': 'Cricket',
      'match_code': 'SP-10245',
      'current_batter': 'Rahul',
      'current_bowler': 'Amit',
    },
  );
}

RefereeMatchResponse _upcomingMatch() {
  return RefereeMatchResponse(
    id: 102,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    roundName: 'Quarter Final',
    scheduledAt:
        _now.add(const Duration(hours: 1, minutes: 30)).toIso8601String(),
    venueName: 'ABC Sports Arena, Madhapur, Hyderabad',
    status: 1,
    statusLabel: 'Scheduled',
    canOfficiate: true,
    teamA: const RefereeMatchTeam(id: 3, name: 'Thunder Titans'),
    teamB: const RefereeMatchTeam(id: 4, name: 'Royal Smashers'),
    matchNumber: 'SP-10245',
    raw: const {
      'sport_name': 'Cricket',
      'booked_by_type': 'partner',
      'distance_km': 8.4,
      'duration_hours': 2,
    },
  );
}

RefereeMatchResponse _bookingMatch() {
  return RefereeMatchResponse(
    id: 201,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    matchNumber: 'SP-10245',
    matchDate: '2026-12-14',
    startTime: '19:20',
    venueName: 'ABC Sports Arena, Madhapur, Hyderabad',
    status: 1,
    statusLabel: 'Upcoming',
    teamA: const RefereeMatchTeam(id: 301, name: 'Rahul Kumar'),
    raw: const {
      'request_type': 'REFEREE_BOOKING',
      'booking_id': 77,
      'sport_name': 'Cricket',
      'booked_by': 'Rahul Kumar',
      'customer_name': 'Rahul Kumar',
      'booked_by_type': 'user',
      'distance_km': 8.4,
      'duration_hours': 2,
    },
  );
}

RefereeMatchRequestResponse _request({
  bool canAccept = true,
  bool canReject = true,
}) {
  return RefereeMatchRequestResponse(
    id: 55,
    assignmentId: 550,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    matchNumber: 'SP-10245',
    matchDate: '2026-12-14',
    startTime: '20:00:00',
    venueName: 'KPHB Indoor Stadium',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Scheduled',
    teamA: const RefereeMatchTeam(id: 7, name: 'Rahul Kumar'),
    teamB: const RefereeMatchTeam(id: 8, name: 'Royal Strikers'),
    raw: {
      'sport_name': 'Cricket',
      'booked_by': 'Rahul Kumar',
      'booked_by_type': 'user',
      'fee': 1500,
      'distance_km': 8.4,
      'duration_hours': 2,
      'can_accept': canAccept,
      'can_reject': canReject,
    },
  );
}

RefereeDashboardResponse _dashboard() {
  return const RefereeDashboardResponse(
    profile: RefereeDashboardProfile(id: 1, name: 'Moiz Ali'),
    availability: RefereeAvailabilityStatusResponse(
      isAvailable: true,
      acceptingMatches: true,
    ),
    statistics: RefereeStatistics(
      liveMatches: 1,
      upcomingMatches: 4,
      completedMatches: 6,
      pendingRequests: 1,
    ),
    wallet: RefereeWalletSummary(
      balance: 3650,
      totalEarned: 5150,
      pendingEarnings: 0,
    ),
    raw: {
      'profile': {'name': 'Moiz Ali'},
      'stats': {'pending_requests': 1},
    },
  );
}

RefereeHomeDashboardPayload _payload({
  List<RefereeMatchResponse> matches = const [],
  List<RefereeMatchRequestResponse> requests = const [],
  bool withDashboard = true,
}) {
  return RefereeHomeDashboardPayload(
    matches: matches,
    requests: requests,
    dashboard: withDashboard ? _dashboard() : null,
  );
}

Widget _app(Widget screen) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: screen,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Future<RefereeHomeDashboardPayload> payloadFuture,
  Future<bool> Function(bool)? availabilityUpdater,
  VoidCallback? onBookingsTap,
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    _app(
      RefereeHomeDashboardScreen(
        payloadFuture: payloadFuture,
        availabilityUpdater: availabilityUpdater,
        onBookingsTap: onBookingsTap,
        pollInterval: Duration.zero,
        now: () => _now,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    MatchLiveScore.debugFetchOverride =
        (matchId) async => _liveScore(matchId: matchId);
  });

  tearDown(() {
    MatchLiveScore.debugFetchOverride = null;
  });

  testWidgets('Figma 01 empty assigned state is honest and complete',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(const RefereeHomeDashboardPayload()),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Good Evening'), findsOneWidget);
    expect(find.text('Referee'), findsOneWidget);
    expect(find.text('0'), findsOneWidget); // header wallet chip
    expect(find.text('Search cricket, football..'), findsOneWidget);
    expect(find.text('Referee Status'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('Not taking new matches'), findsOneWidget);
    expect(
      find.text("You won't receive new referee requests."),
      findsOneWidget,
    );
    expect(find.text('Wallet Balance'), findsOneWidget);
    expect(find.text('₹0'), findsOneWidget);
    expect(find.text('₹0 Total earned'), findsOneWidget);
    expect(find.text('₹0 Pending'), findsOneWidget);
    expect(find.text('No Assigned Matches'), findsOneWidget);
    expect(find.text('Enjoy your day!'), findsOneWidget);
    expect(
      find.text("We'll notify you when new matches are assigned."),
      findsOneWidget,
    );
    // No real ad payload: the placeholder module must not be rendered.
    expect(find.text('Ads Banner'), findsNothing);
    expect(find.byKey(const ValueKey('home_ads_banner')), findsNothing);
    expect(find.text('Needs Attention'), findsNothing);
    expect(find.text('Incoming Requests'), findsNothing);
    expect(find.text('Live Now'), findsNothing);
  });

  testWidgets('Figma 02 active live state renders live card and request',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(
          matches: [_liveMatch()],
          requests: [_request()],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Moiz Ali'), findsOneWidget);
    expect(find.text('3,650'), findsOneWidget);
    expect(find.text('₹3,650'), findsOneWidget);
    expect(find.text('₹5,150 Total earned'), findsOneWidget);
    expect(find.text('₹0 Pending'), findsOneWidget);
    expect(find.text('On'), findsOneWidget);
    expect(find.text('Ready for your next match'), findsOneWidget);
    expect(find.text('Needs Attention'), findsOneWidget);
    expect(find.text('Booking History'), findsOneWidget);
    expect(find.text('Live Now'), findsWidgets);
    expect(find.text("Today's Match"), findsOneWidget);
    expect(find.text("Today's Booking"), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Earnings'), findsOneWidget);
    expect(find.text('₹5,150'), findsOneWidget);
    expect(find.text('Quarter Final'), findsOneWidget);
    expect(
      find.text('Hyderabad Corporate Cricket Tournament'),
      findsWidgets,
    );
    expect(find.text('Thunder Titans'), findsOneWidget);
    expect(find.text('34/1'), findsOneWidget);
    expect(find.text('Royal Strikers'), findsOneWidget);
    expect(find.text('31/2'), findsOneWidget);
    expect(find.text('5.5 Over'), findsOneWidget);
    expect(find.text('Current Batter'), findsOneWidget);
    expect(find.text('Rahul'), findsOneWidget);
    expect(find.text('Current Bowler'), findsOneWidget);
    expect(find.text('Amit'), findsOneWidget);
    expect(find.text('Need 4 Runs in 1 Ball Left'), findsOneWidget);
    expect(find.text('Open Live Match'), findsOneWidget);
    expect(find.text('Incoming Requests'), findsOneWidget);
    expect(find.text('Rahul Kumar'), findsOneWidget);
    expect(find.text('₹1500'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
    expect(find.text('Ads Banner'), findsNothing);
  });

  testWidgets('home request card honours can_accept / can_reject flags',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(
          matches: [_upcomingMatch()],
          requests: [_request(canAccept: false, canReject: true)],
        ),
      ),
    );
    expect(find.byKey(const ValueKey('home_request_accept')), findsNothing);
    expect(find.text('Accept'), findsNothing);
    expect(find.byKey(const ValueKey('home_request_decline')), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(
          matches: [_upcomingMatch()],
          requests: [_request(canAccept: true, canReject: false)],
        ),
      ),
    );
    expect(find.byKey(const ValueKey('home_request_accept')), findsOneWidget);
    expect(find.byKey(const ValueKey('home_request_decline')), findsNothing);
    expect(find.text('Decline'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Figma 03 upcoming match state renders upcoming card',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(
          matches: [_upcomingMatch()],
          requests: [_request()],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text("Today's Match"), findsOneWidget);
    expect(find.text('Upcoming'), findsWidgets);
    expect(find.text('By Partner'), findsOneWidget);
    expect(find.text('Today, 08:30 PM'), findsOneWidget);
    expect(find.text('SP-10245'), findsWidgets);
    expect(find.text('ABC Sports Arena, Madhapur, Hyderabad'), findsOneWidget);
    expect(find.text('8.4 km'), findsWidgets);
    expect(
      find.textContaining('01:30:00', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('At 8:30 PM – 10:30 PM'), findsOneWidget);
    expect(find.text('START MATCH'), findsOneWidget);
    expect(find.text('Ads Banner'), findsNothing);
  });

  testWidgets('Figma 04 booking state renders booking card', (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(
          matches: [_bookingMatch()],
          requests: [_request()],
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text("Today's Booking"), findsOneWidget);
    expect(find.text('By User'), findsWidgets);
    expect(find.text('19:20'), findsOneWidget);
    expect(find.text('Rahul Kumar'), findsWidgets);
    expect(find.textContaining('Mon, 14 Dec'), findsWidgets);
    expect(find.textContaining('7:20 PM – 9:20 PM'), findsOneWidget);
    expect(find.text('START SESSION'), findsOneWidget);
    expect(find.text('Ads Banner'), findsNothing);
  });

  testWidgets('loading state renders a layout-shaped skeleton', (tester) async {
    final completer = Completer<RefereeHomeDashboardPayload>();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _app(
        RefereeHomeDashboardScreen(
          payloadFuture: completer.future,
          pollInterval: Duration.zero,
          now: () => _now,
        ),
      ),
    );
    await tester.pump();

    expect(
      find.byKey(const ValueKey('home_dashboard_skeleton')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    completer.complete(const RefereeHomeDashboardPayload());
    await tester.pumpAndSettle();
    expect(find.text('No Assigned Matches'), findsOneWidget);
  });

  testWidgets('error state is scoped with Retry that reloads', (tester) async {
    final completer = Completer<RefereeHomeDashboardPayload>();
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _app(
        RefereeHomeDashboardScreen(
          payloadFuture: completer.future,
          pollInterval: Duration.zero,
          now: () => _now,
        ),
      ),
    );
    await tester.pump();
    completer.completeError(Exception('offline'));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load home'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Referee Status'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('home_retry_button')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Unable to load home'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('status toggle failure rolls back and shows a snackbar',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(matches: [_upcomingMatch()], requests: [_request()]),
      ),
      availabilityUpdater: (value) async => throw Exception('network down'),
    );

    expect(find.text('On'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home_status_toggle')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('On'), findsOneWidget);
    expect(find.textContaining('Unable to update status'), findsOneWidget);

    // Let the snackbar timer expire so no pending timer remains.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('quick actions meet 44px touch targets', (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(matches: [_upcomingMatch()], requests: [_request()]),
      ),
    );

    final needs = tester.getSize(
      find.byKey(const ValueKey('home_needs_attention')),
    );
    final history = tester.getSize(
      find.byKey(const ValueKey('home_booking_history')),
    );
    expect(needs.height, greaterThanOrEqualTo(44));
    expect(history.height, greaterThanOrEqualTo(44));
    expect(tester.takeException(), isNull);
  });

  testWidgets('search opens Bookings and mic explains its state',
      (tester) async {
    var opened = 0;
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(matches: [_upcomingMatch()], requests: [_request()]),
      ),
      onBookingsTap: () => opened++,
    );

    await tester.tap(find.byKey(const ValueKey('home_search_bar')));
    await tester.pump();
    expect(opened, 1);

    await tester.tap(find.byKey(const ValueKey('home_search_mic')));
    await tester.pump();
    expect(find.text('Voice search is not available yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('match tabs switch groups and all matches are reachable',
      (tester) async {
    final secondUpcoming = RefereeMatchResponse(
      id: 103,
      tournamentName: 'Second Upcoming Cup',
      roundName: 'Semi Final',
      scheduledAt: _now.add(const Duration(hours: 3)).toIso8601String(),
      venueName: 'Second Ground',
      status: 1,
      statusLabel: 'Scheduled',
      canOfficiate: true,
      teamA: const RefereeMatchTeam(id: 5, name: 'Team A'),
      teamB: const RefereeMatchTeam(id: 6, name: 'Team B'),
      matchNumber: 'SP-103',
      raw: const {
        'sport_name': 'Cricket',
        'booked_by_type': 'partner',
        'distance_km': 4.2,
        'duration_hours': 2,
      },
    );
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(
          matches: [
            _liveMatch(),
            _upcomingMatch(),
            secondUpcoming,
            _bookingMatch(),
          ],
          requests: [_request()],
        ),
      ),
    );

    expect(find.text('Open Live Match'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('home_match_tab_today')),
    );
    await tester.pumpAndSettle();
    expect(find.text('START MATCH'), findsWidgets);
    expect(
      find.byKey(const ValueKey('home_match_carousel')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('home_match_tab_booking')),
    );
    await tester.pumpAndSettle();
    expect(find.text('START SESSION'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'missing request fields are omitted and missing dashboard is unavailable',
      (tester) async {
    final minimal = RefereeMatchRequestResponse(
      id: 9,
      assignmentId: 90,
      statusLabel: 'Scheduled',
      raw: const {},
    );
    await _pump(
      tester,
      payloadFuture: Future.value(
        RefereeHomeDashboardPayload(
          matches: const [],
          requests: [minimal],
          dashboardFailed: true,
        ),
      ),
    );

    expect(find.text('Cricket'), findsNothing);
    expect(find.textContaining('SP-'), findsNothing);
    expect(find.text('—'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders without overflow at 390x844 (live state)',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(matches: [_liveMatch()], requests: [_request()]),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Open Live Match'), findsOneWidget);
  });

  testWidgets('renders without overflow at 360x800 (booking state)',
      (tester) async {
    await _pump(
      tester,
      payloadFuture: Future.value(
        _payload(matches: [_bookingMatch()], requests: [_request()]),
      ),
      size: const Size(360, 800),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('START SESSION'), findsOneWidget);
  });

  group('goldens', () {
    testWidgets('01 home empty 390x844', (tester) async {
      await _pump(
        tester,
        payloadFuture: Future.value(const RefereeHomeDashboardPayload()),
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/01_home_empty_390.png'),
      );
    });

    testWidgets('02 home live 390x844', (tester) async {
      await _pump(
        tester,
        payloadFuture: Future.value(
          _payload(matches: [_liveMatch()], requests: [_request()]),
        ),
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/02_home_live_390.png'),
      );
    });

    testWidgets('03 home upcoming 390x844', (tester) async {
      await _pump(
        tester,
        payloadFuture: Future.value(
          _payload(matches: [_upcomingMatch()], requests: [_request()]),
        ),
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/03_home_upcoming_390.png'),
      );
    });

    testWidgets('04 home booking 390x844', (tester) async {
      await _pump(
        tester,
        payloadFuture: Future.value(
          _payload(matches: [_bookingMatch()], requests: [_request()]),
        ),
      );
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/04_home_booking_390.png'),
      );
    });
  });
}
