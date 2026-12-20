import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'booking_models.dart';
import 'booking_repository.dart';

/// Steps of the location screen (Figma E1-04 -> E1-07).
enum LocationStep { search, detected, venue, bookingType }

/// How the user wants to book (Figma E1-07).
enum BookingMode { quick, choose }

/// Booking-type segment on the schedule screen (Figma E1-08 / E1-12).
enum ScheduleMode { hourly, daily }

/// Status of a booking shown on the Booking Details screen (Package 2).
enum BookingDetailsStatus { upcoming, ongoing, completed }

/// Events for the referee-booking flow.
///
/// Implemented as a sealed hierarchy (rather than a bare enum) so events can
/// carry payloads (selected sport/location/referee, etc.).
sealed class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class BookingLoad extends BookingEvent {
  const BookingLoad();
}

class BookingRetry extends BookingEvent {
  const BookingRetry();
}

class BookingSelectSport extends BookingEvent {
  final Sport sport;
  const BookingSelectSport(this.sport);

  @override
  List<Object?> get props => [sport];
}

class BookingSelectLocation extends BookingEvent {
  final Location location;
  const BookingSelectLocation(this.location);

  @override
  List<Object?> get props => [location];
}

/// Moves from the detected state (E1-05) to the venue state (E1-06).
class BookingConfirmLocation extends BookingEvent {
  const BookingConfirmLocation();
}

/// Moves from the venue state (E1-06) to the booking-type state (E1-07).
class BookingSelectBookingType extends BookingEvent {
  const BookingSelectBookingType();
}

/// Returns to the search step (E1-04) e.g. via "Change Location".
class BookingResetLocation extends BookingEvent {
  const BookingResetLocation();
}

/// Records the booking mode chosen on E1-07.
class BookingChooseMode extends BookingEvent {
  final BookingMode mode;
  const BookingChooseMode(this.mode);

  @override
  List<Object?> get props => [mode];
}

class BookingSelectScheduleMode extends BookingEvent {
  final ScheduleMode mode;
  const BookingSelectScheduleMode(this.mode);

  @override
  List<Object?> get props => [mode];
}

class BookingSelectDate extends BookingEvent {
  final String date;
  const BookingSelectDate(this.date);

  @override
  List<Object?> get props => [date];
}

class BookingSelectTime extends BookingEvent {
  final String time;
  const BookingSelectTime(this.time);

  @override
  List<Object?> get props => [time];
}

class BookingSelectDuration extends BookingEvent {
  final String duration;
  const BookingSelectDuration(this.duration);

  @override
  List<Object?> get props => [duration];
}

/// Switches the Booking Details screen between status variants.
class BookingSelectDetailsStatus extends BookingEvent {
  final BookingDetailsStatus status;
  const BookingSelectDetailsStatus(this.status);

  @override
  List<Object?> get props => [status];
}

class BookingSelectReferee extends BookingEvent {
  final Referee referee;
  const BookingSelectReferee(this.referee);

  @override
  List<Object?> get props => [referee];
}

class BookingConfirm extends BookingEvent {
  const BookingConfirm();
}

class BookingPay extends BookingEvent {
  final String bookingId;
  final Payment method;
  const BookingPay(this.bookingId, this.method);

  @override
  List<Object?> get props => [bookingId, method];
}

class BookingRateReview extends BookingEvent {
  final String bookingId;
  final Rating rating;
  const BookingRateReview(this.bookingId, this.rating);

  @override
  List<Object?> get props => [bookingId, rating];
}

/// Loads the sport catalogue (`fetchSports`) for the Select Sport screen.
class BookingLoadSports extends BookingEvent {
  const BookingLoadSports();
}

/// Loads a live quote for the current selection (Confirm screen).
class BookingLoadQuote extends BookingEvent {
  const BookingLoadQuote();
}

/// Stores the extension child booking created/payed in the extension
/// payment flow so the success screen can render its real values.
class BookingSetExtensionBooking extends BookingEvent {
  final Booking booking;
  final String? paidVia;
  const BookingSetExtensionBooking(this.booking, {this.paidVia});

  @override
  List<Object?> get props => [booking, paidVia];
}

/// State for the referee-booking flow.
class BookingState extends Equatable {
  final bool isLoading;
  final bool hasError;
  final Failure? error;
  final List<Booking> bookings;
  final Sport? selectedSport;
  final Location? selectedLocation;
  final Location? confirmedLocation;
  final Referee? selectedReferee;
  final Booking? bookingDetails;
  final Rating? ratings;
  final LocationStep locationStep;
  final BookingMode? bookingMode;
  final ScheduleMode scheduleMode;
  final String selectedDate;
  final String selectedTime;
  final String selectedDuration;
  final BookingDetailsStatus detailsStatus;

