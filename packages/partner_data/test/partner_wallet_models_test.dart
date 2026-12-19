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
}
