import 'dart:async';

import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_app/app/router/app_router.dart';
import 'package:referee_app/features/matches/presentation/screens/booking_session_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/match_verification_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/start_match_screen.dart';
import 'package:referee_app/features/matches/presentation/widgets/verify/verify_chrome.dart';
import 'package:referee_app/features/matches/presentation/widgets/verify/verify_tokens.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

// ---------------------------------------------------------------------------
// Real-API-shaped fixtures (parsed through the production DTOs).
// ---------------------------------------------------------------------------

Map<String, dynamic> _partnerMatchJson(
        {int id = 501, String code = 'SP-10245'}) =>
    {
      'id': id,
      'match_code': code,
      'tournament_name': 'Hyderabad Corporate Cricket Tournament',
      'venue_name': 'KPHB Indoor Stadium',
      'location': 'ABC Sports Arena, Madhapur, Hyderabad',
      'scheduled_at': '2026-10-12T17:00:00',
      'match_date': '2026-10-12',
      'start_time': '17:00:00',
      'status': 1,
      'status_label': 'Upcoming',
      'booking_source': 'PARTNER',
      'booked_by_type': 'PARTNER',
      'customer_name': 'Suresh Reddy',
      'distance_km': 8.4,
      'duration_minutes': 120,
      'participants': {
        'team_a': {
          'id': 10,
          'name': 'Hyd Highlanders',
          'members': [
            {'user_id': 201, 'name': 'Shravan Prajapati', 'is_captain': true},
            {'user_id': 202, 'name': 'Rohit Sharma', 'is_captain': false},
          ],
        },
        'team_b': {
          'id': 11,
          'name': 'Delhi Warriors',
          'members': [
            {'user_id': 301, 'name': 'Kiran Varma', 'is_captain': true},
            {'user_id': 302, 'name': 'Sanny Reddy', 'is_captain': false},
          ],
        },
      },
    };

Map<String, dynamic> _independentMatchJson() => {
      'id': 4210,
      'match_code': 'SP-4210',
      'match_number': 1,
      'tournament_name': 'SPORTO QA Tournament',
      'venue_name': 'SPORTO QA Ground 4',
      'location': 'Kukatpally, Hyderabad',
      'scheduled_at': '2026-11-25T10:00:00+00:00',
      'match_date': '2026-11-25',
      'start_time': '10:00',
      'status': 1,
      'status_label': 'Upcoming',
      'participants': {
        'team_a': {
          'id': 21,
          'name': 'Team Alpha',
          'members': [
            {'user_id': 401, 'name': 'Alpha Captain', 'is_captain': true},
          ],
        },
        'team_b': {
          'id': 22,
          'name': 'Team Beta',
          'members': [
            {'user_id': 402, 'name': 'Beta Captain', 'is_captain': true},
          ],
        },
      },
    };

RefereeMatchResponse _match(Map<String, dynamic> json) =>
    RefereeMatchResponse.fromJson(json);

Map<String, dynamic> _readinessJson({
  String sessionStatus = 'NOT_STARTED',
  bool teamsVerified = true,
  bool groundReady = true,
  bool captainRequired = true,
  bool captainAVerified = false,
  bool captainBVerified = false,
  bool? captainComplete,
  bool canStartToss = false,
  bool canStartMatch = false,
  bool? serviceAuthorized = true,
  int? originalBookingId,
  int? activeServiceBookingId,
  bool activeServiceIsExtension = false,
  int? serviceRemainingSeconds,
  String? serverTime,
  int? remainingSeconds,
  bool includeFlags = true,
}) =>
    {
      'match_id': 501,
      'session_status': sessionStatus,
      'teams_verified': teamsVerified,
      'ground_ready': groundReady,
      'service_authorized': serviceAuthorized,
      if (captainRequired) 'captain_verification_required': true,
      if (originalBookingId != null) 'original_booking_id': originalBookingId,
      if (activeServiceBookingId != null)
        'active_service_booking_id': activeServiceBookingId,
      'active_service_is_extension': activeServiceIsExtension,
      if (serviceRemainingSeconds != null)
        'service_remaining_seconds': serviceRemainingSeconds,
      if (captainRequired)
        'captains': {
          'A': {
            'team_id': 10,
            'verified': captainAVerified,
            'verified_at':
                captainAVerified ? '2026-12-08T13:35:00+00:00' : null,
            'blocking_reason': null,
          },
          'B': {
            'team_id': 11,
            'verified': captainBVerified,
            'verified_at':
                captainBVerified ? '2026-12-08T13:36:00+00:00' : null,
            'blocking_reason': null,
          },
        },
      if (captainRequired)
        'captain_verification_complete':
            captainComplete ?? (captainAVerified && captainBVerified),
      if (includeFlags) 'can_start_toss': canStartToss,
      if (includeFlags) 'can_start_match': canStartMatch,
      if (serverTime != null) 'server_time': serverTime,
      if (remainingSeconds != null) 'remaining_seconds': remainingSeconds,
    };

