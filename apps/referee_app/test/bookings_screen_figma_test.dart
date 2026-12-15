import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/matches/presentation/screens/bookings_screen.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

// ---------------------------------------------------------------------------
// Fixtures — only real API-shaped fields (no fabricated UI fallbacks).
// ---------------------------------------------------------------------------

final DateTime _requestsClock = DateTime(2026, 10, 12, 17, 58, 30);
final DateTime _liveClock = DateTime(2026, 10, 12, 18, 55, 0);
final DateTime _completedClock = DateTime(2026, 11, 12, 20, 0, 0);

RefereeMatchRequestResponse _extensionRequest() {
  return RefereeMatchRequestResponse(
    id: 70,
    assignmentId: 700,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    matchNumber: 'SP-10245',
    matchDate: '2026-10-12',
    startTime: '18:00:00',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Pending',
    raw: const {
      'sport_name': 'Cricket',
      'booked_by': 'Rahul Kumar',
      'booked_by_type': 'user',
      'is_extension': true,
      'duration_hours': 2,
      'extension_details': {
        'requested_extension_minutes': 30,
        'session_status': 'Upcoming',
        'end_time': '19:30',
        'current_session_date': '2026-10-12',
        'session_start': '18:00',
        'session_end': '19:00',
        'requested_by': 'Rahul Kumar',
        'tournament_name': 'Hyderabad Corporate Cricket Tournament',
        'request_received_at': '17:45',
        'status': 'Pending',
      },
    },
  );
}

RefereeMatchRequestResponse _normalRequest({
  int id = 55,
  int assignmentId = 550,
  String customer = 'Rahul Kumar',
  bool partner = false,
  bool minimal = false,
  bool canAccept = true,
  bool canReject = true,
}) {
  return RefereeMatchRequestResponse(
    id: id,
    assignmentId: assignmentId,
    tournamentName: minimal ? null : 'Hyderabad Corporate Cricket Tournament',
    matchNumber: minimal ? null : 'SP-10245',
    matchDate: minimal ? null : '2026-10-12',
    startTime: minimal ? null : '19:00:00',
    location: minimal ? null : 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Scheduled',
    raw: minimal
        ? const {}
        : {
            'sport_name': 'Cricket',
            'booked_by': customer,
            'booked_by_type': partner ? 'partner' : 'user',
            'fee': 1500,
            'distance_km': 8.4,
            'duration_hours': 2,
            'display_time': '14:20',
            'can_accept': canAccept,
            'can_reject': canReject,
          },
  );
}

RefereeMatchResponse _liveMatch() {
  return RefereeMatchResponse(
    id: 101,
    matchNumber: 'SP-10245',
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    scheduledAt: '2026-10-12T17:00:00',
    venueName: 'KPHB Indoor Stadium',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Live',
    raw: const {
      'sport_name': 'Cricket',
      'booked_by': 'Suresh Reddy',
      'booked_by_type': 'user',
      'distance_km': 8.4,
      'duration_hours': 2,
      'display_time': '14:20',
    },
  );
}

RefereeMatchResponse _upcomingPartnerBooking() {
  return const RefereeMatchResponse(
    id: 201,
    matchNumber: 'SP-10245',
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    scheduledAt: '2026-10-12T18:00:00',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Upcoming',
    raw: {
      'request_type': 'REFEREE_BOOKING',
      'booking': {'id': 201, 'booking_source': 'partner'},
      'booking_source': 'partner',
      'sport_name': 'Cricket',
      'distance_km': 8.4,
      'duration_hours': 2,
    },
  );
}

RefereeMatchResponse _upcomingUserMatch() {
  return const RefereeMatchResponse(
    id: 202,
    matchNumber: 'SP-10245',
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    scheduledAt: '2026-10-12T18:00:00',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Upcoming',
    raw: {
      'sport_name': 'Cricket',
      'booked_by': 'Rahul Kumar',
      'booked_by_type': 'user',
      'distance_km': 8.4,
      'duration_hours': 2,
    },
  );
}

