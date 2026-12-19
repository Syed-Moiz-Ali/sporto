import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_app/features/matches/presentation/screens/my_achievements_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/my_sports_screen.dart';
import 'package:referee_app/features/matches/presentation/screens/profile_screen.dart';
import 'package:referee_app/features/pricing/presentation/screens/my_pricing_screen.dart';
import 'package:referee_app/features/wallet/presentation/screens/tournaments_history_screen.dart';
import 'package:referee_app/features/wallet/presentation/screens/transaction_details_screen.dart';
import 'package:referee_app/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:referee_app/features/wallet/presentation/screens/wallet_transactions_screen.dart';
import 'package:referee_app/features/wallet/presentation/widgets/wallet_shared_widgets.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

// ---------------------------------------------------------------------------
// Fixtures (test-only API-shaped data; production screens have no static rows)
// ---------------------------------------------------------------------------

const _profile = RefereeProfileResponse(
  name: 'Shravan Prajapati',
  mobile: '9876543210',
  sports: ['Cricket'],
  experienceYears: 8,
  totalMatches: 34,
  rating: 4.8,
  disputesCount: 1,
  wallet: RefereeWalletSummary(
    balance: 25000,
    totalEarned: 840000,
    pendingEarnings: 98600,
    currency: 'INR',
    walletExists: true,
    earningsAvailable: true,
  ),
);

const _profileNoWallet = RefereeProfileResponse(
  name: 'Test Referee',
  mobile: '9000000000',
  sports: ['Cricket'],
);

RefereeWalletSummary _wallet() {
  return const RefereeWalletSummary(
    balance: 120400,
    reservedBalance: 0,
    totalEarned: 840000,
    pendingEarnings: 98600,
    currency: 'INR',
    walletExists: true,
    earningsAvailable: true,
  );
}

RefereeWalletTransaction _earningTx({
  int id = 1,
  String? title = 'Match earnings',
  String? description = 'Referee fee',
  String? tournament = 'Gachibowli Super Over Qualifier',
  double? amount = 3000,
  String? createdAt = '2026-09-09T19:42:00Z',
}) {
  return RefereeWalletTransaction(
    id: id,
    reference: 'TXN-$id',
    amount: amount,
    status: 'paid',
    statusLabel: 'Paid',
    category: 'earnings',
    description: description,
    title: title,
    tournamentName: tournament,
    createdAt: createdAt,
    direction: 'CREDIT',
    currency: 'INR',
    paymentMethod: 'Spoto Wallet Credit',
  );
}

RefereeWalletTransaction _withdrawalTx({int id = 2}) {
  return RefereeWalletTransaction(
    id: id,
    reference: 'TXN-$id',
    amount: 1000,
    status: 'processing',
    statusLabel: 'Processing',
    category: 'withdrawal',
    description: 'Wallet withdrawal',
    title: 'Bank payout',
    createdAt: '2026-09-10T10:00:00Z',
    direction: 'DEBIT',
    currency: 'INR',
    paymentMethod: 'Bank Payout',
  );
}

RefereeWalletTransactionsPage _transactionsPage(
  List<RefereeWalletTransaction> items,
) {
  return RefereeWalletTransactionsPage(
    items: items,
    total: items.length,
    currentPage: 1,
    lastPage: 1,
  );
}

RefereeTournamentHistoryItem _tournament({
  required int id,
  required String name,
  String? code,
  int? status,
  String? currency,
}) {
  return RefereeTournamentHistoryItem(
    id: id,
    name: name,
    code: code,
    status: status,
    currency: currency,
  );
}