  /// Selectable booking dates (next 7 days from bloc creation).
  final List<String> availableDates;

  /// Selectable start times for [selectedDate] (30-minute slots from the
  /// current time for today, from 06:00 for later dates).
  final List<String> availableTimes;

  /// Duration choices in 30-minute steps.
  final List<String> availableDurations;

  /// Sport catalogue for the Select Sport screen.
  final List<Sport> sports;
  final bool sportsLoading;
  final String? sportsError;

  /// Live quote for the current selection, when loaded.
  final BookingQuote? quote;
  final bool quoteLoading;
  final String? quoteError;

  /// Extension child booking after a successful extension payment.
  final Booking? extensionBooking;
  final String? extensionPaidVia;

  const BookingState({
    this.isLoading = true,
    this.hasError = false,
    this.error,
    this.bookings = const [],
    this.selectedSport,
    this.selectedLocation,
    this.confirmedLocation,
    this.selectedReferee,
    this.bookingDetails,
    this.ratings,
    this.locationStep = LocationStep.search,
    this.bookingMode,
    this.scheduleMode = ScheduleMode.hourly,
    this.selectedDate = '16 Nov 2026',
    this.selectedTime = '3:00 PM',
    this.selectedDuration = '1 Hour',
    this.detailsStatus = BookingDetailsStatus.upcoming,
    this.availableDates = const [],
    this.availableTimes = const [],
    this.availableDurations = bookingDurationOptions,
    this.sports = const [],
    this.sportsLoading = false,
    this.sportsError,
    this.quote,
    this.quoteLoading = false,
    this.quoteError,
    this.extensionBooking,
    this.extensionPaidVia,
  });

