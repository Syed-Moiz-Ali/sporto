import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_app/features/matches/presentation/screens/booking_detail_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/booking_history_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/referee_scoring_tab_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/schedule_matches_screen.dart';
import 'package:referee_app/features/matches/presentation/widgets/booking_history/booking_history_helpers.dart';
import 'package:referee_app/features/matches/presentation/widgets/match_live_score.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

final DateTime _clock = DateTime(2026, 12, 15, 18, 0, 0);

// ---------------------------------------------------------------------------
// Real-shaped fixtures (only fields the backend actually returns).
// ---------------------------------------------------------------------------

RefereeMatchResponse _completedBooking({
  int id = 301,
  String status = 'COMPLETED',
  bool partner = true,
  int? fee = 800,
  List<String>? teams,
  String? groupReason,
}) {
  final teamA = teams?[0] ?? 'Hyd Highlanders';
  final teamB = teams?[1] ?? 'Delhi Warriors';
  return RefereeMatchResponse(
    id: id,
    matchNumber: 'SP-10245',
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    scheduledAt: '2026-12-14T20:00:00',
    venueName: 'KPHB Indoor Stadium',
    statusLabel: 'Completed',
    raw: {
      'request_type': 'REFEREE_BOOKING',
      'booking_status': status,
      'booking_source': partner ? 'partner' : 'user',
      'sport_name': 'Cricket',
      'team_a': {'name': teamA},
      'team_b': {'name': teamB},
      if (fee != null) 'fee': fee,
      'duration_hours': 2,
      'payment_status': 'SUCCESS',
      'earning_status': 'PAID',
      if (groupReason != null) 'decline_reason': groupReason,
    },
  );
}

RefereeMatchResponse _acceptedUpcoming({int id = 201}) {
  return RefereeMatchResponse(
    id: id,
    matchNumber: 'SP-10245',
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    scheduledAt: '2026-12-15T18:01:30',
    venueName: 'KPHB Indoor Stadium',
    location: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Confirmed',
    raw: const {
      'request_type': 'REFEREE_BOOKING',
      'booking_status': 'CONFIRMED',
      'booking_source': 'partner',
      'sport_name': 'Cricket',
      'team_a': {'name': 'Hyd Highlanders'},
      'team_b': {'name': 'Delhi Warriors'},
      'distance_km': 8.4,
      'duration_hours': 2,
      'fee': 800,
    },
  );
}

RefereeMatchResponse _declinedBooking({int id = 202}) {
  return RefereeMatchResponse(
    id: id,
    matchNumber: 'SP-10246',
    tournamentName: 'SPOTO Hyderabad Football League',
    scheduledAt: '2026-12-14T20:00:00',
    venueName: 'KPHB Indoor Stadium',
    statusLabel: 'Declined',
    raw: const {
      'request_type': 'REFEREE_BOOKING',
      'booking_status': 'DECLINED',
      'booking_source': 'partner',
      'sport_name': 'Cricket',
      'team_a': {'name': 'Zoto Warrior'},
      'team_b': {'name': 'Soto Snackers'},
      'fee': 800,
      'decline_reason': 'I have another match scheduled.',
    },
  );
}

RefereeMatchResponse _expiredBooking({int id = 203}) {
  return RefereeMatchResponse(
    id: id,
    matchNumber: 'SP-10247',
    tournamentName: 'SPOTO Hyderabad Football League',
    scheduledAt: '2026-12-14T20:00:00',
    venueName: 'KPHB Indoor Stadium',
    statusLabel: 'Expired',
    raw: const {
      'request_type': 'REFEREE_BOOKING',
      'booking_status': 'EXPIRED',
      'booking_source': 'partner',
      'sport_name': 'Cricket',
      'team_a': {'name': 'Zoto Warrior'},
      'team_b': {'name': 'Soto Snackers'},
      'fee': 800,
      'expiry_reason': 'Start window expired',
    },
  );
}