Map<String, dynamic> _bookingSessionJson({
  required int bookingId,
  String bookingSource = 'PARTNER',
  String bookingStatus = 'CONFIRMED',
  String sessionStatus = 'NOT_STARTED',
  int? matchId,
  int? extensionOfBookingId,
  int? originalBookingId,
  int? durationMinutes,
  String? scheduledStartAt,
  String? scheduledEndAt,
  String? scheduledStartLocal,
  String? scheduledEndLocal,
  String? serverTime,
  int? remainingSeconds,
  bool? canStartSession,
  bool? canStartExtendedSession,
  String? extensionStartDeadlineAt,
  bool? extensionStartWindowOpen,
  bool? extensionParentServiceCompleted,
  bool? extensionStartWindowExpired,
  String? extensionStartReviewReason,
  String? startAuthorizationMethod,
  String? startedAt,
}) =>
    {
      'booking_id': bookingId,
      'booking_source': bookingSource,
      'booking_status': bookingStatus,
      'payment_status': 'SUCCESS',
      'session_status': sessionStatus,
      'match_id': matchId,
      'extension_of_booking_id': extensionOfBookingId,
      if (originalBookingId != null) 'original_booking_id': originalBookingId,
      'duration_minutes': durationMinutes,
      'scheduled_start_at': scheduledStartAt,
      'scheduled_end_at': scheduledEndAt,
      'scheduled_start_local': scheduledStartLocal,
      'scheduled_end_local': scheduledEndLocal,
      'server_time': serverTime,
      'remaining_seconds': remainingSeconds,
      if (canStartSession != null) 'can_start_session': canStartSession,
      if (canStartExtendedSession != null)
        'can_start_extended_session': canStartExtendedSession,
      if (extensionStartDeadlineAt != null)
        'extension_start_deadline_at': extensionStartDeadlineAt,
      if (extensionStartWindowOpen != null)
        'extension_start_window_open': extensionStartWindowOpen,
      if (extensionParentServiceCompleted != null)
        'extension_parent_service_completed': extensionParentServiceCompleted,
      if (extensionStartWindowExpired != null)
        'extension_start_window_expired': extensionStartWindowExpired,
      if (extensionStartReviewReason != null)
        'extension_start_review_reason': extensionStartReviewReason,
      if (startAuthorizationMethod != null)
        'start_authorization_method': startAuthorizationMethod,
      'started_at': startedAt,
    };

RefereeMatchSessionResponse _session(Map<String, dynamic> json) =>
    RefereeMatchSessionResponse.fromJson(json);

RefereeBookingSessionResponse _booking(Map<String, dynamic> json) =>
    RefereeBookingSessionResponse.fromJson(json);

Map<String, dynamic> _activeExtendedChildJson() => _bookingSessionJson(
      bookingId: 102,
      extensionOfBookingId: 101,
      bookingStatus: 'ONGOING',
      sessionStatus: 'STARTED',
      matchId: 501,
      durationMinutes: 30,
      scheduledStartAt: '2026-10-12T14:00:00+00:00',
      scheduledEndAt: '2026-10-12T14:30:00+00:00',
      scheduledStartLocal: '2026-10-12T19:30:00+05:30',
      scheduledEndLocal: '2026-10-12T19:30:00+05:30',
      serverTime: '2026-10-12T14:25:00+00:00',
      remainingSeconds: 300,
      canStartExtendedSession: false,
      startAuthorizationMethod: 'LINKED_EXTENSION_START',
      startedAt: '2026-10-12T14:20:00+00:00',
    );

Map<String, dynamic> _originalSessionJson({int durationMinutes = 120}) =>
    _bookingSessionJson(
      bookingId: 101,
      bookingStatus: 'COMPLETED',
      sessionStatus: 'ENDED',
      matchId: 501,
      durationMinutes: durationMinutes,
      scheduledStartAt: '2026-10-12T12:00:00+00:00',
      scheduledEndAt: '2026-10-12T14:00:00+00:00',
      scheduledStartLocal: '2026-10-12T17:30:00+05:30',
      scheduledEndLocal: '2026-10-12T19:30:00+05:30',
      serverTime: '2026-10-12T14:25:00+00:00',
      remainingSeconds: 0,
      canStartExtendedSession: false,
    );

Map<String, dynamic> _extensionPendingJson({
  bool canStart = true,
  bool? windowOpen = true,
  bool? parentCompleted,
  bool? windowExpired,
  String? reviewReason,
  String? deadlineAt = '2026-12-08T13:45:00+00:00',
  String? serverTime = '2026-12-08T13:40:00+00:00',
}) =>
    _bookingSessionJson(
      bookingId: 202,
      bookingSource: 'PARTNER',
      bookingStatus: 'CONFIRMED',
      sessionStatus: 'NOT_STARTED',
      extensionOfBookingId: 101,
      durationMinutes: 60,
      scheduledStartAt: '2026-12-08T13:30:00+00:00',
      scheduledEndAt: '2026-12-08T14:30:00+00:00',
      scheduledStartLocal: '2026-12-08T19:00:00+05:30',
      scheduledEndLocal: '2026-12-08T20:00:00+05:30',
      serverTime: serverTime,
      remainingSeconds: null,
      canStartSession: false,
      canStartExtendedSession: canStart,
      extensionStartDeadlineAt: deadlineAt,
      extensionStartWindowOpen: windowOpen,
      extensionParentServiceCompleted: parentCompleted,
      extensionStartWindowExpired: windowExpired,
      extensionStartReviewReason: reviewReason,
    );

// ---------------------------------------------------------------------------
// Fake remote datasource
// ---------------------------------------------------------------------------

_FakeRemote _activeExtensionRemote() {
  final remote = _FakeRemote()
    ..matchData = _match(_partnerMatchJson())
    ..readiness = _session(
      _readinessJson(
        sessionStatus: 'STARTED',
        captainAVerified: true,
        captainBVerified: true,
        serviceAuthorized: true,
        originalBookingId: 101,
        activeServiceBookingId: 102,
        activeServiceIsExtension: true,
        serviceRemainingSeconds: 300,
        serverTime: '2026-10-12T14:25:00+00:00',
        remainingSeconds: 300,
      ),
    );
  remote.bookingSessions = {
    '102': _booking(_activeExtendedChildJson()),
    '101': _booking(_originalSessionJson()),
  };
  return remote;
}

