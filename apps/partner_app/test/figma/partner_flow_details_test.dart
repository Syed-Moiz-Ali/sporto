import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_app/features/referee_booking/application/booking_bloc.dart';
import 'package:partner_app/features/referee_booking/application/booking_models.dart';
import 'package:partner_app/features/referee_booking/application/booking_repository.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/booking_list_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/partner_live_booking_details.dart';
import 'package:partner_app/features/referee_booking/presentation/screens/rate_review_screen.dart';
import 'package:partner_app/features/referee_booking/presentation/widgets/booking_list_status_section.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

/// Partner flow: bookings list + live booking details (all states) +
/// rate & review. Fixtures are fake-repository/fake-remote backed; every
/// asserted value comes from those fixtures, never from demo constants.
void main() {
  group('Bookings list', () {
    testWidgets('tabs filter by status with real counts', (tester) async {
      final repo = _FakeRepo(bookings: _threeBookings());
      await _pumpList(tester, repo);

      expect(find.textContaining('Upcoming (1)'), findsOneWidget);
      expect(find.textContaining('Ongoing (1)'), findsOneWidget);
      expect(find.textContaining('Completed (1)'), findsOneWidget);
      expect(find.byType(BookingListBookingRow), findsOneWidget);

      await tester.tap(find.textContaining('Ongoing (1)'));
      await tester.pump();
      expect(find.byType(BookingListBookingRow), findsOneWidget);
      expect(find.text('Vijay Mohan'), findsWidgets);

      await tester.tap(find.textContaining('Completed (1)'));
      await tester.pump();
      expect(find.byType(BookingListBookingRow), findsOneWidget);
      expect(find.text('Ravi Kumar'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pull-to-refresh reloads bookings', (tester) async {
      final repo = _FakeRepo(bookings: _threeBookings());
      await _pumpList(tester, repo);
      expect(repo.fetchCount, 1);

      final indicator = tester.widget<RefreshIndicator>(
        find.byType(RefreshIndicator),
      );
      await indicator.onRefresh();
      await tester.pump();
      expect(repo.fetchCount, 2);
      expect(find.textContaining('Upcoming (1)'), findsOneWidget);
    });

    testWidgets('empty state', (tester) async {
      final emptyRepo = _FakeRepo(bookings: const []);
      await _pumpList(tester, emptyRepo);
      expect(find.text('No referee bookings yet'), findsOneWidget);
    });

    testWidgets('error state with retry', (tester) async {
      final failingRepo = _FakeRepo(bookings: _threeBookings(), failLoad: true);
      await _pumpList(tester, failingRepo);
      expect(find.text('Retry'), findsWidgets);

      failingRepo.failLoad = false;
      await tester.tap(find.text('Retry').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(find.textContaining('Upcoming (1)'), findsOneWidget);
    });

    testWidgets('list does not overflow at 360x800', (tester) async {
      final repo = _FakeRepo(bookings: _threeBookings());
      await _pumpList(tester, repo, size: const Size(360, 800));
      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  });

  group('Live booking details - upcoming (confirmed)', () {
    testWidgets('shows Figma sections from API fields', (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      await _pumpLive(tester, remote);

      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('Confirmed'), findsWidgets);
      expect(find.text('REF-71910900'), findsOneWidget);
      expect(find.text('13 Oct 2026'), findsOneWidget);
      expect(find.text('5:00 PM'), findsWidgets);
      expect(find.text('Full Day'), findsOneWidget);
      expect(find.text('Kompally Turf Arena'), findsOneWidget);
      expect(find.text('Kompally, Hyderabad'), findsOneWidget);
      expect(find.text('Payment'), findsOneWidget);
      expect(find.text('₹2500'), findsOneWidget);
      expect(find.text('₹250'), findsOneWidget);
      expect(find.text('Total Paid'), findsOneWidget);
      expect(find.text('₹2750'), findsOneWidget);
      expect(find.text('Start Session'), findsOneWidget);
      expect(find.text('Extend Booking'), findsOneWidget);
      expect(find.text('Configure Scoring Match'), findsOneWidget);
      expect(find.text('Issue Toss OTP'), findsOneWidget);
      await _scrollTo(tester, find.text('Cancel Booking'));
      expect(find.text('Cancel Booking'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Start Session issues start OTP and shows Figma OTP card',
        (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      await _pumpLive(tester, remote);

      await tester.tap(find.text('Start Session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(remote.issuePhases, ['start']);
      expect(find.text('Start Session OTP'), findsOneWidget);
      expect(find.text('220788'), findsOneWidget);
      expect(
        find.text('Share this OTP with your referee to start the session.'),
        findsOneWidget,
      );
    });

    testWidgets('Extend Booking navigates to payment-extension route',
        (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      await _pumpLive(tester, remote);

      await tester.tap(find.text('Extend Booking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('PF_EXTENSION_SCREEN'), findsOneWidget);
    });

    testWidgets('assign-match dialog records the request', (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      await _pumpLive(tester, remote);

      await tester.tap(find.text('Configure Scoring Match'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.enterText(
        find.widgetWithText(TextField, 'Team A id'),
        '2175',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Team B id'),
        '2176',
      );
      await tester.tap(find.widgetWithText(TextButton, 'Assign'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(remote.assignRequests, hasLength(1));
      expect(remote.assignRequests.single.teamIds, [2175, 2176]);
      expect(remote.assignRequests.single.sportFormatId, 1);
    });

    testWidgets('cancel dialog: Keep does nothing, confirm sends reason',
        (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      await _pumpLive(tester, remote);
      await _scrollTo(tester, find.text('Cancel Booking'));

      await tester.tap(find.text('Cancel Booking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Cancel booking?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Keep'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(remote.cancelledReasons, isEmpty);

      await tester.tap(find.text('Cancel Booking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'Match postponed');
      await tester.tap(find.widgetWithText(TextButton, 'Cancel booking'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(remote.cancelledReasons, ['Match postponed']);
    });
  });

  group('Live booking details - pending payment', () {
    testWidgets('Pay Now calls pay-wallet with idempotency key',
        (tester) async {
      final remote = _FakeRemote(
        booking: _booking(
          status: 'PENDING_PAYMENT',
          paymentStatus: 'PENDING',
        ),
      );
      await _pumpLive(tester, remote);

      expect(find.text('Pending Payment'), findsWidgets);
      expect(find.text('Pay Now'), findsOneWidget);
      expect(find.text('Total Amount'), findsOneWidget);
      expect(find.text('Start Session'), findsNothing);

      await tester.tap(find.text('Pay Now'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(remote.payWalletCalls, 1);
      expect(remote.lastIdempotencyKey, startsWith('partner-pay-42-'));
    });
  });

  group('Live booking details - ongoing', () {
    testWidgets('countdown ticks from remaining_seconds/server_time',
        (tester) async {
      final remote = _FakeRemote(booking: _ongoingBooking(countdown: true));
      await _pumpLive(tester, remote);

      expect(find.text('Ongoing'), findsWidgets);
      expect(find.text('End This Session?'), findsOneWidget);
      expect(find.text('02:00'), findsOneWidget);
      expect(find.text('Session end in'), findsOneWidget);
      expect(find.textContaining('Actual Start:'), findsWidgets);

      // The periodic timer fires on elapse and recomputes the remaining
      // time from the fixture deadline (server_time + remaining_seconds),
      // so the label drops out of 02:00 into the 01:xx range.
      await tester.pump(const Duration(seconds: 1));
      final ticked = tester
          .widgetList<Text>(
            find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  w.data != null &&
                  RegExp(r'^\d{2}:\d{2}$').hasMatch(w.data!),
            ),
          )
          .map((w) => w.data!)
          .toList();
      expect(ticked, hasLength(1));
      expect(ticked.single, startsWith('01:'));

      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      await tester.tap(find.text('Yes, End Session'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(remote.issuePhases, isEmpty);
      expect(remote.endSessionCalls, 1);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('without remaining_seconds no fake countdown is shown',
        (tester) async {
      final remote = _FakeRemote(booking: _ongoingBooking(countdown: false));
      await _pumpLive(tester, remote);

      expect(find.text('End This Session?'), findsOneWidget);
      expect(find.text('Session end in'), findsNothing);
      expect(find.text('02:00'), findsNothing);
      expect(find.textContaining('Session Started At'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('ongoing does not overflow at 360x800', (tester) async {
      final remote = _FakeRemote(booking: _ongoingBooking(countdown: false));
      await _pumpLive(tester, remote, size: const Size(360, 800));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('Live booking details - completed & terminal', () {
    testWidgets('completed shows ended banner, payment, review CTA when paid',
        (tester) async {
      final remote = _FakeRemote(
        booking: _booking(status: 'COMPLETED', paymentStatus: 'PAID'),
      );
      await _pumpLive(tester, remote);

      expect(find.text('This Session has been Ended'), findsOneWidget);
      expect(find.text('Started At'), findsOneWidget);
      expect(find.text('6:00 PM'), findsWidgets);
      expect(find.text('End At'), findsOneWidget);
      expect(find.text('8:00 PM'), findsWidgets);
      expect(find.text('Cancel Booking'), findsNothing);
      expect(find.text('Rate & Review'), findsOneWidget);

      await tester.tap(find.text('Rate & Review'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('PF_REVIEW_SCREEN'), findsOneWidget);
    });

    testWidgets('completed without paid payment hides review CTA',
        (tester) async {
      final remote = _FakeRemote(
        booking: _booking(status: 'COMPLETED', paymentStatus: 'PENDING'),
      );
      await _pumpLive(tester, remote);
      expect(find.text('Rate & Review'), findsNothing);
    });

    testWidgets('cancelled shows honest terminal state, no actions',
        (tester) async {
      final remote = _FakeRemote(
        booking: _booking(
          status: 'CANCELLED',
          paymentStatus: 'PENDING',
          extra: const {'cancellation_reason': 'Venue unavailable'},
        ),
      );
      await _pumpLive(tester, remote);

      expect(find.text('Cancelled'), findsWidgets);
      expect(find.text('Venue unavailable'), findsOneWidget);
      expect(find.text('Start Session'), findsNothing);
      expect(find.text('Cancel Booking'), findsNothing);
      expect(find.text('Pay Now'), findsNothing);
    });
  });

  group('Live booking details - loading & error', () {
    testWidgets('skeleton while loading, then data', (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      remote.holdGet = true;
      await _pumpLive(tester, remote);

      expect(find.byType(SportoSkeletonCard), findsWidgets);
      expect(find.bySemanticsLabel('Loading booking details'), findsWidgets);

      remote.completeGet();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(find.text('Suresh Reddy'), findsOneWidget);
    });

    testWidgets('error view retries to success', (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking(), failGet: true);
      await _pumpLive(tester, remote);
      expect(find.text('Retry'), findsOneWidget);

      remote.failGet = false;
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(remote.getCalls, greaterThanOrEqualTo(2));
    });
  });

  group('Rate & review', () {
    testWidgets('submit dispatches rating/tags/review for the booking',
        (tester) async {
      await _loadFonts();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final repo = _FakeRepo(bookings: _threeBookings());
      final bloc = BookingBloc(repo)
        ..add(const BookingSelectReferee(
          Referee(
            id: 'r2',
            name: 'Vijay Mohan',
            sport: 'Cricket',
            level: 3,
            rating: 4.6,
            matches: 28,
            pricePerMatch: 1800,
          ),
        ))
        ..add(const BookingConfirm());
      await tester.pumpWidget(
        MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          routerConfig: GoRouter(
            initialLocation: '/bookings/review',
            routes: [
              ShellRoute(
                builder: (context, state, child) =>
                    BlocProvider<BookingBloc>.value(value: bloc, child: child),
                routes: [
                  GoRoute(
                    path: '/bookings/review',
                    builder: (c, s) => const RateReviewScreen(),
                  ),
                  GoRoute(
                    path: '/bookings/:id',
                    builder: (c, s) =>
                        const Scaffold(body: Text('PF_DETAILS_STUB')),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(find.text('How was Vijay Mohan?'), findsOneWidget);
      expect(find.text('Quick Tags'), findsOneWidget);
      expect(find.text('Cancel Booking'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Rate 4 stars'));
      await tester.pump();
      await tester.tap(find.text('Fair Decisions'));
      await tester.pump();
      await _scrollTo(tester, find.byType(TextField));
      await tester.enterText(
        find.byType(TextField),
        'Great referee, very fair.',
      );
      await _scrollTo(tester, find.text('Submit Review'));
      await tester.tap(find.text('Submit Review'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();

      expect(repo.lastReviewBookingId, '42');
      expect(repo.lastRating?.stars, 4);
      expect(repo.lastRating?.tags, containsAll(['On Time', 'Fair Decisions']));
      expect(repo.lastRating?.review, 'Great referee, very fair.');
      expect(find.text('PF_DETAILS_STUB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Goldens (390x844)', () {
    testWidgets('pf14 bookings list', (tester) async {
      final repo = _FakeRepo(bookings: _threeBookings());
      await _pumpList(tester, repo);
      await _precacheAvatar(tester);
      await tester.pump();
      await expectLater(
        find.byType(BookingListScreen),
        matchesGoldenFile('partner_flow_goldens/pf14_bookings_list_390.png'),
      );
    });

    testWidgets('pf39 details upcoming', (tester) async {
      final remote = _FakeRemote(booking: _confirmedBooking());
      await _pumpLive(tester, remote);
      await _precacheAvatar(tester);
      await tester.pump();
      await expectLater(
        find.byType(PartnerLiveBookingDetails),
        matchesGoldenFile('partner_flow_goldens/pf39_details_upcoming_390.png'),
      );
    });

    testWidgets('pf42 details ongoing', (tester) async {
      final remote = _FakeRemote(booking: _ongoingBooking(countdown: true));
      await _pumpLive(tester, remote);
      await _precacheAvatar(tester);
      await tester.pump();
      await expectLater(
        find.byType(PartnerLiveBookingDetails),
        matchesGoldenFile('partner_flow_goldens/pf42_details_ongoing_390.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('pf43 details completed', (tester) async {
      final remote = _FakeRemote(
        booking: _booking(status: 'COMPLETED', paymentStatus: 'PAID'),
      );
      await _pumpLive(tester, remote);
      await _precacheAvatar(tester);
      await tester.pump();
      await expectLater(
        find.byType(PartnerLiveBookingDetails),
        matchesGoldenFile(
            'partner_flow_goldens/pf43_details_completed_390.png'),
      );
    });

    testWidgets('pf rate review', (tester) async {
      await _loadFonts();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final repo = _FakeRepo(bookings: _threeBookings());
      final bloc = BookingBloc(repo)
        ..add(const BookingSelectReferee(
          Referee(
            id: 'r2',
            name: 'Vijay Mohan',
            sport: 'Cricket',
            level: 3,
            rating: 4.6,
            matches: 28,
            pricePerMatch: 1800,
          ),
        ));
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          home: BlocProvider<BookingBloc>.value(
            value: bloc,
            child: const RateReviewScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      await _precacheAvatar(tester);
      await tester.pump();
      await expectLater(
        find.byType(RateReviewScreen),
        matchesGoldenFile('partner_flow_goldens/pf_rate_review_390.png'),
      );
    });
  });
}

List<Booking> _threeBookings() => const [
      Booking(
        id: '1',
        status: BookingStatus.upcoming,
        refereeName: 'Suresh Reddy',
        sport: 'Cricket',
        level: 3,
        durationLabel: 'Full Day',
        dateLabel: '13 Oct 2026',
        timeLabel: '5:00 PM',
        price: 2750,
        venue: 'Kompally Turf Arena',
      ),
      Booking(
        id: '2',
        status: BookingStatus.ongoing,
        refereeName: 'Vijay Mohan',
        sport: 'Cricket',
        level: 3,
        durationLabel: 'Full Day',
        dateLabel: '13 Oct 2026',
        timeLabel: '5:00 PM',
        price: 2750,
        venue: 'Kompally Turf Arena',
      ),
      Booking(
        id: '3',
        status: BookingStatus.completed,
        refereeName: 'Ravi Kumar',
        sport: 'Cricket',
        level: 2,
        durationLabel: '2 Hours',
        dateLabel: '12 Oct 2026',
        timeLabel: '7:00 PM',
        price: 2750,
        venue: 'Kompally Turf Arena',
      ),
    ];

/// Live-booking fixture mirroring the Figma 39/42/56 sample values, carried
/// entirely in the wire fields the screens read.
PartnerBooking _booking({
  required String status,
  String session = 'NOT_STARTED',
  String? paymentStatus = 'PAID',
  Map<String, dynamic> extra = const {},
}) {
  return PartnerBooking.fromJson({
    'id': 42,
    'booking_number': 'REF-71910900',
    'booking_status': status,
    'payment_status': paymentStatus,
    'total_amount': '2750.00',
    'currency': 'INR',
    'referee_name': 'Suresh Reddy',
    'sport_name': 'Cricket',
    'venue_name': 'Kompally Turf Arena',
    'area': 'Kompally',
    'city': 'Hyderabad',
    'booking_date': '2026-10-13',
    'start_time': '17:00',
    'duration_minutes': 480,
    'booking_type': 'DAILY',
    'referee_fee': '2500.00',
    'platform_fee': '250.00',
    'session_status': session,
    'session_started_at': '2026-10-13T18:00:00',
    'session_ended_at': '2026-10-13T20:00:00',
    ...extra,
  });
}

PartnerBooking _confirmedBooking() => _booking(status: 'CONFIRMED');

PartnerBooking _ongoingBooking({required bool countdown}) {
  final extra = <String, dynamic>{
    'session_started_at': '2026-10-13T17:00:00',
  };
  if (countdown) {
    extra['remaining_seconds'] = 120;
    extra['server_time'] = DateTime.now().toUtc().toIso8601String();
  }
  return _booking(status: 'ONGOING', session: 'STARTED', extra: extra);
}

Future<void> _pumpList(
  WidgetTester tester,
  _FakeRepo repo, {
  Size size = const Size(390, 844),
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  final bloc = BookingBloc(repo)..add(const BookingLoad());
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      home: BlocProvider<BookingBloc>.value(
        value: bloc,
        child: const BookingListScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
}

Future<void> _pumpLive(
  WidgetTester tester,
  _FakeRemote remote, {
  Size size = const Size(390, 844),
}) async {
  await _loadFonts();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      routerConfig: GoRouter(
        initialLocation: '/bookings/42',
        routes: [
          GoRoute(
            path: '/bookings/review',
            builder: (c, s) => const Scaffold(body: Text('PF_REVIEW_SCREEN')),
          ),
          GoRoute(
            path: '/bookings/:id',
            builder: (c, s) => PartnerLiveBookingDetails(
              bookingId: s.pathParameters['id']!,
              remote: remote,
            ),
          ),
          GoRoute(
            path: '/book-referee/payment-extension',
            builder: (c, s) =>
                const Scaffold(body: Text('PF_EXTENSION_SCREEN')),
          ),
          GoRoute(
            path: '/',
            builder: (c, s) => const Scaffold(body: Text('PF_HOME')),
          ),
        ],
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
}

Future<void> _precacheAvatar(WidgetTester tester) async {
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage(
        'assets/referee_booking/images/avatar_referee.png',
        package: 'ui_kit',
      ),
      tester.element(find.byType(MaterialApp)),
    );
  });
}

class _FakeRepo implements BookingRepository {
  List<Booking> bookings;
  bool failLoad;
  int fetchCount = 0;
  String? lastReviewBookingId;
  Rating? lastRating;

  _FakeRepo({required this.bookings, this.failLoad = false});

  @override
  Future<List<Booking>> fetchBookings() async {
    fetchCount++;
    if (failLoad) throw Exception('load failed');
    return bookings;
  }

  @override
  Future<List<Sport>> fetchSports() async => const [];

  @override
  Future<List<Referee>> discoverReferees({
    required int sportId,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
  }) async =>
      const [];

  @override
  Future<BookingQuote> fetchQuote({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async =>
      const BookingQuote(refereeFee: 400, platformFee: 0.4, total: 400.4);

  @override
  Future<Booking> getBooking(String bookingId) async =>
      bookings.isNotEmpty ? bookings.first : throw StateError('no booking');

  @override
  Future<Booking> extendBooking(String bookingId, int additionalHours) async =>
      bookings.isNotEmpty ? bookings.first : throw StateError('no booking');

  @override
  Future<ExtensionQuote> fetchExtensionQuote(
    String bookingId,
    int additionalHours,
  ) async =>
      const ExtensionQuote(
        available: true,
        maxAdditionalHours: 12,
        refereeFee: 400,
        platformFee: 0.4,
        total: 400.4,
      );

  @override
  Future<List<Referee>> fetchReferees() async => const [];

  @override
  Future<Booking> confirmBooking(Booking draft) async => draft;

  @override
  Future<void> payBooking(String bookingId, Payment method) async {}

  @override
  Future<void> submitReview(String bookingId, Rating rating) async {
    lastReviewBookingId = bookingId;
    lastRating = rating;
  }

  @override
  Future<Booking> createBooking({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    return const Booking(
      id: '42',
      status: BookingStatus.upcoming,
      refereeName: 'Vijay Mohan',
      sport: 'Cricket',
      level: 3,
      durationLabel: '2 Hours',
      dateLabel: '13 Oct 2026',
      timeLabel: '5:00 PM',
      price: 2750,
    );
  }
}

class _FakeRemote extends Fake implements PartnerRemoteDataSource {
  _FakeRemote({required this.booking, this.failGet = false});

  PartnerBooking booking;
  bool failGet;
  bool holdGet = false;
  Completer<PartnerBooking>? _getCompleter;

  int getCalls = 0;
  final List<String> issuePhases = [];
  int endSessionCalls = 0;
  final List<String> cancelledReasons = [];
  final List<PartnerAssignMatchRequest> assignRequests = [];
  int payWalletCalls = 0;
  String? lastIdempotencyKey;

  void completeGet() {
    _getCompleter?.complete(booking);
    _getCompleter = null;
    holdGet = false;
  }

  @override
  Future<PartnerBooking> getPartnerBooking(Object bookingId) {
    getCalls++;
    if (holdGet) {
      _getCompleter = Completer<PartnerBooking>();
      return _getCompleter!.future;
    }
    if (failGet) return Future<PartnerBooking>.error(Exception('load failed'));
    return Future<PartnerBooking>.value(booking);
  }

  @override
  Future<PartnerBookingSessionOtp> issuePartnerBookingSessionOtp(
    Object bookingId, {
    String phase = 'start',
  }) async {
    issuePhases.add(phase);
    return PartnerBookingSessionOtp(otp: '220788', phase: phase);
  }

  @override
  Future<PartnerBooking> endPartnerBookingSession(Object bookingId) async {
    endSessionCalls++;
    return booking;
  }

  @override
  Future<PartnerBooking> cancelPartnerBooking(
    Object bookingId,
    String reason,
  ) async {
    cancelledReasons.add(reason);
    return booking;
  }

  @override
  Future<PartnerBooking> assignBookingMatch(
    Object bookingId,
    PartnerAssignMatchRequest request,
  ) async {
    assignRequests.add(request);
    return booking;
  }

  @override
  Future<PartnerBookingPaymentResult> payPartnerBookingWallet(
    Object bookingId, {
    required String idempotencyKey,
  }) async {
    payWalletCalls++;
    lastIdempotencyKey = idempotencyKey;
    return const PartnerBookingPaymentResult(mode: 'wallet');
  }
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