RefereeMatchResponse _groupedBooking({
  required int id,
  required bool extension,
}) {
  return RefereeMatchResponse(
    id: id,
    matchNumber: 'SP-10300',
    scheduledAt: '2026-12-14T18:00:00',
    venueName: 'KPHB Indoor Stadium',
    statusLabel: 'Completed',
    raw: {
      'request_type': 'REFEREE_BOOKING',
      'booking_status': 'COMPLETED',
      'sport_name': 'Cricket',
      'team_a': {'name': 'Hyd Highlanders'},
      'team_b': {'name': 'Delhi Warriors'},
      'fee': 900,
      if (extension) 'is_extension': true,
      if (extension) 'extension_of_booking_id': 401,
      'booking_group': {
        'booking_group_id': 401,
        'original_booking_id': 401,
        'active_service_booking_id': 402,
        'original_duration_minutes': 120,
        'extension_duration_minutes': 60,
        'total_confirmed_duration_minutes': 180,
      },
    },
  );
}

RefereeBookingSessionResponse _session({
  int bookingId = 201,
  int? matchId = 501,
  String status = 'NOT_STARTED',
  String bookingStatus = 'CONFIRMED',
  int? remainingSeconds,
  bool? canStartSession,
  bool? canStartExtendedSession,
  String? paymentStatus,
  String? earningStatus,
  String? refereeFee,
  String? totalAmount,
  String? currency,
  int? durationMinutes,
  String? startedAt,
  String? endedAt,
}) {
  return RefereeBookingSessionResponse(
    bookingId: bookingId,
    matchId: matchId,
    bookingStatus: bookingStatus,
    paymentStatus: paymentStatus,
    earningStatus: earningStatus,
    refereeFee: refereeFee,
    totalAmount: totalAmount,
    currency: currency,
    sessionStatus: status,
    remainingSeconds: remainingSeconds,
    canStartSession: canStartSession,
    canStartExtendedSession: canStartExtendedSession,
    durationMinutes: durationMinutes,
    startedAt: startedAt,
    endedAt: endedAt,
    scheduledStartAt: '2026-12-15T19:00:00',
    scheduledEndAt: '2026-12-15T21:00:00',
  );
}

Widget _app(Widget home) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: home,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(_app(home));
  await tester.pump();
  await tester.pump();
}

BookingHistoryScreen _history({
  Future<List<RefereeMatchResponse>>? future,
  Future<List<RefereeMatchResponse>> Function()? loader,
  BookingHistoryFilter initialFilter = BookingHistoryFilter.all,
  ValueChanged<RefereeMatchResponse>? onOpenBooking,
  ValueChanged<RefereeMatchResponse>? onStartBooking,
}) {
  return BookingHistoryScreen(
    bookingsFuture: future,
    bookingsLoader: loader,
    clock: () => _clock,
    initialFilter: initialFilter,
    onOpenBooking: onOpenBooking,
    onStartBooking: onStartBooking,
  );
}

RefereeScoreResponse _figmaScore({int matchId = 101}) {
  return RefereeScoreResponse.fromJson({
    'match': {'id': matchId, 'status': 2},
    'teams': [
      {'id': 1, 'team_name': 'Thunder Titans', 'players': []},
      {'id': 2, 'team_name': 'Royal Strikers', 'players': []},
    ],
    'scoring': {
      'enabled': true,
      'method': 'BALL_BY_BALL',
      'score': {
        'teams': {
          '1': {
            'score': 28,
            'wickets': 1,
            'legal_balls': 28,
            'overs': '4.4',
          },
          '2': {
            'score': 31,
            'wickets': 2,
            'legal_balls': 30,
            'overs': '5.0',
          },
        },
      },
      'runtime': {
        'state': 'LIVE',
        'current_over': 4,
        'current_ball': 4,
        'runs_required': 4,
        'current_striker': {'user_id': 11, 'name': 'Rahul'},
        'current_bowler': {'user_id': 22, 'name': 'Amit'},
      },
    },
  });
}

