import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_app/features/referee_booking/application/booking_bloc.dart';
import 'package:partner_app/features/referee_booking/application/booking_models.dart';
import 'package:partner_app/features/referee_booking/application/booking_repository.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_location_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_overview_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_schedule_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/choose_referee_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/referee_profile_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/select_sport_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/widgets/discovery/pf_skeletons.dart';
import 'package:partner_app/features/referee_booking/presentation/widgets/location/booking_location_service.dart';
import 'package:ui_kit/ui_kit.dart';

/// Discovery-flow rebuild tests (Figma 04/05/06-09/10/22/23).
///
/// Data comes from [MockBookingRepository.instant] (fixed seed data);
/// production wiring is `ApiBookingRepository` via partner_data.
DateTime _fixedClock() => DateTime(2026, 11, 16);

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget child, {
    BookingBloc? bloc,
    Size size = const Size(390, 844),
    bool precache = false,
  }) async {
    await _loadFonts();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        home: BlocProvider<BookingBloc>.value(
          value: bloc ??
              BookingBloc(MockBookingRepository.instant(seed: 1),
                  clock: _fixedClock),
          child: child,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    if (precache) {
      await tester.runAsync(() async {
        // Both avatars: the illustrated placeholder and the photo used by
        // the referee cards (avatar_referee_photo.jpg).
        for (final asset in const [
          'assets/referee_booking/images/avatar_referee.png',
          'assets/referee_booking/images/avatar_referee_photo.jpg',
        ]) {
          await precacheImage(
            AssetImage(asset, package: 'ui_kit'),
            tester.element(find.byType(MaterialApp)),
          );
        }
      });
      await tester.pump();
    }
  }

  BookingBloc loadedBloc() =>
      BookingBloc(MockBookingRepository.instant(seed: 1), clock: _fixedClock)
        ..add(const BookingLoad());

  BookingBloc flowBloc() =>
      BookingBloc(MockBookingRepository.instant(seed: 1), clock: _fixedClock)
        ..add(const BookingSelectSport(Sport(id: 'cricket', name: 'Cricket')))
        ..add(const BookingSelectLocation(
          Location(
            id: 'l1',
            venue: 'KPHB Indoor Stadium',
            area: 'Kompally, Hyderabad',
          ),
        ))
        ..add(const BookingConfirmLocation());

  Future<void> pumpWithBlocRouter(
    WidgetTester tester,
    BookingBloc bloc,
    String initial, {
    Size size = const Size(390, 844),
  }) async {
    await _loadFonts();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final router = GoRouter(
      initialLocation: initial,
      routes: [
        ShellRoute(
          builder: (context, state, child) =>
              BlocProvider<BookingBloc>.value(value: bloc, child: child),
          routes: [
            GoRoute(
              path: '/',
              builder: (c, s) => const Scaffold(body: Text('HomeStub')),
            ),
            GoRoute(
              path: '/book-referee/overview',
              builder: (c, s) => const BookingOverviewScreen(),
            ),
            GoRoute(
              path: '/book-referee/sport',
              builder: (c, s) => const SelectSportScreen(),
            ),
            GoRoute(
              path: '/book-referee/location',
              builder: (c, s) => const BookingLocationScreen(),
            ),
            GoRoute(
              path: '/book-referee/schedule',
              builder: (c, s) => const BookingScheduleScreen(),
            ),
            GoRoute(
              path: '/book-referee/referee',
              builder: (c, s) => const ChooseRefereeScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (c, s) => const RefereeProfileScreen(),
                ),
              ],
            ),
            GoRoute(
              path: '/book-referee/summary',
              builder: (c, s) => const Scaffold(body: Text('SummaryStub')),
            ),
            GoRoute(
              path: '/bookings/:id',
              builder: (c, s) => const Scaffold(body: Text('DetailsStub')),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: SportoTheme.darkTheme,
        routerConfig: router,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
  }

  group('Overview (Figma 04)', () {
    testWidgets('shows banner, tabs with counts and booking rows',
        (tester) async {
      await pumpScreen(
        tester,
        const BookingOverviewScreen(),
        bloc: loadedBloc(),
        precache: true,
      );
      expect(find.text('Tournament'), findsOneWidget);
      expect(find.text('Book Now'), findsOneWidget);
      expect(find.text('Upcoming (1)'), findsOneWidget);
      expect(find.text('Ongoing (1)'), findsOneWidget);
      expect(find.text('Completed (1)'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsWidgets);
      expect(find.text('Last Assigned'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('tab switch filters bookings', (tester) async {
      await pumpScreen(
        tester,
        const BookingOverviewScreen(),
        bloc: loadedBloc(),
        precache: true,
      );
      await tester.tap(find.text('Ongoing (1)'));
      await tester.pump();
      expect(find.text('Vijay Mohan'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Book Now navigates to sport; no overflow at 360x800',
        (tester) async {
      await pumpWithBlocRouter(
        tester,
        loadedBloc(),
        '/book-referee/overview',
        size: const Size(360, 800),
      );
      await tester.tap(find.text('Book Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(SelectSportScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Select Sport (Figma 05)', () {
    testWidgets('grid renders sports, selected semantics, 44px+ cards',
        (tester) async {
      final bloc = BookingBloc(MockBookingRepository.instant(seed: 1),
          clock: _fixedClock)
        ..add(const BookingSelectSport(Sport(id: 'cricket', name: 'Cricket')));
      await pumpScreen(tester, const SelectSportScreen(), bloc: bloc);
      expect(find.text('Which sport needs an official?'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('Football'), findsOneWidget);
      expect(find.text('Badminton'), findsOneWidget);
      final size = tester.getSize(
        find
            .ancestor(
              of: find.text('Football'),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      expect(size.height, greaterThanOrEqualTo(44));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });

    testWidgets('tapping a sport continues to location', (tester) async {
      final bloc = BookingBloc(MockBookingRepository.instant(seed: 1),
          clock: _fixedClock);
      await pumpWithBlocRouter(tester, bloc, '/book-referee/sport');
      await tester.tap(find.text('Football'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(BookingLocationScreen), findsOneWidget);
      expect(bloc.state.selectedSport?.name, 'Football');
      expect(tester.takeException(), isNull);
    });
  });

  group('Location (Figma 06-09)', () {
    BookingBloc locationBloc() =>
        BookingBloc(MockBookingRepository.instant(seed: 1), clock: _fixedClock)
          ..add(const BookingSelectSport(Sport(id: '1', name: 'Cricket')));

    testWidgets('empty state hides the game location card', (tester) async {
      await pumpScreen(
        tester,
        BookingLocationScreen(locationService: _FakeBookingLocationService()),
        bloc: locationBloc(),
      );
      expect(find.text('Game Location'), findsOneWidget);
      expect(find.text('Where is your game?'), findsOneWidget);
      expect(find.text('Your Game Location'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('current location fills the game location card',
        (tester) async {
      final bloc = locationBloc();
      await pumpScreen(
        tester,
        BookingLocationScreen(
          locationService: const _FakeBookingLocationService(
            currentLocationResult: Location(
              id: 'current',
              venue: 'Kompally Turf Arena',
              area: 'Kompally, Hyderabad, Telangana 500014, India',
            ),
          ),
        ),
        bloc: bloc,
      );
      await tester.tap(find.text('Use My Current Location'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Your Game Location'), findsOneWidget);
      expect(
        find.text('Kompally, Hyderabad, Telangana 500014, India'),
        findsOneWidget,
      );
      expect(bloc.state.selectedLocation?.id, 'current');
      expect(bloc.state.locationStep, LocationStep.detected);
      expect(tester.takeException(), isNull);
    });

    testWidgets('current location shows a spinner while resolving',
        (tester) async {
      final bloc = locationBloc();
      final service = _PendingBookingLocationService();
      await pumpScreen(
        tester,
        BookingLocationScreen(locationService: service),
        bloc: bloc,
      );
      await tester.tap(find.text('Use My Current Location'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      service.completer.complete(const Location(
        id: 'current',
        venue: 'Kompally Turf Arena',
        area: 'Kompally, Hyderabad',
      ));
      await tester.pump();
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Your Game Location'), findsOneWidget);
      expect(bloc.state.locationStep, LocationStep.detected);
      expect(tester.takeException(), isNull);
    });

    testWidgets('denied location permission warns and keeps card hidden',
        (tester) async {
      final bloc = locationBloc();
      await pumpScreen(
        tester,
        BookingLocationScreen(locationService: _FakeBookingLocationService()),
        bloc: bloc,
      );
      await tester.tap(find.text('Use My Current Location'));
      await tester.pump();
      await tester.pump();
      expect(
        find.text(
          'Location permission is required to use your current location.',
        ),
        findsOneWidget,
      );
      expect(find.text('Your Game Location'), findsNothing);
      expect(bloc.state.selectedLocation, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('search selection sets the location', (tester) async {
      final bloc = locationBloc();
      await pumpScreen(
        tester,
        BookingLocationScreen(
          locationService: const _FakeBookingLocationService(
            searchResult: Location(
              id: 'maps',
              venue: 'Gachibowli Stadium',
              area: 'Gachibowli, Hyderabad',
            ),
          ),
        ),
        bloc: bloc,
      );
      await tester.tap(find.text('Select Current Location'));
      await tester.pump();
      await tester.pump();
      expect(bloc.state.selectedLocation?.venue, 'Gachibowli Stadium');
      expect(find.text('Your Game Location'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 360x800', (tester) async {
      await pumpScreen(
        tester,
        BookingLocationScreen(
          locationService: const _FakeBookingLocationService(
            currentLocationResult: Location(
              id: 'current',
              venue: 'Kompally Turf Arena',
              area: 'Kompally, Hyderabad, Telangana 500014, India',
            ),
          ),
        ),
        bloc: locationBloc(),
        size: const Size(360, 800),
      );
      await tester.tap(find.text('Use My Current Location'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Your Game Location'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('booking type shows Quick and Browse paths', (tester) async {
      final bloc = flowBloc()..add(const BookingSelectBookingType());
      await pumpScreen(tester, const BookingLocationScreen(), bloc: bloc);
      expect(find.text('Find Me a Referee'), findsOneWidget);
      expect(find.text('Choose Your Referee'), findsOneWidget);
      expect(find.text('Quick Book'), findsOneWidget);
      expect(find.text('Browse Referees'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Schedule (Figma 10)', () {
    testWidgets('segmented + chips update bloc state', (tester) async {
      final bloc = flowBloc();
      await pumpScreen(tester, const BookingScheduleScreen(), bloc: bloc);
      expect(find.text('Booking Type'), findsOneWidget);
      expect(find.text('KPHB Indoor Stadium'), findsWidgets);
      await tester.tap(find.text('Daily'));
      await tester.pump();
      expect(bloc.state.scheduleMode, ScheduleMode.daily);
      // Start times are generated from the bloc clock (fixed in this test),
      // so select the second option instead of a hardcoded label.
      final secondTime = bloc.state.availableTimes[1];
      await tester.tap(find.text(secondTime));
      await tester.pump();
      expect(bloc.state.selectedTime, secondTime);
      final daily = tester.getSize(
        find
            .ancestor(
              of: find.text('Daily'),
              matching: find.byType(GestureDetector),
            )
            .first,
      );
      expect(daily.height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 360x800', (tester) async {
      await pumpScreen(
        tester,
        const BookingScheduleScreen(),
        bloc: flowBloc(),
        size: const Size(360, 800),
      );
      expect(find.text('Register Individually'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Choose Referee (Figma 22)', () {
    testWidgets('lists referees from repository and opens profile',
        (tester) async {
      final bloc = flowBloc();
      await pumpWithBlocRouter(tester, bloc, '/book-referee/referee');
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Choose Referee'), findsOneWidget);
      expect(find.text('Sort By'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      await tester.tap(find.text('Top Rated'));
      await tester.pump();
      await tester.tap(find.text('Suresh Reddy'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(RefereeProfileScreen), findsOneWidget);
      expect(find.text('Book This Referee'), findsOneWidget);
      expect(bloc.state.selectedReferee?.name, 'Suresh Reddy');
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading skeleton while referees are pending', (tester) async {
      final bloc = BookingBloc(_PendingRepo(), clock: _fixedClock);
      await pumpScreen(tester, const ChooseRefereeScreen(), bloc: bloc);
      expect(find.byType(PfRefereeCardSkeleton), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty state when no referees returned', (tester) async {
      final bloc = BookingBloc(_EmptyRepo(), clock: _fixedClock);
      await pumpScreen(tester, const ChooseRefereeScreen(), bloc: bloc);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('No referees available yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('scoped error with Retry when fetch fails', (tester) async {
      final bloc = BookingBloc(_FailRepo(), clock: _fixedClock);
      await pumpScreen(tester, const ChooseRefereeScreen(), bloc: bloc);
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Could not load referees'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Referee Profile (Figma 23)', () {
    testWidgets('shows selected referee stats and pricing', (tester) async {
      final bloc = flowBloc()
        ..add(const BookingSelectReferee(
          Referee(
            id: 'r2',
            name: 'Vijay Mohan',
            sport: 'Cricket',
            level: 3,
            rating: 4.6,
            matches: 28,
            pricePerMatch: 1800,
            distanceKm: 4.2,
          ),
        ));
      await pumpScreen(tester, const RefereeProfileScreen(), bloc: bloc);
      expect(find.text('Vijay Mohan'), findsOneWidget);
      expect(find.text('Pricing'), findsOneWidget);
      expect(find.text('Per Match'), findsOneWidget);
      expect(find.text('Book This Referee'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty state without a selected referee', (tester) async {
      await pumpScreen(
        tester,
        const RefereeProfileScreen(),
        bloc: BookingBloc(MockBookingRepository.instant(seed: 1),
            clock: _fixedClock),
      );
      expect(find.text('No referee selected'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Goldens (390x844)', () {
    testWidgets('pf04 overview', (tester) async {
      await pumpScreen(
        tester,
        const BookingOverviewScreen(),
        bloc: loadedBloc(),
        precache: true,
      );
      await expectLater(
        find.byType(BookingOverviewScreen),
        matchesGoldenFile('partner_flow_goldens/pf04_book_referee_390.png'),
      );
    });

    testWidgets('pf05 select sport', (tester) async {
      final bloc = BookingBloc(MockBookingRepository.instant(seed: 1),
          clock: _fixedClock)
        ..add(const BookingSelectSport(Sport(id: 'cricket', name: 'Cricket')));
      await pumpScreen(tester, const SelectSportScreen(), bloc: bloc);
      await expectLater(
        find.byType(SelectSportScreen),
        matchesGoldenFile('partner_flow_goldens/pf05_select_sport_390.png'),
      );
    });

    testWidgets('pf10 schedule', (tester) async {
      await pumpScreen(
        tester,
        const BookingScheduleScreen(),
        bloc: flowBloc(),
      );
      await expectLater(
        find.byType(BookingScheduleScreen),
        matchesGoldenFile('partner_flow_goldens/pf10_schedule_390.png'),
      );
    });

    testWidgets('pf choose referee', (tester) async {
      await pumpScreen(
        tester,
        const ChooseRefereeScreen(),
        bloc: flowBloc(),
        precache: true,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await expectLater(
        find.byType(ChooseRefereeScreen),
        matchesGoldenFile('partner_flow_goldens/pf_choose_referee_390.png'),
      );
    });

    testWidgets('pf referee profile', (tester) async {
      final bloc = flowBloc()
        ..add(const BookingSelectReferee(
          Referee(
            id: 'r2',
            name: 'Vijay Mohan',
            sport: 'Cricket',
            level: 3,
            rating: 4.6,
            matches: 28,
            pricePerMatch: 1800,
            distanceKm: 4.2,
          ),
        ));
      await pumpScreen(
        tester,
        const RefereeProfileScreen(),
        bloc: bloc,
        precache: true,
      );
      await expectLater(
        find.byType(RefereeProfileScreen),
        matchesGoldenFile('partner_flow_goldens/pf_referee_profile_390.png'),
      );
    });
  });
}

class _FakeBookingLocationService implements BookingLocationService {
  const _FakeBookingLocationService({
    this.currentLocationResult,
    this.searchResult,
  });

  /// Resolved device location; null mimics denied permission.
  final Location? currentLocationResult;

  /// What the place search returns; null mimics the user cancelling.
  final Location? searchResult;

  @override
  Future<Location?> currentLocation() async => currentLocationResult;

  @override
  Future<Location?> searchPlaces(BuildContext context) async => searchResult;
}

class _PendingBookingLocationService implements BookingLocationService {
  final completer = Completer<Location?>();

  @override
  Future<Location?> currentLocation() => completer.future;

  @override
  Future<Location?> searchPlaces(BuildContext context) async => null;
}

class _PendingRepo extends MockBookingRepository {
  _PendingRepo() : super.instant(seed: 1);

  @override
  Future<List<Referee>> fetchReferees() => Completer<List<Referee>>().future;
}

class _EmptyRepo extends MockBookingRepository {
  _EmptyRepo() : super.instant(seed: 1);

  @override
  Future<List<Referee>> fetchReferees() async => const [];
}

class _FailRepo extends MockBookingRepository {
  _FailRepo() : super.instant(seed: 1);

  @override
  Future<List<Referee>> fetchReferees() async =>
      throw Exception('network down');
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
