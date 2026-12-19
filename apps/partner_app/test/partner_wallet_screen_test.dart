import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:partner_app/features/tournaments/presentation/screens/partner_profile_detail_screens.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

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
        loader: () async => PartnerWalletSummary.fromJson({
          'tournaments_count': 14,
          'tournament_balances_by_currency': [
            {'currency': 'INR', 'balance': '1200.50'},
          ],
          'payer_wallet': {
            'currency': 'INR',
            'status': 'ACTIVE',
            'available_balance': '2500.00',
            'reserved_balance': '100.00',
          },
        }),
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
    expect(find.text('Tournament Balances'), findsOneWidget);
    expect(find.text('INR'), findsOneWidget);
    expect(find.text('₹1,200.5'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
      ),
    );

    expect(find.text('₹0'), findsWidgets);
    expect(find.text('Payer wallet: EMPTY'), findsOneWidget);
    expect(find.text('No tournament balances yet.'), findsOneWidget);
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
          return PartnerWalletSummary.fromJson({
            'tournaments_count': 1,
            'tournament_balances_by_currency': [],
            'payer_wallet': {
              'currency': 'INR',
              'status': 'ACTIVE',
              'available_balance': '10.00',
              'reserved_balance': '0.00',
            },
          });
        },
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