RefereeMatchResponse _liveScoringMatch() {
  return const RefereeMatchResponse(
    id: 101,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    roundName: 'Quarter Final',
    venueName: 'Hyderabad',
    statusLabel: 'Live',
    teamA: RefereeMatchTeam(id: 1, name: 'Thunder Titans', score: '28/1'),
    teamB: RefereeMatchTeam(id: 2, name: 'Royal Strikers', score: '31/2'),
  );
}

RefereeMatchResponse _scheduleUpcoming({
  int id = 102,
  String source = 'user',
}) {
  return RefereeMatchResponse(
    id: id,
    tournamentName: 'Hyderabad Corporate Cricket Tournament',
    matchNumber: 'SP-10245',
    scheduledAt: '2026-12-15T19:00:00',
    venueName: 'ABC Sports Arena, Madhapur, Hyderabad',
    statusLabel: 'Scheduled',
    canOfficiate: true,
    teamA: const RefereeMatchTeam(id: 3, name: 'Delhi Warriors'),
    teamB: const RefereeMatchTeam(id: 4, name: 'Hyd Highlanders'),
    raw: {
      'sport_name': 'Cricket',
      'booking_source': source,
      if (source == 'user') 'booked_by': 'Rahul Kumar',
      'duration_hours': 2,
      'distance_km': 8.4,
      'request_type': 'REFEREE_BOOKING',
    },
  );
}

RefereeMatchResponse _scheduleCompleted() {
  return const RefereeMatchResponse(
    id: 104,
    tournamentName: 'Hyderabad Super Cup',
    matchNumber: 'SP-10245',
    scheduledAt: '2026-12-14T20:00:00',
    venueName: 'KPHB Indoor Stadium',
    statusLabel: 'Completed',
    teamA: RefereeMatchTeam(id: 7, name: 'Delhi Warriors', score: '90/2'),
    teamB: RefereeMatchTeam(id: 8, name: 'Hyd Highlanders', score: '85/3'),
    raw: {
      'sport_name': 'Cricket',
      'booking_source': 'partner',
      'winner_team_name': 'Hyd Highlanders',
    },
  );
}

