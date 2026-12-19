import '../../../application/booking_bloc.dart';

/// Amounts shown on Confirm / Payment, derived ONLY from real API values
/// in bloc state:
///
/// * [BookingState.quote] — the live quote from
///   `POST /v1/partner/referee-bookings/quote` (exact fee split).
/// * [BookingState.bookingDetails] fees — `referee_fee` / `platform_fee`
///   mapped from the created booking response.
/// * [BookingState.selectedReferee] `pricePerMatch` — the discover price
///   for the requested slot (referee fee basis only; platform fee and
///   total stay unknown until a quote/booking exists).
///
/// Nothing is assumed (the live platform fee is 10 bps, not 10%). Unknown
/// values are `null` and the UI shows an honest `—`.
class PfAmounts {
  final double? refereeFee;
  final double? platformFee;
  final double? total;

  const PfAmounts({
    required this.refereeFee,
    required this.platformFee,
    required this.total,
  });

  String get refereeFeeLabel =>
      refereeFee == null ? '\u2014' : pfRupees(refereeFee!);
  String get platformFeeLabel =>
      platformFee == null ? '\u2014' : pfRupees(platformFee!);
  String get totalLabel => total == null ? '\u2014' : pfRupees(total!);
}

/// `₹385` for whole values, `₹400.40` otherwise (no trailing-zero noise).
String pfRupees(double value) {
  final rounded = (value * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) {
    return '\u20B9${rounded.toInt()}';
  }
  var text = rounded.toStringAsFixed(2);
  while (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  if (text.endsWith('.')) text = text.substring(0, text.length - 1);
  return '\u20B9$text';
}

/// State-derived amounts, or `null` when no money value exists yet.
PfAmounts? pfAmountsFromState(BookingState state) {
  final quote = state.quote;
  if (quote != null) {
    return PfAmounts(
      refereeFee: quote.refereeFee,
      platformFee: quote.platformFee,
      total: quote.total,
    );
  }
  final booked = state.bookingDetails;
  if (booked != null && booked.price > 0) {
    return PfAmounts(
      refereeFee: booked.refereeFee,
      platformFee: booked.platformFee,
      total: booked.price,
    );
  }
  final feeBasis = state.selectedReferee?.pricePerMatch;
  if (feeBasis != null && feeBasis > 0) {
    return PfAmounts(
      refereeFee: feeBasis,
      platformFee: null,
      total: null,
    );
  }
  return null;
}