  BookingState copyWith({
    bool? isLoading,
    bool? hasError,
    Failure? error,
    List<Booking>? bookings,
    Sport? selectedSport,
    Location? selectedLocation,
    Location? confirmedLocation,
    Referee? selectedReferee,
    Booking? bookingDetails,
    Rating? ratings,
    LocationStep? locationStep,
    BookingMode? bookingMode,
    ScheduleMode? scheduleMode,
    String? selectedDate,
    String? selectedTime,
    String? selectedDuration,
    BookingDetailsStatus? detailsStatus,
    List<String>? availableDates,
    List<String>? availableTimes,
    List<String>? availableDurations,
    List<Sport>? sports,
    bool? sportsLoading,
    String? sportsError,
    BookingQuote? quote,
    bool? quoteLoading,
    String? quoteError,
    Booking? extensionBooking,
    String? extensionPaidVia,
    bool clearError = false,
    bool clearQuote = false,
    bool clearSportsError = false,
    bool clearQuoteError = false,
    bool clearRatings = false,
  }) {
    return BookingState(
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      error: clearError ? null : (error ?? this.error),
      bookings: bookings ?? this.bookings,
      selectedSport: selectedSport ?? this.selectedSport,
      selectedLocation: selectedLocation ?? this.selectedLocation,
      confirmedLocation: confirmedLocation ?? this.confirmedLocation,
      selectedReferee: selectedReferee ?? this.selectedReferee,
      bookingDetails: bookingDetails ?? this.bookingDetails,
      ratings: clearRatings ? null : (ratings ?? this.ratings),
      locationStep: locationStep ?? this.locationStep,
      bookingMode: bookingMode ?? this.bookingMode,
      scheduleMode: scheduleMode ?? this.scheduleMode,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTime: selectedTime ?? this.selectedTime,
      selectedDuration: selectedDuration ?? this.selectedDuration,
      detailsStatus: detailsStatus ?? this.detailsStatus,
      availableDates: availableDates ?? this.availableDates,
      availableTimes: availableTimes ?? this.availableTimes,
      availableDurations: availableDurations ?? this.availableDurations,
      sports: sports ?? this.sports,
      sportsLoading: sportsLoading ?? this.sportsLoading,
      sportsError: clearSportsError ? null : (sportsError ?? this.sportsError),
      quote: clearQuote ? null : (quote ?? this.quote),
      quoteLoading: quoteLoading ?? this.quoteLoading,
      quoteError: clearQuoteError ? null : (quoteError ?? this.quoteError),
      extensionBooking: extensionBooking ?? this.extensionBooking,
      extensionPaidVia: extensionPaidVia ?? this.extensionPaidVia,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        hasError,
        error,
        bookings,
        selectedSport,
        selectedLocation,
        confirmedLocation,
        selectedReferee,
        bookingDetails,
        ratings,
        locationStep,
        bookingMode,
        scheduleMode,
        selectedDate,
        selectedTime,
        selectedDuration,
        detailsStatus,
        availableDates,
        availableTimes,
        availableDurations,
        sports,
        sportsLoading,
        sportsError,
        quote,
        quoteLoading,
        quoteError,
        extensionBooking,
        extensionPaidVia,
      ];
}

/// Human-readable message from an API failure: the backend field errors
/// first (e.g. "No eligible available referee matches this sport, location
/// and time."), then the exception message. Never a bare `Instance of ...`.
String apiErrorMessage(Object error) {
  if (error is SportoApiException) {
    final errors = error.errors;
    if (errors is Map) {
      final messages = <String>[];
      for (final value in errors.values) {
        if (value is List) {
          messages.addAll(
            value.map((v) => '$v').where((v) => v.trim().isNotEmpty),
          );
        } else if (value != null && '$value'.trim().isNotEmpty) {
          messages.add('$value');
        }
      }
      if (messages.isNotEmpty) return messages.join('\n');
    }
    return error.message;
  }
  final text = '$error';
  return text.startsWith('Exception: ') ? text.substring(11) : text;
}

/// Start-time options for the schedule screen: 30-minute slots.
///
/// For today the slots begin at the next half-hour after [from] and stop at
/// the end of the day; for other dates they run from 06:00. Eight options.
List<String> bookingTimeOptions(DateTime from, {bool sameDay = true}) {
  String label(DateTime t) {
    final hour12 = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
    final period = t.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:${t.minute.toString().padLeft(2, '0')} $period';
  }

  DateTime cursor;
  if (sameDay) {
    // First 30-minute boundary at or after now (never a past time).
    final m = from.minute;
    final add = m == 0 || m == 30 ? 0 : (m < 30 ? 30 - m : 60 - m);
    cursor = DateTime(from.year, from.month, from.day, from.hour, m + add);
  } else {
    cursor = DateTime(from.year, from.month, from.day, 6);
  }

  final slots = <String>[];
  for (var i = 0; i < 8; i++) {
    final t = cursor.add(Duration(minutes: 30 * i));
    if (sameDay && t.day != from.day)
      break; // never offer a time in the past day
    slots.add(label(t));
  }
  return slots;
}

/// Duration options in 30-minute steps.
const List<String> bookingDurationOptions = [
  '30 Mins',
  '1 Hour',
  '1 Hour 30 Mins',
  '2 Hours',
];

/// Booking date options: the next 7 days from [from] (today by default),
/// formatted like the schedule chips (`16 Nov 2026`).
List<String> bookingDateOptions([DateTime? from]) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final start = from ?? DateTime.now();
  return List.generate(7, (i) {
    final day = start.add(Duration(days: i));
    return '${day.day} ${months[day.month - 1]} ${day.year}';
  });
}

