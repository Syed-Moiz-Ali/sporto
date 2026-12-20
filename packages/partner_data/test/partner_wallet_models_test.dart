import 'package:flutter_test/flutter_test.dart';
import 'package:partner_data/partner_data.dart';

void main() {
  group('PartnerWalletSummary', () {
    test('parses the live wallet payload shape', () {
      final wallet = PartnerWalletSummary.fromJson({
        'tournaments_count': 14,
        'tournament_balances_by_currency': [],
        'payer_wallet': {
          'currency': 'INR',
          'status': 'EMPTY',
          'available_balance': '0.00',
          'reserved_balance': '0.00',
        },
      });

      expect(wallet.tournamentsCount, 14);
      expect(wallet.tournamentBalancesByCurrency, isEmpty);
      expect(wallet.payerWallet?.currency, 'INR');
      expect(wallet.payerWallet?.status, 'EMPTY');
      expect(wallet.payerWallet?.availableBalance, 0);
      expect(wallet.payerWallet?.reservedBalance, 0);
    });

    test('parses funded balances and per-currency entries', () {
      final wallet = PartnerWalletSummary.fromJson({
        'tournaments_count': 3,
        'tournament_balances_by_currency': [
          {'currency': 'INR', 'balance': '1200.50'},
        ],
        'payer_wallet': {
          'currency': 'INR',
          'status': 'ACTIVE',
          'available_balance': 2500,
          'reserved_balance': '100.00',
        },
      });

      expect(wallet.payerWallet?.availableBalance, 2500);
      expect(wallet.payerWallet?.reservedBalance, 100);
      expect(wallet.tournamentBalancesByCurrency, hasLength(1));
      expect(
        wallet.tournamentBalancesByCurrency.single['balance'],
        '1200.50',
      );
    });

    test('tolerates missing fields', () {
      final wallet = PartnerWalletSummary.fromJson({});
      expect(wallet.tournamentsCount, isNull);
      expect(wallet.payerWallet, isNull);
      expect(wallet.tournamentBalancesByCurrency, isEmpty);
    });
  });

  group('PartnerWalletTopUp', () {
    test('parses create/verify/history rows', () {
      final created = PartnerWalletTopUp.fromJson({
        'payment_id': 131,
        'amount': '500.00',
        'currency': 'INR',
        'payment_status': 'PENDING',
      });
      expect(created.paymentId, 131);
      expect(created.isPending, isTrue);
      expect(created.availableBalance, isNull);

      final verified = PartnerWalletTopUp.fromJson({
        'payment_id': 131,
        'amount': '500.00',
        'currency': 'INR',
        'payment_status': 'SUCCESS',
        'wallet': {
          'available_balance': '1500.00',
          'reserved_balance': '0.00',
        },
      });
      expect(verified.isSuccess, isTrue);
      expect(verified.availableBalance, '1500.00');
      expect(verified.reservedBalance, '0.00');
    });

    test('parses the history page', () {
      final page = PartnerWalletTopUpPage.fromJson({
        'current_page': 1,
        'total': 3,
        'data': [
          {'payment_id': 93, 'amount': '500.00', 'payment_status': 'REJECTED'},
          {'payment_id': 92, 'amount': '500.00', 'payment_status': 'SUCCESS'},
          {'payment_id': 91, 'amount': '500.00', 'payment_status': 'PENDING'},
        ],
      });
      expect(page.total, 3);
      expect(page.items.map((e) => e.paymentStatus),
          ['REJECTED', 'SUCCESS', 'PENDING']);
    });
  });
}