class _FakeRemote extends RefereeRemoteDataSource {
  _FakeRemote();

  RefereeMatchResponse? matchData;
  Object? matchError;
  Completer<void>? matchGate;

  RefereeMatchSessionResponse? readiness;
  RefereeMatchSessionResponse? sessionFallback;
  Object? readinessError;

  Map<String, RefereeBookingSessionResponse> bookingSessions = {};
  Object? bookingDetailsError = const FormatException('not configured');

  final List<String> calls = [];
  String? lastCaptainSlot;
  String? lastCaptainOtp;
  int? teamsVerifiedArg;
  int? groundReadyArg;
  bool? teamsVerifiedParam;
  bool? groundReadyParam;

  Future<RefereeMatchSessionResponse> Function(String slot, String otp)?
      captainHandler;
  Future<RefereeBookingSessionResponse> Function(int bookingId, String otp)?
      bookingOtpHandler;
  RefereeBookingSessionResponse? extensionResponse;
  Object? extensionError;
  RefereeMatchSessionResponse? verifyTeamsResponse;
  RefereeMatchSessionResponse? startResponse;

  @override
  Future<RefereeMatchResponse> showMyMatchData(Object matchId) async {
    calls.add('showMyMatchData:$matchId');
    if (matchGate != null) await matchGate!.future;
    if (matchError != null) throw matchError!;
    return matchData!;
  }

  @override
  Future<RefereeMatchSessionResponse> getMatchReadiness(Object matchId) async {
    calls.add('getMatchReadiness:$matchId');
    if (readinessError != null) throw readinessError!;
    if (readiness != null) return readiness!;
    throw StateError('no readiness');
  }

  @override
  Future<RefereeMatchSessionResponse> getMatchSession(Object matchId) async {
    calls.add('getMatchSession:$matchId');
    if (sessionFallback != null) return sessionFallback!;
    throw StateError('no session');
  }

  @override
  Future<RefereeMatchSessionResponse> verifyMatchTeams(
    Object matchId, {
    bool teamsVerified = true,
    bool groundReady = true,
  }) async {
    calls.add('verifyMatchTeams:$matchId');
    teamsVerifiedArg = teamsVerified ? 1 : 0;
    groundReadyArg = groundReady ? 1 : 0;
    teamsVerifiedParam = teamsVerified;
    groundReadyParam = groundReady;
    final response = verifyTeamsResponse ?? readiness;
    if (response != null) readiness = response;
    return response ?? _session(_readinessJson());
  }

  @override
  Future<RefereeMatchSessionResponse> verifyMatchCaptain(
    Object matchId, {
    required String teamSlot,
    required String otp,
  }) async {
    calls.add('verifyMatchCaptain:$matchId:$teamSlot');
    lastCaptainSlot = teamSlot;
    lastCaptainOtp = otp;
    final handler = captainHandler;
    if (handler != null) return handler(teamSlot, otp);
    return readiness ?? _session(_readinessJson());
  }

  @override
  Future<RefereeMatchSessionResponse> startMatchSession(
    Object matchId, {
    String? otp,
  }) async {
    calls.add('startMatchSession:$matchId');
    return startResponse ??
        _session(
            _readinessJson(sessionStatus: 'STARTED', captainRequired: false));
  }

  @override
  Future<RefereeBookingSessionResponse> getBookingSession(
    Object bookingId,
  ) async {
    calls.add('getBookingSession:$bookingId');
    final session = bookingSessions['$bookingId'];
    if (session == null) throw const FormatException('no booking session');
    return session;
  }

  @override
  Future<RefereeMatchResponse> getBookingDetails(Object bookingId) async {
    calls.add('getBookingDetails:$bookingId');
    if (bookingDetailsError != null) throw bookingDetailsError!;
    return matchData!;
  }

  @override
  Future<RefereeBookingSessionResponse> verifyBookingStartOtp(
    Object bookingId, {
    required String otp,
  }) async {
    calls.add('verifyBookingStartOtp:$bookingId');
    final handler = bookingOtpHandler;
    if (handler != null) return handler(bookingId as int, otp);
    return _booking(
      _bookingSessionJson(
        bookingId: bookingId as int,
        bookingStatus: 'ONGOING',
        sessionStatus: 'STARTED',
        canStartSession: false,
        remainingSeconds: 3600,
      ),
    );
  }

  @override
  Future<RefereeBookingSessionResponse> startExtendedSession(
    Object bookingId,
  ) async {
    calls.add('startExtendedSession:$bookingId');
    if (extensionError != null) throw extensionError!;
    return extensionResponse ??
        _booking(
          _bookingSessionJson(
            bookingId: bookingId as int,
            extensionOfBookingId: 101,
            bookingStatus: 'ONGOING',
            sessionStatus: 'STARTED',
            durationMinutes: 60,
            scheduledStartAt: '2026-12-08T13:30:00+00:00',
            scheduledEndAt: '2026-12-08T14:30:00+00:00',
            scheduledStartLocal: '2026-12-08T19:00:00+05:30',
            scheduledEndLocal: '2026-12-08T20:00:00+05:30',
            serverTime: '2026-12-08T13:40:00+00:00',
            remainingSeconds: 3000,
            canStartExtendedSession: false,
            startAuthorizationMethod: 'LINKED_EXTENSION_START',
          ),
        );
  }
}

