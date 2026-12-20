import 'package:flutter_test/flutter_test.dart';
import 'package:partner_data/partner_data.dart';

void main() {
  group('PartnerRefereeRates', () {
    test('parses the live rates payload', () {
      final rates = PartnerRefereeRates.fromJson({
        'sport_id': 1,
        'referee_id': null,
        'quick_booking_uses_sport_rate': true,
        'personal_rates_apply_to': 'DIRECT',
        'rates': {
          'hourly': {
            'rate_id': 1,
            'personal_rate_id': null,
            'unit_amount': '200.00',
            'platform_fee_bps': 10,
            'daily_minutes': 480,
            'currency': 'INR',
            'scope': 'SPORT',
          },
          'daily': {
            'rate_id': 2,
            'personal_rate_id': 7,
            'unit_amount': '1400.00',
            'platform_fee_bps': 10,
            'daily_minutes': 480,
            'currency': 'INR',
            'scope': 'REFEREE',
          },
        },
        'daily_extra_hour_unit_amount': '200.00',
        'daily_max_additional_hours': 16,
      });

      expect(rates.sportId, 1);
      expect(rates.refereeId, isNull);
      expect(rates.quickBookingUsesSportRate, isTrue);
      expect(rates.personalRatesApplyTo, 'DIRECT');
      expect(rates.hourly?.unitAmount, '200.00');
      expect(rates.hourly?.isPersonal, isFalse);
      expect(rates.daily?.isPersonal, isTrue);
      expect(rates.daily?.platformFeeBps, 10);
      expect(rates.dailyMaxAdditionalHours, 16);
    });
  });

  group('PartnerRefereeAvailability', () {
    test('parses calendar days and slots', () {
      final availability = PartnerRefereeAvailability.fromJson({
        'booking_date': '2026-12-22',
        'booking_type': 'HOURLY',
        'booking_method': 'DIRECT',
        'referee_id': 12447,
        'timezone': 'Asia/Kolkata',
        'duration_minutes': 120,
        'additional_hours': 0,
        'calendar_days': [
          {'date': '2026-12-22', 'available': false},
          {'date': '2026-12-23', 'available': true},
        ],
        'slots': ['10:00', '12:00'],
        'availability_is_live_snapshot': true,
        'quote_must_be_refreshed_before_payment': true,
      });

      expect(availability.bookingDate, '2026-12-22');
      expect(availability.calendarDays, hasLength(2));
      expect(availability.calendarDays.last.available, isTrue);
      expect(availability.slots, ['10:00', '12:00']);
      expect(availability.availabilityIsLiveSnapshot, isTrue);
      expect(availability.quoteMustBeRefreshedBeforePayment, isTrue);
    });
  });

  group('PartnerRefereePublicProfile', () {
    test('parses the live profile payload', () {
      final profile = PartnerRefereePublicProfile.fromJson({
        'referee_id': 12447,
        'display_name': 'Test Partner',
        'profile_photo': null,
        'sports': [
          {'id': 1, 'name': 'Cricket'},
          {'id': 2, 'name': 'Football'},
        ],
        'experience_years': 25,
        'highest_qualification': 'degree',
        'public_bio': null,
        'certification_title': null,
        'matches_handled_count': 5,
        'reviews_count': 0,
        'rating_average': null,
        'rating_breakdown': {'1': 0, '5': 0},
        'accepting_bookings': true,
        'available_for_selected_slot': null,
        'distance_km': null,
        'preferred_city': 'hyd',
        'rates': {'sport_id': 1, 'rates': {}},
        'reviews_are_from_funded_completed_bookings': true,
      });

      expect(profile.refereeId, 12447);
      expect(profile.sports.map((s) => s.name), ['Cricket', 'Football']);
      expect(profile.experienceYears, 25);
      expect(profile.acceptingBookings, isTrue);
      expect(profile.availableForSelectedSlot, isNull);
      expect(profile.ratingBreakdown['5'], 0);
      expect(profile.rates, isNotNull);
      expect(profile.reviewsAreFromFundedCompletedBookings, isTrue);
    });
  });

  group('PartnerBookingExtensionQuote', () {
    test('parses availability, price and reason', () {
      final quote = PartnerBookingExtensionQuote.fromJson({
        'available': false,
        'max_additional_hours': 12,
        'unavailable_reason': 'Referee not available for the requested time.',
        'original_end_at': '2026-12-22T10:00:00+00:00',
        'price': {
          'referee_fee': '400.00',
          'platform_fee': '0.40',
          'total_amount': '400.40',
          'currency': 'INR',
        },
      });

      expect(quote.available, isFalse);
      expect(quote.maxAdditionalHours, 12);
      expect(quote.unavailableReason,
          'Referee not available for the requested time.');
      expect(quote.refereeFee, '400.00');
      expect(quote.platformFee, '0.40');
      expect(quote.totalAmount, '400.40');
    });

    test('defaults to unavailable for an empty payload', () {
      final quote = PartnerBookingExtensionQuote.fromJson({});
      expect(quote.available, isFalse);
      expect(quote.maxAdditionalHours, isNull);
    });
  });

  group('PartnerBookingSession', () {
    test('parses the live session payload', () {
      final session = PartnerBookingSession.fromJson({
        'booking_id': 21,
        'referee_id': null,
        'match_id': null,
        'booking_status': 'EXPIRED',
        'payment_status': 'FAILED',
        'referee_fee': '200.00',
        'platform_fee': '0.20',
        'total_amount': '200.20',
        'currency': 'INR',
        'session_status': 'NOT_STARTED',
        'timezone': 'Asia/Kolkata',
        'scheduled_start_at': '2026-12-15T06:23:00+00:00',
        'scheduled_end_at': '2026-12-15T07:23:00+00:00',
        'server_time': '2026-12-19T15:01:30+00:00',
        'remaining_seconds': 0,
      });

      expect(session.bookingId, 21);
      expect(session.bookingStatus, 'EXPIRED');
      expect(session.sessionStatus, 'NOT_STARTED');
      expect(session.serverTime, '2026-12-19T15:01:30+00:00');
      expect(session.remainingSeconds, 0);
    });
  });

  group('PartnerDirectoryReferee', () {
    test('parses directory rows', () {
      final referee = PartnerDirectoryReferee.fromJson({
        'id': 12419,
        'name': 'SUJITH Reddy',
        'profile_photo_url': null,
        'status': 'active',
      });
      expect(referee.id, 12419);
      expect(referee.name, 'SUJITH Reddy');
      expect(referee.status, 'active');
    });
  });

  group('PartnerRefereeReviewPage', () {
    test('parses paginated reviews', () {
      final page = PartnerRefereeReviewPage.fromJson({
        'current_page': 1,
        'total': 1,
        'data': [
          {
            'id': 3,
            'rating': 5,
            'comment': 'Professional service',
            'created_at': '2026-12-18T10:00:00+00:00',
          },
        ],
      });
      expect(page.total, 1);
      expect(page.items.single.rating, 5);
      expect(page.items.single.comment, 'Professional service');
    });
  });
}
