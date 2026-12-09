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
    scheduledTime: DateTime.now().add(const Duration(hours: 2, minutes: 15)),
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

  Widget createStartWidget({
    String? expectedOtp,
    String sourceLabel = 'by User',
  }) {
    final data = BeforeTossMatch.fromEntity(dummyMatch);
    return MaterialApp(
      theme: SportoTheme.darkTheme,
      home: StartMatchScreen(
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
          expectedOtp: expectedOtp,
          matchId: data.matchId,
        ),
      ),
    );
  }

  group('Before Toss — Match Details (Figma 01)', () {
    testWidgets('renders header, match card and final checklist',
        (tester) async {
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
      expect(find.text('Booking Location'), findsOneWidget);
      expect(find.text('Booking Details'), findsOneWidget);
      expect(find.text('Final Checklist'), findsOneWidget);
      expect(find.text('Team 1'), findsOneWidget);
      expect(find.text('Team 2'), findsOneWidget);
      expect(find.text('Toss'), findsOneWidget);
      expect(find.text('START MATCH'), findsOneWidget);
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

  testWidgets('START MATCH goes to StartMatchScreen OTP gate in the entity flow',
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

  group('Before Toss — Start Match Dual OTP (Figma 02 & 03)', () {
    testWidgets('renders Start Session card and both player OTP cards',
        (tester) async {
      await tester.pumpWidget(createStartWidget());
      await tester.pumpAndSettle();

      expect(find.text('Start Match'), findsOneWidget);
      expect(find.text('Match verification'), findsOneWidget);
      expect(find.text('Start Session?'), findsOneWidget);
      expect(
        find.text(
          'Collect the 6-digit OTP from both Player and enter it below.',
        ),
        findsOneWidget,
      );
      expect(find.text('Delhi Warriors'), findsNWidgets(2));
      expect(find.text('Hyd Highlanders'), findsNWidgets(2));
      expect(find.text('Enter OTP shared by Player 1'), findsOneWidget);
      expect(find.text('Enter OTP shared by Player 2'), findsOneWidget);
      expect(find.text('Enter Otp to verify'), findsNWidgets(2));
      expect(find.text('Both OTPs are required'), findsOneWidget);
      expect(find.text('Verify OTP & Start Match'), findsOneWidget);
      expect(find.textContaining('Contact the teams'), findsOneWidget);
    });

    testWidgets(
        'accepts 6-digit input per player and transitions to Otp Verified',
        (tester) async {
      await tester.pumpWidget(createStartWidget());
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      expect(fields, findsNWidgets(2));

      await tester.enterText(fields.at(0), '225687');
      await tester.pump();

      expect(find.text('Otp Verified'), findsOneWidget);
      expect(find.text('Enter Otp to verify'), findsOneWidget);

      await tester.enterText(fields.at(1), '134908');
      await tester.pump();

      expect(find.text('Otp Verified'), findsNWidgets(2));
    });

    testWidgets('short OTP shows validation message', (tester) async {
      await tester.pumpWidget(createStartWidget());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), '12');
      await tester.ensureVisible(find.text('Verify OTP & Start Match'));
      await tester.tap(find.text('Verify OTP & Start Match'));
      await tester.pump();

      expect(
        find.text('Enter the 6-digit OTP from both players.'),
        findsOneWidget,
      );
    });

    testWidgets('renders without overflow on 390x844 and 360x800',
        (tester) async {
      for (final size in const [Size(390, 844), Size(360, 800)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(createStartWidget());
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Before Toss — Start Match Partner OTP (by Partner)', () {
    testWidgets('renders single 6-digit match OTP UI for by Partner',
        (tester) async {
      await tester.pumpWidget(createStartWidget(sourceLabel: 'by Partner'));
      await tester.pumpAndSettle();

      expect(find.text('Start Match'), findsOneWidget);
      expect(find.text('Start Session?'), findsOneWidget);
      expect(
        find.text('Share this OTP with your referee to start the session.'),
        findsOneWidget,
      );
      expect(find.text('Enter 6-digit match OTP'), findsOneWidget);
      expect(find.text("Haven't received the OTP?"), findsOneWidget);
      expect(find.text('Verify OTP & Start Match'), findsOneWidget);
      expect(find.text('Having trouble?'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });
  });
}