// ---------------------------------------------------------------------------
// Pump helpers
// ---------------------------------------------------------------------------

Future<void> _setSize(
  WidgetTester tester,
  Size size, {
  bool disableAnimations = false,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpSimple(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 844),
  bool disableAnimations = false,
}) async {
  await _setSize(tester, size, disableAnimations: disableAnimations);
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      theme: SportoTheme.darkTheme,
      builder: disableAnimations
          ? (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  disableAnimations: true,
                ),
                child: child!,
              )
          : null,
      home: home,
    ),
  );
}

Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  required Widget Function() startBuilder,
  Size size = const Size(390, 844),
}) async {
  await _setSize(tester, size);
  final router = GoRouter(
    initialLocation: '/start',
    routes: [
      GoRoute(path: '/start', builder: (context, state) => startBuilder()),
      GoRoute(
        path: AppRouter.startMatchPath,
        builder: (context, state) =>
            const Scaffold(body: Text('START MATCH SCREEN')),
      ),
      GoRoute(
        path: AppRouter.conductTossPath,
        builder: (context, state) =>
            const Scaffold(body: Text('CONDUCT TOSS SCREEN')),
      ),
      GoRoute(
        path: AppRouter.liveScoringPath,
        builder: (context, state) =>
            const Scaffold(body: Text('LIVE SCORING SCREEN')),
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
  return router;
}

/// Pumps a few frames without advancing a full second (keeps countdowns stable).
Future<void> _pumpLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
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
  await tester.pump(const Duration(milliseconds: 20));
}

void main() {
  group('Verify Teams — independent tournament match', () {
    testWidgets(
        'MatchVerificationScreen shows roster verification and no Captain OTP',
        (tester) async {
      final remote = _FakeRemote()
        ..matchData = _match(_independentMatchJson())
        ..readiness = _session(
          _readinessJson(
            captainRequired: false,
            teamsVerified: false,
            groundReady: false,
            includeFlags: false,
          ),
        )
        ..verifyTeamsResponse = _session(
          _readinessJson(
            captainRequired: false,
            teamsVerified: true,
            groundReady: true,
            canStartMatch: true,
          ),
        );

      await _pumpRouter(
        tester,
        startBuilder: () => MatchVerificationScreen(
          matchId: '4210',
          remoteDataSource: remote,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verify Teams'), findsOneWidget);
      expect(find.text('SPORTO QA Tournament'), findsOneWidget);
      expect(find.text('Team Alpha'), findsNWidgets(2));
      expect(find.text('Team Beta'), findsNWidgets(2));
      expect(find.text('Roster Confirmed'), findsNWidgets(2));
      expect(find.text('Ground ready'), findsOneWidget);
      expect(find.text('Start Session?'), findsNothing);
      expect(find.byKey(const ValueKey('captain_otp_A')), findsNothing);
      expect(find.text('Teams Ready, Continue'), findsOneWidget);
      expect(find.textContaining('Confirm both team rosters'), findsOneWidget);

      await tester.tap(find.text('Roster Confirmed').at(0));
      await tester.pump();
      await tester.tap(find.text('Roster Confirmed').at(1));
      await tester.pump();
      await tester.tap(find.text('Ground ready'));
      await tester.pump();

      expect(find.textContaining('Confirm both team rosters'), findsNothing);
      await tester.ensureVisible(find.text('Teams Ready, Continue'));
      await tester.tap(find.text('Teams Ready, Continue'));
      await tester.pumpAndSettle();

      expect(remote.teamsVerifiedArg, 1);
      expect(remote.groundReadyArg, 1);
      expect(find.text('START MATCH SCREEN'), findsOneWidget);
      expect(
        remote.calls.where((c) => c.startsWith('verifyMatchCaptain')),
        isEmpty,
      );
    });

    testWidgets(
        'StartMatchScreen never shows Captain OTP for independent match',
        (tester) async {
      final remote = _FakeRemote()
        ..matchData = _match(_independentMatchJson())
        ..readiness = _session(
          _readinessJson(
            captainRequired: false,
            teamsVerified: true,
            groundReady: true,
            includeFlags: false,
          ),
        );

      await _pumpRouter(
        tester,
        startBuilder: () => StartMatchScreen(
          matchId: '4210',
          remoteDataSource: remote,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verify Teams'), findsOneWidget);
      expect(find.text('SPORTO QA Tournament'), findsOneWidget);
      expect(find.text('Start Session?'), findsNothing);
      expect(find.byKey(const ValueKey('captain_otp_A')), findsNothing);
      expect(find.byKey(const ValueKey('captain_otp_B')), findsNothing);
      expect(find.textContaining('Both OTPs are required'), findsNothing);
      expect(find.text('Toss required'), findsOneWidget);
      expect(find.text('Conduct Toss'), findsOneWidget);

      await tester.ensureVisible(find.text('Conduct Toss'));
      await tester.tap(find.text('Conduct Toss'));
      await tester.pumpAndSettle();
      expect(find.text('CONDUCT TOSS SCREEN'), findsOneWidget);
      expect(
        remote.calls.where((c) => c.startsWith('verifyMatchCaptain')),
        isEmpty,
      );
    });

    testWidgets(
        'StartMatchScreen independent match verifies readiness then starts without OTP',
        (tester) async {
      final remote = _FakeRemote()
        ..matchData = _match(_independentMatchJson())
        ..readiness = _session(
          _readinessJson(
            captainRequired: false,
            teamsVerified: false,
            groundReady: false,
            includeFlags: false,
          ),
        )
        ..verifyTeamsResponse = _session(
          _readinessJson(
            captainRequired: false,
            teamsVerified: true,
            groundReady: true,
            canStartMatch: true,
          ),
        )
        ..startResponse = _session(
          _readinessJson(
            captainRequired: false,
            sessionStatus: 'STARTED',
            includeFlags: false,
          ),
        );

      await _pumpRouter(
        tester,
        startBuilder: () => StartMatchScreen(
          matchId: '4210',
          remoteDataSource: remote,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Teams & ground not verified'), findsOneWidget);
      await tester.tap(find.text('Verify Teams & Ground'));
      await tester.pumpAndSettle();

      expect(remote.teamsVerifiedParam, isTrue);
      expect(remote.groundReadyParam, isTrue);
      expect(find.text('Ready to start'), findsOneWidget);
      expect(find.text('START MATCH'), findsOneWidget);

      await tester.tap(find.text('START MATCH'));
      await tester.pumpAndSettle();
      expect(find.text('LIVE SCORING SCREEN'), findsOneWidget);
    });
  });

  group('Captain OTP — Partner match', () {
    testWidgets('Team A and Team B verify via datasource and update readiness',
        (tester) async {
      var aVerified = false;
      var bVerified = false;
      final remote = _FakeRemote()
        ..matchData = _match(_partnerMatchJson())
        ..readiness = _session(_readinessJson());
      remote.captainHandler = (slot, otp) async {
        if (otp == '482730' && slot == 'A') aVerified = true;
        if (otp == '693205' && slot == 'B') bVerified = true;
        final updated = _session(
          _readinessJson(
            captainAVerified: aVerified,
            captainBVerified: bVerified,
            canStartMatch: aVerified && bVerified,
          ),
        );
        remote.readiness = updated;
        return updated;
      };

      await _pumpRouter(
        tester,
        startBuilder: () => StartMatchScreen(
          matchId: '501',
          remoteDataSource: remote,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start Session?'), findsOneWidget);
      expect(
        find.text(
          "Collect the 6-digit OTP from each team's representative and enter it below.",
        ),
        findsOneWidget,
      );
      expect(find.text('Hyd Highlanders'), findsOneWidget);
      expect(find.text('Delhi Warriors'), findsOneWidget);
      expect(
        find.text('Hyderabad Corporate Cricket Tournament'),
        findsNothing,
      );
      expect(find.textContaining('Shravan Prajapati'), findsOneWidget);
      expect(find.textContaining('Kiran Varma'), findsOneWidget);
      expect(find.text('Enter Otp to verify'), findsNWidgets(2));
      expect(find.text('Both OTPs are required'), findsOneWidget);
      expect(
        find.text(
          'The match can only start after both teams are successfully verified.',
        ),
        findsOneWidget,
      );
      expect(find.text('Verify OTP & Continue'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('captain_otp_A')),
        '482730',
      );
      await tester.pump();
      expect(find.text('Verify OTP'), findsOneWidget);
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();

      expect(remote.lastCaptainSlot, 'A');
      expect(remote.lastCaptainOtp, '482730');
      expect(find.text('Otp Verified'), findsOneWidget);
      expect(find.text('Enter Otp to verify'), findsOneWidget);
      expect(find.text('Both OTPs are required'), findsNothing);
      expect(find.text("Haven't received the OTP?"), findsOneWidget);
      // Figma 52: the match ticket appears once a captain is verified.
      expect(
        find.text('Hyderabad Corporate Cricket Tournament'),
        findsOneWidget,
      );
      expect(find.text('Hyd Highlanders'), findsNWidgets(2));

      await tester.enterText(
        find.byKey(const ValueKey('captain_otp_B')),
        '693205',
      );
      await tester.pump();
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();

      expect(remote.lastCaptainSlot, 'B');
      expect(remote.lastCaptainOtp, '693205');
      expect(find.text('Otp Verified'), findsNWidgets(2));
      expect(find.text('Ready to start'), findsOneWidget);
      expect(find.text('Verify OTP & Start Match'), findsOneWidget);

      await tester.ensureVisible(find.text('Verify OTP & Start Match'));
      await tester.tap(find.text('Verify OTP & Start Match'));
      await tester.pumpAndSettle();
      expect(find.text('LIVE SCORING SCREEN'), findsOneWidget);
    });

    testWidgets('shows invalid, expired and exhausted server errors inline',
        (tester) async {
      final remote = _FakeRemote()
        ..matchData = _match(_partnerMatchJson())
        ..readiness = _session(_readinessJson());
      remote.captainHandler = (slot, otp) async {
        if (otp == '000000') {
          throw const SportoApiException('Invalid captain OTP.',
              statusCode: 422);
        }
        if (otp == '111111') {
          throw const SportoApiException(
            'The captain OTP has expired. Request a new code in the User app.',
            statusCode: 409,
          );
        }
        if (otp == '222222') {
          throw const SportoApiException(
            'Captain OTP attempts are exhausted. Request a new code after expiry.',
            statusCode: 429,
          );
        }
        throw const SportoApiException('Invalid captain OTP.', statusCode: 422);
      };

      await _pumpSimple(
        tester,
        StartMatchScreen(matchId: '501', remoteDataSource: remote),
      );
      await tester.pumpAndSettle();

      final field = find.byKey(const ValueKey('captain_otp_A'));

      await tester.enterText(field, '000000');
      await tester.pump();
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();
      expect(find.text('Invalid captain OTP.'), findsOneWidget);
      expect(find.text('Otp Verified'), findsNothing);

      await tester.enterText(field, '111111');
      await tester.pump();
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'The captain OTP has expired. Request a new code in the User app.',
        ),
        findsOneWidget,
      );
      expect(find.text('Otp Verified'), findsNothing);

      await tester.enterText(field, '222222');
      await tester.pump();
      await tester.tap(find.text('Verify OTP'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Captain OTP attempts are exhausted. Request a new code after expiry.',
        ),
        findsOneWidget,
      );
      expect(find.text('Otp Verified'), findsNothing);
    });

    testWidgets('CTA stays disabled until readiness flags allow start/toss',
        (tester) async {
      Future<void> pumpWith(Map<String, dynamic> json) async {
        final remote = _FakeRemote()
          ..matchData = _match(_partnerMatchJson())
          ..readiness = _session(json);
        await _pumpSimple(
          tester,
          StartMatchScreen(matchId: '501', remoteDataSource: remote),
        );
        await tester.pumpAndSettle();
      }

      // Both captains verified, but neither Toss nor Match Start allowed.
      await pumpWith(_readinessJson(
        captainAVerified: true,
        captainBVerified: true,
        canStartMatch: false,
        canStartToss: false,
      ));
      expect(find.text('Match Start locked'), findsOneWidget);
      expect(find.text('Verify OTP & Continue'), findsOneWidget);
      await tester.tap(find.text('Verify OTP & Continue'));
      await tester.pump();
      expect(find.text('LIVE SCORING SCREEN'), findsNothing);
      expect(find.text('CONDUCT TOSS SCREEN'), findsNothing);

      // captain_verification_complete=false blocks even if flags disagree.
      await pumpWith(_readinessJson(
        captainAVerified: true,
        captainBVerified: true,
        captainComplete: false,
        canStartMatch: true,
      ));
      expect(find.text('Captain verification incomplete'), findsOneWidget);
      expect(find.text('Verify OTP & Start Match'), findsNothing);

      // Service cutoff/unauthorized blocks.
      await pumpWith(_readinessJson(
        captainAVerified: true,
        captainBVerified: true,
        canStartMatch: true,
        serviceAuthorized: false,
      ));
      expect(find.text('Service not active'), findsOneWidget);
      expect(find.text('Verify OTP & Start Match'), findsNothing);

      // can_start_toss allows the Toss action.
      final tossRemote = _FakeRemote()
        ..matchData = _match(_partnerMatchJson())
        ..readiness = _session(_readinessJson(
          captainAVerified: true,
          captainBVerified: true,
          canStartToss: true,
          canStartMatch: false,
        ));
      await _pumpRouter(
        tester,
        startBuilder: () => StartMatchScreen(
          matchId: '501',
          remoteDataSource: tossRemote,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Continue to Toss'), findsOneWidget);
      await tester.ensureVisible(find.text('Continue to Toss'));
      await tester.tap(find.text('Continue to Toss'));
      await tester.pumpAndSettle();
      expect(find.text('CONDUCT TOSS SCREEN'), findsOneWidget);
      expect(
        tossRemote.calls.where((c) => c.startsWith('startMatchSession')),
        isEmpty,
      );
    });
  });

  group('Extension / Session timer — BookingSessionScreen', () {
    testWidgets('starts extension only when allowed and shows server timer',
        (tester) async {
      final childPending = _booking(_extensionPendingJson(
        canStart: true,
        parentCompleted: false,
      ));
      final original = _booking(_originalSessionJson());
      final startedChild = _booking(
        _bookingSessionJson(
          bookingId: 202,
          extensionOfBookingId: 101,
          bookingStatus: 'ONGOING',
          sessionStatus: 'STARTED',
          durationMinutes: 60,
          scheduledStartAt: '2026-12-08T13:30:00+00:00',
          scheduledEndAt: '2026-12-08T14:30:00+00:00',
          scheduledStartLocal: '2026-12-08T19:00:00+05:30',
          scheduledEndLocal: '2026-12-08T20:00:00+05:30',
          serverTime: '2026-12-08T13:40:00+00:00',
          remainingSeconds: 3000,
          canStartExtendedSession: false,
          startAuthorizationMethod: 'LINKED_EXTENSION_START',
        ),
      );
      final remote = _FakeRemote()
        ..bookingSessions = {'202': childPending, '101': original}
        ..extensionResponse = startedChild;

      await _pumpSimple(
        tester,
        BookingSessionScreen(bookingId: '202', remoteDataSource: remote),
      );
      await _pumpLoaded(tester);

      expect(find.text('Session Details'), findsOneWidget);
      expect(find.text('Extension Session'), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      expect(find.text('Start Extended Session'), findsOneWidget);
      expect(
        find.text('No OTP is required to start the extension.'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('04:59'), findsOneWidget);

      await tester.ensureVisible(find.text('Start Extended Session'));
      await tester.tap(find.text('Start Extended Session'));
      await _pumpLoaded(tester);

      expect(remote.calls.contains('startExtendedSession:202'), isTrue);
      expect(find.text('Start Extended Session'), findsNothing);
      expect(find.text('Your Extended Session Active'), findsOneWidget);
      expect(find.text('50:00 mins', findRichText: true), findsOneWidget);
      expect(find.text('02:00 hr'), findsOneWidget);
      expect(find.text('03:00:00 mins'), findsOneWidget);
      expect(find.text('Session ends at 8:00 PM'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('explains disabled extension states and never calls API',
        (tester) async {
      final cases = <(Map<String, dynamic>, String)>[
        (
          _extensionPendingJson(
            canStart: false,
            windowOpen: false,
            deadlineAt: null,
            serverTime: null,
          ),
          'The extension start window is not open yet.',
        ),
        (
          _extensionPendingJson(
            canStart: false,
            windowExpired: true,
            deadlineAt: null,
            serverTime: null,
          ),
          'The extension start window has expired.',
        ),
        (
          _extensionPendingJson(
            canStart: false,
            parentCompleted: false,
            deadlineAt: null,
            serverTime: null,
          ),
          'The parent session must be completed before this extension starts.',
        ),
        (
          _extensionPendingJson(
            canStart: false,
            reviewReason: 'MISSED_START_WINDOW',
            deadlineAt: null,
            serverTime: null,
          ),
          'The extension start window was missed. Review is required.',
        ),
      ];

      for (final (json, expectedMessage) in cases) {
        final remote = _FakeRemote()..bookingSessions = {'202': _booking(json)};
        await _pumpSimple(
          tester,
          BookingSessionScreen(bookingId: '202', remoteDataSource: remote),
        );
        await tester.pumpAndSettle();

        expect(find.text('Start Extended Session'), findsOneWidget);
        expect(find.text(expectedMessage), findsOneWidget);
        await tester.tap(find.text('Start Extended Session'));
        await tester.pump();
        expect(
          remote.calls.where((c) => c.startsWith('startExtendedSession')),
          isEmpty,
        );
      }
    });

    testWidgets(
        'dynamic remaining_seconds counts down, clamps at 0 and disposes',
        (tester) async {
      final active = _booking(
        _bookingSessionJson(
          bookingId: 101,
          bookingStatus: 'ONGOING',
          sessionStatus: 'STARTED',
          durationMinutes: 120,
          scheduledStartAt: '2026-10-12T12:00:00+00:00',
          scheduledEndAt: '2026-10-12T14:00:00+00:00',
          scheduledEndLocal: '2026-10-12T19:30:00+05:30',
          serverTime: '2026-10-12T13:57:55+00:00',
          remainingSeconds: 125,
          canStartSession: false,
        ),
      );
      final remote = _FakeRemote()..bookingSessions = {'101': active};

      await _pumpSimple(
        tester,
        BookingSessionScreen(bookingId: '101', remoteDataSource: remote),
      );
      await _pumpLoaded(tester);

      expect(find.text('Your Session has been started'), findsOneWidget);
      expect(find.text('02:05'), findsOneWidget);
      expect(find.text('Remaining'), findsOneWidget);
      expect(find.text('Session ends at 7:30 PM'), findsNothing);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('02:04'), findsOneWidget);

      await tester.pump(const Duration(seconds: 130));
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('Session ended'), findsOneWidget);

      // Remounting and disposing mid-countdown must cancel the timer cleanly.
      await _pumpSimple(
        tester,
        BookingSessionScreen(bookingId: '101', remoteDataSource: remote),
      );
      await _pumpLoaded(tester);
      expect(find.text('02:05'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('original booking shows Start OTP when can_start_session',
        (tester) async {
      final original = _booking(
        _bookingSessionJson(
          bookingId: 101,
          bookingStatus: 'CONFIRMED',
          sessionStatus: 'NOT_STARTED',
          durationMinutes: 120,
          canStartSession: true,
          scheduledStartAt: '2026-10-12T12:00:00+00:00',
          scheduledEndAt: '2026-10-12T14:00:00+00:00',
        ),
      );
      final remote = _FakeRemote()..bookingSessions = {'101': original};

      await _pumpSimple(
        tester,
        BookingSessionScreen(bookingId: '101', remoteDataSource: remote),
      );
      await tester.pumpAndSettle();

      expect(find.text('Start Extended Session'), findsNothing);
      expect(find.text('START SESSION (START OTP)'), findsOneWidget);
      expect(find.text('CONDUCT TOSS'), findsOneWidget);
      expect(find.text('VERIFY TOSS OTP'), findsNothing);
    });

    testWidgets('original booking without Start eligibility offers Toss only',
        (tester) async {
      final original = _booking(
        _bookingSessionJson(
          bookingId: 101,
          bookingStatus: 'CONFIRMED',
          sessionStatus: 'NOT_STARTED',
          durationMinutes: 120,
          canStartSession: false,
          scheduledStartAt: '2026-10-12T12:00:00+00:00',
          scheduledEndAt: '2026-10-12T14:00:00+00:00',
        ),
      );
      final remote = _FakeRemote()..bookingSessions = {'101': original};

      await _pumpSimple(
        tester,
        BookingSessionScreen(bookingId: '101', remoteDataSource: remote),
      );
      await tester.pumpAndSettle();

      expect(find.text('START SESSION (START OTP)'), findsNothing);
      expect(find.text('CONDUCT TOSS'), findsOneWidget);
      expect(find.text('VERIFY TOSS OTP'), findsNothing);
    });
  });

  group('Verify Teams — active extension + goldens', () {
    testWidgets(
        'shows real extended-session timer, durations, customer, venue and no mock copy',
        (tester) async {
      final remote = _activeExtensionRemote();
      await _pumpSimple(
        tester,
        MatchVerificationScreen(matchId: '501', remoteDataSource: remote),
      );
      await _pumpLoaded(tester);

      expect(find.text('Verify Teams'), findsOneWidget);
      expect(find.text('Your Extended Session Active'), findsOneWidget);
      expect(find.text('05:00 mins', findRichText: true), findsOneWidget);
      expect(find.text('Session ends at 7:30 PM'), findsOneWidget);
      expect(find.text('02:00 hr'), findsOneWidget);
      expect(find.text('02:30:00 mins'), findsOneWidget);
      expect(find.text('Suresh Reddy'), findsOneWidget);
      expect(find.text('KPHB Indoor Stadium'), findsOneWidget);
      expect(
        find.text('ABC Sports Arena, Madhapur, Hyderabad'),
        findsOneWidget,
      );
      expect(find.text('8.4 km'), findsOneWidget);
      expect(find.text('Booking Details'), findsOneWidget);
      expect(find.text('Start Session?'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.pump(const Duration(seconds: 1));
      expect(find.text('04:59 mins', findRichText: true), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('golden 18_verify_teams_390', (tester) async {
      final remote = _activeExtensionRemote();
      await _pumpSimple(
        tester,
        MatchVerificationScreen(matchId: '501', remoteDataSource: remote),
      );
      await _pumpLoaded(tester);
      await _precacheAvatar(tester);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/18_verify_teams_390.png'),
      );
    });

    testWidgets('golden 21_start_session_390', (tester) async {
      final remote = _FakeRemote()
        ..matchData = _match(_partnerMatchJson())
        ..readiness = _session(
          _readinessJson(captainAVerified: false, captainBVerified: false),
        );
      await _pumpSimple(
        tester,
        StartMatchScreen(matchId: '501', remoteDataSource: remote),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/21_start_session_390.png'),
      );
    });
  });

  group('States, targets and responsive sizes', () {
    testWidgets('loading skeleton honors disableAnimations and error retries',
        (tester) async {
      final remote = _FakeRemote()
        ..matchGate = Completer<void>()
        ..matchData = _match(_partnerMatchJson())
        ..readiness = _session(_readinessJson());

      await _pumpSimple(
        tester,
        MatchVerificationScreen(matchId: '501', remoteDataSource: remote),
        disableAnimations: true,
      );
      await tester.pump();
      expect(find.byType(VerifySkeleton), findsOneWidget);
      expect(tester.takeException(), isNull);

      remote.matchGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(VerifySkeleton), findsNothing);

      final failing = _FakeRemote()
        ..matchError = const FormatException('Network unavailable.');
      await _pumpSimple(
        tester,
        MatchVerificationScreen(matchId: '501', remoteDataSource: failing),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unable to load details'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      failing.matchError = null;
      failing.matchData = _match(_partnerMatchJson());
      failing.readiness = _session(_readinessJson());
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Verify Teams'), findsOneWidget);
    });

    testWidgets('renders without overflow at 390x844 and 360x800',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        final active = _activeExtensionRemote();
        await _pumpSimple(
          tester,
          MatchVerificationScreen(matchId: '501', remoteDataSource: active),
          size: size,
        );
        await _pumpLoaded(tester);
        expect(tester.takeException(), isNull, reason: 'Verify Teams at $size');

        final captain = _FakeRemote()
          ..matchData = _match(_partnerMatchJson())
          ..readiness = _session(_readinessJson());
        await _pumpSimple(
          tester,
          StartMatchScreen(matchId: '501', remoteDataSource: captain),
          size: size,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'Start Match at $size');

        final extension = _FakeRemote()
          ..bookingSessions = {
            '202': _booking(_extensionPendingJson()),
          };
        await _pumpSimple(
          tester,
          BookingSessionScreen(bookingId: '202', remoteDataSource: extension),
          size: size,
        );
        await _pumpLoaded(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Booking Session at $size',
        );
      }
    });

    testWidgets('interactive controls meet 44px targets and semantics labels',
        (tester) async {
      final remote = _activeExtensionRemote();
      await _pumpSimple(
        tester,
        MatchVerificationScreen(matchId: '501', remoteDataSource: remote),
      );
      await _pumpLoaded(tester);

      final back = tester.getSize(find.bySemanticsLabel('Back'));
      expect(back.width, greaterThanOrEqualTo(44));
      expect(back.height, greaterThanOrEqualTo(44));

      final call = tester.getSize(find.bySemanticsLabel('Call Suresh Reddy'));
      expect(call.width, greaterThanOrEqualTo(44));
      expect(call.height, greaterThanOrEqualTo(44));

      final helpRemote = _FakeRemote()
        ..matchData = _match(_partnerMatchJson())
        ..readiness = _session(_readinessJson());
      await _pumpSimple(
        tester,
        StartMatchScreen(matchId: '501', remoteDataSource: helpRemote),
      );
      await tester.pumpAndSettle();
      final cta =
          tester.getSize(find.bySemanticsLabel('Verify OTP & Continue'));
      expect(cta.height, greaterThanOrEqualTo(44));
      final otpVerify = tester.getSize(
        find.bySemanticsLabel('Verify Team A OTP'),
      );
      expect(otpVerify.height, greaterThanOrEqualTo(44));
      final trouble = tester.getSize(
        find.bySemanticsLabel('Having trouble? Contact the teams'),
      );
      expect(trouble.height, greaterThanOrEqualTo(44));
    });
  });

  group('Formatting helpers', () {
    test('countdown and duration formats clamp and never invent values', () {
      expect(formatCountdown(300), '05:00');
      expect(formatCountdown(125), '02:05');
      expect(formatCountdown(0), '00:00');
      expect(formatCountdown(-10), '00:00');
      expect(formatCountdown(3661), '01:01:01');
      expect(formatDurationHrCompact(120), '02:00 hr');
      expect(formatDurationHrCompact(null), isNull);
      expect(formatTotalDurationMinutes(150), '02:30:00 mins');
      expect(formatDurationLabel(120), '2 hr 0 min');
      expect(formatIsoTime(null, localIso: '2026-10-12T19:30:00+05:30'),
          '7:30 PM');
    });
  });
}
