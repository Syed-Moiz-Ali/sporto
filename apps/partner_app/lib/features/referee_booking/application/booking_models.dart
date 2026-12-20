import 'package:equatable/equatable.dart';

/// Domain models for the referee-booking flow.
///
/// Kept local to the feature; the repository can be swapped for a real API
/// implementation without touching the screens or the bloc.

enum BookingStatus { upcoming, ongoing, completed }

/// A bookable sport.
class Sport extends Equatable {
  final String id;
  final String name;
  final String? iconAsset;

  const Sport({required this.id, required this.name, this.iconAsset});

  @override
  List<Object?> get props => [id, name, iconAsset];
}

/// A venue / game location.
class Location extends Equatable {
  final String id;
  final String venue;
  final String area;
  final double? distanceKm;

  const Location({
    required this.id,
    required this.venue,
    required this.area,
    this.distanceKm,
  });

  @override
  List<Object?> get props => [id, venue, area, distanceKm];
}

/// A referee available for booking.
class Referee extends Equatable {
  final String id;
  final String name;
  final String sport;
  final int level;
  final double rating;
  final int matches;

  /// Referee fee for the requested slot (discover `price.referee_fee`),
  /// not a per-match catalogue price.
  final double pricePerMatch;
  final double? distanceKm;

  /// Backend `experience_years` when the endpoint provides it.
  final int? experienceYears;

  /// Backend `available` flag when provided (defaults to true for
  /// legacy/mock sources that have no availability concept).
  final bool available;

  const Referee({
    required this.id,
    required this.name,
    required this.sport,
    required this.level,
    required this.rating,
    required this.matches,
    required this.pricePerMatch,
    this.distanceKm,
    this.experienceYears,
    this.available = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        sport,
        level,
        rating,
        matches,
        pricePerMatch,
        distanceKm,
        experienceYears,
        available,
      ];
}

/// A payment method.
class Payment extends Equatable {
  final String id;
  final String label;
  final bool selected;

  const Payment({required this.id, required this.label, this.selected = false});

  @override
  List<Object?> get props => [id, label, selected];
}

/// A submitted rating/review.
class Rating extends Equatable {
  final int stars;
  final List<String> tags;
  final String? review;

  const Rating({required this.stars, this.tags = const [], this.review});

  @override
  List<Object?> get props => [stars, tags, review];
}

/// A referee booking shown in lists / details.
class Booking extends Equatable {
  final String id;
  final BookingStatus status;
  final String refereeName;
  final String sport;
  final int level;
  final String durationLabel;
  final String dateLabel;
  final String timeLabel;
  final double price;
  final String venue;

  /// Backend fee split (`referee_fee` / `platform_fee`); null when the
  /// source response did not carry them. Never derived by assumption.
  final double? refereeFee;
  final double? platformFee;

  /// Backend `duration_minutes` and scheduled window (ISO strings as
  /// returned, e.g. `scheduled_start_at`); null when absent.
  final int? durationMinutes;
  final String? scheduledStartAt;
  final String? scheduledEndAt;

  const Booking({
    required this.id,
    required this.status,
    required this.refereeName,
    required this.sport,
    required this.level,
    required this.durationLabel,
    required this.dateLabel,
    required this.timeLabel,
    required this.price,
    this.venue = '',
    this.refereeFee,
    this.platformFee,
    this.durationMinutes,
    this.scheduledStartAt,
    this.scheduledEndAt,
  });

  @override
  List<Object?> get props => [
        id,
        status,
        refereeName,
        sport,
        level,
        durationLabel,
        dateLabel,
        timeLabel,
        price,
        venue,
        refereeFee,
        platformFee,
        durationMinutes,
        scheduledStartAt,
        scheduledEndAt,
      ];
}

/// Live quote from `POST /v1/partner/referee/quote`: the exact fee split
/// the created booking will carry.
class BookingQuote extends Equatable {
  final double refereeFee;
  final double platformFee;
  final double total;
  final String currency;

  const BookingQuote({
    required this.refereeFee,
    required this.platformFee,
    required this.total,
    this.currency = 'INR',
  });

  @override
  List<Object?> get props => [refereeFee, platformFee, total, currency];
}

/// Read-only extension eligibility and price
/// (`POST /v1/partner/referee/bookings/{booking}/extension-quote`).
///
/// Nothing is created or held by the quote; [available] must be true
/// before the extension is requested. Price fields are null when the API
/// did not send them (they are never derived locally).
class ExtensionQuote extends Equatable {
  final bool available;
  final int? maxAdditionalHours;
  final String? unavailableReason;
  final String? startAt;
  final String? endAt;
  final double? refereeFee;
  final double? platformFee;
  final double? total;
  final String currency;

  const ExtensionQuote({
    required this.available,
    this.maxAdditionalHours,
    this.unavailableReason,
    this.startAt,
    this.endAt,
    this.refereeFee,
    this.platformFee,
    this.total,
    this.currency = 'INR',
  });

  @override
  List<Object?> get props => [
        available,
        maxAdditionalHours,
        unavailableReason,
        startAt,
        endAt,
        refereeFee,
        platformFee,
        total,
        currency,
      ];
}

/// Generic failure surfaced to the UI error state.
class Failure extends Equatable {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}
