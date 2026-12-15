import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/matches/presentation/screens/accept_booking_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/booking_confirmed_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/incoming_requests_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/request_details_screen.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

// ---------------------------------------------------------------------------
// Real API-shaped fixtures (no fabricated fallback fields).
// ---------------------------------------------------------------------------

RefereeMatchRequestResponse _pendingRequest({
  int id = 55,
  int assignmentId = 550,
  String customer = 'Suresh Reddy',
  String source = 'user',
  int? fee = 900,
  Map<String, dynamic> extraRaw = const {},
}) {
  return RefereeMatchRequestResponse(
    id: id,
    assignmentId: assignmentId,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    matchNumber: 'SP-10245',
    matchDate: '2026-10-12',
    startTime: '17:00:00',
    venueName: 'KPHB Indoor Stadium',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Request Received',
    raw: {
      'request_type': 'REFEREE_BOOKING',
      'booking_id': id,
      'sport_name': 'Cricket',
      'booked_by': customer,
      'booked_by_type': source,
      'fee': fee,
      'distance_km': 8.4,
      'duration_hours': 2,
      'display_time': '14:20',
      'status_label': 'Request Received',
      'can_accept': true,
      'can_reject': true,
      ...extraRaw,
    }..removeWhere((_, value) => value == null),
  );
}

RefereeMatchRequestResponse _extensionRequest({
  bool accepted = false,
}) {
  return _pendingRequest(
    id: 70,
    assignmentId: 700,
    source: 'partner',
    extraRaw: {
      'booking_id': 102,
      'original_booking_id': 101,
      'extension_of_booking_id': 101,
      'is_extension': true,
      'requested_extension_minutes': 30,
      'original_duration_minutes': 120,
      'total_confirmed_duration_minutes': 150,
      'extension_end_time': '19:30',
      'status_label': accepted ? 'Upcoming' : 'Request Received',
      if (accepted) 'can_accept': false,
      if (accepted) 'can_reject': false,
      if (accepted) 'can_start_extended_session': true,
      if (accepted) 'extension_start_deadline_at': '2026-10-12T19:45:00+05:30',
    },
  );
}

RefereeMatchRequestResponse _declinedRequest() {
  return _pendingRequest(
    id: 71,
    assignmentId: 710,
    source: 'partner',
    extraRaw: {
      'status_label': 'Declined',
      'declined_at': '2026-10-12T16:00:00+05:30',
      'declined_reason': 'I have another match scheduled.',
    },
  );
}

RefereeMatchRequestResponse _expiredRequest() {
  return _pendingRequest(
    id: 72,
    assignmentId: 720,
    source: 'partner',
    extraRaw: {
      'status_label': 'Expired',
      'expired_at': '2026-10-12T14:05:00+05:30',
    },
  );
}

