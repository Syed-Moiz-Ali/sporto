/// Models for `GET /v1/partner/wallet` (verified live 2026-12-15):
///
/// ```json
/// {
///   "tournaments_count": 14,
///   "tournament_balances_by_currency": [],
///   "payer_wallet": {
///     "currency": "INR",
///     "status": "EMPTY",
///     "available_balance": "0.00",
///     "reserved_balance": "0.00"
///   }
/// }
/// ```
///
/// The per-currency tournament balance entries carried no documented
/// inner shape beyond currency grouping, so they are kept as raw maps
/// and rendered generically by the UI.
library;

String? _text(dynamic value) {
  final text = value?.toString().trim();
  return (text == null || text.isEmpty) ? null : text;
}

double? _amount(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}');
}

int? _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}');
}

/// The partner payer wallet used for referee-booking `pay-wallet`.
class PartnerPayerWallet {
  const PartnerPayerWallet({
    this.currency,
    this.status,
    this.availableBalance,
    this.reservedBalance,
  });

  final String? currency;

  /// e.g. `EMPTY`, `ACTIVE`.
  final String? status;
  final double? availableBalance;
  final double? reservedBalance;

  factory PartnerPayerWallet.fromJson(Map<String, dynamic> json) =>
      PartnerPayerWallet(
        currency: _text(json['currency']),
        status: _text(json['status']),
        availableBalance: _amount(json['available_balance']),
        reservedBalance: _amount(json['reserved_balance']),
      );
}

/// `GET /v1/partner/wallet` response.
class PartnerWalletSummary {
  const PartnerWalletSummary({
    this.tournamentsCount,
    this.payerWallet,
    this.tournamentBalancesByCurrency = const [],
  });

  final int? tournamentsCount;
  final PartnerPayerWallet? payerWallet;

  /// Raw per-currency balance entries as returned by the backend.
  final List<Map<String, dynamic>> tournamentBalancesByCurrency;

  factory PartnerWalletSummary.fromJson(Map<String, dynamic> json) {
    final balances = json['tournament_balances_by_currency'];
    return PartnerWalletSummary(
      tournamentsCount: _int(json['tournaments_count']),
      payerWallet: json['payer_wallet'] is Map
          ? PartnerPayerWallet.fromJson(
              Map<String, dynamic>.from(json['payer_wallet'] as Map),
            )
          : null,
      tournamentBalancesByCurrency: balances is List
          ? balances
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
          : const [],
    );
  }
}
