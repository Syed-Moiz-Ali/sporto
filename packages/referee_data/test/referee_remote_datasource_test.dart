import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:referee_data/referee_data.dart';

const _matchRequestJson = <String, dynamic>{
  'id': 301,
  'status': 1,
  'status_label': 'Upcoming',
  'participants': {
    'team_a': {'id': 11, 'name': 'Team Alpha'},
    'team_b': {'id': 12, 'name': 'Team Beta'},
  },
};

const _bookingRequestJson = <String, dynamic>{
  'assignment_id': 401,
  'assignment_status': 1,
  'booking': {
    'id': 402,
    'booking_number': 'RB-2',
    'booking_status': 'REQUESTED',
    'venue_name': 'Sample Ground',
  },
};

Map<String, dynamic> _envelope(Object? data) => <String, dynamic>{
      'success': true,
      'message': 'ok',
      'data': data,
    };

Map<String, dynamic> _matchRequestsPage(List<Object?> items) =>
    _envelope(<String, dynamic>{'items': items, 'total': items.length});

Map<String, dynamic> _bookingRequestsPage(List<Object?> items) =>
    _envelope(<String, dynamic>{'data': items, 'total': items.length});

void main() {
  group('listIncomingRequestsData', () {
    test('combines pending match and booking requests', () async {
      final client = _FakeApiClient((path, query) async {
        if (path == SportoApiEndpoints.refereeMatches.matchRequests) {
          return _matchRequestsPage([_matchRequestJson]);
        }
        if (path == SportoApiEndpoints.refereeBookings.requests) {
          return _bookingRequestsPage([_bookingRequestJson]);
        }
        throw StateError('Unexpected path: $path');
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final bundle = await datasource.listIncomingRequestsData(
        retryDelay: Duration.zero,
      );

      expect(bundle.matchRequests.single.id, 301);
      expect(bundle.bookingRequests.single.id, 402);
      expect(bundle.total, 2);
      expect(bundle.requests.length, 2);
      expect(bundle.isEmpty, isFalse);
      expect(
          client.callsFor(SportoApiEndpoints.refereeMatches.matchRequests), 1);
      expect(client.callsFor(SportoApiEndpoints.refereeBookings.requests), 1);
    });

    test('tolerates one failing endpoint without retrying', () async {
      final client = _FakeApiClient((path, query) async {
        if (path == SportoApiEndpoints.refereeMatches.matchRequests) {
          return _matchRequestsPage([_matchRequestJson]);
        }
        throw const SportoApiException('Booking endpoint unavailable.');
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final bundle = await datasource.listIncomingRequestsData(
        retryDelay: Duration.zero,
      );

      expect(bundle.matchRequests.single.id, 301);
      expect(bundle.bookingRequests, isEmpty);
      expect(bundle.total, 1);
      expect(client.callsFor(SportoApiEndpoints.refereeBookings.requests), 1);
    });

    test('retries once when both lists are empty', () async {
      final attempts = <String, int>{};
      final client = _FakeApiClient((path, query) async {
        final count = (attempts[path] ?? 0) + 1;
        attempts[path] = count;
        if (path == SportoApiEndpoints.refereeMatches.matchRequests) {
          return _matchRequestsPage(
            count == 1 ? const [] : [_matchRequestJson],
          );
        }
        if (path == SportoApiEndpoints.refereeBookings.requests) {
          return _bookingRequestsPage(
            count == 1 ? const [] : [_bookingRequestJson],
          );
        }
        throw StateError('Unexpected path: $path');
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final bundle = await datasource.listIncomingRequestsData(
        retryDelay: Duration.zero,
      );

      expect(bundle.total, 2);
      expect(
          client.callsFor(SportoApiEndpoints.refereeMatches.matchRequests), 2);
      expect(client.callsFor(SportoApiEndpoints.refereeBookings.requests), 2);
    });

    test('throws when both endpoints still fail after the retry', () async {
      final client = _FakeApiClient((path, query) async {
        throw const SportoApiException('Endpoint unavailable.');
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      await expectLater(
        datasource.listIncomingRequestsData(retryDelay: Duration.zero),
        throwsA(
          isA<SportoApiException>().having(
            (error) => error.message,
            'message',
            contains('both match-requests and booking-requests failed'),
          ),
        ),
      );
      expect(
          client.callsFor(SportoApiEndpoints.refereeMatches.matchRequests), 2);
      expect(client.callsFor(SportoApiEndpoints.refereeBookings.requests), 2);
    });
  });

  group('booking endpoints', () {
    test('lists invitations with pagination and maps top-level flags',
        () async {
      final client = _FakeApiClient((path, query) async {
        expect(path, SportoApiEndpoints.refereeBookings.requests);
        expect(query, {'page': 2, 'per_page': 20});
        return _bookingRequestsPage([
          {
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
            'scheduled_start_at': '2026-12-08T13:30:00+00:00',
            'scheduled_end_at': '2026-12-08T14:30:00+00:00',
            'booked_by': {'display_name': 'Suresh Reddy'},
            'booking': {
              'id': 102,
              'booking_number': 'RB-102',
              'sport_name': 'Cricket',
              'booking_status': 'REQUESTED',
            },
          }
        ]);
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final rows = await datasource.listBookingRequestsData(
        page: 2,
        perPage: 20,
      );

      expect(rows.single.id, 102);
      expect(rows.single.assignmentId, 37);
      expect(rows.single.raw['fee'], '500.00');
      expect(rows.single.raw['duration_hours'], 1.0);
      expect(rows.single.scheduledAt, '2026-12-08T13:30:00+00:00');
      expect(rows.single.canAccept, isTrue);
      expect(rows.single.canReject, isFalse);
    });

    test('loads booking request detail and sends accept/reject bodies',
        () async {
      final client = _FakeApiClient(
        (path, query) async {
          expect(path, SportoApiEndpoints.refereeBookings.request(37));
          return _envelope({
            'assignment_id': 37,
            'booking': {
              'id': 102,
              'booking_status': 'REQUESTED',
              'can_accept': true,
              'can_reject': true,
            },
          });
        },
        postHandler: (path, body) async {
          if (path == SportoApiEndpoints.refereeBookings.accept(37)) {
            expect(body, const <String, dynamic>{});
          } else if (path == SportoApiEndpoints.refereeBookings.reject(37)) {
            expect(body, {'reason': 'Schedule conflict'});
          } else {
            fail('Unexpected POST $path');
          }
          return _envelope(<String, dynamic>{});
        },
      );
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final detail = await datasource.getBookingRequestData(37);
      expect(detail.id, 102);
      expect(detail.canAccept, isTrue);
      expect(detail.canReject, isTrue);

      await datasource.acceptBookingRequest(37);
      await datasource.rejectBookingRequest(37, reason: 'Schedule conflict');
      expect(
        client.postCalls,
        [
          SportoApiEndpoints.refereeBookings.accept(37),
          SportoApiEndpoints.refereeBookings.reject(37),
        ],
      );
    });

    test('lists filtered bookings with pagination and maps detail/group',
        () async {
      final client = _FakeApiClient((path, query) async {
        if (path == SportoApiEndpoints.refereeBookings.bookings) {
          expect(query, {
            'filter': 'all',
            'page': 3,
            'per_page': 50,
          });
          return _envelope({
            'data': [
              {
                'id': 102,
                'booking_status': 'ONGOING',
                'is_extension': true,
                'extension_of_booking_id': 101,
                'session_status': 'STARTED',
              }
            ],
            'total': 1,
          });
        }
        if (path == SportoApiEndpoints.refereeBookings.booking(102)) {
          return _envelope({
            'id': 102,
            'booking_status': 'ONGOING',
            'is_extension': true,
            'extension_of_booking_id': 101,
            'original_start_review_reason': 'SERVICE_NOT_STARTED',
            'booking_group': {
              'booking_group_id': 101,
              'original_booking_id': 101,
              'active_service_booking_id': 102,
              'original_duration_minutes': 120,
              'extension_duration_minutes': 60,
              'total_confirmed_duration_minutes': 180,
            },
          });
        }
        fail('Unexpected GET $path');
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final rows = await datasource.listBookingsData(
        filter: 'all',
        page: 3,
        perPage: 50,
      );
      expect(rows.single.id, 102);
      expect(rows.single.isExtensionBooking, isTrue);
      expect(rows.single.extensionOfBookingId, 101);

      final detail = await datasource.getBookingDetails(102);
      expect(detail.bookingGroupId, 101);
      expect(detail.originalBookingId, 101);
      expect(detail.originalStartReviewReason, 'SERVICE_NOT_STARTED');
    });

    test('reads booking session and posts Start OTP / empty start-extension',
        () async {
      final client = _FakeApiClient(
        (path, query) async {
          expect(path, SportoApiEndpoints.refereeBookings.session(102));
          return _envelope({
            'booking_id': 102,
            'extension_of_booking_id': 101,
            'is_extension': true,
            'booking_status': 'CONFIRMED',
            'payment_status': 'SUCCESS',
            'session_status': 'NOT_STARTED',
            'server_time': '2026-12-08T13:40:00+00:00',
            'remaining_seconds': null,
            'can_start_session': false,
            'can_start_extended_session': true,
            'extension_start_window_open': true,
            'extension_start_deadline_at': '2026-12-08T13:45:00+00:00',
            'original_start_review_reason': 'SERVICE_NOT_STARTED',
          });
        },
        postHandler: (path, body) async {
          if (path == SportoApiEndpoints.refereeBookings.verifyStart(101)) {
            expect(body, {'otp': '123456'});
            return _envelope({
              'booking_id': 101,
              'booking_status': 'ONGOING',
              'session_status': 'STARTED',
              'start_authorization_method': 'INITIAL_OTP_START',
            });
          }
          if (path == SportoApiEndpoints.refereeBookings.startExtension(102)) {
            expect(body, const <String, dynamic>{});
            return _envelope({
              'booking_id': 102,
              'booking_status': 'ONGOING',
              'session_status': 'STARTED',
              'start_authorization_method': 'LINKED_EXTENSION_START',
              'remaining_seconds': 3000,
            });
          }
          fail('Unexpected POST $path');
        },
      );
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final session = await datasource.getBookingSession(102);
      expect(session.bookingId, 102);
      expect(session.isChildExtension, isTrue);
      expect(session.canStartSession, isFalse);
      expect(session.canStartExtendedSession, isTrue);
      expect(session.extensionStartWindowOpen, isTrue);
      expect(session.extensionStartDeadlineAt, '2026-12-08T13:45:00+00:00');
      expect(session.originalStartReviewReason, 'SERVICE_NOT_STARTED');

      final originalStarted = await datasource.verifyBookingStartOtp(
        101,
        otp: '123456',
      );
      expect(originalStarted.startAuthorizationMethod, 'INITIAL_OTP_START');

      final extensionStarted = await datasource.startExtendedSession(102);
      expect(extensionStarted.bookingId, 102);
      expect(
        extensionStarted.startAuthorizationMethod,
        'LINKED_EXTENSION_START',
      );
      expect(extensionStarted.remainingSeconds, 3000);
      expect(
        client.postCalls,
        [
          SportoApiEndpoints.refereeBookings.verifyStart(101),
          SportoApiEndpoints.refereeBookings.startExtension(102),
        ],
      );
    });
  });

  group('bank writes', () {
    test('posts the canonical body and parses created details', () async {
      final client = _FakeApiClient(
        (path, query) async => throw StateError('Unexpected GET $path'),
        postHandler: (path, body) async {
          expect(path, SportoApiEndpoints.bank.add);
          expect(body, {
            'type': 'BANK',
            'details': {
              'account_number': '000011112222',
              'account_holder': 'Sample Holder',
              'ifsc': 'TEST0001234',
            },
            'bank_name': 'Sample Bank',
            'is_default': true,
          });
          return _envelope(<String, dynamic>{
            'id': 1,
            'type': 'BANK',
            'bank_name': 'Sample Bank',
            'masked_account_number': '********9012',
            'is_default': true,
          });
        },
      );
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final created = await datasource.addBankDetails(
        RefereeBankDetailsRequest.bankAccount(
          accountNumber: '000011112222',
          accountHolder: 'Sample Holder',
          ifsc: 'TEST0001234',
          bankName: 'Sample Bank',
          isDefault: true,
        ),
      );

      expect(created.id, 1);
      expect(created.displayName, 'Sample Bank');
      expect(created.lastFour, '9012');
      expect(created.isDefault, isTrue);
      expect(client.postCalls, [SportoApiEndpoints.bank.add]);
    });

    test('returns the fallback when the response has no data', () async {
      final client = _FakeApiClient(
        (path, query) async => throw StateError('Unexpected GET $path'),
        postHandler: (path, body) async => _envelope(null),
      );
      final datasource = RefereeRemoteDataSource(apiClient: client);
      const fallback = RefereeBankDetails(
        id: 7,
        type: 'UPI',
        upiId: 'sample@upi',
      );

      final created = await datasource.addBankDetails(
        RefereeBankDetailsRequest.upi(upi: 'sample@upi'),
        fallback: fallback,
      );

      expect(created.id, 7);
      expect(created.isUpi, isTrue);
      expect(created.displayName, 'sample@upi');
    });
  });

  group('listBankDetailsData', () {
    test('returns an empty list for data: []', () async {
      final client = _FakeApiClient((path, query) async {
        expect(path, SportoApiEndpoints.bank.list);
        return _envelope(const []);
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      expect(await datasource.listBankDetailsData(), isEmpty);
    });

    test('parses saved BANK rows nested under data.data', () async {
      final client = _FakeApiClient((path, query) async {
        expect(path, SportoApiEndpoints.bank.list);
        return _envelope(<String, dynamic>{
          'data': [
            {
              'id': 1,
              'type': 'BANK',
              'bank_name': 'Sample Bank',
              'masked_account_number': '********9012',
              'is_active': true,
              'is_default': true,
            },
          ],
        });
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final rows = await datasource.listBankDetailsData();
      expect(rows.single.displayName, 'Sample Bank');
      expect(rows.single.lastFour, '9012');
      expect(rows.single.isDefault, isTrue);
    });
  });

  group('wallet receipt and statement', () {
    test('parses the wallet transaction receipt by id', () async {
      final client = _FakeApiClient((path, query) async {
        expect(path, SportoApiEndpoints.dashboard.walletTransaction(31));
        return _envelope(<String, dynamic>{
          'id': 31,
          'reference': 'd64f4f19',
          'amount': '100.25',
          'currency': 'INR',
          'direction': 'CREDIT',
          'status': 2,
          'status_label': 'Completed',
          'booking_id': 12,
          'match_id': 501,
        });
      });
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final row = await datasource.getWalletTransactionData(31);

      expect(row.id, 31);
      expect(row.amount, 100.25);
      expect(row.isCredit, isTrue);
      expect(row.matchId, 501);
    });

    test('returns the CSV statement as raw text', () async {
      final client = _FakeApiClient(
        (path, query) async => throw StateError('Unexpected GET $path'),
        textHandler: (path) async {
          expect(path, SportoApiEndpoints.dashboard.walletStatement);
          return 'id,amount\n31,100.25\n';
        },
      );
      final datasource = RefereeRemoteDataSource(apiClient: client);

      final csv = await datasource.downloadWalletStatementCsv();

      expect(csv, contains('100.25'));
      expect(client.textCalls, [
        SportoApiEndpoints.dashboard.walletStatement,
      ]);
    });
  });
}

typedef _GetHandler = Future<Map<String, dynamic>> Function(
  String path,
  Map<String, dynamic>? queryParameters,
);

typedef _PostHandler = Future<Map<String, dynamic>> Function(
  String path,
  Map<String, dynamic>? body,
);

typedef _TextHandler = Future<String> Function(String path);

class _FakeApiClient extends SportoApiClient {
  _FakeApiClient(
    this._handler, {
    _PostHandler? postHandler,
    _TextHandler? textHandler,
  })  : _postHandler = postHandler,
        _textHandler = textHandler,
        super(baseUrl: 'https://example.test');

  final _GetHandler _handler;
  final _PostHandler? _postHandler;
  final _TextHandler? _textHandler;
  final List<String> calls = [];
  final List<String> postCalls = [];
  final List<String> textCalls = [];

  int callsFor(String path) => calls.where((call) => call == path).length;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    calls.add(path);
    return _handler(path, queryParameters);
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
  }) {
    postCalls.add(path);
    final handler = _postHandler;
    if (handler == null) throw StateError('Unexpected POST $path');
    return handler(path, body);
  }

  @override
  Future<String> getText(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    textCalls.add(path);
    final handler = _textHandler;
    if (handler == null) throw StateError('Unexpected GET(text) $path');
    return handler(path);
  }
}
