import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/features/partner_api/application/partner_api_bloc.dart';
import 'package:partner_app/features/tournaments/application/tournament_bloc.dart';
import 'package:partner_app/features/tournaments/presentation/screens/partner_main_screen.dart';
import 'package:partner_app/features/tournaments/presentation/screens/referee_management_screen.dart'
    show RefereeScheduleMatch;
import 'package:partner_app/features/tournaments/presentation/screens/referee_tab/referee_assigned_success_screen.dart';
import 'package:partner_app/features/tournaments/presentation/screens/referee_tab/referee_tab_assign_screen.dart';
import 'package:partner_app/features/tournaments/presentation/screens/referee_tab/referee_tab_data.dart';
import 'package:partner_app/features/tournaments/presentation/screens/referee_tab/referee_tab_screen.dart';
import 'package:partner_app/features/tournaments/presentation/screens/referee_tab/referee_tab_widgets.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

/// Standalone Referees tab rebuild against `redesign/refree_standalone_tab`
/// (screens 01 Referees, 02 Assign Referee, 03 success; 04 is a text-only
/// title graphic and is intentionally skipped).
///
/// Fixtures feed the real widget/API shapes; sample Figma values appear only
/// as test fixture data, never as app fallbacks.
///
/// Run goldens with:
/// `flutter test --update-goldens test/figma/partner_referee_tab_test.dart`
void main() {
  group('Referees tab', () {
    test('formatMatchTimeLabel humanizes today, tomorrow and other days', () {
      final now = DateTime(2026, 12, 20, 12);
      expect(
        formatMatchTimeLabel(date: '2026-12-20', time: '20:00', now: now),
        'Today, 08:00 PM',
      );
      expect(
        formatMatchTimeLabel(date: '2026-12-21', time: '09:30', now: now),
        'Tomorrow, 09:30 AM',
      );
      expect(
        formatMatchTimeLabel(date: '2026-12-25', time: '17:05', now: now),
        '25 Dec, 05:05 PM',
      );
      // No time -> day only; unparseable input passes through untouched.
      expect(formatMatchTimeLabel(date: '2026-12-25', now: now), '25 Dec');
      expect(
        formatMatchTimeLabel(date: 'not-a-date', time: 'evening', now: now),
        'not-a-date, evening',
      );
      expect(formatMatchTimeLabel(now: now), isNull);
    });

    testWidgets('golden prt01 referees tab 390', (tester) async {
      await _pumpGolden(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: _bookings(),
          // More than the collapsed limit so "View all" is part of the state.
          initialMatches: _matches(count: 5),
          clock: _clock,
        ),
        const ValueKey('prt01-tab-golden'),
      );
      // "View all" must actually be on screen in the golden state.
      expect(find.text('View all'), findsOneWidget);
      expect(tester.getRect(find.text('View all')).bottom, lessThan(844));
      await expectLater(
        find.byKey(const ValueKey('prt01-tab-golden')),
        matchesGoldenFile('partner_referee_tab_goldens/prt01-referees.png'),
      );
    });

    testWidgets('ready to assign lists only confirmed bookings without match',
        (tester) async {
      await _pumpScreen(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: _bookings(),
          initialMatches: _matches(),
        ),
      );

      expect(find.text('Ready to Assign (2)'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(find.text('Vijay Mohan'), findsOneWidget);
      // Already attached to a match -> not ready.
      expect(find.text('Assigned Referee'), findsNothing);
      // Cancelled -> not ready.
      expect(find.text('Cancelled Referee'), findsNothing);
      // Status pills come from the booking status.
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);
      // The venue line uses the whole row width: no early ellipsis.
      final venue = find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Kompally Turf Arena'),
      );
      expect(venue, findsOneWidget);
      expect(
        tester.renderObject<RenderParagraph>(venue).didExceedMaxLines,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('search filters matches and bookings locally', (tester) async {
      await _pumpScreen(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: _bookings(),
          initialMatches: _matches(),
        ),
      );

      await tester.tap(find.text('Search'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(TextField), 'Vijay');
      await tester.pump();

      expect(find.text('Vijay Mohan'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsNothing);
      // Matches are filtered too: no match contains "Vijay".
      expect(find.byType(RefereeMatchCard), findsNothing);
      expect(find.text('Ready to Assign (1)'), findsOneWidget);
    });

    testWidgets('By Date sorts matches and bookings by schedule',
        (tester) async {
      await _pumpScreen(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: _bookings(),
          initialMatches: _matches(),
        ),
      );

      final before = tester
          .widgetList<RefereeMatchCard>(find.byType(RefereeMatchCard))
          .map((card) => card.match.id)
          .toList();
      expect(before.first, '11'); // 20 Dec

      await tester.tap(find.text('By Date'));
      await tester.pump();

      final after = tester
          .widgetList<RefereeMatchCard>(find.byType(RefereeMatchCard))
          .map((card) => card.match.id)
          .toList();
      expect(after.first, '12'); // 19 Dec comes first once sorted
    });

    testWidgets('View all expands the needs-referee list', (tester) async {
      await _pumpScreen(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: const [],
          initialMatches: _matches(count: 5),
        ),
      );

      expect(find.byType(RefereeMatchCard), findsNWidgets(3));
      expect(find.text('View all'), findsOneWidget);

      await tester.tap(find.text('View all'));
      await tester.pump();

      expect(find.byType(RefereeMatchCard), findsNWidgets(5));
      expect(find.text('Show less'), findsOneWidget);
    });

    testWidgets('book-referee segment hides the needs-referee section',
        (tester) async {
      await _pumpScreen(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: _bookings(),
          initialMatches: _matches(),
        ),
      );

      expect(find.text('Needs Referee'), findsOneWidget);
      await tester.tap(find.text('Book Referee'));
      await tester.pump();
      expect(find.text('Needs Referee'), findsNothing);
      // Ready to Assign is shared by both segments.
      expect(find.text('Ready to Assign (2)'), findsOneWidget);
    });

    testWidgets('no overflow at 320x640 or 360x740', (tester) async {
      for (final size in [const Size(320, 640), const Size(360, 740)]) {
        await _pumpScreen(
          tester,
          RefereeTabScreen(
            loadRemote: false,
            initialBookings: _bookings(),
            initialMatches: _matches(),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: 'overflow at $size');
      }
    });

    testWidgets('matches the Figma geometry at 390', (tester) async {
      await _pumpScreen(
        tester,
        RefereeTabScreen(
          loadRemote: false,
          initialBookings: _bookings(),
          initialMatches: _matches(),
        ),
      );

      // 20px gutter, as in the 390 canvas.
      expect(tester.getTopLeft(find.byType(ReadyToAssignSection)).dx, 20);
      // Search pill 93x32 (Figma `Shape`).
      final searchPill = find
          .ancestor(
              of: find.text('Search'),
              matching: find.byType(SportoGlassSurface))
          .first;
      expect(tester.getSize(searchPill), const Size(93, 32));
      // Segmented control 46 high (Figma `Shape`).
      expect(tester.getSize(find.byType(RefereeSegmented)).height, 46);
      // Booking row 70 high, match card 107 high.
      expect(tester.getSize(find.byType(ReadyBookingCard).first).height, 70);
      expect(
        tester.getSize(find.byType(RefereeMatchCard).first).height,
        closeTo(107, 4),
      );
    });

    testWidgets('empty data shows designed empty states', (tester) async {
      await _pumpScreen(
        tester,
        const RefereeTabScreen(
          loadRemote: false,
          initialBookings: [],
          initialMatches: [],
        ),
      );

      expect(find.text('Ready to Assign (0)'), findsOneWidget);
      expect(
        find.text('No referee bookings waiting for a match.'),
        findsOneWidget,
      );
      expect(
        find.text('Every match has a referee assigned.'),
        findsOneWidget,
      );
    });
  });

  group('Assign Referee', () {
    testWidgets('golden prt02 assign referee 390', (tester) async {
      await _pumpGolden(
        tester,
        RefereeTabAssignScreen(
          match: _matches().first,
          booking: ReadyToAssignBooking(_bookings().first),
          loadRemote: false,
          initialReferees: _eligibleReferees(),
          clock: _clock,
        ),
        const ValueKey('prt02-assign-golden'),
      );
      await expectLater(
        find.byKey(const ValueKey('prt02-assign-golden')),
        matchesGoldenFile('partner_referee_tab_goldens/prt02-assign.png'),
      );
    });

    testWidgets('Select calls the assign API then opens the success screen',
        (tester) async {
      final remote = _FakeRemote();
      await _pumpScreen(
        tester,
        RefereeTabAssignScreen(
          match: _matches().first,
          booking: ReadyToAssignBooking(_bookings().first),
          remoteDataSource: remote,
          loadRemote: false,
          initialReferees: _eligibleReferees(),
        ),
      );

      await tester.tap(find.text('Select').first);
      await tester.pumpAndSettle();

      expect(remote.assignCalls, 1);
      expect(remote.lastTournamentId, 1);
      expect(remote.lastMatchId, 11);
      expect(remote.lastRefereeId, 1);
      // Success screen built from real state.
      expect(find.byType(RefereeAssignedSuccessScreen), findsOneWidget);
      expect(find.text('REFEREE ASSIGNED SUCCESSFULLY!'), findsOneWidget);
      expect(
        find.text('Suresh Reddy is now assigned to this match.'),
        findsOneWidget,
      );
      expect(find.text('REF-71858723'), findsOneWidget);
      expect(find.text('Booking Confirmed'), findsOneWidget);
    });

    testWidgets('API error shows the real message and stays', (tester) async {
      final remote = _FakeRemote(
        assignError: const SportoApiException(
          'Referee already assigned to this match.',
          statusCode: 409,
        ),
      );
      await _pumpScreen(
        tester,
        RefereeTabAssignScreen(
          match: _matches().first,
          remoteDataSource: remote,
          loadRemote: false,
          initialReferees: _eligibleReferees(),
        ),
      );

      await tester.tap(find.text('Select').first);
      await tester.pump();

      expect(
        find.text('Referee already assigned to this match.'),
        findsOneWidget,
      );
      expect(find.byType(RefereeAssignedSuccessScreen), findsNothing);
      expect(find.text('Eligible Referees'), findsOneWidget);
    });
  });

  group('Shell', () {
    setUp(() => PartnerMainScreen.activeTabIndex = 0);

    testWidgets('Referees is the 5th tab (index 3) and opens the new tab',
        (tester) async {
      await _configureView(tester);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<PartnerApiBloc>(
              create: (_) => _FakePartnerApiBloc(),
            ),
            BlocProvider<TournamentBloc>(
              create: (_) => _FakeTournamentBloc(),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: SportoTheme.darkTheme,
            // isLoading suppresses the tab's remote load (offline test).
            home: const PartnerMainScreen(isLoading: true),
          ),
        ),
      );
      await tester.pump();

      final nav = find.byType(SportoBottomNav);
      expect(
        find.descendant(of: nav, matching: find.text('Referees')),
        findsOneWidget,
      );
      // Not built until visited (it would fetch while hidden otherwise).
      expect(find.byType(RefereeTabScreen), findsNothing);

      await tester
          .tap(find.descendant(of: nav, matching: find.text('Referees')));
      await tester.pump();

      expect(PartnerMainScreen.activeTabIndex, 3);
      expect(find.byType(RefereeTabScreen), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(RefereeTabScreen),
          matching: find.text('Book A Referee'),
        ),
        findsOneWidget,
      );
    });
  });

  group('Success screen', () {
    testWidgets('golden prt03 referee assigned 390', (tester) async {
      await _pumpGolden(
        tester,
        RefereeAssignedSuccessScreen(result: _result()),
        const ValueKey('prt03-success-golden'),
      );
      await expectLater(
        find.byKey(const ValueKey('prt03-success-golden')),
        matchesGoldenFile('partner_referee_tab_goldens/prt03-success.png'),
      );
    });

    testWidgets('omits segments the API did not provide', (tester) async {
      await _pumpScreen(
        tester,
        const RefereeAssignedSuccessScreen(
          result: RefereeAssignmentResult(
            match: RefereeScheduleMatch(
              id: 'm9',
              tournamentName: 'Gachibowli Cup',
              tournamentCode: 'SPT-9',
              round: 'League',
              date: '',
              ground: 'Ground 9',
              teamA: 'Alpha',
              teamB: 'Beta',
            ),
            refereeName: 'Ravi Kumar',
          ),
        ),
      );

      expect(find.text('Ravi Kumar is now assigned to this match.'),
          findsOneWidget);
      // No booking number -> no booking ref and no "Booking Confirmed" pill.
      expect(find.text('Booking Confirmed'), findsNothing);
      expect(find.text('Referee Assigned'), findsOneWidget);
      // No rating/experience/level/matches/distance segments.
      expect(find.text('4.8'), findsNothing);
      expect(find.textContaining('km'), findsNothing);
      expect(find.textContaining('yrs'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}

// ---------------------------------------------------------------------------
// Fixtures
// ---------------------------------------------------------------------------

const _tournament = PartnerTournamentResponse(
  id: 1,
  name: 'SPOTO Corporate Cricket Cup',
  sportId: 1,
  sportFormatId: 1,
  tournamentTypeId: 1,
  status: 1,
);

/// Fixed clock so Today/Tomorrow labels never flake the goldens.
DateTime _clock() => DateTime(2026, 12, 20, 12);

PartnerTournamentMatchResponse _match({
  required int id,
  required String round,
  required String date,
  required String teamA,
  required String teamB,
}) =>
    PartnerTournamentMatchResponse(
      id: id,
      tournamentId: 1,
      roundName: round,
      matchDate: date,
      startTime: '20:00',
      venueName: 'Kompally Turf Arena',
      teamAName: teamA,
      teamBName: teamB,
      raw: const {'sport_name': 'Cricket'},
    );

List<RefereeScheduleMatch> _matches({int count = 3}) {
  final base = [
    _match(
      id: 11,
      round: 'Final Match',
      date: '2026-12-20',
      teamA: 'Thunder Titans',
      teamB: 'Royal Smashers',
    ),
    _match(
      id: 12,
      round: 'Semifinal',
      date: '2026-12-19',
      teamA: 'Deccan Chargers',
      teamB: 'Sunrisers',
    ),
    _match(
      id: 13,
      round: 'Bonus Exhibition',
      date: '2026-12-21',
      teamA: 'Warriors',
      teamB: 'Kings',
    ),
    _match(
      id: 14,
      round: 'Quarter Final',
      date: '2026-12-22',
      teamA: 'Titans B',
      teamB: 'Smashers B',
    ),
    _match(
      id: 15,
      round: 'League',
      date: '2026-12-23',
      teamA: 'Alpha',
      teamB: 'Beta',
    ),
  ];
  return base
      .take(count)
      .map((match) => RefereeScheduleMatch.fromApi(match, _tournament))
      .toList();
}

List<PartnerBooking> _bookings() => [
      PartnerBooking(
        id: 1,
        bookingNumber: 'REF-71858723',
        bookingStatus: 'CONFIRMED',
        raw: const {
          'match_id': null,
          'referee_name': 'Suresh Reddy',
          'sport_name': 'Cricket',
          'venue_name': 'Kompally Turf Arena',
          'booking_type': 'DAILY',
          'booking_date': '2026-10-13',
          'start_time': '17:00',
          'duration_minutes': 480,
          'scheduled_start_at': '2026-10-13T17:00:00+05:30',
        },
      ),
      PartnerBooking(
        id: 2,
        bookingNumber: 'REF-71910900',
        bookingStatus: 'ONGOING',
        raw: const {
          'match_id': null,
          'referee_name': 'Vijay Mohan',
          'sport_name': 'Cricket',
          'venue_name': 'HITEC Box Cricket Arena',
          'booking_type': 'HOURLY',
          'booking_date': '2026-10-14',
          'start_time': '09:00',
          'duration_minutes': 120,
          'scheduled_start_at': '2026-10-14T09:00:00+05:30',
        },
      ),
      PartnerBooking(
        id: 3,
        bookingNumber: 'REF-71000001',
        bookingStatus: 'CONFIRMED',
        raw: const {
          'match_id': 7,
          'referee_name': 'Assigned Referee',
          'sport_name': 'Cricket',
        },
      ),
      PartnerBooking(
        id: 4,
        bookingNumber: 'REF-71000002',
        bookingStatus: 'CANCELLED',
        raw: const {
          'match_id': null,
          'referee_name': 'Cancelled Referee',
          'sport_name': 'Cricket',
        },
      ),
    ];

List<PartnerEligibleRefereeResponse> _eligibleReferees() => const [
      PartnerEligibleRefereeResponse(
        id: 1,
        name: 'Suresh Reddy',
        sportName: 'Cricket',
        level: 3,
        rating: 4.8,
        matches: 34,
        available: true,
        status: 'Available Now',
      ),
      PartnerEligibleRefereeResponse(
        id: 2,
        name: 'Vijay Mohan',
        sportName: 'Cricket',
        level: 2,
        rating: 4.6,
        matches: 28,
        available: true,
        status: 'Available Now',
      ),
    ];

RefereeAssignmentResult _result() => RefereeAssignmentResult(
      match: _matches().first,
      refereeName: 'Suresh Reddy',
      refereeId: 1,
      bookingNumber: 'REF-71858723',
      sportName: 'Cricket',
      rating: 4.8,
      experienceYears: 8,
      level: 3,
      matches: 34,
      distanceKm: 2.4,
      durationLabel: 'Full Day',
    );

// ---------------------------------------------------------------------------
// Harness
// ---------------------------------------------------------------------------

class _FakeRemote extends Fake implements PartnerRemoteDataSource {
  _FakeRemote({this.assignError});

  final Object? assignError;
  int assignCalls = 0;
  Object? lastTournamentId;
  Object? lastMatchId;
  int? lastRefereeId;

  @override
  Future<PartnerMatchRefereeAssignmentResponse> assignMatchRefereeData(
    Object tournamentId,
    Object matchId,
    PartnerMatchRefereeAssignmentRequest request,
  ) async {
    assignCalls++;
    lastTournamentId = tournamentId;
    lastMatchId = matchId;
    lastRefereeId = request.refereeId;
    if (assignError != null) throw assignError!;
    return PartnerMatchRefereeAssignmentResponse(
      id: 1,
      tournamentId: 1,
      matchId: 11,
      refereeId: request.refereeId,
      refereeName: 'Suresh Reddy',
    );
  }
}

class _FakePartnerApiBloc extends Bloc<PartnerApiEvent, PartnerApiState>
    implements PartnerApiBloc {
  _FakePartnerApiBloc() : super(const PartnerApiInitialState()) {
    on<PartnerApiEvent>((event, emit) {});
  }
}

class _FakeTournamentBloc extends Bloc<TournamentEvent, TournamentState>
    implements TournamentBloc {
  _FakeTournamentBloc() : super(TournamentInitialState()) {
    on<TournamentEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _configureView(
  WidgetTester tester, {
  Size size = const Size(390, 844),
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
}) async {
  await _configureView(tester, size: size);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      home: child,
    ),
  );
  await tester.pump();
}

Future<void> _pumpGolden(
  WidgetTester tester,
  Widget child,
  Key key,
) async {
  await _configureView(tester);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      home: Container(
        key: key,
        color: const Color(0xFF090C10),
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 24),
          ),
          child: child,
        ),
      ),
    ),
  );
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage(
        SportoRefereeBookingIcons.avatarRefereePhoto,
        package: SportoAssets.package,
      ),
      tester.element(find.byType(MaterialApp)),
    );
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _loadFonts() async {
  for (final font in const {
    'MaterialIcons': ['fonts/MaterialIcons-Regular.otf'],
    'packages/ui_kit/Quicksand': [
      'packages/ui_kit/assets/fonts/Quicksand-Regular.ttf',
      'packages/ui_kit/assets/fonts/Quicksand-Medium.ttf',
      'packages/ui_kit/assets/fonts/Quicksand-SemiBold.ttf',
      'packages/ui_kit/assets/fonts/Quicksand-Bold.ttf',
    ],
  }.entries) {
    final loader = FontLoader(font.key);
    for (final asset in font.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