RefereeTournamentHistoryPage _tournamentsPage(
  List<RefereeTournamentHistoryItem> items,
) {
  return RefereeTournamentHistoryPage(
    items: items,
    total: items.length,
    page: 1,
    lastPage: 1,
  );
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Widget _app(Widget home) {
  return MaterialApp(
    key: UniqueKey(),
    debugShowCheckedModeBanner: false,
    theme: SportoTheme.darkTheme,
    home: home,
  );
}

Widget _scaffold(Widget child) {
  return Scaffold(
    backgroundColor: const Color(0xFF090C10),
    body: child,
  );
}

void _setSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _pumpLoaded(
  WidgetTester tester,
  Widget home, {
  Size size = const Size(390, 844),
}) async {
  _setSize(tester, size);
  await tester.pumpWidget(_app(home));
  await tester.pump();
  await tester.pump();
}

List<RefereeBookingRateItem> _pricingRates() => [
      const RefereeBookingRateItem(
        id: 1,
        sportId: 1,
        sportName: 'Cricket',
        bookingType: 'HOURLY',
        unitAmount: 200,
        currency: 'INR',
        status: 1,
        canUpdate: true,
      ),
      const RefereeBookingRateItem(
        sportId: 1,
        sportName: 'Cricket',
        bookingType: 'DAILY',
        currency: 'INR',
        sharedRate: RefereeSharedBookingRate(
          source: 'SPORT',
          unitAmount: 1400,
        ),
        canCreate: true,
      ),
      const RefereeBookingRateItem(
        id: 2,
        sportId: 2,
        sportName: 'Football',
        bookingType: 'HOURLY',
        unitAmount: 300,
        currency: 'INR',
        status: 2,
        canUpdate: true,
      ),
    ];

Widget _pricingScreen({PricingRateSaver? saver}) {
  return MyPricingScreen(
    ratesLoader: () async => _pricingRates(),
    rateSaver: saver,
  );
}

void main() {
  group('Profile (91/95)', () {
    testWidgets('renders real header, stats, wallet pill and menu rows',
        (tester) async {
      await _pumpLoaded(
        tester,
        _scaffold(RefereeProfileScreen(loadProfile: () async => _profile)),
      );

      expect(find.text('Shravan Prajapati'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('8 yrs'), findsOneWidget);
      expect(find.text('₹ 25,000'), findsOneWidget);

      expect(find.text('34'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Matches'), findsOneWidget);
      expect(find.text('Rating'), findsOneWidget);
      expect(find.text('Disputes'), findsOneWidget);

      for (final label in const [
        'Statistic',
        'Wallet & Transactions',
        'My Achievements',
        'My Pricing',
        'My Tournaments',
        'My Sports',
        'Manage Availability',
        'Booking History',
        'Bank Account',
        'Notification Settings',
        'Settings',
        'About Sporto',
        'Terms & Condition',
        'Privacy Policy',
        'Help Center',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('Support Center'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('every profile menu / action target is at least 44px tall',
        (tester) async {
      await _pumpLoaded(
        tester,
        _scaffold(RefereeProfileScreen(loadProfile: () async => _profile)),
      );

      for (final label in const [
        'Statistic',
        'Wallet & Transactions',
        'My Achievements',
        'My Pricing',
        'My Tournaments',
        'My Sports',
        'Manage Availability',
        'Booking History',
        'Bank Account',
        'Notification Settings',
        'Settings',
        'About Sporto',
        'Terms & Condition',
        'Privacy Policy',
        'Help Center',
      ]) {
        final finder = find.byKey(ValueKey('profile_menu_$label'));
        expect(finder, findsOneWidget, reason: label);
        expect(
          tester.getSize(finder).height,
          greaterThanOrEqualTo(44),
          reason: label,
        );
      }
      for (final key in const [
        ValueKey('profile_wallet_pill'),
        ValueKey('profile_action_Support Center'),
        ValueKey('profile_action_Logout'),
      ]) {
        expect(
          tester.getSize(find.byKey(key)).height,
          greaterThanOrEqualTo(44),
          reason: '$key',
        );
      }
    });

    testWidgets('shows a skeleton while loading', (tester) async {
      final completer = Completer<RefereeProfileResponse>();
      await _pumpLoaded(
        tester,
        _scaffold(
          RefereeProfileScreen(loadProfile: () => completer.future),
        ),
      );

      expect(find.byType(SportoShimmer), findsWidgets);
      expect(find.text('Shravan Prajapati'), findsNothing);

      completer.complete(_profile);
      await tester.pump();
      await tester.pump();
      expect(find.text('Shravan Prajapati'), findsOneWidget);
    });

    testWidgets('shows error and retries through loadProfile', (tester) async {
      var calls = 0;
      Future<RefereeProfileResponse> loader() async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return _profile;
      }

      await _pumpLoaded(
        tester,
        _scaffold(RefereeProfileScreen(loadProfile: loader)),
      );

      expect(find.text('Unable to load profile.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Shravan Prajapati'), findsOneWidget);
      expect(calls, 2);
    });

    testWidgets('hides wallet pill when balance is absent and keeps stats',
        (tester) async {
      await _pumpLoaded(
        tester,
        _scaffold(
          RefereeProfileScreen(loadProfile: () async => _profileNoWallet),
        ),
      );

      expect(find.byKey(const ValueKey('profile_wallet_pill')), findsNothing);
      expect(find.text('Test Referee'), findsOneWidget);
    });

    testWidgets('new destinations invoke injected callbacks', (tester) async {
      var achievements = 0;
      var sports = 0;
      var bookingHistory = 0;
      await _pumpLoaded(
        tester,
        _scaffold(
          RefereeProfileScreen(
            loadProfile: () async => _profile,
            onOpenAchievements: () => achievements++,
            onOpenSports: () => sports++,
            onOpenBookingHistory: () => bookingHistory++,
          ),
        ),
      );

      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_menu_My Achievements')),
      );
      await tester.tap(
        find.byKey(const ValueKey('profile_menu_My Achievements')),
      );
      await tester.pump();
      expect(achievements, 1);

      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_menu_My Sports')),
      );
      await tester.tap(find.byKey(const ValueKey('profile_menu_My Sports')));
      await tester.pump();
      expect(sports, 1);

      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_menu_Booking History')),
      );
      await tester.tap(
        find.byKey(const ValueKey('profile_menu_Booking History')),
      );
      await tester.pump();
      expect(bookingHistory, 1);
    });

    testWidgets('My Achievements opens the real unavailable screen',
        (tester) async {
      _setSize(tester, const Size(390, 844));
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => _scaffold(
              RefereeProfileScreen(loadProfile: () async => _profile),
            ),
          ),
          GoRoute(
            path: '/my-achievements',
            builder: (_, __) => const MyAchievementsScreen(),
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: SportoTheme.darkTheme,
          routerConfig: router,
        ),
      );
      await tester.pump();
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const ValueKey('profile_menu_My Achievements')),
      );
      await tester.tap(
        find.byKey(const ValueKey('profile_menu_My Achievements')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MyAchievementsScreen), findsOneWidget);
    });

    testWidgets('long identity wraps without overflow at 360x800',
        (tester) async {
      const longProfile = RefereeProfileResponse(
        name: 'Venkata Ramakrishna Suryanarayana Prabhakar Reddy',
        mobile: '+91 98765 43210',
        email: 'very.long.referee.address@example.com',
        sports: ['Cricket'],
        experienceYears: 12,
        totalMatches: 1234,
        rating: 4.9,
        disputesCount: 12,
        wallet: RefereeWalletSummary(balance: 1234567, currency: 'INR'),
      );
      await _pumpLoaded(
        tester,
        _scaffold(RefereeProfileScreen(loadProfile: () async => longProfile)),
        size: const Size(360, 800),
      );

      expect(tester.takeException(), isNull);
      expect(
        find.text('Venkata Ramakrishna Suryanarayana Prabhakar Reddy'),
        findsOneWidget,
      );
    });
  });

  group('My Achievements (98/99)', () {
    testWidgets('renders honest unavailable state and no fake badges',
        (tester) async {
      await _pumpLoaded(tester, const MyAchievementsScreen());

      expect(find.text('My Achievements'), findsOneWidget);
      expect(find.text('Badge data is not available yet'), findsOneWidget);
      expect(find.text('No achievements to display'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('achievements_empty_state')),
        findsOneWidget,
      );

      for (final fake in const [
        'First Match',
        'First Win',
        'Champion',
        'MVP',
        'Orange Cap',
        'Purple Cap',
        'Legend',
        '2 of 10 badges earned',
      ]) {
        expect(find.text(fake), findsNothing, reason: fake);
      }

      expect(
        tester.getSize(find.byKey(const ValueKey('profile_page_back'))).height,
        greaterThanOrEqualTo(44),
      );
    });
  });

  group('My Sports (133/134)', () {
    testWidgets('renders real profile sports only', (tester) async {
      await _pumpLoaded(
        tester,
        MySportsScreen(initialProfile: _profile),
      );

      expect(find.text('My Sports'), findsOneWidget);
      expect(find.text('Cricket'), findsOneWidget);
      expect(find.text('Your Sports'), findsOneWidget);
      expect(find.text('Football'), findsNothing);
      expect(find.text('Volleyball'), findsNothing);
      expect(find.text('Basketball'), findsNothing);
      expect(find.text('Athletics'), findsNothing);

      expect(
        tester.getSize(find.byKey(const ValueKey('profile_page_back'))).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('sports_new_button'))).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('sports_change_Cricket')))
            .height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('renders an honest empty state when profile has no sports',
        (tester) async {
      await _pumpLoaded(
        tester,
        MySportsScreen(
          loadProfile: () async => const RefereeProfileResponse(name: 'A'),
        ),
      );

      expect(find.text('No sports added yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('sports_empty_state')), findsOneWidget);
      expect(find.text('Volleyball'), findsNothing);
      expect(find.text('Add a Sport'), findsNothing);
    });

    testWidgets('shows loading skeleton, error and retry', (tester) async {
      final completer = Completer<RefereeProfileResponse>();
      await _pumpLoaded(
        tester,
        MySportsScreen(loadProfile: () => completer.future),
      );
      expect(find.byType(SportoShimmer), findsWidgets);

      completer.completeError(Exception('offline'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Unable to load sports'), findsOneWidget);
    });

    testWidgets('retry reloads sports from injected loader', (tester) async {
      var calls = 0;
      Future<RefereeProfileResponse> loader() async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return _profile;
      }

      await _pumpLoaded(tester, MySportsScreen(loadProfile: loader));
      await tester.pump();
      expect(find.text('Unable to load sports'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Cricket'), findsOneWidget);
      expect(calls, 2);
    });

    testWidgets('unavailable actions show honest snackbars', (tester) async {
      await _pumpLoaded(tester, MySportsScreen(initialProfile: _profile));

      await tester.tap(find.byKey(const ValueKey('sports_new_button')));
      await tester.pump();
      expect(
        find.text('Adding sports is not available yet.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('sports_change_Cricket')));
      await tester.pump();
      expect(
        find.text('Sport changes are not available yet.'),
        findsOneWidget,
      );
    });
  });

  group('Wallet (92/93) & Wallet Transactions (94)', () {
    testWidgets('renders API balance, stats and recent transactions',
        (tester) async {
      await _pumpLoaded(
        tester,
        WalletScreen(
          walletFuture: Future.value(_wallet()),
          transactionsFuture: Future.value(
            _transactionsPage([_earningTx()]),
          ),
        ),
      );

      expect(find.text('Wallet Transaction'), findsOneWidget);
      expect(find.text('Wallet balance'), findsOneWidget);
      expect(find.text('₹ 1,20,400'), findsOneWidget);
      expect(find.text('Pending Settlement'), findsOneWidget);
      expect(find.text('₹ 98,600'), findsOneWidget);
      expect(find.text('Total Earnings'), findsOneWidget);
      expect(find.text('₹ 8.40L'), findsOneWidget);
      expect(find.text('Recent Transactions'), findsOneWidget);
      expect(find.byType(WalletLedgerTile), findsOneWidget);
      expect(find.text('Match earnings'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);

      expect(
        tester.getSize(find.byType(WalletCircleIconButton)).height,
        greaterThanOrEqualTo(44),
      );
      final withdrawButton = find.ancestor(
        of: find.text('Withdraw'),
        matching: find.byType(WalletPill),
      );
      expect(
        tester.getSize(withdrawButton).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('shows loading skeleton and error with retry', (tester) async {
      final wallet = Completer<RefereeWalletSummary>();
      final transactions = Completer<RefereeWalletTransactionsPage>();
      await _pumpLoaded(
        tester,
        WalletScreen(
          walletFuture: wallet.future,
          transactionsFuture: transactions.future,
        ),
      );

      expect(find.byType(SportoShimmer), findsWidgets);
      expect(find.text('Wallet balance'), findsNothing);

      wallet.completeError(Exception('offline'));
      transactions.complete(_transactionsPage(const []));
      await tester.pump();
      await tester.pump();

      expect(find.text('Unable to load wallet'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('transactions list has no fabricated rows when API is empty',
        (tester) async {
      await _pumpLoaded(
        tester,
        WalletTransactionsScreen(
          transactionsFuture: Future.value(_transactionsPage(const [])),
        ),
      );

      expect(find.text('Wallet Transaction'), findsOneWidget);
      expect(find.text('No transactions yet'), findsOneWidget);
      expect(find.byType(WalletLedgerTile), findsNothing);
      expect(find.textContaining('TXN-2026-1042'), findsNothing);
      expect(find.text('Hyderabad Corporate Cricket Tournament'), findsNothing);
    });

    testWidgets('transactions tabs filter and row opens details',
        (tester) async {
      await _pumpLoaded(
        tester,
        WalletTransactionsScreen(
          transactionsFuture: Future.value(
            _transactionsPage([
              _earningTx(id: 7, title: 'Older earning'),
              _withdrawalTx(),
            ]),
          ),
        ),
      );

      expect(find.byType(WalletLedgerTile), findsNWidgets(2));
      await tester.tap(find.text('Earnings'));
      await tester.pump();
      expect(find.byType(WalletLedgerTile), findsOneWidget);
      expect(find.text('Older earning'), findsOneWidget);

      await tester.tap(find.text('Older earning'));
      await tester.pumpAndSettle();
      expect(find.byType(TransactionDetailsScreen), findsOneWidget);
      expect(find.text('+₹ 3,000'), findsOneWidget);
      expect(find.text('TXN-7'), findsOneWidget);
    });
  });

  group('Transaction Details (97)', () {
    testWidgets('renders paper fields from the tapped transaction',
        (tester) async {
      await _pumpLoaded(
        tester,
        TransactionDetailsScreen(transaction: _earningTx()),
      );

      expect(find.text('Transaction Details'), findsOneWidget);
      expect(find.text('+₹ 3,000'), findsOneWidget);
      expect(find.text('Earnings'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      expect(find.text('Transaction Ref'), findsOneWidget);
      expect(find.text('TXN-1'), findsOneWidget);
      expect(find.text('Payment Method'), findsOneWidget);
      expect(find.text('Spoto Wallet Credit'), findsOneWidget);
      expect(find.text('Direction'), findsOneWidget);
      expect(find.text('Credited'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Match earnings'), findsOneWidget);
      expect(find.text('Referee fee'), findsOneWidget);
      expect(find.text('Tournament Details'), findsOneWidget);
      expect(
        find.text('Gachibowli Super Over Qualifier'),
        findsOneWidget,
      );
      expect(
        tester.getSize(find.byType(WalletCircleIconButton)).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('renders honest unavailable state without a transaction',
        (tester) async {
      await _pumpLoaded(tester, const TransactionDetailsScreen());

      expect(
        find.text('Transaction details are not available yet.'),
        findsOneWidget,
      );
    });
  });

  group('My Tournaments (96)', () {
    testWidgets('renders real tournament fields and filters', (tester) async {
      await _pumpLoaded(
        tester,
        TournamentsHistoryScreen(
          tournamentsFuture: Future.value(
            _tournamentsPage([
              _tournament(
                id: 1,
                name: 'Hitech City Super Over Cup',
                code: 'T-1001',
                status: 7,
                currency: 'INR',
              ),
              _tournament(
                id: 2,
                name: 'Cancelled Cup',
                code: 'T-1002',
                status: 8,
                currency: 'USD',
              ),
            ]),
          ),
        ),
      );

      expect(find.text('Tournaments History'), findsOneWidget);
      expect(find.text('Hitech City Super Over Cup'), findsOneWidget);
      expect(find.text('T-1001'), findsOneWidget);
      expect(find.text('INR'), findsOneWidget);
      expect(find.text('Venue'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Level'), findsOneWidget);
      expect(find.text('Earnings'), findsWidgets);
      expect(find.text('Cancelled Cup'), findsNothing);

      await tester.tap(find.text('Cancelled'));
      await tester.pump();
      expect(find.text('Cancelled Cup'), findsOneWidget);
      expect(find.text('T-1002'), findsOneWidget);

      expect(
        tester.getSize(find.byType(WalletCircleIconButton)).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets('shows loading, error/retry and empty states', (tester) async {
      final completer = Completer<RefereeTournamentHistoryPage>();
      await _pumpLoaded(
        tester,
        TournamentsHistoryScreen(tournamentsFuture: completer.future),
      );
      expect(find.byType(SportoShimmer), findsWidgets);

      completer.completeError(Exception('offline'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Unable to load tournaments'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('shows empty state when completed list is empty',
        (tester) async {
      await _pumpLoaded(
        tester,
        TournamentsHistoryScreen(
          tournamentsFuture: Future.value(_tournamentsPage(const [])),
        ),
      );
      expect(find.text('No completed tournaments yet'), findsOneWidget);

      await tester.tap(find.text('Cancelled'));
      await tester.pump();
      expect(find.text('No cancelled tournaments yet'), findsOneWidget);
    });
  });

  group('My Pricing (111-113, rates API)', () {
    testWidgets('renders API rate rows and toggles save via saver',
        (tester) async {
      final saves = <(RefereeBookingRateItem, double?, int?)>[];
      await _pumpLoaded(
        tester,
        _pricingScreen(
          saver: (item, amount, status) async {
            saves.add((item, amount, status));
          },
        ),
      );

      expect(find.text('My Pricing'), findsOneWidget);
      expect(find.text('Cricket Hourly'), findsOneWidget);
      expect(find.text('Cricket Daily'), findsOneWidget);
      expect(find.text('Football Hourly'), findsOneWidget);
      expect(find.text('₹200'), findsOneWidget);
      expect(find.text('₹1,400'), findsOneWidget);
      expect(find.text('₹300'), findsOneWidget);

      expect(
        tester.getSize(find.byKey(const ValueKey('pricing_back'))).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('pricing_toggle_1_HOURLY')))
            .height,
        greaterThanOrEqualTo(44),
      );
      expect(
          find.byKey(const ValueKey('pricing_toggle_1_DAILY')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('pricing_toggle_1_HOURLY')));
      await tester.pump();
      expect(saves.single.$3, 2);
      await tester.tap(find.byKey(const ValueKey('pricing_toggle_1_HOURLY')));
      await tester.pump();
      expect(saves.last.$3, 1);
    });

    testWidgets('edit sheet matches Figma and saves amount via saver',
        (tester) async {
      final saves = <(RefereeBookingRateItem, double?, int?)>[];
      await _pumpLoaded(
        tester,
        _pricingScreen(
          saver: (item, amount, status) async {
            saves.add((item, amount, status));
          },
        ),
      );

      await tester.tap(find.byKey(const ValueKey('pricing_card_1_HOURLY')));
      await tester.pumpAndSettle();

      expect(find.text('Edit Price'), findsOneWidget);
      expect(find.text('Cricket Hourly'), findsWidgets);
      expect(find.text('Enter Price'), findsOneWidget);
      expect(find.text('Submit'), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('pricing_close'))).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('pricing_submit'))).height,
        greaterThanOrEqualTo(44),
      );

      await tester.enterText(
        find.byKey(const ValueKey('pricing_price_field')),
        '750',
      );
      await tester.tap(find.byKey(const ValueKey('pricing_submit')));
      await tester.pumpAndSettle();
      expect(saves.single.$1.id, 1);
      expect(saves.single.$2, 750);
      expect(find.text('₹750'), findsOneWidget);

      saves.clear();
      await tester.tap(find.byKey(const ValueKey('pricing_card_1_DAILY')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('pricing_price_field')),
        '1500',
      );
      await tester.tap(find.byKey(const ValueKey('pricing_submit')));
      await tester.pumpAndSettle();
      expect(saves.single.$1.id, isNull);
      expect(saves.single.$2, 1500);
    });

    testWidgets('edit sheet closes without saving', (tester) async {
      final saves = <(RefereeBookingRateItem, double?, int?)>[];
      await _pumpLoaded(
        tester,
        _pricingScreen(
          saver: (item, amount, status) async {
            saves.add((item, amount, status));
          },
        ),
      );
      await tester.tap(find.byKey(const ValueKey('pricing_card_1_HOURLY')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('pricing_close')));
      await tester.pumpAndSettle();
      expect(find.text('Edit Price'), findsNothing);
      expect(saves, isEmpty);
      expect(find.text('₹200'), findsOneWidget);
    });

    testWidgets('shows error and retries through rates loader', (tester) async {
      var calls = 0;
      await _pumpLoaded(
        tester,
        MyPricingScreen(
          ratesLoader: () async {
            calls++;
            if (calls == 1) throw Exception('offline');
            return _pricingRates();
          },
          rateSaver: (_, __, ___) async {},
        ),
      );
      expect(find.text('Unable to load pricing'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('pricing_retry')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Cricket Hourly'), findsOneWidget);
    });
  });

  group('Responsive 390x844 and 360x800', () {
    testWidgets('all wave 3B screens render without overflow', (tester) async {
      final screens = <Widget>[
        _scaffold(RefereeProfileScreen(loadProfile: () async => _profile)),
        const MyAchievementsScreen(),
        MySportsScreen(initialProfile: _profile),
        WalletScreen(
          walletFuture: Future.value(_wallet()),
          transactionsFuture: Future.value(_transactionsPage([_earningTx()])),
        ),
        WalletTransactionsScreen(
          transactionsFuture: Future.value(
            _transactionsPage([_earningTx(), _withdrawalTx()]),
          ),
        ),
        TransactionDetailsScreen(transaction: _earningTx()),
        TournamentsHistoryScreen(
          tournamentsFuture: Future.value(
            _tournamentsPage([
              _tournament(
                id: 1,
                name: 'Hitech City Super Over Cup',
                code: 'T-1001',
                status: 7,
                currency: 'INR',
              ),
            ]),
          ),
        ),
        _pricingScreen(),
      ];

      for (final size in const [Size(390, 844), Size(360, 800)]) {
        _setSize(tester, size);
        for (final screen in screens) {
          await tester.pumpWidget(_app(screen));
          await tester.pump();
          await tester.pump();
          expect(
            tester.takeException(),
            isNull,
            reason: '${screen.runtimeType} overflowed at $size',
          );
        }
      }
    });
  });

  group('Figma 390x844 goldens', () {
    Future<void> pumpGolden(WidgetTester tester, Widget home) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(_app(home));
      await tester.pumpAndSettle();
    }

    testWidgets('91 profile 390', (tester) async {
      await pumpGolden(
        tester,
        _scaffold(RefereeProfileScreen(loadProfile: () async => _profile)),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/91_profile_390.png'),
      );
    });

    testWidgets('92 wallet 390', (tester) async {
      await pumpGolden(
        tester,
        WalletScreen(
          walletFuture: Future.value(_wallet()),
          transactionsFuture: Future.value(
            _transactionsPage([_earningTx()]),
          ),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/92_wallet_390.png'),
      );
    });

    testWidgets('94 wallet transactions 390', (tester) async {
      await pumpGolden(
        tester,
        WalletTransactionsScreen(
          transactionsFuture: Future.value(
            _transactionsPage([_earningTx(), _withdrawalTx()]),
          ),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/94_wallet_transactions_390.png'),
      );
    });

    testWidgets('96 my tournaments 390', (tester) async {
      await pumpGolden(
        tester,
        TournamentsHistoryScreen(
          tournamentsFuture: Future.value(
            _tournamentsPage([
              _tournament(
                id: 1,
                name: 'Hitech City Super Over Cup',
                code: 'T-1001',
                status: 7,
                currency: 'INR',
              ),
              _tournament(
                id: 2,
                name: 'Hitech Box Cricket Arena Cup',
                code: 'T-1002',
                status: 7,
                currency: 'INR',
              ),
            ]),
          ),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/96_my_tournaments_390.png'),
      );
    });

    testWidgets('97 transaction details 390', (tester) async {
      await pumpGolden(
        tester,
        TransactionDetailsScreen(
          transaction: _earningTx(
            id: 88301,
            title: 'Sponsorship',
            description: 'Winner Prize (your split)',
            tournament: 'Spoto Kondapur Super Over Cup',
            amount: 1000,
          ),
        ),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/97_transaction_details_390.png'),
      );
    });

    testWidgets('98 achievements 390', (tester) async {
      await pumpGolden(tester, const MyAchievementsScreen());
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/98_achievements_390.png'),
      );
    });

    testWidgets('111 my pricing 390', (tester) async {
      await pumpGolden(tester, _pricingScreen());
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/111_my_pricing_390.png'),
      );
    });

    testWidgets('133 my sports 390', (tester) async {
      await pumpGolden(tester, MySportsScreen(initialProfile: _profile));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/133_my_sports_390.png'),
      );
    });
  });
}
