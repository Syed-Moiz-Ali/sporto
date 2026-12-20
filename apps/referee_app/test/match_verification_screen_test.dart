import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_app/features/matches/presentation/screens/match_verification_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/start_match_screen.dart';
import 'package:referee_app/features/matches/presentation/widgets/before_toss_widgets.dart';
import 'package:shared_domain/shared_domain.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final dummyMatch = CricketMatchEntity(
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

  Widget createDetailsWidget() {
    return MaterialApp(
      theme: SportoTheme.darkTheme,
      home: MatchVerificationScreen(
        match: dummyMatch,
        matchId: dummyMatch.id,
      ),
    );
  }

  Widget createStartWidget({String sourceLabel = 'by User'}) {
    final data = BeforeTossMatch.fromEntity(dummyMatch);
    return MaterialApp(
      theme: SportoTheme.darkTheme,
      home: StartMatchScreen(
        offline: true,
        match: BeforeTossMatch(
          tournament: data.tournament,
          venue: data.venue,
          location: data.location,
          teamA: data.teamA,
          teamB: data.teamB,
          sport: data.sport,
          code: data.code,
          sourceLabel: sourceLabel,
          dateText: data.dateText,
          startTimeText: data.startTimeText,
          durationText: data.durationText,
          expectedOtp: data.expectedOtp,
          matchId: data.matchId,
        ),
      ),
    );
  }

  group('Before Toss — Verify Teams (entity flow)', () {
    testWidgets('renders rebuilt header, match info and CTA', (tester) async {
      await tester.pumpWidget(createDetailsWidget());
      await tester.pumpAndSettle();

      expect(find.text('Match Details'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('SP-20481'), findsOneWidget);
      expect(find.text('by Partner'), findsOneWidget);
      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('Asia Cup 2026'), findsOneWidget);
      expect(find.text('Delhi Warriors'), findsOneWidget);
      expect(find.text('Hyd Highlanders'), findsOneWidget);
      expect(find.text('Vs'), findsOneWidget);
      expect(find.text('START MATCH'), findsOneWidget);
      expect(find.text('Start Session?'), findsNothing);
    });

    testWidgets('renders without overflow on 390x844 and 360x800',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createDetailsWidget());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });

  testWidgets(
      'START MATCH goes to StartMatchScreen OTP gate in the entity flow',
      (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => MatchVerificationScreen(
            match: dummyMatch,
            matchId: dummyMatch.id,
          ),
        ),
        GoRoute(
          path: '/start-match',
          builder: (context, state) =>
              const Scaffold(body: Text('START MATCH OTP GATE')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
        theme: SportoTheme.darkTheme,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('START MATCH'));
    await tester.pumpAndSettle();

    expect(find.text('START MATCH OTP GATE'), findsOneWidget);
  });

  group('Before Toss — StartMatchScreen (no live API session)', () {
    testWidgets('renders honest readiness-unavailable state with no OTP inputs',
        (tester) async {
      await tester.pumpWidget(createStartWidget());
      await tester.pumpAndSettle();

      expect(find.text('Verify Teams'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('SP-20481'), findsOneWidget);
      expect(find.text('Asia Cup 2026'), findsOneWidget);
      expect(find.text('Readiness unavailable'), findsOneWidget);
      expect(find.text('START MATCH'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Start Session?'), findsNothing);
      expect(find.bySemanticsLabel('Back'), findsOneWidget);
    });

    testWidgets('renders without overflow on 390x844 and 360x800',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createStartWidget(sourceLabel: 'by Partner'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });
}
