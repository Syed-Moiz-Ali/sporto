import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the canonical partner referee API paths (MD06 integration doc).
/// The old `/v1/partner/referee-bookings` root was removed server-side with
/// no compatibility aliases (verified live 2026-12-19), so any regression
/// here breaks the whole partner booking flow at runtime.
void main() {
  final e = SportoApiEndpoints.partnerRefereeBookings;

  test('uses the canonical /v1/partner/referee root', () {
    expect(e.root, '/v1/partner/referee');
    expect(e.bookings, '/v1/partner/referee/bookings');
    expect(e.quote, '/v1/partner/referee/quote');
    expect(e.search, '/v1/partner/referee/search');
    expect(e.rates, '/v1/partner/referee/rates');
    expect(e.availability, '/v1/partner/referee/availability');
    expect(e.lastAssigned, '/v1/partner/referee/last-assigned');
    expect(e.directory, '/v1/partner/referee/directory');
  });

  test('booking sub-resources hang off /bookings/{id}', () {
    expect(e.booking(21), '/v1/partner/referee/bookings/21');
    expect(e.payWallet(21), '/v1/partner/referee/bookings/21/pay-wallet');
    expect(e.payments(21), '/v1/partner/referee/bookings/21/payments');
    expect(e.assignMatch(21), '/v1/partner/referee/bookings/21/assign-match');
    expect(e.session(21), '/v1/partner/referee/bookings/21/session');
    expect(e.sessionOtp(21), '/v1/partner/referee/bookings/21/session/otp');
    expect(e.sessionEnd(21), '/v1/partner/referee/bookings/21/session/end');
    expect(e.cancel(21), '/v1/partner/referee/bookings/21/cancel');
    expect(
      e.extensionQuote(21),
      '/v1/partner/referee/bookings/21/extension-quote',
    );
    expect(e.extend(21), '/v1/partner/referee/bookings/21/extend');
    expect(e.review(21), '/v1/partner/referee/bookings/21/review');
  });

  test('referee-scoped resources', () {
    expect(e.slotQuote(12447), '/v1/partner/referee/12447/slot-quote');
    expect(e.profile(12447), '/v1/partner/referee/12447/profile');
    expect(e.reviews(12447), '/v1/partner/referee/12447/reviews');
  });

  test('never emits the removed referee-bookings root', () {
    final paths = [
      e.root,
      e.bookings,
      e.quote,
      e.search,
      e.rates,
      e.availability,
      e.lastAssigned,
      e.directory,
      e.booking(1),
      e.payWallet(1),
      e.payments(1),
      e.assignMatch(1),
      e.session(1),
      e.sessionOtp(1),
      e.sessionEnd(1),
      e.cancel(1),
      e.extensionQuote(1),
      e.extend(1),
      e.review(1),
      e.slotQuote(1),
      e.profile(1),
      e.reviews(1),
    ];
    for (final path in paths) {
      expect(path, isNot(contains('referee-bookings')));
    }
  });
}