void main() {
  group('Booking History (Figma 100/101/103/106/108)', () {
    testWidgets('renders Figma header, real stats, tabs and real cards',
        (tester) async {
      final opened = <int>[];
      await _pump(
        tester,
        _history(
          future: Future.value([
            _completedBooking(),
            _acceptedUpcoming(),
            _declinedBooking(),
            _expiredBooking(),
          ]),
          onOpenBooking: (b) => opened.add(b.id),
        ),
      );

      expect(find.text('Booking History'), findsOneWidget);
      expect(
          find.byKey(const ValueKey('booking_history_back')), findsOneWidget);
      for (final label in const [
        'All',
        'Accepted',
        'Completed',
        'Declined',
        'Expired',
      ]) {
        expect(find.text(label), findsWidgets);
      }

      // Stats are derived from the real rows: 4 total, 1 completed,
      // 1 declined, earned = sum of completed fees (800).
      expect(
        find.byKey(const ValueKey('booking_history_stat_total')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking_history_stat_total')),
          matching: find.text('4'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking_history_stat_completed')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('booking_history_stat_earned')),
          matching: find.text('\u20B9800'),
        ),
        findsOneWidget,
      );

      expect(
        find.byKey(const ValueKey('booking_history_card_301')),
        findsOneWidget,
      );
      expect(find.text('Hyd Highlanders'), findsWidgets);
      expect(find.text('Delhi Warriors'), findsWidgets);
      expect(
        find.text('Reason: I have another match scheduled.'),
        findsOneWidget,
      );
      expect(find.text('Reason: Start window expired'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('booking_history_card_201')));
      await tester.pump();
      expect(opened, [201]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('filters All / Accepted / Completed / Declined / Expired',
        (tester) async {
      final started = <int>[];
      await _pump(
        tester,
        _history(
          future: Future.value([
            _completedBooking(),
            _acceptedUpcoming(),
            _declinedBooking(),
            _expiredBooking(),
          ]),
          onStartBooking: (b) => started.add(b.id),
        ),
      );

      await tester.tap(
        find.byKey(const ValueKey('booking_history_tab_accepted')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('booking_history_card_201')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('booking_history_card_301')),
        findsNothing,
      );
      expect(find.text('START MATCH'), findsOneWidget);
      expect(find.textContaining('Starts in'), findsOneWidget);
      expect(find.textContaining('00:01:30'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('booking_history_start_201')));
      await tester.pump();
      expect(started, [201]);

      await tester.tap(
        find.byKey(const ValueKey('booking_history_tab_completed')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('booking_history_card_301')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('booking_history_card_201')),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey('booking_history_tab_declined')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('booking_history_card_202')),
        findsOneWidget,
      );
      expect(
        find.text('Reason: I have another match scheduled.'),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('booking_history_tab_expired')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('booking_history_card_203')),
        findsOneWidget,
      );
      expect(find.text('Expired'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders real booking_group with both individual cards',
        (tester) async {
      await _pump(
        tester,
        _history(
          future: Future.value([
            _groupedBooking(id: 401, extension: false),
            _groupedBooking(id: 402, extension: true),
          ]),
        ),
      );

      expect(
        find.byKey(const ValueKey('booking_history_group_401')),
        findsOneWidget,
      );
      expect(find.text('Booking group #401'), findsOneWidget);
      expect(find.text('Original #401'), findsOneWidget);
      expect(find.text('Original 2 hr'), findsOneWidget);
      expect(find.text('Extension 1 hr'), findsOneWidget);
      expect(find.text('Total 3 hr'), findsOneWidget);
      expect(find.text('Active service #402'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('booking_history_card_401')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('booking_history_card_402')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('omits missing fields instead of fabricating them',
        (tester) async {
      final minimal = RefereeMatchResponse(
        id: 501,
        statusLabel: 'Completed',
        raw: const {},
      );
      await _pump(tester, _history(future: Future.value([minimal])));

      expect(
        find.byKey(const ValueKey('booking_history_card_501')),
        findsOneWidget,
      );
      expect(find.text('Booking #501'), findsOneWidget);
      expect(find.textContaining('Reason:'), findsNothing);
      expect(find.textContaining('km'), findsNothing);
      expect(find.textContaining('\u20B9'), findsNothing);
      expect(find.text('Cricket'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading skeleton then content', (tester) async {
      final completer = Completer<List<RefereeMatchResponse>>();
      await _pump(tester, _history(future: completer.future));

      expect(
        find.byKey(const ValueKey('booking_history_skeleton')),
        findsOneWidget,
      );
      expect(find.text('Booking History'), findsOneWidget);

      completer.complete([_completedBooking()]);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('booking_history_card_301')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('empty states per tab are designed', (tester) async {
      await _pump(tester, _history(future: Future.value(const [])));
      expect(find.text('No booking history yet'), findsOneWidget);
      expect(find.text('Refresh'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('booking_history_tab_accepted')),
      );
      await tester.pumpAndSettle();
      expect(find.text('No accepted bookings'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('booking_history_tab_declined')),
      );
      await tester.pumpAndSettle();
      expect(find.text('No declined bookings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('error card with Retry recovers via injected loader',
        (tester) async {
      var fail = true;
      await _pump(
        tester,
        _history(
          loader: () async {
            if (fail) throw Exception('network');
            return [_completedBooking()];
          },
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load booking history"), findsOneWidget);
      final retry = find.byKey(const ValueKey('booking_history_retry_button'));
      expect(tester.getSize(retry).height, greaterThanOrEqualTo(44));

      fail = false;
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load booking history"), findsNothing);
      expect(
        find.byKey(const ValueKey('booking_history_card_301')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('44px targets and no overflow at 390 and 360', (tester) async {
      for (final size in const [Size(390, 844), Size(360, 740)]) {
        await _pump(
          tester,
          _history(
            future: Future.value([
              _completedBooking(
                teams: const [
                  'Hyderabad Corporate Cricket Tournament XI',
                  'Delhi Warriors Cricket Club',
                ],
              ),
              _acceptedUpcoming(),
              _declinedBooking(),
              _expiredBooking(),
            ]),
          ),
          size: size,
        );

        final back = find.byKey(const ValueKey('booking_history_back'));
        expect(tester.getSize(back).width, greaterThanOrEqualTo(44));
        expect(tester.getSize(back).height, greaterThanOrEqualTo(44));

        for (final filter in BookingHistoryFilter.values) {
          final tab =
              find.byKey(ValueKey('booking_history_tab_${filter.name}'));
          final tabSize = tester.getSize(tab);
          expect(tabSize.height, greaterThanOrEqualTo(44), reason: '$filter');
          expect(tabSize.width, greaterThanOrEqualTo(44), reason: '$filter');
          await tester.tap(tab);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$filter at $size');
        }

        await tester.tap(
          find.byKey(const ValueKey('booking_history_tab_accepted')),
        );
        await tester.pumpAndSettle();
        final start = find.byKey(const ValueKey('booking_history_start_201'));
        expect(tester.getSize(start).height, greaterThanOrEqualTo(44));
      }
    });

    testWidgets('golden 100 booking history 390', (tester) async {
      await _pump(
        tester,
        _history(
          future: Future.value([
            _completedBooking(),
            _declinedBooking(),
            _expiredBooking(),
          ]),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/100_booking_history_390.png'),
      );
    });

    testWidgets('golden 101 booking history accepted 390', (tester) async {
      await _pump(
        tester,
        _history(
          future: Future.value([_acceptedUpcoming()]),
          initialFilter: BookingHistoryFilter.accepted,
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/101_booking_history_accepted_390.png'),
      );
    });
  });

  group('Booking Detail (36 Live / 37 Upcoming / 38 Completed)', () {
    BookingDetailData upcomingData({bool canStart = true}) {
      final booking = _acceptedUpcoming();
      return BookingDetailData(
        booking: booking,
        session: _session(
          bookingId: 201,
          matchId: 501,
          canStartSession: canStart,
          durationMinutes: 120,
          paymentStatus: 'SUCCESS',
          refereeFee: '1500',
          totalAmount: '1800',
          currency: 'INR',
        ),
      );
    }

    BookingDetailData liveData({int? remaining = 300}) {
      return BookingDetailData(
        booking: RefereeMatchResponse(
          id: 201,
          matchNumber: 'SP-10245',
          tournamentName: 'Hyderabad Corporate Cricket Tournament',
          scheduledAt: '2026-12-15T18:01:30',
          venueName: 'KPHB Indoor Stadium',
          location: 'ABC Sports Arena, Madhapur, Hyderabad',
          statusLabel: 'Ongoing',
          raw: const {
            'request_type': 'REFEREE_BOOKING',
            'booking_status': 'ONGOING',
            'booking_source': 'partner',
            'sport_name': 'Cricket',
            'team_a': {'name': 'Hyd Highlanders'},
            'team_b': {'name': 'Delhi Warriors'},
            'fee': 800,
          },
        ),
        session: _session(
          bookingId: 201,
          matchId: 501,
          status: 'STARTED',
          bookingStatus: 'ONGOING',
          remainingSeconds: remaining,
          canStartExtendedSession: true,
          durationMinutes: 120,
        ),
      );
    }

    BookingDetailData completedData({bool withPayment = true}) {
      final booking = withPayment
          ? _completedBooking()
          : RefereeMatchResponse(
              id: 301,
              matchNumber: 'SP-10245',
              scheduledAt: '2026-12-14T20:00:00',
              venueName: 'KPHB Indoor Stadium',
              statusLabel: 'Completed',
              raw: const {
                'request_type': 'REFEREE_BOOKING',
                'booking_status': 'COMPLETED',
              },
            );
      return BookingDetailData(
        booking: booking,
        session: withPayment
            ? _session(
                bookingId: 301,
                matchId: 501,
                status: 'ENDED',
                bookingStatus: 'COMPLETED',
                paymentStatus: 'SUCCESS',
                earningStatus: 'PAID',
                refereeFee: '1500',
                totalAmount: '1800',
                currency: 'INR',
                durationMinutes: 120,
                startedAt: '2026-12-14T20:00:00',
                endedAt: '2026-12-14T22:00:00',
              )
            : null,
      );
    }

    Widget detailScreen({
      Future<BookingDetailData>? future,
      Future<BookingDetailData> Function()? loader,
      VoidCallback? onStartSession,
      VoidCallback? onStartExtension,
      VoidCallback? onOpenSession,
      VoidCallback? onOpenScoring,
      VoidCallback? onOpenResult,
    }) {
      return BookingDetailScreen(
        bookingId: '201',
        payloadFuture: future,
        detailLoader: loader,
        clock: () => _clock,
        onStartSession: onStartSession,
        onStartExtension: onStartExtension,
        onOpenSession: onOpenSession,
        onOpenScoring: onOpenScoring,
        onOpenResult: onOpenResult,
      );
    }

    testWidgets('upcoming variant shows real fields and Start Session action',
        (tester) async {
      var started = 0;
      var openedSession = 0;
      await _pump(
        tester,
        detailScreen(
          future: Future.value(upcomingData()),
          onStartSession: () => started++,
          onOpenSession: () => openedSession++,
        ),
      );

      expect(find.text('Upcoming Booking'), findsOneWidget);
      expect(find.text('Accepted'), findsOneWidget);
      expect(
          find.text('Hyderabad Corporate Cricket Tournament'), findsOneWidget);
      expect(find.text('Hyd Highlanders'), findsOneWidget);
      expect(find.text('Delhi Warriors'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('booking_detail_timer')),
        findsOneWidget,
      );
      expect(find.text('01:30'), findsOneWidget);

      final start = find.byKey(const ValueKey('booking_detail_start_session'));
      expect(tester.getSize(start).height, greaterThanOrEqualTo(44));
      await tester.tap(start);
      await tester.pump();
      expect(started, 1);

      await tester
          .tap(find.byKey(const ValueKey('booking_detail_open_session')));
      await tester.pump();
      expect(openedSession, 1);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('upcoming without start permission shows honest waiting state',
        (tester) async {
      await _pump(
        tester,
        detailScreen(future: Future.value(upcomingData(canStart: false))),
      );

      expect(
        find.byKey(const ValueKey('booking_detail_start_session')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('booking_detail_open_session')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Start is not available yet'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('live variant shows real countdown and session actions',
        (tester) async {
      var scoring = 0;
      var session = 0;
      var extension = 0;
      await _pump(
        tester,
        detailScreen(
          future: Future.value(liveData()),
          onOpenScoring: () => scoring++,
          onOpenSession: () => session++,
          onStartExtension: () => extension++,
        ),
      );

      expect(find.text('Live Booking'), findsOneWidget);
      expect(find.text('Live'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      expect(find.text('Session ends in'), findsOneWidget);
      expect(find.text('Session Status'), findsOneWidget);

      await tester
          .tap(find.byKey(const ValueKey('booking_detail_open_scoring')));
      await tester.pump();
      expect(scoring, 1);

      await tester
          .tap(find.byKey(const ValueKey('booking_detail_start_extension')));
      await tester.pump();
      expect(extension, 1);

      await tester
          .tap(find.byKey(const ValueKey('booking_detail_open_session')));
      await tester.pump();
      expect(session, 1);

      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('live variant without remaining_seconds shows no fake timer',
        (tester) async {
      await _pump(
        tester,
        detailScreen(future: Future.value(liveData(remaining: null))),
      );
      expect(
        find.byKey(const ValueKey('booking_detail_timer')),
        findsNothing,
      );
      expect(
        find.text('No active service timer is available.'),
        findsOneWidget,
      );
    });

    testWidgets('completed variant shows payment/earnings and View Result',
        (tester) async {
      var openedResult = 0;
      await _pump(
        tester,
        detailScreen(
          future: Future.value(completedData()),
          onOpenResult: () => openedResult++,
        ),
      );

      expect(find.text('Completed Booking'), findsOneWidget);
      expect(find.text('Earnings & Payment'), findsOneWidget);
      expect(find.text('Referee Fee'), findsWidgets);
      expect(find.text('\u20B91,500'), findsOneWidget);
      expect(find.text('\u20B91,800'), findsOneWidget);
      expect(find.text('Payment Status'), findsOneWidget);
      expect(find.text('Earning Status'), findsOneWidget);
      expect(find.text('Paid'), findsWidgets);
      expect(find.text('Success'), findsNothing);

      await tester
          .tap(find.byKey(const ValueKey('booking_detail_view_result')));
      await tester.pump();
      expect(openedResult, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('completed without payment data shows honest unavailable note',
        (tester) async {
      await _pump(
        tester,
        detailScreen(future: Future.value(completedData(withPayment: false))),
      );
      expect(find.text('Completed Booking'), findsOneWidget);
      expect(
        find.text('Earnings and payment details are not available.'),
        findsOneWidget,
      );
      expect(find.textContaining('\u20B91,500'), findsNothing);
    });

    testWidgets(
        'shows original service review reason and recorded financial fields',
        (tester) async {
      final booking = _completedBooking();
      final session = RefereeBookingSessionResponse(
        bookingId: 301,
        matchId: 501,
        bookingStatus: 'COMPLETED',
        paymentStatus: 'SUCCESS',
        sessionStatus: 'ENDED',
        earningStatus: 'PAID',
        refereeFee: '1500',
        totalAmount: '1800',
        currency: 'INR',
        durationMinutes: 120,
        originalStartReviewReason: 'SERVICE_NOT_STARTED',
        actualEarningAmount: 800,
        refereeWalletCreditAmount: 800,
      );
      await _pump(
        tester,
        detailScreen(
          future: Future.value(
            BookingDetailData(booking: booking, session: session),
          ),
        ),
      );

      expect(
        find.text('Service not started - review required.'),
        findsOneWidget,
      );
      expect(find.text('Actual Earning'), findsOneWidget);
      expect(find.text('Wallet Credit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('declined variant shows real reason only', (tester) async {
      await _pump(
        tester,
        detailScreen(
          future: Future.value(
            BookingDetailData(booking: _declinedBooking()),
          ),
        ),
      );
      expect(find.text('Declined Booking'), findsOneWidget);
      expect(find.text('Declined'), findsOneWidget);
      expect(
        find.text('Reason: I have another match scheduled.'),
        findsOneWidget,
      );
      expect(find.text('Start Session'), findsNothing);
    });

    testWidgets('loading skeleton and error retry', (tester) async {
      final completer = Completer<BookingDetailData>();
      await _pump(tester, detailScreen(future: completer.future));
      expect(
        find.byKey(const ValueKey('booking_detail_skeleton')),
        findsOneWidget,
      );
      completer.complete(upcomingData());
      await tester.pumpAndSettle();
      expect(find.text('Upcoming Booking'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());

      var fail = true;
      await _pump(
        tester,
        detailScreen(
          loader: () async {
            if (fail) throw Exception('network');
            return upcomingData();
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load booking details"), findsOneWidget);
      final retry = find.byKey(const ValueKey('booking_detail_retry_button'));
      expect(tester.getSize(retry).height, greaterThanOrEqualTo(44));
      fail = false;
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(find.text('Upcoming Booking'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at 390 and 360 across variants', (tester) async {
      for (final size in const [Size(390, 844), Size(360, 740)]) {
        for (final data in [
          upcomingData(),
          liveData(),
          completedData(),
        ]) {
          await _pump(
            tester,
            detailScreen(future: Future.value(data)),
            size: size,
          );
          expect(tester.takeException(), isNull, reason: '$size');
          await tester.pumpWidget(const SizedBox.shrink());
        }
      }
    });

    testWidgets('golden 37 upcoming booking detail 390', (tester) async {
      await _pump(
        tester,
        detailScreen(future: Future.value(upcomingData())),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/37_booking_detail_390.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('golden 38 completed booking detail 390', (tester) async {
      await _pump(
        tester,
        detailScreen(future: Future.value(completedData())),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/38_booking_detail_390.png'),
      );
    });

    testWidgets('golden 36 live booking detail 390', (tester) async {
      await _pump(
        tester,
        detailScreen(future: Future.value(liveData())),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/36_booking_detail_390.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('Scoring / Matches tab Figma 39 / 48 / 86', () {
    setUp(() {
      MatchLiveScore.debugFetchOverride =
          (matchId) async => _figmaScore(matchId: matchId);
    });

    tearDown(() {
      MatchLiveScore.debugFetchOverride = null;
    });

    testWidgets('Figma 39 scoring tab renders real live card fields',
        (tester) async {
      await _pump(
        tester,
        RefereeScoringTabScreen(
          payloadFuture: Future.value([_liveScoringMatch()]),
          clock: () => _clock,
        ),
      );

      expect(find.text('Good Evening'), findsOneWidget);
      expect(find.text('Live Scoring'), findsOneWidget);
      expect(find.text('Quarter Final'), findsOneWidget);
      expect(find.text('4.4 Over'), findsOneWidget);
      expect(
        find.text('Hyderabad Corporate Cricket Tournament'),
        findsOneWidget,
      );
      expect(find.text('28/1'), findsOneWidget);
      expect(find.text('31/2'), findsOneWidget);
      expect(find.textContaining('Rahul'), findsOneWidget);
      expect(find.textContaining('Amit'), findsOneWidget);
      expect(find.textContaining('Need 4 Runs'), findsOneWidget);
      expect(find.text('Open Live Match'), findsOneWidget);
      final button = find.byKey(const ValueKey('open_live_match_btn'));
      expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Figma 39 scoring tab has no overflow at 390 and 360',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 740)]) {
        await _pump(
          tester,
          RefereeScoringTabScreen(
            payloadFuture: Future.value([_liveScoringMatch()]),
            clock: () => _clock,
          ),
          size: size,
        );
        expect(tester.takeException(), isNull, reason: '$size');
      }
    });

    testWidgets('Figma 48/86 matches tab renders upcoming and completed cards',
        (tester) async {
      await _pump(
        tester,
        ScheduleMatchesScreen(
          matchesFuture: Future.value([
            _scheduleUpcoming(),
            _scheduleCompleted(),
          ]),
          clock: () => _clock,
        ),
      );

      expect(find.text('Good Evening'), findsOneWidget);
      expect(find.text('Matches'), findsOneWidget);
      expect(find.text('Upcoming'), findsWidgets);
      expect(find.text('Completed'), findsWidgets);
      expect(
        find.byKey(const ValueKey('schedule_upcoming_card_102')),
        findsOneWidget,
      );
      expect(find.text('Rahul Kumar'), findsOneWidget);
      expect(find.text('START MATCH'), findsOneWidget);
      expect(find.textContaining('Starts in'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('schedule_tab_Completed')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('schedule_completed_card_104')),
        findsOneWidget,
      );
      expect(find.text('Hyd Highlanders'), findsOneWidget);
      expect(find.text('Winner'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('golden 39 scoring tab 390', (tester) async {
      await _pump(
        tester,
        RefereeScoringTabScreen(
          payloadFuture: Future.value([_liveScoringMatch()]),
          clock: () => _clock,
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/39_scoring_tab_390.png'),
      );
    });

    testWidgets('golden 48 matches tab 390', (tester) async {
      await _pump(
        tester,
        ScheduleMatchesScreen(
          matchesFuture: Future.value([_scheduleUpcoming()]),
          clock: () => _clock,
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/48_matches_tab_390.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('golden 86 matches completed 390', (tester) async {
      await _pump(
        tester,
        ScheduleMatchesScreen(
          matchesFuture: Future.value([_scheduleCompleted()]),
          clock: () => _clock,
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/86_matches_completed_390.png'),
      );
    });
  });
}