RefereeMatchResponse _completedBooking() {
  return const RefereeMatchResponse(
    id: 301,
    matchNumber: 'SP-10245',
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    scheduledAt: '2026-11-12T20:00:00',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Completed',
    raw: {
      'request_type': 'REFEREE_BOOKING',
      'booking': {'id': 301, 'booking_source': 'partner'},
      'booking_source': 'partner',
      'sport_name': 'Cricket',
      'distance_km': 8.4,
      'fee': 500,
      'duration_hours': 2,
      'booked_by_type': 'partner',
    },
  );
}

// ---------------------------------------------------------------------------
// Pump helpers
// ---------------------------------------------------------------------------

Future<void> _pumpBookings(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

RefereeBookingsScreen _screen({
  RefereeBookingsPayload? payload,
  Future<RefereeBookingsPayload>? payloadFuture,
  Future<RefereeIncomingRequestsBundle> Function()? requestsLoader,
  Future<List<RefereeMatchResponse>> Function()? matchesLoader,
  Future<List<RefereeMatchResponse>> Function()? bookingsLoader,
  DateTime? clock,
  int initialTab = 0,
  ValueChanged<RefereeMatchRequestResponse>? onOpenRequest,
  ValueChanged<RefereeMatchRequestResponse>? onAcceptRequest,
  Future<void> Function(RefereeMatchRequestResponse)? onDeclineRequest,
  ValueChanged<RefereeMatchResponse>? onOpenMatch,
  ValueChanged<RefereeMatchResponse>? onStartMatch,
}) {
  return RefereeBookingsScreen(
    payloadFuture:
        payloadFuture ?? (payload == null ? null : Future.value(payload)),
    requestsLoader: requestsLoader,
    matchesLoader: matchesLoader,
    bookingsLoader: bookingsLoader,
    pollInterval: Duration.zero,
    clock: () => clock ?? _requestsClock,
    initialTab: initialTab,
    onOpenRequest: onOpenRequest,
    onAcceptRequest: onAcceptRequest,
    onDeclineRequest: onDeclineRequest,
    onOpenMatch: onOpenMatch,
    onStartMatch: onStartMatch,
  );
}

void main() {
  group('Bookings tab — Requests', () {
    testWidgets(
      'renders Figma request + extension cards with exact 390 sizes',
      (tester) async {
        await _pumpBookings(
          tester,
          _screen(
            payload: RefereeBookingsPayload(
              requests: [_extensionRequest(), _normalRequest()],
            ),
          ),
        );

        expect(find.text('Bookings'), findsOneWidget);
        expect(find.text('Good Evening'), findsOneWidget);
        expect(find.byKey(const ValueKey('bookings_search_field')),
            findsOneWidget);
        expect(find.text('Requests'), findsOneWidget);
        expect(find.text('Live'), findsOneWidget);
        expect(find.text('Upcoming'), findsWidgets);
        expect(find.text('Completed'), findsOneWidget);

        // Extension card (Figma 06/15, 350x258) — real extension fields.
        expect(find.byKey(const ValueKey('booking_extension_card_70')),
            findsOneWidget);
        expect(find.text('Extend Request'), findsOneWidget);
        expect(find.text('Request Received : 5:45 PM'), findsOneWidget);
        expect(find.text('Pending'), findsOneWidget);
        expect(find.text('Extension Details'), findsOneWidget);
        expect(find.text('Requested Extension'), findsOneWidget);
        expect(find.text('30 Mins'), findsOneWidget);
        expect(find.text('7:30 PM'), findsOneWidget);
        expect(find.text('Current Session Date'), findsOneWidget);
        expect(find.text('6:00 PM'), findsOneWidget);
        expect(find.text('7:00 PM'), findsOneWidget);
        expect(find.text('Requested By: '), findsOneWidget);
        expect(find.text('View Request Details'), findsOneWidget);

        // Normal request card (Figma 15, 350x170).
        expect(find.byKey(const ValueKey('booking_request_card_55')),
            findsOneWidget);
        expect(find.text('Cricket'), findsNWidgets(2));
        expect(find.text('SP-10245'), findsNWidgets(2));
        expect(find.text('₹1500'), findsOneWidget);
        expect(find.text('8.4 km'), findsOneWidget);
        expect(find.text('14:20'), findsOneWidget);
        expect(find.text('Accept'), findsOneWidget);
        expect(find.text('Decline'), findsOneWidget);
        expect(find.text('Mon, 12 Oct'), findsNWidgets(3));
        expect(find.text('6:00 PM – 8:00 PM'), findsOneWidget);
        expect(find.text('7:00 PM – 9:00 PM'), findsOneWidget);

        final extSize = tester.getSize(
          find.byKey(const ValueKey('booking_extension_card_70')),
        );
        final reqSize = tester.getSize(
          find.byKey(const ValueKey('booking_request_card_55')),
        );
        expect(extSize.width, closeTo(350, 0.1));
        expect(extSize.height, closeTo(258, 0.1));
        expect(reqSize.width, closeTo(350, 0.1));
        expect(reqSize.height, closeTo(170, 0.1));

        // Card x starts at 20 (Figma x=20).
        final topLeft = tester.getTopLeft(
          find.byKey(const ValueKey('booking_extension_card_70')),
        );
        expect(topLeft.dx, closeTo(20, 0.1));
        // Header 49 + search 64 + tabs 44 + list top padding 4 = 161.
        expect(topLeft.dy, closeTo(161, 0.1));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('request card honours can_accept / can_reject flags',
        (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [
              _normalRequest(canAccept: false, canReject: true),
            ],
          ),
        ),
      );
      expect(find.byKey(const ValueKey('accept_request_55')), findsNothing);
      expect(find.text('Accept'), findsNothing);
      expect(find.byKey(const ValueKey('decline_request_55')), findsOneWidget);

      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [
              _normalRequest(canAccept: true, canReject: false),
            ],
          ),
        ),
      );
      expect(find.byKey(const ValueKey('accept_request_55')), findsOneWidget);
      expect(find.byKey(const ValueKey('decline_request_55')), findsNothing);
      expect(find.text('Decline'), findsNothing);

      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [
              _normalRequest(canAccept: false, canReject: false),
            ],
          ),
        ),
      );
      expect(find.byKey(const ValueKey('accept_request_55')), findsNothing);
      expect(find.byKey(const ValueKey('decline_request_55')), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no extension card is fabricated when fields are absent',
        (tester) async {
      await _pumpBookings(
        tester,
        _screen(payload: RefereeBookingsPayload(requests: [_normalRequest()])),
      );

      expect(find.text('Extend Request'), findsNothing);
      expect(find.text('Extension Details'), findsNothing);
      expect(find.byKey(const ValueKey('booking_extension_card_70')),
          findsNothing);
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('missing real fields are omitted instead of faked',
        (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [_normalRequest(id: 9, assignmentId: 90, minimal: true)],
          ),
        ),
      );

      expect(find.text('Cricket'), findsNothing);
      expect(find.textContaining('₹'), findsNothing);
      expect(find.textContaining('km'), findsNothing);
      expect(find.textContaining('Oct'), findsNothing);
      expect(find.textContaining('PM'), findsNothing);
      expect(find.text('Tournament'), findsNothing);
      expect(find.text('14:20'), findsNothing);
      expect(
          find.byKey(const ValueKey('booking_request_card_9')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('search filters requests and only shows on Requests tab',
        (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [
              _normalRequest(),
              _normalRequest(
                id: 66,
                assignmentId: 660,
                customer: 'Arjun Rao',
              ),
            ],
          ),
        ),
      );

      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('booking_request_card_66')),
          findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('bookings_search_field')),
        'Arjun',
      );
      await tester.pumpAndSettle();
      expect(
          find.byKey(const ValueKey('booking_request_card_55')), findsNothing);
      expect(find.byKey(const ValueKey('booking_request_card_66')),
          findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('bookings_search_field')),
        'zzzz',
      );
      await tester.pumpAndSettle();
      expect(find.text('No requests match "zzzz"'), findsOneWidget);
      expect(find.text('Clear search'), findsOneWidget);

      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bookings_tab_live')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bookings_search_field')), findsNothing);
      expect(find.text('No live sessions'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bookings_tab_requests')));
      await tester.pumpAndSettle();
      expect(
          find.byKey(const ValueKey('bookings_search_field')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Bookings tab — Live / Upcoming / Completed', () {
    testWidgets('renders all three match tabs with real fields',
        (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          clock: _liveClock,
          payload: RefereeBookingsPayload(
            matches: [_liveMatch(), _upcomingUserMatch()],
            bookings: [_upcomingPartnerBooking(), _completedBooking()],
          ),
        ),
      );

      // Live tab.
      await tester.tap(find.byKey(const ValueKey('bookings_tab_live')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bookings_search_field')), findsNothing);
      expect(find.byKey(const ValueKey('live_match_card_101')), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(find.text('KPHB Indoor Stadium'), findsOneWidget);
      expect(find.text('Session ends in'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);
      final liveSize = tester.getSize(
        find.byKey(const ValueKey('live_match_card_101')),
      );
      expect(liveSize.width, closeTo(350, 0.1));
      expect(liveSize.height, closeTo(167, 0.1));
      expect(tester.takeException(), isNull);

      // Upcoming tab (uses a clock 1m30s before the 18:00 start).
      await _pumpBookings(
        tester,
        _screen(
          clock: _requestsClock,
          initialTab: 2,
          payload: RefereeBookingsPayload(
            matches: [_liveMatch(), _upcomingUserMatch()],
            bookings: [_upcomingPartnerBooking(), _completedBooking()],
          ),
        ),
      );
      expect(find.byKey(const ValueKey('upcoming_match_card_201')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('upcoming_match_card_202')),
          findsOneWidget);
      expect(find.text('By Partner'), findsOneWidget);
      expect(find.text('by User'), findsOneWidget);
      expect(find.text('START SESSION'), findsOneWidget);
      expect(find.text('START MATCH'), findsOneWidget);
      expect(find.text('Rahul Kumar'), findsOneWidget);
      expect(find.textContaining('00:01:30'), findsNWidgets(2));
      expect(find.text('At 6:00 PM – 8:00 PM'), findsNWidgets(2));
      final upcomingPartnerSize = tester.getSize(
        find.byKey(const ValueKey('upcoming_match_card_201')),
      );
      final upcomingUserSize = tester.getSize(
        find.byKey(const ValueKey('upcoming_match_card_202')),
      );
      expect(upcomingPartnerSize.width, closeTo(340, 0.1));
      expect(upcomingPartnerSize.height, closeTo(193, 0.1));
      expect(upcomingUserSize.width, closeTo(340, 0.1));
      expect(upcomingUserSize.height, closeTo(213, 0.1));
      expect(tester.takeException(), isNull);

      // Completed tab.
      await _pumpBookings(
        tester,
        _screen(
          clock: _completedClock,
          initialTab: 3,
          payload: RefereeBookingsPayload(
            matches: [_liveMatch(), _upcomingUserMatch()],
            bookings: [_upcomingPartnerBooking(), _completedBooking()],
          ),
        ),
      );
      expect(find.byKey(const ValueKey('completed_match_card_301')),
          findsOneWidget);
      expect(find.text('By Partner'), findsOneWidget);
      expect(find.text('12 Nov 2026, 08:00 PM'), findsOneWidget);
      expect(find.text('₹500'), findsOneWidget);
      expect(find.text('Earned'), findsOneWidget);
      expect(find.text('View Details'), findsOneWidget);
      final completedSize = tester.getSize(
        find.byKey(const ValueKey('completed_match_card_301')),
      );
      expect(completedSize.width, closeTo(340, 0.1));
      expect(completedSize.height, closeTo(169, 0.1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty states are designed for every tab', (tester) async {
      await _pumpBookings(
        tester,
        _screen(payload: const RefereeBookingsPayload()),
      );
      expect(find.text('No booking requests yet'), findsOneWidget);
      expect(find.text('Refresh'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bookings_tab_live')));
      await tester.pumpAndSettle();
      expect(find.text('No live sessions'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bookings_tab_upcoming')));
      await tester.pumpAndSettle();
      expect(find.text('No upcoming bookings'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('bookings_tab_completed')));
      await tester.pumpAndSettle();
      expect(find.text('No completed bookings yet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Bookings tab — states', () {
    testWidgets('loading shows a shaped skeleton then content', (tester) async {
      final completer = Completer<RefereeBookingsPayload>();
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          home: _screen(payloadFuture: completer.future),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('bookings_skeleton')), findsOneWidget);

      completer.complete(
        RefereeBookingsPayload(requests: [_normalRequest()]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('bookings_skeleton')), findsNothing);
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('all-failed load shows error card and Retry recovers',
        (tester) async {
      var fail = true;
      await _pumpBookings(
        tester,
        _screen(
          requestsLoader: () async {
            if (fail) throw Exception('network');
            return RefereeIncomingRequestsBundle(
              bookingRequests: [_normalRequest()],
            );
          },
          matchesLoader: () async {
            if (fail) throw Exception('network');
            return const [];
          },
          bookingsLoader: () async {
            if (fail) throw Exception('network');
            return const [];
          },
        ),
      );

      expect(find.text("Couldn't load bookings"), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      final retrySize = tester.getSize(
        find.byKey(const ValueKey('bookings_retry_button')),
      );
      expect(retrySize.height, greaterThanOrEqualTo(44));

      fail = false;
      await tester.tap(find.byKey(const ValueKey('bookings_retry_button')));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load bookings"), findsNothing);
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('partial requests failure scopes error to Requests tab',
        (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          clock: _liveClock,
          requestsLoader: () async => throw Exception('requests down'),
          matchesLoader: () async => [_liveMatch()],
          bookingsLoader: () async => const [],
        ),
      );

      expect(find.text("Couldn't load bookings"), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('bookings_tab_live')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('live_match_card_101')), findsOneWidget);
      expect(find.text("Couldn't load bookings"), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Bookings tab — callbacks, touch targets, widths', () {
    testWidgets('actions invoke injected callbacks', (tester) async {
      final openedRequests = <RefereeMatchRequestResponse>[];
      final acceptedRequests = <RefereeMatchRequestResponse>[];
      final declinedRequests = <RefereeMatchRequestResponse>[];
      final openedMatches = <RefereeMatchResponse>[];
      final startedMatches = <RefereeMatchResponse>[];

      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [_normalRequest()],
            bookings: [_upcomingPartnerBooking()],
          ),
          onOpenRequest: openedRequests.add,
          onAcceptRequest: acceptedRequests.add,
          onDeclineRequest: (request) async => declinedRequests.add(request),
          onOpenMatch: openedMatches.add,
          onStartMatch: startedMatches.add,
        ),
      );

      await tester.tap(find.byKey(const ValueKey('accept_request_55')));
      await tester.pumpAndSettle();
      expect(acceptedRequests.single.id, 55);

      await tester.tap(find.byKey(const ValueKey('decline_request_55')));
      await tester.pumpAndSettle();
      expect(declinedRequests.single.id, 55);

      await tester.tap(find.text('Rahul Kumar'));
      await tester.pumpAndSettle();
      expect(openedRequests.single.id, 55);

      await tester.tap(find.byKey(const ValueKey('bookings_tab_upcoming')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('start_session_201')));
      await tester.pumpAndSettle();
      expect(startedMatches.single.id, 201);

      final card = find.byKey(const ValueKey('upcoming_match_card_201'));
      final topLeft = tester.getTopLeft(card);
      await tester.tapAt(topLeft + const Offset(60, 70));
      await tester.pumpAndSettle();
      expect(openedMatches.single.id, 201);
      expect(tester.takeException(), isNull);
    });

    testWidgets('interactive controls meet 44px touch targets', (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [_extensionRequest(), _normalRequest()],
            bookings: [_upcomingPartnerBooking(), _completedBooking()],
            matches: [_liveMatch()],
          ),
          clock: _liveClock,
        ),
      );

      Future<void> expectMinTarget(Finder finder) async {
        final size = tester.getSize(finder);
        expect(size.width, greaterThanOrEqualTo(44),
            reason: 'width of $finder');
        expect(size.height, greaterThanOrEqualTo(44),
            reason: 'height of $finder');
      }

      await expectMinTarget(
        find.byKey(const ValueKey('bookings_tab_requests')),
      );
      await expectMinTarget(
        find.byKey(const ValueKey('bookings_search_bar')),
      );
      await expectMinTarget(
        find.byKey(const ValueKey('accept_request_55')),
      );
      await expectMinTarget(
        find.byKey(const ValueKey('decline_request_55')),
      );
      await expectMinTarget(
        find.byKey(const ValueKey('view_request_details_70')),
      );

      await tester.tap(find.byKey(const ValueKey('bookings_tab_live')));
      await tester.pumpAndSettle();
      await expectMinTarget(
        find.byKey(const ValueKey('view_details_match_101')),
      );

      await tester.tap(find.byKey(const ValueKey('bookings_tab_upcoming')));
      await tester.pumpAndSettle();
      await expectMinTarget(
        find.byKey(const ValueKey('start_session_201')),
      );

      await tester.tap(find.byKey(const ValueKey('bookings_tab_completed')));
      await tester.pumpAndSettle();
      await expectMinTarget(
        find.byKey(const ValueKey('view_details_match_301')),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 390x844 and 360x800 across all tabs',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        await _pumpBookings(
          tester,
          _screen(
            clock: _liveClock,
            payload: RefereeBookingsPayload(
              requests: [_extensionRequest(), _normalRequest()],
              matches: [_liveMatch(), _upcomingUserMatch()],
              bookings: [_upcomingPartnerBooking(), _completedBooking()],
            ),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: 'requests @ $size');

        for (final key in const [
          'bookings_tab_live',
          'bookings_tab_upcoming',
          'bookings_tab_completed',
          'bookings_tab_requests',
        ]) {
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$key @ $size');
        }
      }

      // Check 44px touch targets also hold at 360 width.
      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [_normalRequest()],
            bookings: [_upcomingPartnerBooking()],
          ),
        ),
        size: const Size(360, 800),
      );
      final acceptSize = tester.getSize(
        find.byKey(const ValueKey('accept_request_55')),
      );
      expect(acceptSize.height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });
  });

  group('Bookings tab — 390x844 goldens', () {
    testWidgets('06 bookings requests 390', (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          payload: RefereeBookingsPayload(
            requests: [_extensionRequest(), _normalRequest()],
          ),
        ),
      );
      expect(find.text('Bookings'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/06_bookings_requests_390.png'),
      );
    });

    testWidgets('27 bookings live 390', (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          clock: _liveClock,
          initialTab: 1,
          payload: RefereeBookingsPayload(matches: [_liveMatch()]),
        ),
      );
      expect(find.text('Session ends in'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/27_bookings_live_390.png'),
      );
    });

    testWidgets('29 bookings upcoming 390', (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          clock: _requestsClock,
          initialTab: 2,
          payload: RefereeBookingsPayload(
            matches: [_upcomingUserMatch()],
            bookings: [_upcomingPartnerBooking()],
          ),
        ),
      );
      expect(find.text('START SESSION'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/29_bookings_upcoming_390.png'),
      );
    });

    testWidgets('33 bookings completed 390', (tester) async {
      await _pumpBookings(
        tester,
        _screen(
          clock: _completedClock,
          initialTab: 3,
          payload: RefereeBookingsPayload(bookings: [_completedBooking()]),
        ),
      );
      expect(find.text('12 Nov 2026, 08:00 PM'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/33_bookings_completed_390.png'),
      );
    });
  });
}
