import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_app/features/partner_api/application/partner_api_bloc.dart';
import 'package:partner_app/features/tournaments/application/tournament_bloc.dart';
import 'package:partner_app/features/tournaments/presentation/screens/partner_main_screen.dart';
import 'package:partner_app/features/tournaments/presentation/widgets/home_flow/home_header.dart';
import 'package:partner_app/features/tournaments/presentation/widgets/home_flow/live_tournament_section.dart';
import 'package:partner_app/features/tournaments/presentation/widgets/home_flow/quick_actions.dart';
import 'package:partner_app/features/tournaments/presentation/widgets/home_flow/stats_tiles.dart';
import 'package:partner_app/features/tournaments/presentation/widgets/home_flow/todays_matches_section.dart';
import 'package:partner_app/features/tournaments/presentation/widgets/home_flow/wallet_card.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

/// Partner home rebuild against `redesign/partner_home_new` (01_Home).
/// Fixtures feed the real bloc state shapes; sample Figma values appear
/// only as test fixture data, never as app fallbacks. Finders are scoped
/// to home widgets because the shell's IndexedStack builds every tab.
///
/// Run goldens with:
/// `flutter test --update-goldens test/figma/partner_home_new_test.dart`
void main() {
  setUp(() => PartnerMainScreen.activeTabIndex = 0);

  // Golden runs first: earlier pumps in this process (other view sizes,
  // taps) slightly shift software-rasterized alpha/text rendering and make
  // the comparison flaky when this test executes last.
  testWidgets('golden ph01 home 390', (tester) async {
    // NOTE: the greeting line is time-of-day aware, so regenerate this
    // golden when the run crosses morning/afternoon/evening boundaries.
    await _pumpHome(tester, state: _loadedState(), golden: true);
    await expectLater(
      find.byKey(const ValueKey('partner-home-golden')),
      matchesGoldenFile('partner_home_goldens/ph01_home_390.png'),
    );
  });

  testWidgets(
      'home renders header, wallet, quick actions, stats, live + today '
      'matches from bloc state', (tester) async {
    await _pumpHome(tester, state: _loadedState());

    final header = find.byType(PartnerHomeHeader);
    expect(find.descendant(of: header, matching: find.text('Shrvn Test')),
        findsOneWidget);
    expect(find.descendant(of: header, matching: find.textContaining('Good ')),
        findsOneWidget);

    // Wallet from dashboard fixture: wallet_balance + revenue earnings.
    final wallet = find.byType(PartnerHomeWalletCard);
    expect(find.descendant(of: wallet, matching: find.text('Wallet balance')),
        findsOneWidget);
    expect(find.descendant(of: wallet, matching: find.text('₹1,20,400')),
        findsOneWidget);
    expect(
        find.descendant(
            of: wallet, matching: find.text('₹84,650 Total earnings')),
        findsOneWidget);

    // Quick actions. Earnings/Withdraw/Admin/Ads are intentionally absent:
    // no routed wallet destination and no admin-run/ad data in state.
    final quick = find.byType(PartnerHomeQuickActions);
    expect(find.descendant(of: quick, matching: find.text('Create')),
        findsOneWidget);
    expect(find.descendant(of: quick, matching: find.text('Book Referee')),
        findsOneWidget);
    expect(find.descendant(of: quick, matching: find.text('Assign')),
        findsOneWidget);
    expect(find.text('Withdraw'), findsNothing);
    expect(find.text('Admin Run Mega'), findsNothing);
    expect(find.text('Ads Banner'), findsNothing);

    // Stats tiles (fixture: 1 live, 1 upcoming, 2 completed, 1 in review).
    expect(find.byType(PartnerHomeStatsTiles), findsOneWidget);
    expect(find.bySemanticsLabel('1 live tournaments'), findsOneWidget);
    expect(find.bySemanticsLabel('1 upcoming tournaments'), findsOneWidget);
    expect(find.bySemanticsLabel('2 completed tournaments'), findsOneWidget);
    expect(find.bySemanticsLabel('1 tournaments in review'), findsOneWidget);

    // Live tournament card.
    final live = find.byType(PartnerHomeLiveSection);
    expect(find.descendant(of: live, matching: find.text('Live Tournament')),
        findsOneWidget);
    expect(
        find.descendant(of: live, matching: find.text('Hyderabad Super Cup')),
        findsOneWidget);
    expect(find.descendant(of: live, matching: find.text('Quarter Final')),
        findsOneWidget);
    expect(find.descendant(of: live, matching: find.text('Live Now')),
        findsOneWidget);
    expect(find.descendant(of: live, matching: find.text('Open Tournament')),
        findsOneWidget);
    expect(find.descendant(of: live, matching: find.text('Monitor')),
        findsOneWidget);

    // Today's matches carousel (1 upcoming tournament in fixture).
    final matches = find.byType(PartnerHomeTodaysMatches);
    expect(
        find.descendant(
            of: matches, matching: find.text("Today's Matches (1)")),
        findsOneWidget);
    expect(find.descendant(of: matches, matching: find.text('View All')),
        findsOneWidget);
    expect(
        find.descendant(of: matches, matching: find.text('Mumbai Super Cup')),
        findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Book Referee quick action navigates to booking overview',
      (tester) async {
    await _pumpHomeWithRouter(tester, state: _loadedState());
    final book = find.descendant(
      of: find.byType(PartnerHomeQuickActions),
      matching: find.text('Book Referee'),
    );
    await tester.tap(book);
    await tester.pumpAndSettle();
    expect(find.text('BOOKING_OVERVIEW_STUB'), findsOneWidget);
  });

  testWidgets('Assign quick action pushes referee management (no route)',
      (tester) async {
    // isLoading:true suppresses the pushed screen's remote load in tests.
    await _pumpHome(tester, state: _loadedState(), isLoading: true);
    final assign = find.descendant(
      of: find.byType(PartnerHomeQuickActions),
      matching: find.text('Assign'),
    );
    await tester.ensureVisible(assign);
    await tester.tap(assign);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('By Match'), findsWidgets);
  });

  testWidgets('shell has the 5 Figma tabs and switching updates index',
      (tester) async {
    await _pumpHome(tester, state: _loadedState());
    final nav = find.byType(SportoBottomNav);
    Finder navText(String label) =>
        find.descendant(of: nav, matching: find.text(label));
    for (final label in [
      'Home',
      'Tournaments',
      'Schedules',
      'Referees',
      'Profile',
    ]) {
      expect(navText(label), findsOneWidget, reason: label);
    }

    await tester.tap(navText('Schedules'));
    await tester.pump();
    expect(PartnerMainScreen.activeTabIndex, 2);

    await tester.tap(navText('Profile'));
    await tester.pump();
    expect(PartnerMainScreen.activeTabIndex, 4);
  });

  testWidgets('loading hook shows shimmers and no amounts', (tester) async {
    await _pumpHome(tester,
        state: const PartnerApiInitialState(), isLoading: true);
    final shimmers =
        tester.widgetList<SportoShimmer>(find.byType(SportoShimmer));
    expect(shimmers.length, greaterThanOrEqualTo(10));
    expect(find.byType(PartnerHomeWalletCard), findsOneWidget);
    expect(find.text('Wallet balance'), findsNothing);
  });

  testWidgets('empty loaded state shows honest empty sections', (tester) async {
    await _pumpHome(tester, state: _loadedState(tournaments: const []));
    final live = find.byType(PartnerHomeLiveSection);
    expect(
        find.descendant(
            of: live, matching: find.text('No live tournaments currently')),
        findsOneWidget);
    final matches = find.byType(PartnerHomeTodaysMatches);
    expect(
        find.descendant(
            of: matches, matching: find.text('No scheduled matches today')),
        findsOneWidget);
    // Stats fall back to real zeroes from the empty list.
    expect(find.bySemanticsLabel('0 live tournaments'), findsOneWidget);
  });

  testWidgets('loaded state without dashboard amounts omits wallet card',
      (tester) async {
    await _pumpHome(
      tester,
      state: _loadedState(tournaments: const [], noDashboard: true),
    );
    expect(find.byType(PartnerHomeWalletCard), findsNothing);
    expect(find.text('Wallet balance'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at 390x844 or 360x800', (tester) async {
    for (final size in [const Size(390, 844), const Size(360, 800)]) {
      await _pumpHome(tester, state: _loadedState(), size: size);
      expect(tester.takeException(), isNull, reason: 'overflow at $size');
    }
  });
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required PartnerApiState state,
  bool? isLoading,
  Size size = const Size(390, 844),
  bool golden = false,
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  final child = PartnerMainScreen(
    isLoading: isLoading,
    // Fixed clock so the time-aware greeting never flakes the golden.
    clock: () => DateTime(2026, 11, 16, 9, 30),
  );
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<PartnerApiBloc>(
          create: (_) => _FakePartnerApiBloc(state),
        ),
        BlocProvider<TournamentBloc>(create: (_) => _FakeTournamentBloc()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        home: golden
            ? Container(
                key: const ValueKey('partner-home-golden'),
                color: const Color(0xFF090C10),
                child: MediaQuery(
                  data: const MediaQueryData(
                    size: Size(390, 844),
                    padding: EdgeInsets.only(top: 40),
                  ),
                  child: child,
                ),
              )
            : child,
      ),
    ),
  );
  await tester.pump();
  if (golden) {
    await tester.runAsync(() async {
      for (final asset in [
        SportoAssets.home,
        SportoAssets.tournaments,
        SportoAssets.matches,
        SportoAssets.profile,
      ]) {
        await precacheImage(
          AssetImage(asset, package: SportoAssets.package),
          tester.element(find.byType(MaterialApp)),
        );
      }
    });
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pumpHomeWithRouter(
  WidgetTester tester, {
  required PartnerApiState state,
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, __) => const PartnerMainScreen()),
      GoRoute(
        path: '/book-referee/overview',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('BOOKING_OVERVIEW_STUB'))),
      ),
      GoRoute(
        path: '/tournaments/:id',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('DETAIL_STUB'))),
      ),
      GoRoute(
        path: '/tournaments/live',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('LIVE_STUB'))),
      ),
      GoRoute(
        path: '/create-tournament',
        builder: (_, __) =>
            const Scaffold(body: Center(child: Text('CREATE_STUB'))),
      ),
    ],
  );

  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<PartnerApiBloc>(
          create: (_) => _FakePartnerApiBloc(state),
        ),
        BlocProvider<TournamentBloc>(create: (_) => _FakeTournamentBloc()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
}