/// Bloc driving the referee-booking flow. All data comes from
/// [BookingRepository]; no business logic lives in screens.
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository repository;
  final DateTime Function() _clock;

  BookingBloc(this.repository, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        super(_initialState(clock ?? DateTime.now)) {
    on<BookingLoad>(_onLoad);
    on<BookingRetry>(_onLoad);
    on<BookingLoadSports>(_onLoadSports);
    on<BookingLoadQuote>(_onLoadQuote);
    on<BookingSetExtensionBooking>((event, emit) => emit(state.copyWith(
          extensionBooking: event.booking,
          extensionPaidVia: event.paidVia,
        )));
    on<BookingSelectSport>((event, emit) =>
        emit(state.copyWith(selectedSport: event.sport, clearQuote: true)));
    on<BookingSelectLocation>((event, emit) => emit(state.copyWith(
          selectedLocation: event.location,
          locationStep: LocationStep.detected,
          clearQuote: true,
        )));
    on<BookingConfirmLocation>((event, emit) => emit(state.copyWith(
          confirmedLocation: state.selectedLocation,
          locationStep: LocationStep.venue,
          clearQuote: true,
        )));
    on<BookingSelectBookingType>((event, emit) =>
        emit(state.copyWith(locationStep: LocationStep.bookingType)));
    on<BookingResetLocation>((event, emit) =>
        emit(state.copyWith(locationStep: LocationStep.search)));
    on<BookingChooseMode>(
        (event, emit) => emit(state.copyWith(bookingMode: event.mode)));
    on<BookingSelectScheduleMode>((event, emit) =>
        emit(state.copyWith(scheduleMode: event.mode, clearQuote: true)));
    on<BookingSelectDate>((event, emit) {
      final times = _timesFor(event.date);
      emit(state.copyWith(
        selectedDate: event.date,
        availableTimes: times,
        selectedTime: times.isNotEmpty ? times.first : state.selectedTime,
        clearQuote: true,
      ));
    });
    on<BookingSelectTime>((event, emit) =>
        emit(state.copyWith(selectedTime: event.time, clearQuote: true)));
    on<BookingSelectDuration>((event, emit) => emit(
        state.copyWith(selectedDuration: event.duration, clearQuote: true)));
    on<BookingSelectDetailsStatus>(
        (event, emit) => emit(state.copyWith(detailsStatus: event.status)));
    on<BookingSelectReferee>((event, emit) =>
        emit(state.copyWith(selectedReferee: event.referee, clearQuote: true)));
    on<BookingConfirm>(_onConfirm);
    on<BookingPay>((event, emit) async {
      await repository.payBooking(event.bookingId, event.method);
    });
    on<BookingRateReview>((event, emit) async {
      // Never fake success: surface a failed submission as error state so
      // the review screen can stay put and show the message.
      emit(state.copyWith(
        clearRatings: true,
        hasError: false,
        clearError: true,
      ));
      try {
        await repository.submitReview(event.bookingId, event.rating);
        emit(state.copyWith(ratings: event.rating));
      } catch (error) {
        emit(state.copyWith(hasError: true, error: Failure('$error')));
      }
    });
  }

  static BookingState _initialState(DateTime Function() clock) {
    final now = clock();
    final dates = bookingDateOptions(now);
    final times = bookingTimeOptions(now);
    return BookingState(
      availableDates: dates,
      selectedDate: dates.first,
      availableTimes: times,
      selectedTime: times.isNotEmpty ? times.first : '3:00 PM',
    );
  }

  /// Start-time options for [date]: from now when it is today, otherwise a
  /// full-day list starting at 06:00.
  List<String> _timesFor(String date) {
    final now = _clock();
    final parsed = DateTime.tryParse(apiDate(date));
    final sameDay = parsed == null ||
        (parsed.year == now.year &&
            parsed.month == now.month &&
            parsed.day == now.day);
    return bookingTimeOptions(now, sameDay: sameDay);
  }

  ({
    int sportId,
    String bookingMethod,
    String bookingType,
    String bookingDate,
    String startTime,
    int durationMinutes,
    String venueName,
    String city,
    int? refereeId
  }) _bookingParams() {
    final refereeId = int.tryParse(state.selectedReferee?.id ?? '');
    return (
      sportId: int.tryParse(state.selectedSport?.id ?? '1') ?? 1,
      bookingMethod:
          state.bookingMode == BookingMode.choose && refereeId != null
              ? 'DIRECT'
              : 'QUICK',
      bookingType:
          state.scheduleMode == ScheduleMode.daily ? 'DAILY' : 'HOURLY',
      bookingDate: apiDate(state.selectedDate),
      startTime: apiTime(state.selectedTime),
      durationMinutes:
          durationMinutesFor(state.selectedDuration, state.scheduleMode),
      venueName:
          state.confirmedLocation?.venue ?? state.selectedLocation?.venue ?? '',
      city:
          cityOf(state.confirmedLocation?.area ?? state.selectedLocation?.area),
      refereeId: refereeId,
    );
  }

  Future<void> _onLoadSports(
    BookingLoadSports event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(sportsLoading: true, clearSportsError: true));
    try {
      final sports = await repository.fetchSports();
      emit(state.copyWith(sportsLoading: false, sports: sports));
    } catch (error) {
      emit(state.copyWith(
        sportsLoading: false,
        sportsError: apiErrorMessage(error),
      ));
    }
  }

  Future<void> _onLoadQuote(
    BookingLoadQuote event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(quoteLoading: true, clearQuoteError: true));
    try {
      final p = _bookingParams();
      final quote = await repository.fetchQuote(
        sportId: p.sportId,
        bookingMethod: p.bookingMethod,
        bookingType: p.bookingType,
        bookingDate: p.bookingDate,
        startTime: p.startTime,
        durationMinutes: p.durationMinutes,
        venueName: p.venueName,
        city: p.city,
        refereeId: p.refereeId,
      );
      emit(state.copyWith(quoteLoading: false, quote: quote));
    } catch (error) {
      emit(state.copyWith(
          quoteLoading: false, quoteError: apiErrorMessage(error)));
    }
  }

  Future<void> _onConfirm(
    BookingConfirm event,
    Emitter<BookingState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, hasError: false, clearError: true));
    try {
      final p = _bookingParams();
      final booking = await repository.createBooking(
        sportId: p.sportId,
        bookingMethod: p.bookingMethod,
        bookingType: p.bookingType,
        bookingDate: p.bookingDate,
        startTime: p.startTime,
        durationMinutes: p.durationMinutes,
        venueName: p.venueName,
        city: p.city,
        refereeId: p.refereeId,
      );
      emit(state.copyWith(
        isLoading: false,
        bookingDetails: booking,
        bookings: [booking, ...state.bookings],
      ));
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        hasError: true,
        error: Failure(error.toString()),
      ));
    }
  }

  /// `16 Nov 2026` -> `2026-11-16` (shared with discovery screens).
  static String apiDate(String value) {
    const months = {
      'Jan': '01',
      'Feb': '02',
      'Mar': '03',
      'Apr': '04',
      'May': '05',
      'Jun': '06',
      'Jul': '07',
      'Aug': '08',
      'Sep': '09',
      'Oct': '10',
      'Nov': '11',
      'Dec': '12',
    };
    final parts = value.trim().split(' ');
    if (parts.length == 3 && months.containsKey(parts[1])) {
      return '${parts[2]}-${months[parts[1]]}-${parts[0].padLeft(2, '0')}';
    }
    return value.trim();
  }

  /// `3:00 PM` -> `15:00`.
  static String apiTime(String value) {
    final match = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)$', caseSensitive: false)
        .firstMatch(value.trim());
    if (match == null) return value.trim();
    var hour = int.tryParse(match.group(1)!) ?? 0;
    final minute = match.group(2)!;
    final pm = match.group(3)!.toUpperCase() == 'PM';
    if (pm && hour < 12) hour += 12;
    if (!pm && hour == 12) hour = 0;
    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  /// Selected duration label -> minutes (daily = 480). Handles both
  /// `30 Mins` and `1 Hour 30 Mins` shapes.
  static int durationMinutesFor(String value, ScheduleMode mode) {
    if (mode == ScheduleMode.daily) return 480;
    final hours = RegExp(r'(\d+)\s*Hour').firstMatch(value);
    final mins = RegExp(r'(\d+)\s*Min').firstMatch(value);
    final total = (int.tryParse(hours?.group(1) ?? '') ?? 0) * 60 +
        (int.tryParse(mins?.group(1) ?? '') ?? 0);
    return total > 0 ? total : 60;
  }

  /// City value sent to the API from an area string. The backend matches
  /// `city` exactly against the referee's `preferred_city` (verified live:
  /// `hyd` matches, `Hyderabad` returns none). Google addresses end with
  /// country/state/postal segments, so those are skipped from the end and
  /// the first remaining segment (the city) is used.
  static String cityOf(String? area) {
    final text = area?.trim() ?? '';
    if (text.isEmpty) return 'Hyderabad';
    final segments = text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    for (var i = segments.length - 1; i >= 0; i--) {
      final segment = segments[i];
      if (RegExp(r'\d').hasMatch(segment)) continue; // postal / door numbers
      if (_nonCitySegments.contains(segment.toLowerCase())) continue;
      return segment;
    }
    return segments.isEmpty ? text : segments.last;
  }

  /// Country/state names that appear after the city in Indian addresses.
  static const Set<String> _nonCitySegments = {
    'india',
    'ind',
    'telangana',
    'andhra pradesh',
    'karnataka',
    'maharashtra',
    'tamil nadu',
    'kerala',
    'gujarat',
    'rajasthan',
    'uttar pradesh',
    'madhya pradesh',
    'west bengal',
  };

  Future<void> _onLoad(BookingEvent event, Emitter<BookingState> emit) async {
    emit(state.copyWith(isLoading: true, hasError: false, clearError: true));
    try {
      final bookings = await repository.fetchBookings();
      emit(state.copyWith(isLoading: false, bookings: bookings));
    } catch (error) {
      emit(state.copyWith(
        isLoading: false,
        hasError: true,
        error: Failure(error.toString()),
      ));
    }
  }
}
