import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_data/referee_data.dart';

/// Contract tests for the booking endpoints/fields documented in
/// `new_apis/SPORTO_REFEREE_FRONTEND_INTEGRATION_GUIDE.md`.
void main() {
  group('booking invitation mapping', () {
    test('keeps top-level invitation fields authoritative over nested booking',
        () {
      final request = RefereeMatchRequestResponse.fromBookingRequestJson({
        'request_type': 'REFEREE_BOOKING',
        'assignment_id': 37,
        'booking_id': 102,
        'original_booking_id': 101,
        'extension_of_booking_id': 101,
        'is_extension': true,
        'booking_source': 'PARTNER',
        'fee': '500.00',
        'currency': 'INR',
        'duration_minutes': 60,
        'match_id': 501,
        'expires_at': '2026-12-08T12:05:00+00:00',
        'can_accept': true,
        'can_reject': false,
        'timezone': 'Asia/Kolkata',
        'scheduled_start_at': '2026-12-08T13:30:00+00:00',
        'scheduled_end_at': '2026-12-08T14:30:00+00:00',
        'booked_by': {'display_name': 'Suresh Reddy'},
        'booking': {
          'id': 102,
          'booking_number': 'RB-102',
          'sport_name': 'Cricket',
          'venue_name': 'KPHB Indoor Stadium',
          'city': 'Hyderabad',
          'booking_status': 'REQUESTED',
          'display_status': 'Request Received',
        },
      });

      expect(request.id, 102);
      expect(request.assignmentId, 37);
      expect(request.matchNumber, 'RB-102');
      expect(request.venueName, 'KPHB Indoor Stadium');
      expect(request.location, 'Hyderabad');
      expect(request.scheduledAt, '2026-12-08T13:30:00+00:00');
      expect(request.teamA?.name, 'Suresh Reddy');
      expect(request.raw['fee'], '500.00');
      expect(request.raw['currency'], 'INR');
      expect(request.raw['duration_minutes'], 60);
      expect(request.raw['duration_hours'], 1.0);
      expect(request.raw['match_id'], 501);
      expect(request.raw['expires_at'], '2026-12-08T12:05:00+00:00');
      expect(request.raw['timezone'], 'Asia/Kolkata');
      expect(request.canAccept, isTrue);
      expect(request.canReject, isFalse);
      expect(request.isExtensionBooking, isTrue);
      expect(request.originalBookingId, 101);
      expect(request.extensionOfBookingId, 101);
      expect(request.canOfficiate, isTrue);
    });

    test('omitted action flags remain null (never defaulted to allowed)', () {
      final request = RefereeMatchRequestResponse.fromBookingRequestJson({
        'assignment_id': 38,
        'booking': {
          'id': 103,
          'booking_status': 'REQUESTED',
        },
      });

      expect(request.canAccept, isNull);
      expect(request.canReject, isNull);
    });
  });

  group('booking detail and history mapping', () {
    test('exposes booking_group, review reason and financial fields', () {
      final booking = RefereeMatchResponse.fromBookingJson({
        'id': 102,
        'booking_number': 'RB-102',
        'booking_status': 'COMPLETED',
        'payment_status': 'SUCCESS',
        'is_extension': true,
        'extension_of_booking_id': 101,
        'original_start_review_reason': 'SERVICE_NOT_STARTED',
        'actual_earning_amount': '500.00',
        'referee_wallet_credit_amount': '500.00',
        'earning_wallet_transaction_id': 206,
        'booking_group': {
          'booking_group_id': 101,
          'original_booking_id': 101,
          'original_match_id': 501,
          'active_service_booking_id': 102,
          'original_duration_minutes': 120,
          'extension_duration_minutes': 60,
          'total_confirmed_duration_minutes': 180,
          'original': {'booking_id': 101},
          'extensions': [
            {'booking_id': 102},
          ],
        },
      });

      expect(booking.bookingGroupId, 101);
      expect(booking.bookingGroup?['original_match_id'], 501);
      expect(booking.originalBookingId, 101);
      expect(booking.extensionOfBookingId, 101);
      expect(booking.isExtensionBooking, isTrue);
      expect(booking.originalStartReviewReason, 'SERVICE_NOT_STARTED');
      expect(booking.paymentStatus, 'SUCCESS');
      expect(booking.actualEarningAmount, 500);
      expect(booking.refereeWalletCreditAmount, 500);
      expect(booking.earningWalletTransactionId, 206);
    });
  });

  group('booking session mapping', () {
    test('parses extension start, review and financial fields', () {
      final session = RefereeBookingSessionResponse.fromJson({
        'booking_id': 102,
        'original_booking_id': 101,
        'extension_of_booking_id': 101,
        'is_extension': true,
        'booking_source': 'PARTNER',
        'match_id': 501,
        'booking_status': 'ONGOING',
        'payment_status': 'SUCCESS',
        'session_status': 'STARTED',
        'start_authorization_method': 'LINKED_EXTENSION_START',
        'timezone': 'Asia/Kolkata',
        'scheduled_start_at': '2026-12-08T13:30:00+00:00',
        'scheduled_end_at': '2026-12-08T14:30:00+00:00',
        'started_at': '2026-12-08T13:40:00+00:00',
        'server_time': '2026-12-08T13:40:00+00:00',
        'remaining_seconds': 3000,
        'can_start_session': false,
        'can_start_extended_session': false,
        'extension_start_deadline_at': '2026-12-08T13:45:00+00:00',
        'extension_start_window_open': true,
        'extension_parent_service_completed': true,
        'extension_start_window_expired': false,
        'original_start_review_reason': 'SERVICE_NOT_STARTED',
        'actual_earning_amount': '500.00',
        'earning_record_id': 77,
        'referee_wallet_credit_amount': '500.00',
      });

      expect(session.bookingId, 102);
      expect(session.matchId, 501);
      expect(session.isChildExtension, isTrue);
      expect(session.rootOriginalBookingId, 101);
      expect(session.sessionStatus, 'STARTED');
      expect(session.remainingSeconds, 3000);
      expect(session.canStartSession, isFalse);
      expect(session.canStartExtendedSession, isFalse);
      expect(session.extensionStartWindowOpen, isTrue);
      expect(session.extensionParentServiceCompleted, isTrue);
      expect(session.extensionStartWindowExpired, isFalse);
      expect(session.startAuthorizationMethod, 'LINKED_EXTENSION_START');
      expect(session.originalStartReviewReason, 'SERVICE_NOT_STARTED');
      expect(session.actualEarningAmount, 500);
      expect(session.earningRecordId, 77);
      expect(session.refereeWalletCreditAmount, 500);
    });
  });

  group('booking endpoint paths', () {
    test('matches the documented booking API contract', () {
      expect(
        SportoApiEndpoints.refereeBookings.requests,
        '/v1/referee/bookings/requests',
      );
      expect(
        SportoApiEndpoints.refereeBookings.request(37),
        '/v1/referee/bookings/requests/37',
      );
      expect(
        SportoApiEndpoints.refereeBookings.accept(37),
        '/v1/referee/bookings/requests/37/accept',
      );
      expect(
        SportoApiEndpoints.refereeBookings.reject(37),
        '/v1/referee/bookings/requests/37/reject',
      );
      expect(
        SportoApiEndpoints.refereeBookings.bookings,
        '/v1/referee/bookings',
      );
      expect(
        SportoApiEndpoints.refereeBookings.booking(102),
        '/v1/referee/bookings/102',
      );
      expect(
        SportoApiEndpoints.refereeBookings.session(102),
        '/v1/referee/bookings/102/session',
      );
      expect(
        SportoApiEndpoints.refereeBookings.verifyStart(102),
        '/v1/referee/bookings/102/session/start/verify',
      );
      expect(
        SportoApiEndpoints.refereeBookings.startExtension(102),
        '/v1/referee/bookings/102/session/start-extension',
      );
      expect(
        RefereeVerifyEndpoints.startExtension(102),
        '/v1/referee/bookings/102/session/start-extension',
      );
    });
  });
}