class _FakePartnerApiBloc extends Bloc<PartnerApiEvent, PartnerApiState>
    implements PartnerApiBloc {
  _FakePartnerApiBloc(
      [PartnerApiState initialState = const PartnerApiInitialState()])
      : super(initialState) {
    on<PartnerApiEvent>((event, emit) {});
  }
}

class _FakeTournamentBloc extends Bloc<TournamentEvent, TournamentState>
    implements TournamentBloc {
  _FakeTournamentBloc([TournamentState? initialState])
      : super(initialState ?? TournamentInitialState()) {
    on<TournamentEvent>((event, emit) {});
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PartnerApiLoadedState _loadedState({
  List<PartnerTournamentResponse>? tournaments,
  bool noDashboard = false,
}) {
  final personal = PartnerPersonalInformation(
    firstName: 'Shrvn',
    lastName: 'Test',
    mobileNumber: '9999999999',
  );
  return PartnerApiLoadedState(
    profile: PartnerProfileResponseData(
      personalInformation: personal,
      address: const PartnerAddress(),
      professionalInformation: const PartnerProfessionalInformation(),
      application: const PartnerApplicationSummary(
        id: 1,
        applicationStatus: 4,
        status: 4,
      ),
    ),
    availableSports: const [],
    selectedSports: const [],
    documents: const [],
    application: PartnerApplicationStateResponse(
      applicationStatus: 4,
      canSubmit: true,
      personalInformation: personal,
      address: const PartnerAddress(),
      professionalInformation: const PartnerProfessionalInformation(),
      sports: const [],
      documents: const [],
      timeline: const [],
    ),
    tournamentTypes: const [],
    tournamentSports: const [],
    cricketFormats: const [],
    cricketFormConfig: const [],
    prizeCategories: const [],
    configSportId: 1,
    configSportFormatId: 1,
    tournaments: tournaments ??
        [
          _tournament(
            id: 1,
            name: 'Hyderabad Super Cup',
            status: 6,
            approvalStatus: 4,
            roundName: 'Quarter Final',
            start: '2026-01-05T10:00:00',
          ),
          _tournament(
            id: 2,
            name: 'Mumbai Super Cup',
            status: 3,
            approvalStatus: 2,
            start: '2026-01-06T10:00:00',
          ),
          _tournament(
            id: 3,
            name: 'Completed Alpha Cup',
            status: 7,
            approvalStatus: 4,
            start: '2026-01-02T10:00:00',
          ),
          _tournament(
            id: 4,
            name: 'Completed Beta Cup',
            status: 7,
            approvalStatus: 4,
            start: '2026-01-03T10:00:00',
          ),
        ],
    dashboard: noDashboard
        ? null
        : PartnerDashboard.fromJson({
            'summary': {
              'wallet_balance': 120400,
              'revenue': {'amount': '84650', 'currency': 'INR'},
            },
          }),
  );
}

PartnerTournamentResponse _tournament({
  required int id,
  required String name,
  required int status,
  required int approvalStatus,
  String? roundName,
  required String start,
}) {
  return PartnerTournamentResponse(
    id: id,
    sportId: 1,
    sportFormatId: 1,
    tournamentTypeId: 1,
    name: name,
    code: 'TA-2026-000$id',
    status: status,
    approvalStatus: approvalStatus,
    registeredTeams: 42,
    maximumTeams: 64,
    registrationFee: '400',
    totalPrizeMoney: '25000',
    currency: 'INR',
    tournamentStartAt: start,
    tournamentEndAt: '2026-01-07T18:00:00',
    createdAt: '2026-01-01T10:20:00',
    sport: const SportMasterResponse(
      id: 1,
      name: 'Cricket',
      code: 'CRIC',
      slug: 'cricket',
      description: 'Cricket',
      displayOrder: 1,
    ),
    tournamentVenues: [
      PartnerTournamentVenueResponse(
        id: id,
        venueName: 'HITEC Box Cricket Arena',
        location: 'Hyderabad',
        date: start,
        startTime: start,
        roundName: roundName,
      ),
    ],
  );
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
