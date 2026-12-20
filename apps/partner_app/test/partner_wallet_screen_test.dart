import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/features/tournaments/presentation/screens/partner_profile_detail_screens.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

PartnerWalletSummary _wallet({String available = '2500.00'}) =>
    PartnerWalletSummary.fromJson({
      'tournaments_count': 14,
      'tournament_balances_by_currency': [],
      'payer_wallet': {
        'currency': 'INR',
        'status': 'ACTIVE',
        'available_balance': available,
        'reserved_balance': '100.00',
      },
    });

PartnerWalletTopUp _topUp({
  int paymentId = 131,
  String status = 'PENDING',
  String amount = '500.00',
}) =>
    PartnerWalletTopUp.fromJson({
      'payment_id': paymentId,
      'amount': amount,
      'currency': 'INR',
      'payment_status': status,
    });

PartnerWalletTopUpPage _history(List<PartnerWalletTopUp> items) =>
    PartnerWalletTopUpPage(items: items, total: items.length);

Future<void> _pump(WidgetTester tester, PartnerWalletScreen screen) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(theme: SportoTheme.darkTheme, home: screen),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump();
}

void main() {
  testWidgets('shows payer wallet, reserved and tournament balances',
      (tester) async {
    await _pump(
      tester,
      PartnerWalletScreen(
        loader: () async => _wallet(),
        topUpHistoryLoader: () async => _history(const []),
      ),
    );

    expect(find.text('Wallet'), findsWidgets);
    expect(find.text('Available Balance'), findsOneWidget);
    expect(find.text('₹2,500'), findsOneWidget);
    expect(find.text('Payer wallet: ACTIVE'), findsOneWidget);
    expect(find.text('Reserved Balance'), findsOneWidget);
    expect(find.text('₹100'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('Tournaments'), findsOneWidget);
    expect(find.text('No top-up requests yet.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add money credits wallet when verification succeeds',
      (tester) async {
    var credited = false;
    final created = <(String, String)>[];
    final verified = <int>[];
    await _pump(
      tester,
      PartnerWalletScreen(
        loader: () async => _wallet(available: credited ? '3000.00' : '0.00'),
        topUpHistoryLoader: () async => _history(const []),
        topUpCreator: (amount, key) async {
          created.add((amount, key));
          return _topUp();
        },
        topUpVerifier: (paymentId) async {
          verified.add(paymentId);
          credited = true;
          return _topUp(status: 'SUCCESS');
        },
      ),
    );

    await tester.tap(find.byKey(const ValueKey('wallet_add_money')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('add_money_amount')),
      '500',
    );
    await tester.tap(find.byKey(const ValueKey('add_money_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(created.single.$1, '500.00');
    expect(created.single.$2, startsWith('partner-wallet-top-up-'));
    expect(verified, [131]);
    expect(find.text('Wallet credited ₹500.00.'), findsOneWidget);
    expect(find.text('₹3,000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('verify disabled keeps the request pending and shows it',
      (tester) async {
    var historyCalls = 0;
    await _pump(
      tester,
      PartnerWalletScreen(
        loader: () async => _wallet(available: '0.00'),
        topUpHistoryLoader: () async {
          historyCalls++;
          return _history(historyCalls > 1 ? [_topUp()] : const []);
        },
        topUpCreator: (amount, key) async => _topUp(),
        topUpVerifier: (_) async =>
            throw Exception('Internal wallet top-up verification is disabled.'),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('wallet_add_money')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('add_money_amount')),
      '500',
    );
    await tester.tap(find.byKey(const ValueKey('add_money_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(
      find.text(
          'Top-up request #131 created. It will be credited after approval.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('wallet_topup_131')), findsOneWidget);
    expect(find.text('PENDING'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('add money rejects an amount below ₹1', (tester) async {
    var called = false;
    await _pump(
      tester,
      PartnerWalletScreen(
        loader: () async => _wallet(),
        topUpHistoryLoader: () async => _history(const []),
        topUpCreator: (amount, key) async {
          called = true;
          return _topUp();
        },
      ),
    );

    await tester.tap(find.byKey(const ValueKey('wallet_add_money')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('add_money_amount')),
      '0',
    );
    await tester.tap(find.byKey(const ValueKey('add_money_submit')));
    await tester.pump();

    expect(called, isFalse);
    expect(find.text('Enter an amount of at least ₹1.'), findsOneWidget);
  });

  testWidgets('empty payer wallet shows dashes and no balances',
      (tester) async {
    await _pump(
      tester,
      PartnerWalletScreen(
        loader: () async => PartnerWalletSummary.fromJson({
          'tournaments_count': 14,
          'tournament_balances_by_currency': [],
          'payer_wallet': {
            'currency': 'INR',
            'status': 'EMPTY',
            'available_balance': '0.00',
            'reserved_balance': '0.00',
          },
        }),
        topUpHistoryLoader: () async => _history(const []),
      ),
    );

    expect(find.text('₹0'), findsWidgets);
    expect(find.text('Payer wallet: EMPTY'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('load failure shows retry and recovers', (tester) async {
    var calls = 0;
    await _pump(
      tester,
      PartnerWalletScreen(
        loader: () async {
          calls++;
          if (calls == 1) throw Exception('offline');
          return _wallet(available: '10.00');
        },
        topUpHistoryLoader: () async => _history(const []),
      ),
    );

    expect(find.text('Could not load your wallet.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.text('₹10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
