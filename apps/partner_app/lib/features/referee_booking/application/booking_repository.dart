import 'dart:math';

import 'package:partner_data/partner_data.dart';

import 'booking_models.dart';

/// Repository contract for the referee-booking flow.
///
/// [ApiBookingRepository] is the production implementation (partner
/// booking APIs). [MockBookingRepository] exists for tests/goldens only;
/// it is never wired in the router.
abstract class BookingRepository {
  Future<List<Booking>> fetchBookings();
  Future<List<Sport>> fetchSports();

  /// Last-assigned referees (overview "Last Assigned" section).
  Future<List<Referee>> fetchReferees();

  /// Eligible referees for a slot (`POST /referee/search`).
  Future<List<Referee>> discoverReferees({
    required int sportId,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
  });

  /// Exact price for a slot (`POST /referee/quote`).
  Future<BookingQuote> fetchQuote({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  });

  Future<Booking> getBooking(String bookingId);

  /// Creates the linked extension booking for [bookingId]
  /// (`POST /referee/bookings/{id}/extend`); the returned booking is in
  /// PENDING_PAYMENT and must be paid via [payBooking].
  Future<Booking> extendBooking(String bookingId, int additionalHours);

  /// Read-only extension eligibility and price
  /// (`POST /referee/bookings/{id}/extension-quote`). Call this before
  /// [extendBooking] and only extend when [ExtensionQuote.available].
  Future<ExtensionQuote> fetchExtensionQuote(
    String bookingId,
    int additionalHours,
  );

  Future<Booking> confirmBooking(Booking draft);

  /// Pays [bookingId]. Wallet is the only implemented method; any other
  /// [Payment] throws an honest "not available" error.
  Future<void> payBooking(String bookingId, Payment method);

  /// Submits a rating + written review for [bookingId]
  /// (`POST /referee/bookings/{id}/review`). Tags are UI-only and are not
  /// stored by the API.
  Future<void> submitReview(String bookingId, Rating rating);

  Future<Booking> createBooking({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  });
}

/// In-memory mock. No network calls.
class MockBookingRepository implements BookingRepository {
  final Duration minDelay;
  final Duration maxDelay;
  final Random _random;

  MockBookingRepository({
    this.minDelay = const Duration(milliseconds: 100),
    this.maxDelay = const Duration(milliseconds: 500),
    int? seed,
  }) : _random = Random(seed);

  /// No artificial delay (used by golden tests).
  MockBookingRepository.instant({int? seed})
      : minDelay = Duration.zero,
        maxDelay = Duration.zero,
        _random = Random(seed);

  Future<void> _delay() async {
    if (maxDelay == Duration.zero) return;
    final lo = minDelay.inMilliseconds;
    final hi = maxDelay.inMilliseconds;
    final ms = lo + _random.nextInt((hi - lo).clamp(1, 1 << 30));
    await Future<void>.delayed(Duration(milliseconds: ms));
  }

  @override
  Future<List<Booking>> fetchBookings() async {
    await _delay();
    return const [
      Booking(
        id: 'REF-71858723',
        status: BookingStatus.upcoming,
        refereeName: 'Suresh Reddy',
        sport: 'Cricket',
        level: 3,
        durationLabel: 'Full Day',
        dateLabel: '13 Oct 2026',
        timeLabel: '5:00 PM',
        price: 2750,
      ),
      Booking(
        id: 'REF-71910900',
        status: BookingStatus.ongoing,
        refereeName: 'Vijay Mohan',
        sport: 'Cricket',
        level: 3,
        durationLabel: 'Full Day',
        dateLabel: '13 Oct 2026',
        timeLabel: '5:00 PM',
        price: 2750,
      ),
      Booking(
        id: 'REF-71200455',
        status: BookingStatus.completed,
        refereeName: 'Ravi Kumar',
        sport: 'Cricket',
        level: 2,
        durationLabel: '2 Hours',
        dateLabel: '12 Oct 2026',
        timeLabel: '7:00 PM',
        price: 2750,
      ),
    ];
  }

