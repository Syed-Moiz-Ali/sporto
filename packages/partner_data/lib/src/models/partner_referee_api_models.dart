/// Models for the canonical partner referee APIs under
/// `/api/v1/partner/referee` (MD06 frontend integration doc, verified live
/// 2026-12-19).
library;

import 'partner_referee_booking_models.dart';

String? _text(dynamic value) {
  final text = value?.toString().trim();
  return (text == null || text.isEmpty) ? null : text;
}

int? _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}');
}

double? _double(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}');
}

bool _bool(dynamic value) => value == true || value == 1 || value == '1';

Map<String, dynamic> _map(dynamic value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

List<Map<String, dynamic>> _maps(dynamic value) => value is List
    ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : const [];

/// One row of `GET /v1/partner/referee/directory`.
class PartnerDirectoryReferee {
  const PartnerDirectoryReferee({
    required this.id,
    this.name,
    this.profilePhotoUrl,
    this.status,
  });

  final int id;
  final String? name;
  final String? profilePhotoUrl;
  final String? status;

  factory PartnerDirectoryReferee.fromJson(Map<String, dynamic> json) =>
      PartnerDirectoryReferee(
        id: _int(json['id']) ?? 0,
        name: _text(json['name']),
        profilePhotoUrl: _text(json['profile_photo_url']),
        status: _text(json['status']),
      );
}

/// One hourly/daily rate option from `/rates` or a referee profile.
class PartnerRefereeRate {
  const PartnerRefereeRate({
    this.rateId,
    this.personalRateId,
    this.unitAmount,
    this.platformFeeBps,
    this.dailyMinutes,
    this.currency,
    this.scope,
  });

  final int? rateId;
  final int? personalRateId;
  final String? unitAmount;
  final int? platformFeeBps;
  final int? dailyMinutes;
  final String? currency;

  /// `SPORT` (shared fallback) or `REFEREE` (personal rate).
  final String? scope;

  bool get isPersonal => personalRateId != null || scope == 'REFEREE';

  factory PartnerRefereeRate.fromJson(Map<String, dynamic> json) =>
      PartnerRefereeRate(
        rateId: _int(json['rate_id']),
        personalRateId: _int(json['personal_rate_id']),
        unitAmount: _text(json['unit_amount']),
        platformFeeBps: _int(json['platform_fee_bps']),
        dailyMinutes: _int(json['daily_minutes']),
        currency: _text(json['currency']),
        scope: _text(json['scope']),
      );
}

/// `POST /v1/partner/referee/rates` (and the `rates` block of a profile).
class PartnerRefereeRates {
  const PartnerRefereeRates({
    this.sportId,
    this.refereeId,
    this.quickBookingUsesSportRate,
    this.personalRatesApplyTo,
    this.hourly,
    this.daily,
    this.dailyExtraHourUnitAmount,
    this.dailyMaxAdditionalHours,
  });

  final int? sportId;
  final int? refereeId;
  final bool? quickBookingUsesSportRate;

  /// e.g. `DIRECT` — where personal referee rates apply.
  final String? personalRatesApplyTo;
  final PartnerRefereeRate? hourly;
  final PartnerRefereeRate? daily;
  final String? dailyExtraHourUnitAmount;
  final int? dailyMaxAdditionalHours;

  factory PartnerRefereeRates.fromJson(Map<String, dynamic> json) {
    final rates = _map(json['rates']);
    return PartnerRefereeRates(
      sportId: _int(json['sport_id']),
      refereeId: _int(json['referee_id']),
      quickBookingUsesSportRate: json['quick_booking_uses_sport_rate'] is bool
          ? json['quick_booking_uses_sport_rate'] as bool
          : null,
      personalRatesApplyTo: _text(json['personal_rates_apply_to']),
      hourly: rates['hourly'] is Map
          ? PartnerRefereeRate.fromJson(_map(rates['hourly']))
          : null,
      daily: rates['daily'] is Map
          ? PartnerRefereeRate.fromJson(_map(rates['daily']))
          : null,
      dailyExtraHourUnitAmount: _text(json['daily_extra_hour_unit_amount']),
      dailyMaxAdditionalHours: _int(json['daily_max_additional_hours']),
    );
  }
}

/// One date chip from `POST /availability`.
class PartnerCalendarDay {
  const PartnerCalendarDay({this.date, this.available = false});

  final String? date;
  final bool available;

  factory PartnerCalendarDay.fromJson(Map<String, dynamic> json) =>
      PartnerCalendarDay(
        date: _text(json['date']),
        available: _bool(json['available']),
      );
}

/// `POST /v1/partner/referee/availability` response: seven day chips and
/// the available start slots for the requested date. A snapshot only —
/// the quote must be refreshed before payment.
class PartnerRefereeAvailability {
  const PartnerRefereeAvailability({
    this.bookingDate,
    this.bookingType,
    this.bookingMethod,
    this.refereeId,
    this.timezone,
    this.durationMinutes,
    this.additionalHours = 0,
    this.calendarDays = const [],
    this.slots = const [],
    this.availabilityIsLiveSnapshot = false,
    this.quoteMustBeRefreshedBeforePayment = false,
  });

  final String? bookingDate;
  final String? bookingType;
  final String? bookingMethod;
  final int? refereeId;
  final String? timezone;
  final int? durationMinutes;
  final int additionalHours;
  final List<PartnerCalendarDay> calendarDays;

  /// Start times (e.g. `10:00`) available on [bookingDate].
  final List<String> slots;
  final bool availabilityIsLiveSnapshot;
  final bool quoteMustBeRefreshedBeforePayment;

  factory PartnerRefereeAvailability.fromJson(Map<String, dynamic> json) =>
      PartnerRefereeAvailability(
        bookingDate: _text(json['booking_date']),
        bookingType: _text(json['booking_type']),
        bookingMethod: _text(json['booking_method']),
        refereeId: _int(json['referee_id']),
        timezone: _text(json['timezone']),
        durationMinutes: _int(json['duration_minutes']),
        additionalHours: _int(json['additional_hours']) ?? 0,
        calendarDays: _maps(json['calendar_days'])
            .map(PartnerCalendarDay.fromJson)
            .toList(),
        slots: json['slots'] is List
            ? (json['slots'] as List).map((e) => e.toString()).toList()
            : const [],
        availabilityIsLiveSnapshot:
            _bool(json['availability_is_live_snapshot']),
        quoteMustBeRefreshedBeforePayment:
            _bool(json['quote_must_be_refreshed_before_payment']),
      );
}

/// `POST /v1/partner/referee/{referee}/profile` response: public profile,
/// actual ratings, certification and rates.
class PartnerRefereePublicProfile {
  const PartnerRefereePublicProfile({
    this.refereeId,
    this.displayName,
    this.profilePhoto,
    this.sports = const [],
    this.experienceYears,
    this.highestQualification,
    this.publicBio,
    this.certificationTitle,
    this.certificationLevel,
    this.matchesHandledCount,
    this.reviewsCount,
    this.ratingAverage,
    this.ratingBreakdown = const {},
    this.acceptingBookings = false,
    this.availableForSelectedSlot,
    this.distanceKm,
    this.locationBasis,
    this.preferredCity,
    this.rates,
    this.reviewsAreFromFundedCompletedBookings = false,
  });

  final int? refereeId;
  final String? displayName;
  final String? profilePhoto;
  final List<PartnerAvailableRefereeSport> sports;
  final int? experienceYears;
  final String? highestQualification;
  final String? publicBio;
  final String? certificationTitle;
  final String? certificationLevel;
  final int? matchesHandledCount;
  final int? reviewsCount;
  final double? ratingAverage;

  /// Star -> count, e.g. `{"5": 3, "4": 1}`.
  final Map<String, int> ratingBreakdown;
  final bool acceptingBookings;

  /// Null when the request had no slot to evaluate.
  final bool? availableForSelectedSlot;
  final double? distanceKm;
  final String? locationBasis;
  final String? preferredCity;
  final PartnerRefereeRates? rates;
  final bool reviewsAreFromFundedCompletedBookings;

  factory PartnerRefereePublicProfile.fromJson(Map<String, dynamic> json) {
    final breakdown = _map(json['rating_breakdown']);
    return PartnerRefereePublicProfile(
      refereeId: _int(json['referee_id']),
      displayName: _text(json['display_name']),
      profilePhoto: _text(json['profile_photo']),
      sports: _maps(json['sports'])
          .map((e) => PartnerAvailableRefereeSport(
                id: _int(e['id']) ?? 0,
                name: _text(e['name']) ?? 'Sport',
              ))
          .toList(),
      experienceYears: _int(json['experience_years']),
      highestQualification: _text(json['highest_qualification']),
      publicBio: _text(json['public_bio']),
      certificationTitle: _text(json['certification_title']),
      certificationLevel: _text(json['certification_level']),
      matchesHandledCount: _int(json['matches_handled_count']),
      reviewsCount: _int(json['reviews_count']),
      ratingAverage: _double(json['rating_average']),
      ratingBreakdown: {
        for (final entry in breakdown.entries)
          entry.key: _int(entry.value) ?? 0,
      },
      acceptingBookings: _bool(json['accepting_bookings']),
      availableForSelectedSlot: json['available_for_selected_slot'] is bool
          ? json['available_for_selected_slot'] as bool
          : null,
      distanceKm: _double(json['distance_km']),
      locationBasis: _text(json['location_basis']),
      preferredCity: _text(json['preferred_city']),
      rates: json['rates'] is Map
          ? PartnerRefereeRates.fromJson(_map(json['rates']))
          : null,
      reviewsAreFromFundedCompletedBookings:
          _bool(json['reviews_are_from_funded_completed_bookings']),
    );
  }
}

/// One verified review from `GET /{referee}/reviews`.
class PartnerRefereeReview {
  const PartnerRefereeReview({
    this.id,
    this.rating,
    this.comment,
    this.partnerName,
    this.createdAt,
  });

  final int? id;
  final int? rating;
  final String? comment;
  final String? partnerName;
  final String? createdAt;

  factory PartnerRefereeReview.fromJson(Map<String, dynamic> json) =>
      PartnerRefereeReview(
        id: _int(json['id']),
        rating: _int(json['rating']),
        comment: _text(json['comment']),
        partnerName: _text(json['partner_name'] ?? json['reviewer_name']),
        createdAt: _text(json['created_at']),
      );
}

/// Paginated reviews response.
class PartnerRefereeReviewPage {
  const PartnerRefereeReviewPage({
    this.currentPage = 1,
    this.total = 0,
    this.items = const [],
  });

  final int currentPage;
  final int total;
  final List<PartnerRefereeReview> items;

  factory PartnerRefereeReviewPage.fromJson(Map<String, dynamic> json) =>
      PartnerRefereeReviewPage(
        currentPage: _int(json['current_page']) ?? 1,
        total: _int(json['total']) ?? 0,
        items: _maps(json['data'])
            .map(PartnerRefereeReview.fromJson)
            .toList(growable: false),
      );
}

/// `POST /bookings/{booking}/extension-quote`: read-only duration
/// eligibility and price (creates nothing, holds no slot).
class PartnerBookingExtensionQuote {
  const PartnerBookingExtensionQuote({
    this.available = false,
    this.maxAdditionalHours,
    this.unavailableReason,
    this.originalEndAt,
    this.startAt,
    this.endAt,
    this.refereeFee,
    this.platformFee,
    this.totalAmount,
    this.currency,
    this.pricingSnapshot = const {},
  });

  final bool available;
  final int? maxAdditionalHours;
  final String? unavailableReason;
  final String? originalEndAt;
  final String? startAt;
  final String? endAt;
  final String? refereeFee;
  final String? platformFee;
  final String? totalAmount;
  final String? currency;
  final Map<String, dynamic> pricingSnapshot;

  factory PartnerBookingExtensionQuote.fromJson(Map<String, dynamic> json) {
    final price = _map(json['price']);
    return PartnerBookingExtensionQuote(
      available: _bool(json['available']),
      maxAdditionalHours: _int(json['max_additional_hours']),
      unavailableReason: _text(json['unavailable_reason'] ?? json['reason']),
      originalEndAt: _text(json['original_end_at']),
      startAt: _text(json['start_at']),
      endAt: _text(json['end_at']),
      refereeFee: _text(json['referee_fee'] ?? price['referee_fee']),
      platformFee: _text(json['platform_fee'] ?? price['platform_fee']),
      totalAmount: _text(json['total_amount'] ?? price['total_amount']),
      currency: _text(json['currency'] ?? price['currency']),
      pricingSnapshot:
          _map(json['pricing_snapshot'] ?? price['pricing_snapshot']),
    );
  }
}

/// `GET /bookings/{booking}/session`: session state and server time.
class PartnerBookingSession {
  const PartnerBookingSession({
    this.bookingId,
    this.refereeId,
    this.matchId,
    this.bookingStatus,
    this.paymentStatus,
    this.refereeFee,
    this.platformFee,
    this.totalAmount,
    this.currency,
    this.sessionStatus,
    this.startAuthorizationMethod,
    this.timezone,
    this.startedAt,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.scheduledStartLocal,
    this.scheduledEndLocal,
    this.serverTime,
    this.remainingSeconds,
    this.endedAt,
    this.endedByUserId,
    this.completedAt,
    this.earningStatus,
    this.originalStartReviewReason,
    this.raw = const {},
  });

  final int? bookingId;
  final int? refereeId;
  final int? matchId;
  final String? bookingStatus;
  final String? paymentStatus;
  final String? refereeFee;
  final String? platformFee;
  final String? totalAmount;
  final String? currency;
  final String? sessionStatus;
  final String? startAuthorizationMethod;
  final String? timezone;
  final String? startedAt;
  final String? scheduledStartAt;
  final String? scheduledEndAt;
  final String? scheduledStartLocal;
  final String? scheduledEndLocal;
  final String? serverTime;
  final int? remainingSeconds;
  final String? endedAt;
  final int? endedByUserId;
  final String? completedAt;
  final String? earningStatus;
  final String? originalStartReviewReason;
  final Map<String, dynamic> raw;

  factory PartnerBookingSession.fromJson(Map<String, dynamic> json) =>
      PartnerBookingSession(
        bookingId: _int(json['booking_id']),
        refereeId: _int(json['referee_id']),
        matchId: _int(json['match_id']),
        bookingStatus: _text(json['booking_status']),
        paymentStatus: _text(json['payment_status']),
        refereeFee: _text(json['referee_fee']),
        platformFee: _text(json['platform_fee']),
        totalAmount: _text(json['total_amount']),
        currency: _text(json['currency']),
        sessionStatus: _text(json['session_status']),
        startAuthorizationMethod: _text(json['start_authorization_method']),
        timezone: _text(json['timezone']),
        startedAt: _text(json['started_at']),
        scheduledStartAt: _text(json['scheduled_start_at']),
        scheduledEndAt: _text(json['scheduled_end_at']),
        scheduledStartLocal: _text(json['scheduled_start_local']),
        scheduledEndLocal: _text(json['scheduled_end_local']),
        serverTime: _text(json['server_time']),
        remainingSeconds: _int(json['remaining_seconds']),
        endedAt: _text(json['ended_at']),
        endedByUserId: _int(json['ended_by_user_id']),
        completedAt: _text(json['completed_at']),
        earningStatus: _text(json['earning_status']),
        originalStartReviewReason: _text(json['original_start_review_reason']),
        raw: Map<String, dynamic>.from(json),
      );
}