Future<void> _pump(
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

Future<void> _precacheAvatar(WidgetTester tester) async {
  await tester.runAsync(() async {
    await precacheImage(
      const AssetImage(
        'assets/referee_booking/images/avatar_referee_photo.jpg',
        package: 'ui_kit',
      ),
      tester.element(find.byType(MaterialApp)),
    );
  });
  await tester.pump();
}

void main() {
  group('Incoming Requests (Figma 07)', () {
    testWidgets('renders real request card at exact 350x170 with x=20',
        (tester) async {
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture:
              Future.value([_pendingRequest(customer: 'Rahul Kumar')]),
        ),
      );

      expect(find.text('Incoming Requests'), findsOneWidget);
      expect(find.text('Rahul Kumar'), findsOneWidget);
      expect(find.text('SP-10245'), findsOneWidget);
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);

      final card = find.byKey(const ValueKey('booking_request_card_55'));
      expect(card, findsOneWidget);
      final size = tester.getSize(card);
      expect(size.width, closeTo(350, 0.1));
      expect(size.height, closeTo(170, 0.1));
      expect(tester.getTopLeft(card).dx, closeTo(20, 0.1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('extension card only when real extension fields exist',
        (tester) async {
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture: Future.value([_pendingRequest()]),
        ),
      );
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(find.byKey(const ValueKey('booking_extension_card_70')),
          findsNothing);
      expect(find.text('Extend Request'), findsNothing);

      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture: Future.value([
            _pendingRequest(),
            _extensionRequest(),
          ]),
        ),
      );
      expect(find.byKey(const ValueKey('booking_extension_card_70')),
          findsOneWidget);
      expect(find.text('Extend Request'), findsOneWidget);
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading shows shaped skeleton then content', (tester) async {
      final completer = Completer<List<RefereeMatchRequestResponse>>();
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        MaterialApp(
          theme: SportoTheme.darkTheme,
          home: IncomingRequestsScreen(requestsFuture: completer.future),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('requests_skeleton')), findsOneWidget);

      completer.complete([_pendingRequest()]);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('requests_skeleton')), findsNothing);
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty state is designed and offers refresh', (tester) async {
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture: Future.value(const []),
        ),
      );
      expect(find.text('No incoming requests'), findsOneWidget);
      expect(
        find.text('New booking and match requests will appear here.'),
        findsOneWidget,
      );
      final refresh = find.byKey(const ValueKey('requests_empty_refresh'));
      expect(refresh, findsOneWidget);
      expect(tester.getSize(refresh).height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });

    testWidgets('scoped error state retries and recovers', (tester) async {
      var fail = true;
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsLoader: () async {
            if (fail) throw Exception('network');
            return [_pendingRequest()];
          },
        ),
      );
      expect(find.text("Couldn't load requests"), findsOneWidget);
      final retry = find.byKey(const ValueKey('requests_retry_button'));
      expect(retry, findsOneWidget);
      expect(tester.getSize(retry).height, greaterThanOrEqualTo(44));

      fail = false;
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load requests"), findsNothing);
      expect(find.byKey(const ValueKey('booking_request_card_55')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('decline sheet selects reason and passes it to reject API',
        (tester) async {
      final calls = <({int id, String reason})>[];
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture: Future.value([_pendingRequest()]),
          declineRequest: (request, reason) async {
            calls.add((id: request.assignmentId ?? request.id, reason: reason));
          },
        ),
      );

      await tester.tap(find.byKey(const ValueKey('decline_request_55')));
      await tester.pumpAndSettle();
      expect(
          find.byKey(const ValueKey('decline_reason_sheet')), findsOneWidget);
      expect(find.text('Decline Booking'), findsOneWidget);
      expect(find.text('Select a reason'), findsOneWidget);
      expect(find.text("I'm unavailable on this date"), findsOneWidget);
      expect(find.text('Schedule conflict'), findsOneWidget);

      await tester.tap(find.text('Schedule conflict'));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('decline_submit_button')));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(calls.single.id, 550);
      expect(calls.single.reason, 'Schedule conflict');
      expect(find.byKey(const ValueKey('decline_reason_sheet')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Request Details (Figma 08 + variants)', () {
    testWidgets('pending details renders every region with real data',
        (tester) async {
      await _pump(tester, RequestDetailsScreen(request: _pendingRequest()));
      await _precacheAvatar(tester);

      expect(find.text('Request Details'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('SP-10245'), findsOneWidget);
      expect(find.text('by User'), findsOneWidget);
      expect(find.text('14:20'), findsOneWidget);
      expect(find.text('Booked by'), findsOneWidget);
      expect(find.text('Request Received'), findsWidgets);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(
          find.text('Hyderabad Corporate Cricket Tournament'), findsOneWidget);
      expect(find.text('KPHB Indoor Stadium'), findsOneWidget);
      expect(
          find.text('ABC Sports Arena, Madhapur, Hyderabad'), findsOneWidget);
      expect(find.text('8.4 km'), findsOneWidget);
      expect(find.text('Booking Details'), findsOneWidget);
      expect(find.text('Mon, 12 Oct'), findsOneWidget);
      expect(find.text('5:00 PM'), findsOneWidget);
      expect(find.text('2 hr 0 min'), findsOneWidget);
      expect(find.text('Booking Status'), findsOneWidget);
      expect(find.text('Expected Earnings'), findsOneWidget);
      expect(find.text('₹900'), findsOneWidget);
      expect(find.text('Referee Responsibilities'), findsOneWidget);
      expect(find.textContaining('Payment is released'), findsOneWidget);
      expect(
          find.byKey(const ValueKey('request_details_accept')), findsOneWidget);
      expect(find.byKey(const ValueKey('request_details_decline')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('pending details honours can_accept / can_reject flags',
        (tester) async {
      await _pump(
        tester,
        RequestDetailsScreen(
          request: _pendingRequest(
            extraRaw: {'can_accept': false, 'can_reject': true},
          ),
        ),
      );
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsOneWidget);

      await _pump(
        tester,
        RequestDetailsScreen(
          request: _pendingRequest(
            extraRaw: {'can_accept': true, 'can_reject': false},
          ),
        ),
      );
      expect(find.text('Accept'), findsOneWidget);
      expect(find.text('Decline'), findsNothing);

      await _pump(
        tester,
        RequestDetailsScreen(
          request: _pendingRequest(
            extraRaw: {'can_accept': false, 'can_reject': false},
          ),
        ),
      );
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('extension pending shows requested extension card',
        (tester) async {
      await _pump(tester, RequestDetailsScreen(request: _extensionRequest()));
      await _precacheAvatar(tester);

      expect(find.text('Booking Details'), findsNWidgets(2));
      expect(find.text('Requested Extend Session Duration'), findsOneWidget);
      expect(find.text('30:00'), findsOneWidget);
      expect(find.text('Remaining'), findsOneWidget);
      expect(find.text('Current Session Duration'), findsOneWidget);
      expect(find.text('02:00 hr'), findsOneWidget);
      expect(find.text('Total Session Duration'), findsOneWidget);
      expect(find.text('02:30:00 mins'), findsOneWidget);
      expect(find.text('Booking Location'), findsOneWidget);
      expect(find.text('Accept Extended Session'), findsOneWidget);
      expect(find.text('Decline'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('extension accepted shows confirmation and start CTA',
        (tester) async {
      var started = 0;
      await _pump(
        tester,
        RequestDetailsScreen(
          request: _extensionRequest(accepted: true),
          onStartExtendedSession: () => started++,
        ),
      );
      await _precacheAvatar(tester);

      expect(find.text('Match Details'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Extension Accepted!'), findsOneWidget);
      expect(find.text('Extension Confirmed'), findsOneWidget);
      expect(find.text('Extended Session Duration'), findsOneWidget);
      expect(find.text('30:00'), findsOneWidget);
      expect(find.textContaining('Start window closes at'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      final cta = find.byKey(const ValueKey('request_details_start_extended'));
      expect(cta, findsOneWidget);
      await tester.ensureVisible(cta);
      await tester.pumpAndSettle();
      await tester.tap(cta);
      await tester.pump();
      expect(started, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('declined state renders Figma 107 layout without actions',
        (tester) async {
      await _pump(tester, RequestDetailsScreen(request: _declinedRequest()));
      await _precacheAvatar(tester);

      expect(find.text('Booking Details'), findsOneWidget);
      expect(find.text('Declined'), findsOneWidget);
      expect(find.text('Decline Booking'), findsOneWidget);
      expect(find.text('Declined Reason by Referee'), findsOneWidget);
      expect(find.text('I have another match scheduled.'), findsOneWidget);
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('expired state renders Figma 14/109 layout without actions',
        (tester) async {
      await _pump(tester, RequestDetailsScreen(request: _expiredRequest()));
      await _precacheAvatar(tester);

      expect(find.text('Booking Details'), findsOneWidget);
      expect(find.text('Expired'), findsOneWidget);
      expect(find.text('Booking Expired'), findsOneWidget);
      expect(find.text('Request Expired'), findsOneWidget);
      expect(
        find.text(
          "This request expired because it wasn't accepted within the response time.",
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('The acceptance window for this booking has ended'),
        findsOneWidget,
      );
      expect(find.text('Accept'), findsNothing);
      expect(find.text('Decline'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Accept Booking (Figma 09)', () {
    testWidgets('renders exact accept confirmation content', (tester) async {
      await _pump(
        tester,
        AcceptBookingScreen(request: _pendingRequest()),
      );

      expect(find.text('ACCEPT BOOKING?'), findsOneWidget);
      expect(find.text('You are accepting:'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsNothing);
      expect(
          find.text('Hyderabad Corporate Cricket Tournament'), findsOneWidget);
      expect(find.text('KPHB Indoor Stadium'), findsNWidgets(2));
      expect(find.text('₹900'), findsOneWidget);
      expect(find.text('5:00 PM – 7:00 PM'), findsOneWidget);
      expect(find.text('Confirm Accept'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      final confirm = find.byKey(const ValueKey('accept_booking_confirm'));
      final cancel = find.byKey(const ValueKey('accept_booking_cancel'));
      expect(confirm, findsOneWidget);
      expect(cancel, findsOneWidget);
      expect(tester.getSize(confirm).height, greaterThanOrEqualTo(44));
      expect(tester.getSize(cancel).height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });
  });

  group('Booking Confirmed (Figma 10)', () {
    testWidgets('renders confirmation screen with real data', (tester) async {
      await _pump(
        tester,
        BookingConfirmedScreen(request: _pendingRequest()),
      );
      await _precacheAvatar(tester);

      expect(find.text('BOOKING CONFIRMED'), findsOneWidget);
      expect(
        find.text('Booking confirmed. It is now in your Upcoming bookings.'),
        findsOneWidget,
      );
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('SP-10245'), findsOneWidget);
      expect(find.text('by User'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(find.text('Fee'), findsOneWidget);
      expect(find.text('₹900'), findsOneWidget);
      expect(find.text('2 Hours'), findsOneWidget);
      expect(find.text('View Upcoming'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('No overflow at 390x844 and 360x800', () {
    testWidgets('all four screens fit both viewports', (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        await _pump(
          tester,
          IncomingRequestsScreen(
            requestsFuture: Future.value([
              _pendingRequest(),
              _extensionRequest(),
            ]),
          ),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: 'incoming @ $size');

        await _pump(
          tester,
          RequestDetailsScreen(request: _pendingRequest()),
          size: size,
        );
        await _precacheAvatar(tester);
        expect(tester.takeException(), isNull, reason: 'details @ $size');

        await _pump(
          tester,
          RequestDetailsScreen(request: _extensionRequest()),
          size: size,
        );
        expect(tester.takeException(), isNull,
            reason: 'extension details @ $size');

        await _pump(
          tester,
          RequestDetailsScreen(request: _expiredRequest()),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: 'expired @ $size');

        await _pump(
          tester,
          AcceptBookingScreen(request: _pendingRequest()),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: 'accept @ $size');

        await _pump(
          tester,
          BookingConfirmedScreen(request: _pendingRequest()),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: 'confirmed @ $size');
      }
    });

    testWidgets('decline sheet is scrollable and fits 360x800', (tester) async {
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture: Future.value([_pendingRequest()]),
          declineRequest: (_, __) async {},
        ),
        size: const Size(360, 800),
      );
      await tester.tap(find.byKey(const ValueKey('decline_request_55')));
      await tester.pumpAndSettle();
      expect(
          find.byKey(const ValueKey('decline_reason_sheet')), findsOneWidget);
      await tester.drag(
        find.byKey(const ValueKey('decline_reason_sheet')),
        const Offset(0, -260),
      );
      await tester.pumpAndSettle();
      expect(
          find.byKey(const ValueKey('decline_submit_button')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('390x844 Figma goldens', () {
    testWidgets('07 incoming requests 390', (tester) async {
      await _pump(
        tester,
        IncomingRequestsScreen(
          requestsFuture: Future.value([
            _pendingRequest(customer: 'Rahul Kumar', fee: 1500),
            _pendingRequest(
              id: 56,
              assignmentId: 560,
              customer: 'Rahul Kumar',
              source: 'partner',
              fee: 1500,
            ),
          ]),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/07_incoming_requests_390.png'),
      );
    });

    testWidgets('08 request details 390', (tester) async {
      await _pump(tester, RequestDetailsScreen(request: _pendingRequest()));
      await _precacheAvatar(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/08_request_details_390.png'),
      );
    });

    testWidgets('09 accept booking 390', (tester) async {
      await _pump(tester, AcceptBookingScreen(request: _pendingRequest()));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/09_accept_booking_390.png'),
      );
    });

    testWidgets('10 booking confirmed 390', (tester) async {
      await _pump(tester, BookingConfirmedScreen(request: _pendingRequest()));
      await _precacheAvatar(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/10_booking_confirmed_390.png'),
      );
    });
  });
}