  @override
  Future<List<Sport>> fetchSports() async {
    await _delay();
    return const [
      Sport(id: 'cricket', name: 'Cricket'),
      Sport(id: 'football', name: 'Football'),
      Sport(id: 'badminton', name: 'Badminton'),
      Sport(id: 'basketball', name: 'Basketball'),
      Sport(id: 'volleyball', name: 'Volleyball'),
    ];
  }

  @override
  Future<List<Referee>> discoverReferees({
    required int sportId,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
  }) =>
      fetchReferees();

  @override
  Future<BookingQuote> fetchQuote({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    await _delay();
    final fee = 200.0 * durationMinutes / 60;
    final platform = (fee * 0.001 * 100).round() / 100;
    return BookingQuote(
      refereeFee: fee,
      platformFee: platform,
      total: fee + platform,
    );
  }

  @override
  Future<Booking> getBooking(String bookingId) async {
    await _delay();
    return Booking(
      id: bookingId,
      status: BookingStatus.ongoing,
      refereeName: 'Suresh Reddy',
      sport: 'Cricket',
      level: 3,
      durationLabel: '2 Hours',
      dateLabel: '15 Dec 2026',
      timeLabel: '5:00 PM',
      price: 400.4,
      venue: 'Kompally Turf Arena',
      refereeFee: 400,
      platformFee: 0.4,
      durationMinutes: 120,
      scheduledStartAt: '2026-12-15T17:00:00+05:30',
      scheduledEndAt: '2026-12-15T19:00:00+05:30',
    );
  }

  @override
  Future<Booking> extendBooking(String bookingId, int additionalHours) async {
    await _delay();
    final fee = 200.0 * additionalHours;
    final platform = (fee * 0.001 * 100).round() / 100;
    return Booking(
      id: 'EXT-$bookingId',
      status: BookingStatus.upcoming,
      refereeName: 'Suresh Reddy',
      sport: 'Cricket',
      level: 3,
      durationLabel: '$additionalHours Hours',
      dateLabel: '15 Dec 2026',
      timeLabel: '7:00 PM',
      price: fee + platform,
      venue: 'Kompally Turf Arena',
      refereeFee: fee,
      platformFee: platform,
      durationMinutes: additionalHours * 60,
      scheduledStartAt: '2026-12-15T19:00:00+05:30',
      scheduledEndAt: '2026-12-15T22:00:00+05:30',
    );
  }

  @override
  Future<ExtensionQuote> fetchExtensionQuote(
    String bookingId,
    int additionalHours,
  ) async {
    await _delay();
    final fee = 200.0 * additionalHours;
    final platform = (fee * 0.001 * 100).round() / 100;
    return ExtensionQuote(
      available: true,
      maxAdditionalHours: 12,
      refereeFee: fee,
      platformFee: platform,
      total: fee + platform,
      startAt: '2026-12-15T19:00:00+05:30',
      endAt: '2026-12-15T22:00:00+05:30',
    );
  }

  @override
  Future<List<Referee>> fetchReferees() async {
    await _delay();
    return const [
      Referee(
        id: 'r1',
        name: 'Suresh Reddy',
        sport: 'Cricket',
        level: 3,
        rating: 4.8,
        matches: 34,
        pricePerMatch: 1800,
        distanceKm: 3.6,
      ),
      Referee(
        id: 'r2',
        name: 'Vijay Mohan',
        sport: 'Cricket',
        level: 3,
        rating: 4.6,
        matches: 28,
        pricePerMatch: 1800,
        distanceKm: 4.2,
      ),
    ];
  }

  @override
  Future<Booking> confirmBooking(Booking draft) async {
    await _delay();
    return draft;
  }

  @override
  Future<void> payBooking(String bookingId, Payment method) async {
    await _delay();
    if (method.id != 'wallet') {
      throw StateError(
        '${method.label} payments are not available yet. '
        'Please pay from your wallet.',
      );
    }
  }

  @override
  Future<void> submitReview(String bookingId, Rating rating) async {
    await _delay();
  }

  @override
  Future<Booking> createBooking({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    await _delay();
    return Booking(
      id: 'REF-${DateTime.now().millisecondsSinceEpoch}',
      status: BookingStatus.upcoming,
      refereeName: refereeId == null ? 'Awaiting referee' : 'Assigned Referee',
      sport: 'Cricket',
      level: 3,
      durationLabel: '${(durationMinutes / 60).toStringAsFixed(0)} Hours',
      dateLabel: bookingDate,
      timeLabel: startTime,
      price: 400,
      venue: venueName,
    );
  }
}

/// Real partner-booking repository backed by the partner booking APIs.
class ApiBookingRepository implements BookingRepository {
  ApiBookingRepository({required this.remote});

  final PartnerRemoteDataSource remote;

  @override
  Future<List<Booking>> fetchBookings() async {
    final page = await remote.listPartnerBookings(filter: 'all', perPage: 50);
    return page.items.map(_toBooking).toList();
  }

  @override
  Future<List<Sport>> fetchSports() async {
    // Real catalogue from the partner sports endpoint. No fabricated
    // fallback: errors propagate so the UI can show an honest retry state.
    final sports = await remote.getTournamentSportsData();
    return sports
        .map((sport) => Sport(id: '${sport.id}', name: sport.name))
        .toList();
  }

  @override
  Future<List<Referee>> discoverReferees({
    required int sportId,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
  }) async {
    final page = await remote.discoverAvailableReferees(
      sportId: sportId,
      bookingMethod: 'QUICK',
      bookingType: bookingType,
      bookingDate: bookingDate,
      startTime: startTime,
      durationMinutes: durationMinutes,
      city: city,
      venueName: venueName,
    );
    return page.items.map((ref) {
      final sportName = ref.sports
          .where((s) => s.id == sportId)
          .map((s) => s.name)
          .firstOrNull;
      final fee = double.tryParse(ref.price.refereeFee ?? '') ??
          (double.tryParse(ref.unitAmount ?? '') ?? 0) * durationMinutes / 60;
      return Referee(
        id: '${ref.refereeId}',
        name: ref.displayName,
        sport:
            sportName ?? (ref.sports.isNotEmpty ? ref.sports.first.name : ''),
        level: 0,
        rating: ref.ratingAverage ?? 0,
        matches: ref.matchesHandledCount ?? 0,
        pricePerMatch: fee,
        distanceKm: ref.distanceKm,
        experienceYears: ref.experienceYears,
        available: ref.available,
      );
    }).toList();
  }

  @override
  Future<BookingQuote> fetchQuote({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    final quote = await remote.calculateBookingQuote(
      PartnerBookingQuoteRequest(
        sportId: sportId,
        bookingMethod: bookingMethod,
        bookingType: bookingType,
        bookingDate: bookingDate,
        startTime: startTime,
        durationMinutes: durationMinutes,
        venueName: venueName,
        city: city,
        refereeId: refereeId,
      ),
    );
    return BookingQuote(
      refereeFee: double.tryParse(quote.refereeFee ?? '') ?? 0,
      platformFee: double.tryParse(quote.platformFee ?? '') ?? 0,
      total: double.tryParse(quote.totalAmount ?? '') ?? 0,
      currency: quote.currency ?? 'INR',
    );
  }

  @override
  Future<Booking> getBooking(String bookingId) async {
    final booking = await remote.getPartnerBooking(bookingId);
    return _toBooking(booking);
  }

  @override
  Future<Booking> extendBooking(
    String bookingId,
    int additionalHours,
  ) async {
    final booking = await remote.extendPartnerBooking(
      bookingId,
      additionalHours: additionalHours,
    );
    return _toBooking(booking);
  }

  @override
  Future<ExtensionQuote> fetchExtensionQuote(
    String bookingId,
    int additionalHours,
  ) async {
    final quote = await remote.getPartnerBookingExtensionQuote(
      bookingId,
      additionalHours: additionalHours,
    );
    return ExtensionQuote(
      available: quote.available,
      maxAdditionalHours: quote.maxAdditionalHours,
      unavailableReason: quote.unavailableReason,
      startAt: quote.startAt,
      endAt: quote.endAt,
      refereeFee: double.tryParse(quote.refereeFee ?? ''),
      platformFee: double.tryParse(quote.platformFee ?? ''),
      total: double.tryParse(quote.totalAmount ?? ''),
      currency: quote.currency ?? 'INR',
    );
  }

  @override
  Future<List<Referee>> fetchReferees() async {
    try {
      final page = await remote.listLastAssignedReferees(perPage: 50);
      if (page.items.isNotEmpty) {
        return page.items
            .map((ref) => Referee(
                  id: '${ref.refereeId}',
                  name: ref.displayName,
                  sport:
                      ref.sports.isNotEmpty ? ref.sports.first.name : 'Cricket',
                  level: 3,
                  rating: ref.ratingAverage ?? 0,
                  matches: ref.matchesHandledCount ?? 0,
                  pricePerMatch: double.tryParse(ref.unitAmount ?? '') ?? 0,
                  distanceKm: ref.distanceKm,
                ))
            .toList();
      }
    } catch (_) {}
    return const [];
  }

  @override
  Future<Booking> confirmBooking(Booking draft) async => draft;

  @override
  Future<void> payBooking(String bookingId, Payment method) async {
    // Wallet is the only referee payment method the backend implements;
    // card/UPI/G Pay are Figma-only. Fail honestly instead of pretending.
    if (method.id != 'wallet') {
      throw StateError(
        '${method.label} payments are not available yet. '
        'Please pay from your wallet.',
      );
    }
    await remote.payPartnerBookingWallet(
      bookingId,
      idempotencyKey:
          'partner-pay-$bookingId-${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  @override
  Future<void> submitReview(String bookingId, Rating rating) async {
    // The API stores the star rating and written comment only; quick tags
    // are UI-only and are intentionally not sent.
    await remote.submitPartnerBookingReview(
      bookingId,
      rating: rating.stars,
      comment: rating.review,
    );
  }

  Booking _toBooking(PartnerBooking booking) {
    final raw = booking.raw;
    final status = _status(booking);
    final durationMinutes = (raw['duration_minutes'] as num?)?.toInt() ??
        int.tryParse('${raw['duration_minutes'] ?? ''}');
    return Booking(
      id: '${booking.id}',
      status: status,
      refereeName: raw['referee_name']?.toString() ??
          raw['selected_referee_name']?.toString() ??
          'Awaiting referee',
      sport: raw['sport_name']?.toString() ?? '',
      level: 3,
      durationLabel: durationMinutes != null
          ? (durationMinutes % 60 == 0
              ? '${durationMinutes ~/ 60} Hour${durationMinutes == 60 ? '' : 's'}'
              : '$durationMinutes min')
          : '',
      dateLabel: raw['booking_date']?.toString() ?? '',
      timeLabel: raw['start_time']?.toString() ?? '',
      price: double.tryParse(booking.totalAmount ?? '') ?? 0,
      venue: raw['venue_name']?.toString() ?? '',
      refereeFee: double.tryParse('${raw['referee_fee'] ?? ''}'),
      platformFee: double.tryParse('${raw['platform_fee'] ?? ''}'),
      durationMinutes: durationMinutes,
      scheduledStartAt: raw['scheduled_start_at']?.toString(),
      scheduledEndAt: raw['scheduled_end_at']?.toString(),
    );
  }

  @override
  Future<Booking> createBooking({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String venueName,
    required String city,
    int? refereeId,
  }) async {
    final booking = await remote.createPartnerBooking(
      PartnerBookingCreateRequest(
        sportId: sportId,
        bookingMethod: bookingMethod,
        bookingType: bookingType,
        bookingDate: bookingDate,
        startTime: startTime,
        durationMinutes: durationMinutes,
        venueName: venueName,
        city: city,
        refereeId: refereeId,
      ),
    );
    return _toBooking(booking);
  }

  BookingStatus _status(PartnerBooking booking) {
    switch (booking.bookingStatus) {
      case 'COMPLETED':
        return BookingStatus.completed;
      case 'ONGOING':
      case 'STARTED':
        return BookingStatus.ongoing;
      default:
        return BookingStatus.upcoming;
    }
  }
}
