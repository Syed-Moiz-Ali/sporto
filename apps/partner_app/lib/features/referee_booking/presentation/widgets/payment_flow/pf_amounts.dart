import '../../../../application/booking_bloc.dart';

/// Amounts shown on Confirm / Payment, derived ONLY from bloc state.
///
/// There is no quote endpoint in [BookingRepository] today, so the only
/// money values the state actually carries are:
/// * [BookingState.bookingDetails] `price` — the created booking's total
///   (API `totalAmount`; mock create returns a fixed price). Authoritative
///   once the booking exists.
/// * [BookingState.selectedReferee] `pricePerMatch` — the referee fee basis
///   on the direct/choose branch before creation.
///
/// Platform fee is 10% in every Figma frame (₹350+₹35, ₹400+₹40, ₹1200+₹120).
/// When neither source exists the result is `null` and the UI must show an
/// honest placeholder instead of inventing a number.
class PfAmounts {
  final double refereeFee;
  final double platformFee;
  final double total;

  const PfAmounts({
    required this.refereeFee,
    required this.platformFee,
    required this.total,
  });

  String get refereeFeeLabel => pfRupees(refereeFee);
  String get platformFeeLabel => pfRupees(platformFee);
  String get totalLabel => pfRupees(total);
}

/// `₹385` for whole values, `₹363.64` otherwise (no trailing-zero noise).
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

double _round2(double value) => (value * 100).round() / 100;

/// State-derived amounts, or `null` when no money value exists yet.
PfAmounts? pfAmountsFromState(BookingState state) {
  final bookedTotal = state.bookingDetails?.price;
  if (bookedTotal != null && bookedTotal > 0) {
    // booking.price is the TOTAL (API totalAmount). Split out the 10%
    // platform fee so the rows always sum back to the charged total.
    final referee = _round2(bookedTotal / 1.1);
    return PfAmounts(
      refereeFee: referee,
      platformFee: _round2(bookedTotal - referee),
      total: bookedTotal,
    );
  }
  final feeBasis = state.selectedReferee?.pricePerMatch;
  if (feeBasis != null && feeBasis > 0) {
    final platform = _round2(feeBasis * 0.10);
    return PfAmounts(
      refereeFee: feeBasis,
      platformFee: platform,
      total: _round2(feeBasis + platform),
    );
  }
  return null;
}
