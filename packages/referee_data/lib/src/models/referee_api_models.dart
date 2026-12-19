import 'dart:math';

import 'referee_api_constants.dart';

/// Generates a UUID v4 for `ADD_EVENT` idempotency (`event_uuid`).
String newScoreEventUuid() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

int _intValue(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String? _stringValue(Object? value) => value?.toString();

double? _nullableDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final text = value.toString().trim().replaceAll(',', '');
  if (text.isEmpty || text == 'null') return null;
  return double.tryParse(text);
}

bool _boolValue(Object? value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  final text = value.toString().trim().toLowerCase();
  if (text == '1' || text == 'true') return true;
  if (text == '0' || text == 'false') return false;
  return fallback;
}

Map<String, dynamic> _mapValue(Object? value) {
  return value is Map ? Map<String, dynamic>.from(value) : const {};
}

abstract final class RefereeAssignmentStatus {
  static const assigned = 1;
  static const accepted = 2;
  static const rejected = 3;
  static const cancelled = 4;
}

List<dynamic> _listValue(Object? value) => value is List ? value : const [];

class RefereePersonalRequest {
  const RefereePersonalRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.dateOfBirth,
    required this.gender,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String dateOfBirth;
  final String gender;

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'date_of_birth': dateOfBirth,
        'gender': gender,
      };
}

class RefereeAddressRequest {
  const RefereeAddressRequest({
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.pincode,
    required this.country,
  });

  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String pincode;
  final String country;

  Map<String, dynamic> toJson() => {
        'address_line_1': addressLine1,
        if (addressLine2 != null) 'address_line_2': addressLine2,
        'city': city,
        'state': state,
        'pincode': pincode,
        'country': country,
      };
}

class RefereeSportsRequest {
  const RefereeSportsRequest({
    required this.sportIds,
    required this.experienceYears,
    required this.highestQualification,
  });

  final List<int> sportIds;
  final int experienceYears;
  final String highestQualification;

  Map<String, dynamic> toJson() => {
        'sport_ids': sportIds,
        'experience_years': experienceYears,
        'highest_qualification': highestQualification,
      };
}

class RefereeAvailabilityRequest {
  const RefereeAvailabilityRequest({
    required this.availability,
    required this.preferredCity,
    required this.travelRadius,
    required this.emergencyContactName,
    required this.emergencyContactNumber,
  });

  final List<String> availability;
  final String preferredCity;
  final int travelRadius;
  final String emergencyContactName;
  final String emergencyContactNumber;

  Map<String, dynamic> toJson() => {
        'availability': availability,
        'preferred_city': preferredCity,
        'travel_radius': travelRadius,
        'emergency_contact_name': emergencyContactName,
        'emergency_contact_number': emergencyContactNumber,
      };
}

class RefereeDocumentRequest {
  const RefereeDocumentRequest({
    required this.type,
    required this.filePath,
  });

  final int type;
  final String filePath;

  Map<String, dynamic> toJson() => {'type': type, 'file_path': filePath};
}

class RefereePersonalInformation {
  const RefereePersonalInformation({
    this.firstName,
    this.lastName,
    this.email,
    this.mobileNumber,
    this.dateOfBirth,
    this.gender,
  });

  final String? firstName;
  final String? lastName;
  final String? email;
  final String? mobileNumber;
  final String? dateOfBirth;
  final String? gender;

  factory RefereePersonalInformation.fromJson(Map<String, dynamic> json) =>
      RefereePersonalInformation(
        firstName: _stringValue(json['first_name']),
        lastName: _stringValue(json['last_name']),
        email: _stringValue(json['email']),
        mobileNumber: _stringValue(json['mobile_number']),
        dateOfBirth: _stringValue(json['date_of_birth']),
        gender: _stringValue(json['gender']),
      );
}

class RefereeAddress {
  const RefereeAddress({
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pincode,
    this.country,
  });

  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pincode;
  final String? country;

  factory RefereeAddress.fromJson(Map<String, dynamic> json) => RefereeAddress(
        addressLine1: _stringValue(json['address_line_1']),
        addressLine2: _stringValue(json['address_line_2']),
        city: _stringValue(json['city']),
        state: _stringValue(json['state']),
        pincode: _stringValue(json['pincode']),
        country: _stringValue(json['country']),
      );
}

class RefereeSportsInformation {
  const RefereeSportsInformation({
    this.sportIds = const [],
    this.experienceYears = 0,
    this.highestQualification,
  });

  final List<int> sportIds;
  final int experienceYears;
  final String? highestQualification;

  factory RefereeSportsInformation.fromJson(Map<String, dynamic> json) =>
      RefereeSportsInformation(
        sportIds: _listValue(json['sport_ids']).map(_intValue).toList(),
        experienceYears: _intValue(json['experience_years']),
        highestQualification: _stringValue(json['highest_qualification']),
      );
}

class RefereeAvailability {
  const RefereeAvailability({
    this.days = const [],
    this.preferredCity,
    this.travelRadius = 0,
    this.emergencyContactName,
    this.emergencyContactNumber,
  });

  final List<String> days;
  final String? preferredCity;
  final int travelRadius;
  final String? emergencyContactName;
  final String? emergencyContactNumber;

  factory RefereeAvailability.fromJson(Map<String, dynamic> json) =>
      RefereeAvailability(
        days: _listValue(json['availability'])
            .map((value) => value.toString())
            .toList(),
        preferredCity: _stringValue(json['preferred_city']),
        travelRadius: _intValue(json['travel_radius']),
        emergencyContactName: _stringValue(json['emergency_contact_name']),
        emergencyContactNumber: _stringValue(json['emergency_contact_number']),
      );
}

/// A supported weekly weekday returned by
/// `GET /v1/referee/availability/days`.
class RefereeWeekday {
  const RefereeWeekday({
    required this.code,
    required this.label,
  });

  final String code;
  final String label;

  factory RefereeWeekday.fromJson(Map<String, dynamic> json) => RefereeWeekday(
        code: _stringValue(json['code']) ?? '',
        label: _stringValue(json['label']) ?? '',
      );
}

/// A recurring weekly working-hours slot returned by the availability APIs.
class RefereeAvailabilitySlot {
  const RefereeAvailabilitySlot({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.timezone,
    this.isEnabled = true,
  });

  final int id;
  final String day;
  final String startTime;
  final String endTime;
  final String timezone;
  final bool isEnabled;

  factory RefereeAvailabilitySlot.fromJson(Map<String, dynamic> json) =>
      RefereeAvailabilitySlot(
        id: _intValue(json['id']),
        day: _stringValue(json['day']) ?? '',
        startTime: _stringValue(json['start_time']) ?? '',
        endTime: _stringValue(json['end_time']) ?? '',
        timezone: _stringValue(json['timezone']) ?? 'Asia/Kolkata',
        isEnabled: json['is_enabled'] == null
            ? true
            : json['is_enabled'] == true ||
                json['is_enabled']?.toString() == '1',
      );
}

/// One weekday row from the seven-day availability overview.
class RefereeAvailabilityDay {
  const RefereeAvailabilityDay({
    required this.day,
    required this.label,
    this.isEnabled = true,
    this.hasEnabledSlots = false,
    this.hasConfiguredHours = false,
    this.hasAvailableHours = false,
    this.statusLabel,
    this.slots = const [],
  });

  final String day;
  final String label;
  final bool isEnabled;
  final bool hasEnabledSlots;
  final bool hasConfiguredHours;
  final bool hasAvailableHours;
  final String? statusLabel;
  final List<RefereeAvailabilitySlot> slots;

  factory RefereeAvailabilityDay.fromJson(Map<String, dynamic> json) {
    final day = _stringValue(json['day']) ?? '';
    return RefereeAvailabilityDay(
      day: day,
      label: _stringValue(json['label']) ?? day,
      isEnabled: json['is_enabled'] == null
          ? true
          : json['is_enabled'] == true || json['is_enabled']?.toString() == '1',
      hasEnabledSlots: json['has_enabled_slots'] == true,
      hasConfiguredHours: json['has_configured_hours'] == true,
      hasAvailableHours: json['has_available_hours'] == true,
      statusLabel: _stringValue(json['status_label']),
      slots: _listValue(json['slots'])
          .whereType<Map>()
          .map((item) => RefereeAvailabilitySlot.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }
}

/// `GET /v1/referee/availability` payload.
class RefereeWeeklyAvailability {
  const RefereeWeeklyAvailability({
    this.timezone = 'Asia/Kolkata',
    this.slots = const [],
    this.days = const [],
  });

  final String timezone;
  final List<RefereeAvailabilitySlot> slots;
  final List<RefereeAvailabilityDay> days;

  bool get isEmpty => slots.isEmpty;

  factory RefereeWeeklyAvailability.fromJson(Map<String, dynamic> json) =>
      RefereeWeeklyAvailability(
        timezone: _stringValue(json['timezone']) ?? 'Asia/Kolkata',
        slots: _listValue(json['slots'])
            .whereType<Map>()
            .map((item) => RefereeAvailabilitySlot.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        days: _listValue(json['days'])
            .whereType<Map>()
            .map((item) => RefereeAvailabilityDay.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
      );
}

/// Create/update body for a weekly availability slot.
class RefereeAvailabilitySlotRequest {
  const RefereeAvailabilitySlotRequest({
    required this.day,
    required this.startTime,
    required this.endTime,
    this.isEnabled,
  });

  final String day;
  final String startTime;
  final String endTime;
  final bool? isEnabled;

  Map<String, dynamic> toJson() => {
        'day': day,
        'start_time': startTime,
        'end_time': endTime,
        if (isEnabled != null) 'is_enabled': isEnabled,
      };
}

/// Partial update body for a weekly availability slot.
class RefereeAvailabilitySlotPatch {
  const RefereeAvailabilitySlotPatch({
    this.day,
    this.startTime,
    this.endTime,
    this.isEnabled,
  });

  final String? day;
  final String? startTime;
  final String? endTime;
  final bool? isEnabled;

  bool get isEmpty =>
      day == null && startTime == null && endTime == null && isEnabled == null;

  Map<String, dynamic> toJson() => {
        if (day != null) 'day': day,
        if (startTime != null) 'start_time': startTime,
        if (endTime != null) 'end_time': endTime,
        if (isEnabled != null) 'is_enabled': isEnabled,
      };
}

class RefereeAvailabilityDayRequest {
  const RefereeAvailabilityDayRequest({required this.isEnabled});

  final bool isEnabled;

  Map<String, dynamic> toJson() => {'is_enabled': isEnabled};
}

class RefereeAvailabilityStatusRequest {
  const RefereeAvailabilityStatusRequest({required this.isAvailable});

  final bool isAvailable;

  Map<String, dynamic> toJson() => {'is_available': isAvailable};
}

/// `GET/PUT /v1/referee/availability/status` payload.
class RefereeAvailabilityStatusResponse {
  const RefereeAvailabilityStatusResponse({
    required this.isAvailable,
    this.acceptingMatches = false,
    this.statusLabel,
    this.message,
  });

  final bool isAvailable;
  final bool acceptingMatches;
  final String? statusLabel;
  final String? message;

  factory RefereeAvailabilityStatusResponse.fromJson(
    Map<String, dynamic> json,
  ) =>
      RefereeAvailabilityStatusResponse(
        isAvailable: json['is_available'] == true ||
            json['is_available']?.toString() == '1',
        acceptingMatches: json['accepting_matches'] == true ||
            json['accepting_matches']?.toString() == '1',
        statusLabel: _stringValue(json['status_label']),
        message: _stringValue(json['message']),
      );
}

/// `DELETE /v1/referee/availability/days/{day}` payload.
class RefereeAvailabilityClearResult {
  const RefereeAvailabilityClearResult({
    required this.day,
    required this.deletedSlots,
  });

  final String day;
  final int deletedSlots;

  factory RefereeAvailabilityClearResult.fromJson(Map<String, dynamic> json) =>
      RefereeAvailabilityClearResult(
        day: _stringValue(json['day']) ?? '',
        deletedSlots: _intValue(json['deleted_slots']),
      );
}

class RefereeDocument {
  const RefereeDocument({
    required this.id,
    required this.type,
    required this.fileUrl,
  });

  final int id;
  final int type;
  final String fileUrl;

  factory RefereeDocument.fromJson(Map<String, dynamic> json) =>
      RefereeDocument(
        id: _intValue(json['id']),
        type: _intValue(json['type']),
        fileUrl: _stringValue(json['file_url'] ?? json['file_path']) ?? '',
      );
}

class RefereeApplicationTimeline {
  const RefereeApplicationTimeline({
    required this.status,
    this.reason,
    this.date,
  });

  final int status;
  final String? reason;
  final String? date;

  factory RefereeApplicationTimeline.fromJson(Map<String, dynamic> json) =>
      RefereeApplicationTimeline(
        status: _intValue(json['status']),
        reason: _stringValue(json['reason']),
        date: _stringValue(json['date']),
      );
}

class RefereeApplicationResponse {
  const RefereeApplicationResponse({
    required this.applicationNumber,
    required this.applicationStatus,
    this.submittedAt,
    required this.personalInformation,
    required this.address,
    required this.sports,
    required this.availability,
    this.documents = const [],
    this.timeline = const [],
  });

  final String applicationNumber;
  final int applicationStatus;
  final String? submittedAt;
  final RefereePersonalInformation personalInformation;
  final RefereeAddress address;
  final RefereeSportsInformation sports;
  final RefereeAvailability availability;
  final List<RefereeDocument> documents;
  final List<RefereeApplicationTimeline> timeline;

  bool get isDraft => applicationStatus == 1;
  bool get isPendingReview => applicationStatus == 2 || applicationStatus == 3;
  bool get isApproved => applicationStatus == 4;

  factory RefereeApplicationResponse.fromJson(Map<String, dynamic> json) =>
      RefereeApplicationResponse(
        applicationNumber: _stringValue(json['application_number']) ?? '',
        applicationStatus: _intValue(json['application_status']),
        submittedAt: _stringValue(json['submitted_at']),
        personalInformation: RefereePersonalInformation.fromJson(
          _mapValue(json['personal_information'] ?? json['personal']),
        ),
        address: RefereeAddress.fromJson(_mapValue(json['address'])),
        sports: RefereeSportsInformation.fromJson(_mapValue(json['sports'])),
        availability:
            RefereeAvailability.fromJson(_mapValue(json['availability'])),
        documents: _listValue(json['documents'])
            .whereType<Map>()
            .map((value) =>
                RefereeDocument.fromJson(Map<String, dynamic>.from(value)))
            .toList(),
        timeline: _listValue(json['timeline'])
            .whereType<Map>()
            .map((value) => RefereeApplicationTimeline.fromJson(
                Map<String, dynamic>.from(value)))
            .toList(),
      );
}

class RefereeApplicationStatusResponse {
  const RefereeApplicationStatusResponse({
    required this.applicationNumber,
    required this.applicationStatus,
    this.statusLabel,
    this.submittedAt,
    this.timeline = const [],
  });

  final String applicationNumber;
  final int applicationStatus;
  final String? statusLabel;
  final String? submittedAt;
  final List<RefereeApplicationTimeline> timeline;

  factory RefereeApplicationStatusResponse.fromJson(
    Map<String, dynamic> json,
  ) =>
      RefereeApplicationStatusResponse(
        applicationNumber: _stringValue(json['application_number']) ?? '',
        applicationStatus:
            _intValue(json['application_status'] ?? json['status']),
        statusLabel: _stringValue(json['status_label']),
        submittedAt: _stringValue(json['submitted_at']),
        timeline: _listValue(json['timeline'])
            .whereType<Map>()
            .map((value) => RefereeApplicationTimeline.fromJson(
                Map<String, dynamic>.from(value)))
            .toList(),
      );
}

class RefereeProfileResponse {
  const RefereeProfileResponse(
      {required this.name,
      this.email,
      this.mobile,
      this.sports = const [],
      this.experienceYears,
      this.totalMatches,
      this.rating,
      this.disputesCount,
      this.wallet,
      this.statistics});
  final String name;
  final String? email;
  final String? mobile;
  final List<String> sports;
  final int? experienceYears;
  final int? totalMatches;
  final double? rating;
  final int? disputesCount;
  final RefereeWalletSummary? wallet;
  final RefereeStatistics? statistics;

  factory RefereeProfileResponse.fromJson(Map<String, dynamic> json) {
    final profile =
        Map<String, dynamic>.from((json['profile'] as Map?) ?? const {});
    final sports = (json['sports'] as List? ?? const [])
        .whereType<Map>()
        .map((s) => _stringValue(s['name']) ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    final experience =
        Map<String, dynamic>.from((json['experience'] as Map?) ?? const {});
    final rawStatistics = json['statistics'];
    final statistics = rawStatistics is Map
        ? RefereeStatistics.fromJson(
            Map<String, dynamic>.from(rawStatistics),
          )
        : null;
    final rawWallet = json['wallet'];
    final wallet = rawWallet is Map
        ? RefereeWalletSummary.fromJson(Map<String, dynamic>.from(rawWallet))
        : null;
    return RefereeProfileResponse(
      name: _stringValue(profile['name']) ?? 'Referee',
      email: _stringValue(profile['email']),
      mobile: _stringValue(profile['mobile_number']),
      sports: sports,
      experienceYears: experience['experience_years'] == null
          ? null
          : _intValue(experience['experience_years']),
      totalMatches: _nullableInt(
        profile['total_matches'] ?? statistics?.totalMatches,
      ),
      rating: _nullableDouble(profile['rating'] ?? statistics?.rating),
      disputesCount: _nullableInt(
        profile['disputes_count'] ?? statistics?.disputesCount,
      ),
      wallet: wallet,
      statistics: statistics,
    );
  }
}

class RefereeMatchTeam {
  const RefereeMatchTeam({
    this.id,
    required this.name,
    this.score,
    this.logoUrl,
  });

  final int? id;
  final String name;
  final String? score;
  final String? logoUrl;

  factory RefereeMatchTeam.fromJson(Map<String, dynamic> json) {
    return RefereeMatchTeam(
      id: json['id'] == null ? null : _intValue(json['id']),
      name: _stringValue(
            json['name'] ??
                json['team_name'] ??
                json['display_name'] ??
                json['title'],
          ) ??
          'Team',
      score: _stringValue(json['score'] ?? json['runs']),
      logoUrl: _stringValue(json['team_logo_url'] ?? json['logo_url']),
    );
  }
}

class RefereeMatchResponse {
  const RefereeMatchResponse({
    required this.id,
    this.assignmentId,
    this.tournamentId,
    this.tournamentName,
    this.matchNumber,
    this.roundName,
    this.scheduledAt,
    this.matchDate,
    this.startTime,
    this.venueName,
    this.location,
    this.status,
    this.statusLabel,
    this.role,
    this.assignmentStatus,
    this.notes,
    this.teamA,
    this.teamB,
    this.canOfficiate = false,
    this.blockingCode,
    this.raw = const {},
  });

  final int id;
  final int? assignmentId;
  final int? tournamentId;
  final String? tournamentName;
  final String? matchNumber;
  final String? roundName;
  final String? scheduledAt;
  final String? matchDate;
  final String? startTime;
  final String? venueName;
  final String? location;
  final int? status;
  final String? statusLabel;
  final String? role;
  final int? assignmentStatus;
  final String? notes;
  final RefereeMatchTeam? teamA;
  final RefereeMatchTeam? teamB;
  final bool canOfficiate;
  final String? blockingCode;
  final Map<String, dynamic> raw;

  String get displayTournament =>
      _firstText([tournamentName, raw['competition_name']]) ?? 'Tournament';
  String get displayRound => _firstText([roundName, matchNumber]) ?? 'Match';
  // No fabricated schedule/venue: empty when the API did not provide one;
  // callers hide the element or show an honest unavailable state.
  String get displaySchedule =>
      _firstText([scheduledAt, _joinDateTime(matchDate, startTime)]) ?? '';
  String get displayVenue => _firstText([venueName, location]) ?? '';
  String get displayTeamA => teamA?.name ?? 'Team A';
  String get displayTeamB => teamB?.name ?? 'Team B';
  String get displayStatus =>
      _firstText([statusLabel, raw['status_text'], raw['state']]) ??
      _statusFromValue(status);

  Map<String, dynamic> get tossData => _mapValue(raw['toss']);
  String? get tossState => _stringValue(tossData['state']);
  String? get tossNextAction => _stringValue(tossData['next_action']);
  bool get isTossCompleted =>
      tossData['is_completed'] == true ||
      _stringValue(tossData['state']) == RefereeTossStates.completed;

  bool get isLive {
    final value = displayStatus.toLowerCase();
    return value.contains('live') || value.contains('progress');
  }

  bool get isCompleted {
    final value = displayStatus.toLowerCase();
    return value.contains('complete') || value.contains('finish');
  }

  bool get isUpcoming => !isLive && !isCompleted;

  bool get isBooking =>
      raw['request_type'] == 'REFEREE_BOOKING' ||
      raw['booking'] is Map ||
      raw['booking_id'] != null;

  /// For independent bookings, the generated scoring match id (set by the
  /// partner's `assign-match` call). Null until the partner configures it.
  String? get bookingMatchId {
    final value = raw['match_id'];
    final text = value?.toString().trim() ?? '';
    return text.isEmpty || text == 'null' ? null : text;
  }

  String? get bookingSessionStatus {
    final value = raw['session_status'];
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : text;
  }

  Object? _bookingValue(String key) {
    for (final map in [
      raw,
      _mapValue(raw['booking']),
      _mapValue(raw['match']),
      _mapValue(raw['assignment']),
    ]) {
      final value = map[key];
      if (value == null) continue;
      if (value is String && value.trim().isEmpty) continue;
      return value;
    }
    return null;
  }

  /// Derived `booking_group` returned by booking list/detail APIs when the
  /// backend can resolve the original + extension relationship.
  Map<String, dynamic>? get bookingGroup {
    for (final map in [
      raw,
      _mapValue(raw['booking']),
      _mapValue(raw['match']),
      _mapValue(raw['assignment']),
    ]) {
      final group = map['booking_group'];
      if (group is Map && group.isNotEmpty) {
        return Map<String, dynamic>.from(group);
      }
    }
    return null;
  }

  int? get bookingGroupId =>
      _nullableInt(bookingGroup?['booking_group_id'] ?? bookingGroup?['id']);

  int? get originalBookingId =>
      _nullableInt(_bookingValue('original_booking_id')) ??
      _nullableInt(bookingGroup?['original_booking_id']);

  int? get extensionOfBookingId =>
      _nullableInt(_bookingValue('extension_of_booking_id'));

  bool get isExtensionBooking =>
      _nullableBool(_bookingValue('is_extension')) == true ||
      extensionOfBookingId != null;

  /// Request-level action flags from `GET /bookings/requests`.
  /// Null means the backend did not return the flag; never default to allowed.
  bool? get canAccept => _nullableBool(_bookingValue('can_accept'));
  bool? get canReject => _nullableBool(_bookingValue('can_reject'));
  String? get expiresAt => _stringValue(_bookingValue('expires_at'));
  String? get originalStartReviewReason =>
      _stringValue(_bookingValue('original_start_review_reason'));
  String? get paymentStatus => _stringValue(_bookingValue('payment_status'));
  String? get earningStatus => _stringValue(_bookingValue('earning_status'));
  double? get actualEarningAmount =>
      _nullableDouble(_bookingValue('actual_earning_amount'));
  double? get refereeWalletCreditAmount =>
      _nullableDouble(_bookingValue('referee_wallet_credit_amount'));
  int? get earningWalletTransactionId =>
      _nullableInt(_bookingValue('earning_wallet_transaction_id'));

  /// Maps an independent-booking request wrapper
  /// (`assignment + booking + booked_by`) into the match-shaped card model.
  factory RefereeMatchResponse.fromBookingRequestJson(
    Map<String, dynamic> json,
  ) {
    final booking = _mapValue(json['booking']);
    final bookedBy = _mapValue(json['booked_by']);
    final venue = _mapValue(
      json['venue'] is Map && (json['venue'] as Map).isNotEmpty
          ? json['venue']
          : booking['venue'],
    );
    final tournament = _mapValue(
      json['tournament'] is Map && (json['tournament'] as Map).isNotEmpty
          ? json['tournament']
          : booking['tournament'],
    );
    final sport = _mapValue(
      json['sport'] is Map && (json['sport'] as Map).isNotEmpty
          ? json['sport']
          : booking['sport'],
    );
    final bookedName = _firstText([
      bookedBy['display_name'],
      bookedBy['name'],
      bookedBy['full_name'],
      json['booked_by'] is! Map ? json['booked_by'] : null,
      booking['booked_by'] is! Map ? booking['booked_by'] : null,
      booking['customer_name'],
      booking['booked_by_name'],
    ]);
    final sportName = _firstText([
      json['sport_name'],
      booking['sport_name'],
      sport['name'],
      sport['title'],
    ]);
    final scheduledStart = _firstText([
      json['scheduled_start_at'],
      booking['scheduled_start_at'],
      json['scheduled_at'],
      booking['scheduled_at'],
    ]);
    final scheduledEnd = _firstText([
      json['scheduled_end_at'],
      booking['scheduled_end_at'],
      json['scheduled_end'],
      booking['scheduled_end'],
    ]);
    final durationMinutesRaw =
        json['duration_minutes'] ?? booking['duration_minutes'];
    final durationMinutes = _nullableInt(durationMinutesRaw);
    final durationHoursRaw = durationMinutes != null
        ? durationMinutes / 60.0
        : (booking['duration_hours'] ?? json['duration_hours']);
    final feeValue = json['fee'] ??
        json['expected_referee_fee'] ??
        booking['expected_referee_fee'] ??
        booking['referee_fee'] ??
        booking['total_amount'];
    final bookingIdRaw = json['booking_id'] ??
        booking['id'] ??
        booking['booking_id'] ??
        json['id'];
    final bookingStatus = _firstText([
      json['booking_status'],
      booking['booking_status'],
      json['display_status'],
      booking['display_status'],
    ]);
    final displayStatus = _firstText([
      json['display_status'],
      booking['display_status'],
      json['booking_status'],
      booking['booking_status'],
    ]);
    final label = displayStatus ?? bookingStatus;
    final lower = (label ?? '').toLowerCase();
    final status = lower.contains('complete')
        ? 3
        : lower.contains('ongoing') || lower.contains('progress')
            ? 2
            : 1;
    final isExtension = json['is_extension'] ??
        booking['is_extension'] ??
        json['extension_of_booking_id'];
    final originalBookingId =
        json['original_booking_id'] ?? booking['original_booking_id'];
    final extensionOfBookingId =
        json['extension_of_booking_id'] ?? booking['extension_of_booking_id'];
    final matchId = json['match_id'] ?? booking['match_id'];
    final canAccept = json['can_accept'] ?? booking['can_accept'];
    final canReject = json['can_reject'] ?? booking['can_reject'];
    final expiresAt = json['expires_at'] ?? booking['expires_at'];
    final timezone = json['timezone'] ?? booking['timezone'];
    final currency = json['currency'] ?? booking['currency'];
    final venueName = _firstText([
      json['venue_name'],
      booking['venue_name'],
      venue['venue_name'],
      venue['name'],
    ]);
    final location = _firstText([
      json['location'],
      booking['location'],
      json['city'],
      booking['city'],
      venue['location'],
      venue['address'],
      venue['venue_address'],
    ]);
    final raw = <String, dynamic>{
      ...booking,
      ...json,
      'request_type': 'REFEREE_BOOKING',
      'booking': booking,
      'booking_id': bookingIdRaw,
      'booking_status': bookingStatus,
      'display_status': displayStatus,
      'booking_source': json['booking_source'] ?? booking['booking_source'],
      'sport_name': sportName,
      'booked_by': bookedName,
      'customer_name': _firstText([
        bookedBy['display_name'],
        bookedBy['name'],
        bookedBy['full_name'],
        json['customer_name'],
        booking['customer_name'],
      ]),
      'fee': feeValue,
      'duration_minutes': durationMinutesRaw,
      'duration_hours': durationHoursRaw,
      'scheduled_start_at': scheduledStart,
      'scheduled_end_at': scheduledEnd,
      'match_id': matchId,
      'is_extension': isExtension,
      'original_booking_id': originalBookingId,
      'extension_of_booking_id': extensionOfBookingId,
      'can_accept': canAccept,
      'can_reject': canReject,
      'expires_at': expiresAt,
      'timezone': timezone,
      'currency': currency,
      'payment_status': json['payment_status'] ?? booking['payment_status'],
      'earning_status': json['earning_status'] ?? booking['earning_status'],
      'original_start_review_reason': json['original_start_review_reason'] ??
          booking['original_start_review_reason'],
      'venue_name': venueName,
      'city': _firstText([json['city'], booking['city']]),
    };
    final assignmentStatus =
        _nullableInt(json['assignment_status'] ?? booking['assignment_status']);
    return RefereeMatchResponse(
      id: _intValue(bookingIdRaw),
      assignmentId: _nullableInt(
        json['assignment_id'] ?? booking['assignment_id'],
      ),
      tournamentId: _nullableInt(
        json['tournament_id'] ?? booking['tournament_id'] ?? tournament['id'],
      ),
      tournamentName: _firstText([
        json['tournament_name'],
        booking['tournament_name'],
        tournament['name'],
        tournament['title'],
      ]),
      matchNumber: _firstText([
        json['booking_number'],
        booking['booking_number'],
        booking['booking_code'],
      ]),
      roundName: null,
      scheduledAt: scheduledStart,
      matchDate: _firstText([
        json['booking_date'],
        booking['booking_date'],
        json['local_date'],
        booking['local_date'],
        scheduledStart?.split('T').first,
      ]),
      startTime: _firstText([
        json['start_time'],
        booking['start_time'],
        json['local_start_time'],
        booking['local_start_time'],
      ]),
      venueName: venueName,
      location: location,
      status: status,
      statusLabel: label,
      role: 'Referee',
      assignmentStatus: assignmentStatus,
      notes: null,
      teamA: bookedName == null ? null : RefereeMatchTeam(name: bookedName),
      teamB: null,
      canOfficiate: _nullableBool(canAccept) == true ||
          assignmentStatus == RefereeAssignmentStatus.accepted,
      blockingCode: null,
      raw: raw,
    );
  }

  factory RefereeMatchResponse.fromBookingJson(Map<String, dynamic> json) =>
      RefereeMatchResponse.fromBookingRequestJson({
        'assignment_id': json['id'],
        'assignment_status': 2,
        'booking': json,
      });

  factory RefereeMatchResponse.fromJson(Map<String, dynamic> json) {
    final assignment = _mapValue(json['assignment']);
    final match = _mapValue(json['match']).isNotEmpty
        ? _mapValue(json['match'])
        : Map<String, dynamic>.from(json);
    final tournament = _mapValue(
      match['tournament'] ?? json['tournament'] ?? assignment['tournament'],
    );
    final schedule = _mapValue(match['schedule'] ?? json['schedule']);
    final venue = _mapValue(
      match['venue'] ?? json['venue'] ?? schedule['venue'],
    );
    final participants = _mapValue(
      match['participants'] ?? json['participants'],
    );
    final teamA = _teamFromAny(
      match['team_a'] ??
          match['team1'] ??
          match['home_team'] ??
          json['team_a'] ??
          json['team1'] ??
          json['home_team'] ??
          participants['team_a'],
    );
    final teamB = _teamFromAny(
      match['team_b'] ??
          match['team2'] ??
          match['away_team'] ??
          json['team_b'] ??
          json['team2'] ??
          json['away_team'] ??
          participants['team_b'],
    );

    return RefereeMatchResponse(
      id: _intValue(match['id'] ?? json['match_id'] ?? json['id']),
      assignmentId:
          _nullableInt(json['assignment_id'] ?? assignment['id'] ?? json['id']),
      tournamentId: _nullableInt(
        match['tournament_id'] ?? json['tournament_id'] ?? tournament['id'],
      ),
      tournamentName: _firstText([
        match['tournament_name'],
        json['tournament_name'],
        tournament['name'],
      ]),
      matchNumber: _stringValue(
        match['match_number'] ??
            match['match_no'] ??
            match['fixture_code'] ??
            match['code'],
      ),
      roundName: _stringValue(
        match['round_name'] ??
            match['round']?['name'] ??
            match['stage']?['name'] ??
            match['round'] ??
            match['stage'],
      ),
      scheduledAt: _stringValue(
        match['scheduled_at'] ??
            match['match_start_at'] ??
            json['scheduled_at'] ??
            json['match_start_at'],
      ),
      matchDate: _stringValue(
        match['match_date'] ??
            match['date'] ??
            json['match_date'] ??
            schedule['date'],
      ),
      startTime: _stringValue(
        match['start_time'] ??
            match['time'] ??
            json['start_time'] ??
            schedule['start_time'],
      ),
      venueName: _firstText([
        match['venue_name'],
        json['venue_name'],
        venue['venue_name'],
        venue['name'],
      ]),
      location: _firstText([
        match['location'],
        json['location'],
        venue['location'],
        venue['address'],
        venue['venue_address'],
      ]),
      status: _nullableInt(match['status'] ?? json['status']),
      statusLabel: _stringValue(
        match['status_label'] ?? json['status_label'] ?? match['status_text'],
      ),
      role: _stringValue(json['role'] ?? assignment['role']),
      assignmentStatus: _nullableInt(
        assignment['status'] ?? json['assignment_status'],
      ),
      notes: _stringValue(json['notes'] ?? assignment['notes']),
      teamA: teamA,
      teamB: teamB,
      canOfficiate: match['can_officiate'] == true ||
          match['can_officiate']?.toString() == '1' ||
          json['can_officiate'] == true ||
          json['can_officiate']?.toString() == '1',
      blockingCode: _stringValue(
        match['blocking_code'] ?? json['blocking_code'],
      ),
      raw: Map<String, dynamic>.from(json),
    );
  }

  static RefereeMatchTeam? _teamFromAny(Object? value) {
    if (value is Map) {
      return RefereeMatchTeam.fromJson(Map<String, dynamic>.from(value));
    }
    final text = _stringValue(value);
    if (text == null || text.trim().isEmpty) return null;
    return RefereeMatchTeam(name: text);
  }
}

class RefereeMatchRequestResponse extends RefereeMatchResponse {
  const RefereeMatchRequestResponse({
    required super.id,
    super.assignmentId,
    super.tournamentId,
    super.tournamentName,
    super.matchNumber,
    super.roundName,
    super.scheduledAt,
    super.matchDate,
    super.startTime,
    super.venueName,
    super.location,
    super.status,
    super.statusLabel,
    super.role,
    super.assignmentStatus,
    super.notes,
    super.teamA,
    super.teamB,
    super.canOfficiate,
    super.blockingCode,
    super.raw,
  });

  factory RefereeMatchRequestResponse.fromJson(Map<String, dynamic> json) {
    final match = RefereeMatchResponse.fromJson(json);
    return RefereeMatchRequestResponse._fromMatch(match);
  }

  factory RefereeMatchRequestResponse.fromBookingRequestJson(
    Map<String, dynamic> json,
  ) =>
      RefereeMatchRequestResponse._fromMatch(
        RefereeMatchResponse.fromBookingRequestJson(json),
      );

  factory RefereeMatchRequestResponse.fromBookingJson(
    Map<String, dynamic> json,
  ) =>
      RefereeMatchRequestResponse._fromMatch(
        RefereeMatchResponse.fromBookingJson(json),
      );

  factory RefereeMatchRequestResponse._fromMatch(
    RefereeMatchResponse match,
  ) {
    return RefereeMatchRequestResponse(
      id: match.id,
      assignmentId: match.assignmentId,
      tournamentId: match.tournamentId,
      tournamentName: match.tournamentName,
      matchNumber: match.matchNumber,
      roundName: match.roundName,
      scheduledAt: match.scheduledAt,
      matchDate: match.matchDate,
      startTime: match.startTime,
      venueName: match.venueName,
      location: match.location,
      status: match.status,
      statusLabel: match.statusLabel,
      role: match.role,
      assignmentStatus: match.assignmentStatus,
      notes: match.notes,
      teamA: match.teamA,
      teamB: match.teamB,
      canOfficiate: match.canOfficiate,
      blockingCode: match.blockingCode,
      raw: match.raw,
    );
  }
}

int? _nullableInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

bool? _nullableBool(Object? value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == 'true' || text == '1') return true;
  if (text == 'false' || text == '0') return false;
  return null;
}

String? _firstText(Iterable<Object?> values) {
  for (final value in values) {
    final text = _stringValue(value)?.trim();
    if (text != null && text.isNotEmpty) return text;
  }
  return null;
}

String? _joinDateTime(String? date, String? time) {
  final cleanDate = date?.trim();
  final cleanTime = time?.trim();
  if (cleanDate == null || cleanDate.isEmpty) return cleanTime;
  if (cleanTime == null || cleanTime.isEmpty) return cleanDate;
  return '$cleanDate, $cleanTime';
}

String _statusFromValue(int? value) {
  return switch (value) {
    2 => 'Live',
    3 => 'Completed',
    4 => 'Cancelled',
    _ => 'Scheduled',
  };
}

class RefereeTossDecisionLabels {
  const RefereeTossDecisionLabels._();

  static const Map<String, String> values = {
    RefereeTossDecisions.batFirst: 'Bat First',
    RefereeTossDecisions.bowlFirst: 'Bowl First',
    'KICK_OFF': 'Kick Off',
    'CHOOSE_SIDE': 'Choose Side',
    'SERVE': 'Serve',
    'RECEIVE': 'Receive',
    'COURT_SIDE': 'Choose Court Side',
    'INITIAL_POSSESSION': 'Initial Possession',
    'RAID_FIRST': 'Raid First',
    'CHASE_FIRST': 'Chase First',
    'DEFEND_FIRST': 'Defend First',
    'STARTING_POSSESSION': 'Starting Possession',
    'OFFENSE_FIRST': 'Offense First',
    'DEFENSE_FIRST': 'Defense First',
    'FIRST_BREAK': 'First Break',
    'FIRST_MOVE': 'First Move',
    'KICK_FIRST': 'Kick First',
  };

  static String labelFor(String value) => values[value] ?? value;
}

class RefereeTossOptionResponse {
  const RefereeTossOptionResponse({
    required this.value,
    required this.label,
  });

  final String value;
  final String label;

  factory RefereeTossOptionResponse.fromJson(Map<String, dynamic> json) {
    final value = _stringValue(json['value']) ?? '';
    return RefereeTossOptionResponse(
      value: value,
      label: _stringValue(json['label']) ??
          RefereeTossDecisionLabels.labelFor(value),
    );
  }
}

class RefereeTossStartingRoleResponse {
  const RefereeTossStartingRoleResponse({
    required this.key,
    required this.label,
    required this.isOpponent,
  });

  final String key;
  final String label;
  final bool isOpponent;

  factory RefereeTossStartingRoleResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return RefereeTossStartingRoleResponse(
      key: _stringValue(json['key']) ?? '',
      label: _stringValue(json['label']) ?? '',
      isOpponent:
          json['is_opponent'] == true || json['is_opponent']?.toString() == '1',
    );
  }
}

class RefereeTossRuntimeResponse {
  const RefereeTossRuntimeResponse({
    this.callingTeamId,
    this.calledSide,
    this.landedSide,
    this.winnerTeamId,
    this.decision,
    this.startingSetup,
    this.completedAt,
    this.nextAction,
    this.isResultDecided = false,
    this.isCompleted = false,
    this.allowedActions = const [],
    this.battingTeamId,
    this.bowlingTeamId,
  });

  final int? callingTeamId;
  final String? calledSide;
  final String? landedSide;
  final int? winnerTeamId;
  final String? decision;
  final Map<String, dynamic>? startingSetup;
  final String? completedAt;
  final String? nextAction;
  final bool isResultDecided;
  final bool isCompleted;
  final List<String> allowedActions;
  final int? battingTeamId;
  final int? bowlingTeamId;

  String? get decisionLabel =>
      decision == null ? null : RefereeTossDecisionLabels.labelFor(decision!);

  /// User id assigned to a starting role (e.g. `STRIKER`, `OPENING_BOWLER`).
  int? startingUserId(String roleKey) {
    final setup = startingSetup;
    if (setup == null) return null;
    final value = setup[roleKey];
    if (value is Map) {
      return _nullableInt(value['user_id'] ?? value['id']);
    }
    return _nullableInt(value);
  }

  factory RefereeTossRuntimeResponse.fromJson(Map<String, dynamic> json) {
    final startingSetup = json['starting_setup'];
    final battingTeam = _mapValue(json['batting_team']);
    final bowlingTeam = _mapValue(json['bowling_team']);
    return RefereeTossRuntimeResponse(
      callingTeamId: _nullableInt(json['calling_team_id']),
      calledSide: _stringValue(json['called_side']),
      landedSide: _stringValue(json['landed_side']),
      winnerTeamId: _nullableInt(json['winner_team_id']),
      decision: _stringValue(json['decision']),
      startingSetup: startingSetup is Map
          ? Map<String, dynamic>.from(startingSetup)
          : null,
      completedAt: _stringValue(json['completed_at']),
      nextAction: _stringValue(json['next_action']),
      isResultDecided: json['is_result_decided'] == true,
      isCompleted: json['is_completed'] == true,
      allowedActions: _listValue(json['allowed_actions'])
          .map((value) => value.toString())
          .toList(),
      battingTeamId: _nullableInt(
        json['batting_team_id'] ?? battingTeam['id'],
      ),
      bowlingTeamId: _nullableInt(
        json['bowling_team_id'] ?? bowlingTeam['id'],
      ),
    );
  }
}

class RefereeTossStateResponse {
  const RefereeTossStateResponse({
    required this.enabled,
    this.method,
    this.state,
    this.decisionOptions = const [],
    this.startingRoles = const [],
    required this.runtime,
    this.resultMethods = const [],
    this.isStarted = false,
    this.isResultDecided = false,
    this.isCompletedState = false,
    this.nextActionValue,
    this.allowedActionsValue = const [],
  });

  final bool enabled;
  final String? method;
  final String? state;
  final List<RefereeTossOptionResponse> decisionOptions;
  final List<RefereeTossStartingRoleResponse> startingRoles;
  final RefereeTossRuntimeResponse runtime;
  final List<RefereeTossOptionResponse> resultMethods;
  final bool isStarted;
  final bool isResultDecided;
  final bool isCompletedState;
  final String? nextActionValue;
  final List<String> allowedActionsValue;

  bool get isPending => state == null || state == RefereeTossStates.pending;
  bool get isCalling => state == RefereeTossStates.calling;
  bool get isDecisionPending => state == RefereeTossStates.decisionPending;
  bool get isStartingSetupPending =>
      state == RefereeTossStates.startingSetupPending;
  bool get isDisabled => state == RefereeTossStates.disabled;
  bool get isCompleted =>
      isCompletedState ||
      state == RefereeTossStates.completed ||
      state == RefereeScoreRuntimeStates.completed ||
      runtime.isCompleted ||
      runtime.completedAt != null;

  String? get nextAction => nextActionValue ?? runtime.nextAction;

  List<String> get allowedActions => allowedActionsValue.isNotEmpty
      ? allowedActionsValue
      : runtime.allowedActions;

  factory RefereeTossStateResponse.fromJson(Map<String, dynamic> json) {
    final runtimeJson = _mapValue(json['runtime']);
    return RefereeTossStateResponse(
      enabled: json['enabled'] != false,
      method: _stringValue(json['method']),
      state: _stringValue(json['state']),
      decisionOptions: _listValue(json['decision_options'])
          .whereType<Map>()
          .map((item) => RefereeTossOptionResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      startingRoles: _listValue(json['starting_roles'])
          .whereType<Map>()
          .map((item) => RefereeTossStartingRoleResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      runtime: RefereeTossRuntimeResponse.fromJson(
        runtimeJson.isNotEmpty ? runtimeJson : json,
      ),
      resultMethods: _listValue(json['result_methods'])
          .whereType<Map>()
          .map((item) => RefereeTossOptionResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      isStarted:
          json['is_started'] == true || runtimeJson['is_started'] == true,
      isResultDecided: json['is_result_decided'] == true ||
          runtimeJson['is_result_decided'] == true,
      isCompletedState:
          json['is_completed'] == true || runtimeJson['is_completed'] == true,
      nextActionValue: _stringValue(json['next_action']),
      allowedActionsValue: _listValue(json['allowed_actions'])
          .map((value) => value.toString())
          .toList(),
    );
  }
}

class RefereeTossResponse {
  const RefereeTossResponse({
    this.sportId,
    this.sportName,
    this.formatId,
    this.formatName,
    required this.toss,
    this.teams = const [],
    this.raw = const {},
  });

  final int? sportId;
  final String? sportName;
  final int? formatId;
  final String? formatName;
  final RefereeTossStateResponse toss;
  final List<RefereeTossTeamResponse> teams;
  final Map<String, dynamic> raw;

  factory RefereeTossResponse.fromJson(Map<String, dynamic> json) {
    final sport = _mapValue(json['sport']);
    final format = _mapValue(json['format']);
    return RefereeTossResponse(
      sportId: _nullableInt(sport['id']),
      sportName: _stringValue(sport['name']),
      formatId: _nullableInt(format['id']),
      formatName: _stringValue(format['name']),
      toss: RefereeTossStateResponse.fromJson(_mapValue(json['toss'])),
      teams: _listValue(json['teams'])
          .whereType<Map>()
          .map((item) =>
              RefereeTossTeamResponse.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

class RefereeTossTeamResponse {
  const RefereeTossTeamResponse(
      {required this.id,
      required this.name,
      this.logoUrl,
      this.members = const []});
  final int id;
  final String name;
  final String? logoUrl;
  final List<RefereeTossMemberResponse> members;
  factory RefereeTossTeamResponse.fromJson(Map<String, dynamic> json) =>
      RefereeTossTeamResponse(
        id: _intValue(json['id']),
        name: _stringValue(json['name']) ?? 'Team',
        logoUrl: _stringValue(json['logo_url'] ?? json['team_logo_url']),
        members: _listValue(
          json['members'] ??
              json['players'] ??
              json['roster'] ??
              json['playing_xi'],
        )
            .whereType<Map>()
            .map((m) => RefereeTossMemberResponse.fromJson(
                Map<String, dynamic>.from(m)))
            .toList(),
      );
}

class RefereeTossMemberResponse {
  const RefereeTossMemberResponse(
      {required this.userId, required this.name, this.isCaptain = false});
  final int userId;
  final String name;
  final bool isCaptain;
  factory RefereeTossMemberResponse.fromJson(Map<String, dynamic> json) {
    final user = _mapValue(json['user'] ?? json['player']);
    final role = _stringValue(json['role'] ?? user['role'])?.toLowerCase();
    return RefereeTossMemberResponse(
      userId: _intValue(
        json['user_id'] ?? json['player_id'] ?? user['id'] ?? json['id'],
      ),
      name: _stringValue(
            json['name'] ??
                json['player_name'] ??
                user['name'] ??
                user['full_name'],
          ) ??
          'Player',
      isCaptain: json['is_captain'] == true ||
          json['is_captain']?.toString() == '1' ||
          role == 'captain',
    );
  }
}

class RefereeTossUpdateRequest {
  const RefereeTossUpdateRequest._(this.body);

  final Map<String, dynamic> body;

  factory RefereeTossUpdateRequest.call({
    required String calledSide,
    required int callingTeamId,
    String? otp,
  }) {
    return RefereeTossUpdateRequest._({
      'action': RefereeTossActions.call,
      'called_side': calledSide,
      'calling_team_id': callingTeamId,
      if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
    });
  }

  factory RefereeTossUpdateRequest.flip({String? otp}) {
    return RefereeTossUpdateRequest._({
      'action': RefereeTossActions.flip,
      if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
    });
  }

  factory RefereeTossUpdateRequest.enterResult({
    required int winnerTeamId,
    String? otp,
  }) {
    return RefereeTossUpdateRequest._({
      'action': RefereeTossActions.enterResult,
      'winner_team_id': winnerTeamId,
      if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
    });
  }

  factory RefereeTossUpdateRequest.setDecision({
    required String decision,
    String? otp,
  }) {
    return RefereeTossUpdateRequest._({
      'action': RefereeTossActions.setDecision,
      'decision': decision,
      if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
    });
  }

  factory RefereeTossUpdateRequest.setStartingPlayers({
    required int strikerUserId,
    required int nonStrikerUserId,
    required int openingBowlerUserId,
    String? otp,
  }) {
    return RefereeTossUpdateRequest._({
      'action': RefereeTossActions.setStartingPlayers,
      'striker_user_id': strikerUserId,
      'non_striker_user_id': nonStrikerUserId,
      'opening_bowler_user_id': openingBowlerUserId,
      if (otp != null && otp.trim().isNotEmpty) 'otp': otp.trim(),
    });
  }

  Map<String, dynamic> toJson() => body;
}

class RefereeScorePlayerResponse {
  const RefereeScorePlayerResponse({
    required this.userId,
    required this.name,
  });

  final int userId;
  final String name;

  factory RefereeScorePlayerResponse.fromJson(Map<String, dynamic> json) {
    return RefereeScorePlayerResponse(
      userId: _intValue(json['user_id'] ?? json['id']),
      name: _stringValue(json['name'] ?? json['player_name']) ?? 'Player',
    );
  }
}

class RefereeScoreTeamResponse {
  const RefereeScoreTeamResponse({
    required this.id,
    required this.name,
    this.logoUrl,
    this.players = const [],
  });

  final int id;
  final String name;
  final String? logoUrl;
  final List<RefereeScorePlayerResponse> players;

  factory RefereeScoreTeamResponse.fromJson(Map<String, dynamic> json) {
    return RefereeScoreTeamResponse(
      id: _intValue(json['id'] ?? json['team_id']),
      name: _stringValue(
            json['team_name'] ?? json['name'] ?? json['display_name'],
          ) ??
          'Team',
      logoUrl: _stringValue(json['team_logo_url'] ?? json['logo_url']),
      players: _listValue(json['players'])
          .whereType<Map>()
          .map((item) => RefereeScorePlayerResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
    );
  }
}

class RefereeScoreEventResponse {
  const RefereeScoreEventResponse({
    required this.code,
    required this.label,
    this.type,
    this.value,
    this.requiresPlayer = false,
    this.variableValue = false,
    this.allowedValues = const [],
  });

  final String code;
  final String label;
  final String? type;
  final int? value;
  final bool requiresPlayer;
  final bool variableValue;
  final List<int> allowedValues;

  factory RefereeScoreEventResponse.fromJson(Map<String, dynamic> json) {
    final code = _stringValue(json['code'] ?? json['event_code']) ?? '';
    return RefereeScoreEventResponse(
      code: code,
      label: _stringValue(json['label'] ?? json['name']) ?? code,
      type: _stringValue(json['type']),
      value: _nullableInt(json['value']),
      requiresPlayer: json['requires_player'] == true ||
          json['requires_player']?.toString() == '1',
      variableValue: json['variable_value'] == true ||
          json['variable_value']?.toString() == '1',
      allowedValues: _listValue(json['allowed_values'])
          .map((value) => _nullableInt(value))
          .whereType<int>()
          .toList(),
    );
  }
}

class RefereeScoreTeamRuntime {
  const RefereeScoreTeamRuntime({this.id, this.name, this.logoUrl});

  final int? id;
  final String? name;
  final String? logoUrl;

  bool get isEmpty => id == null && name == null;

  factory RefereeScoreTeamRuntime.fromJson(Map<String, dynamic> json) {
    return RefereeScoreTeamRuntime(
      id: _nullableInt(json['id']),
      name: _stringValue(json['name']),
      logoUrl: _stringValue(json['logo_url']),
    );
  }
}

class RefereeScorePlayerRuntime {
  const RefereeScorePlayerRuntime({
    this.userId,
    this.name,
    this.profileImageUrl,
  });

  final int? userId;
  final String? name;
  final String? profileImageUrl;

  bool get isEmpty => userId == null && name == null;

  factory RefereeScorePlayerRuntime.fromJson(Map<String, dynamic> json) {
    return RefereeScorePlayerRuntime(
      userId: _nullableInt(json['user_id']),
      name: _stringValue(json['name']),
      profileImageUrl: _stringValue(json['profile_image_url']),
    );
  }
}

class RefereeScoreEvent {
  const RefereeScoreEvent({
    required this.type,
    this.sequence,
    this.occurredAt,
    this.data = const {},
  });

  final String type;
  final int? sequence;
  final String? occurredAt;
  final Map<String, dynamic> data;

  bool get isBallRecorded => type == RefereeScoreEventTypes.ballRecorded;
  bool get isOverComplete => type == RefereeScoreEventTypes.overComplete;
  bool get isStrikeRotated => type == RefereeScoreEventTypes.strikeRotated;
  bool get isWicketRecorded => type == RefereeScoreEventTypes.wicketRecorded;
  bool get isInningsComplete => type == RefereeScoreEventTypes.inningsComplete;
  bool get isInningsChanged => type == RefereeScoreEventTypes.inningsChanged;
  bool get isInningsStarted => type == RefereeScoreEventTypes.inningsStarted;
  bool get isMatchCompleted => type == RefereeScoreEventTypes.matchCompleted;
  bool get isEventUndone => type == RefereeScoreEventTypes.eventUndone;

  int? get overNumber => _nullableInt(data['over_number']);
  int? get ballInOver => _nullableInt(data['ball_in_over']);
  String? get eventCode => _stringValue(data['event_code']);
  bool get isLegalDelivery =>
      data['legal_delivery'] == true || data['legal'] == true;
  int? get strikerUserId => _nullableInt(data['striker_user_id']);
  int? get nonStrikerUserId => _nullableInt(data['non_striker_user_id']);
  int? get bowlerUserId => _nullableInt(data['bowler_user_id']);

  factory RefereeScoreEvent.fromJson(Map<String, dynamic> json) {
    return RefereeScoreEvent(
      type: _stringValue(json['type']) ?? '',
      sequence: _nullableInt(json['sequence']),
      occurredAt: _stringValue(json['occurred_at']),
      data: _mapValue(json['data']),
    );
  }
}

class RefereeScoreTeamTotals {
  const RefereeScoreTeamTotals({
    required this.teamId,
    this.score = 0,
    this.wickets = 0,
    this.legalBalls = 0,
    this.overs,
    this.extras = const {},
  });

  final String teamId;
  final int score;
  final int wickets;
  final int legalBalls;
  final String? overs;
  final Map<String, dynamic> extras;

  String get scoreText => '$score/$wickets';

  factory RefereeScoreTeamTotals.fromJson(String teamId, Object? value) {
    final json = _mapValue(value);
    return RefereeScoreTeamTotals(
      teamId: teamId,
      score: _nullableInt(json['score']) ?? 0,
      wickets: _nullableInt(json['wickets']) ?? 0,
      legalBalls: _nullableInt(json['legal_balls']) ?? 0,
      overs: _stringValue(json['overs']),
      extras: _mapValue(json['extras']),
    );
  }
}

class RefereeScoreRuntimeResponse {
  const RefereeScoreRuntimeResponse({
    this.state,
    this.currentOver,
    this.currentBall,
    this.currentInning,
    this.currentBattingTeamId,
    this.currentBowlingTeamId,
    this.currentBattingTeam = const RefereeScoreTeamRuntime(),
    this.currentBowlingTeam = const RefereeScoreTeamRuntime(),
    this.currentStriker = const RefereeScorePlayerRuntime(),
    this.currentNonStriker = const RefereeScorePlayerRuntime(),
    this.currentBowler = const RefereeScorePlayerRuntime(),
    this.currentWicketKeeper = const RefereeScorePlayerRuntime(),
    this.awaitingBatter = false,
    this.awaitingBowler = false,
    this.inningsComplete = false,
    this.isSuperOver = false,
    this.superOverRound,
    this.dismissedBatters = const [],
    this.currentOverDeliveries = const [],
    this.target,
    this.runsRequired,
    this.events = const [],
    this.lastEvent,
  });

  final String? state;
  final int? currentOver;
  final int? currentBall;
  final int? currentInning;
  final int? currentBattingTeamId;
  final int? currentBowlingTeamId;
  final RefereeScoreTeamRuntime currentBattingTeam;
  final RefereeScoreTeamRuntime currentBowlingTeam;
  final RefereeScorePlayerRuntime currentStriker;
  final RefereeScorePlayerRuntime currentNonStriker;
  final RefereeScorePlayerRuntime currentBowler;
  final RefereeScorePlayerRuntime currentWicketKeeper;
  final bool awaitingBatter;
  final bool awaitingBowler;
  final bool inningsComplete;
  final bool isSuperOver;
  final int? superOverRound;
  final List<int> dismissedBatters;
  final List<Map<String, dynamic>> currentOverDeliveries;
  final int? target;
  final int? runsRequired;
  final List<RefereeScoreEvent> events;
  final RefereeScoreEvent? lastEvent;

  factory RefereeScoreRuntimeResponse.fromJson(Map<String, dynamic> json) {
    final lastEvent = _mapValue(json['last_event']);
    return RefereeScoreRuntimeResponse(
      state: _stringValue(json['state']),
      currentOver: _nullableInt(json['current_over']),
      currentBall: _nullableInt(json['current_ball']),
      currentInning: _nullableInt(json['current_inning']),
      currentBattingTeamId: _nullableInt(json['current_batting_team_id']),
      currentBowlingTeamId: _nullableInt(json['current_bowling_team_id']),
      currentBattingTeam: RefereeScoreTeamRuntime.fromJson(
        _mapValue(json['current_batting_team']),
      ),
      currentBowlingTeam: RefereeScoreTeamRuntime.fromJson(
        _mapValue(json['current_bowling_team']),
      ),
      currentStriker: RefereeScorePlayerRuntime.fromJson(
        _mapValue(json['current_striker']),
      ),
      currentNonStriker: RefereeScorePlayerRuntime.fromJson(
        _mapValue(json['current_non_striker']),
      ),
      currentBowler: RefereeScorePlayerRuntime.fromJson(
        _mapValue(json['current_bowler']),
      ),
      currentWicketKeeper: RefereeScorePlayerRuntime.fromJson(
        _mapValue(json['current_wicket_keeper']),
      ),
      awaitingBatter: json['awaiting_batter'] == true,
      awaitingBowler: json['awaiting_bowler'] == true,
      inningsComplete: json['innings_complete'] == true,
      isSuperOver: json['is_super_over'] == true,
      superOverRound: _nullableInt(json['super_over_round']),
      dismissedBatters: _listValue(json['dismissed_batters'])
          .map((value) => _nullableInt(value))
          .whereType<int>()
          .toList(),
      currentOverDeliveries: _listValue(json['current_over_deliveries'])
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(),
      target: _nullableInt(json['target']),
      runsRequired: _nullableInt(json['runs_required']),
      events: _listValue(json['events'])
          .whereType<Map>()
          .map((item) => RefereeScoreEvent.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      lastEvent:
          lastEvent.isEmpty ? null : RefereeScoreEvent.fromJson(lastEvent),
    );
  }
}

class RefereeScoreStateResponse {
  const RefereeScoreStateResponse({
    required this.enabled,
    this.method,
    this.periodType,
    this.periodsCount,
    this.currentPeriod,
    this.oversPerInnings,
    this.availableEvents = const [],
    this.runtime = const RefereeScoreRuntimeResponse(),
    this.score = const {},
    this.allowedActions = const [],
    this.nextAction,
  });

  final bool enabled;
  final String? method;
  final String? periodType;
  final int? periodsCount;
  final int? currentPeriod;
  final int? oversPerInnings;
  final List<RefereeScoreEventResponse> availableEvents;
  final RefereeScoreRuntimeResponse runtime;
  final Map<String, dynamic> score;
  final List<String> allowedActions;
  final String? nextAction;

  String? get runtimeState => runtime.state;

  /// Regulation innings totals snapshotted inside `score.super_over`.
  Map<String, int> get regulationTeamScores {
    final superOver = _mapValue(score['super_over']);
    final regulation = _mapValue(superOver['regulation_teams']);
    final result = <String, int>{};
    regulation.forEach((key, value) {
      result[key] = _nullableInt(_mapValue(value)['score']) ?? 0;
    });
    return result;
  }

  bool isActionAllowed(String action) =>
      allowedActions.isEmpty || allowedActions.contains(action);

  /// Runs scored by [teamId] from the authoritative score payload.
  int teamScore(Object teamId) => teamTotals(teamId).score;

  /// Full authoritative totals (score, wickets, overs, extras) for [teamId].
  RefereeScoreTeamTotals teamTotals(Object teamId) {
    final teams = _mapValue(score['teams']);
    return RefereeScoreTeamTotals.fromJson(
      '$teamId',
      teams['$teamId'] ?? teams[teamId],
    );
  }

  factory RefereeScoreStateResponse.fromJson(Map<String, dynamic> json) {
    return RefereeScoreStateResponse(
      enabled: json['enabled'] == true || json['enabled']?.toString() == '1',
      method: _stringValue(json['method']),
      periodType: _stringValue(json['period_type']),
      periodsCount: _nullableInt(json['periods_count']),
      currentPeriod: _nullableInt(json['current_period']),
      oversPerInnings: _nullableInt(
        json['overs_per_innings'] ?? json['overs'] ?? json['total_overs'],
      ),
      availableEvents: _listValue(json['available_events'])
          .whereType<Map>()
          .map((item) => RefereeScoreEventResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      runtime: RefereeScoreRuntimeResponse.fromJson(
        _mapValue(json['runtime']),
      ),
      score: _mapValue(json['score']),
      allowedActions: _listValue(json['allowed_actions'])
          .map((value) => value.toString())
          .toList(),
      nextAction: _stringValue(json['next_action']),
    );
  }
}

class RefereeScoreResponse {
  const RefereeScoreResponse({
    required this.matchId,
    this.matchStatus,
    this.matchNumber,
    this.winnerTeamId,
    this.isWalkover = false,
    this.sportId,
    this.sportName,
    this.formatId,
    this.formatName,
    this.tournamentId,
    this.tournamentName,
    this.venueId,
    this.venueName,
    this.venueLocation,
    this.resultStatus,
    this.teams = const [],
    required this.scoring,
    this.toss,
    this.finalSubmissionStatus,
    this.finalSubmissionNextAction,
    this.progressionStatus,
    this.recordedEvent = const {},
    this.reversedEvent = const {},
    this.raw = const {},
  });

  final int matchId;
  final int? matchStatus;
  final int? matchNumber;
  final int? winnerTeamId;
  final bool isWalkover;
  final int? sportId;
  final String? sportName;
  final int? formatId;
  final String? formatName;
  final int? tournamentId;
  final String? tournamentName;
  final int? venueId;
  final String? venueName;
  final String? venueLocation;
  final String? resultStatus;
  final List<RefereeScoreTeamResponse> teams;
  final RefereeScoreStateResponse scoring;
  final RefereeTossStateResponse? toss;
  final String? finalSubmissionStatus;
  final String? finalSubmissionNextAction;
  final String? progressionStatus;
  final Map<String, dynamic> recordedEvent;
  final Map<String, dynamic> reversedEvent;
  final Map<String, dynamic> raw;

  bool get isAwaitingEndOtp => finalSubmissionStatus == 'AWAITING_END_OTP';
  bool get isPendingEndOtp =>
      progressionStatus == 'PENDING_END_OTP' || isAwaitingEndOtp;

  String? get statusText {
    final rawStatus = _mapValue(raw['match'])['status'];
    if (rawStatus is String && rawStatus.trim().isNotEmpty) return rawStatus;
    return switch (matchStatus) {
      1 => RefereeMatchStatusLabels.pending,
      2 => RefereeMatchStatusLabels.live,
      3 => RefereeMatchStatusLabels.completed,
      4 => RefereeMatchStatusLabels.cancelled,
      _ => _stringValue(rawStatus),
    };
  }

  bool get isReadOnly =>
      statusText == RefereeMatchStatusLabels.completed ||
      statusText == RefereeMatchStatusLabels.cancelled;
  bool get isLive => statusText == RefereeMatchStatusLabels.live;

  factory RefereeScoreResponse.fromJson(Map<String, dynamic> json) {
    final match = _mapValue(json['match']);
    final sport = _mapValue(json['sport']);
    final format = _mapValue(json['format']);
    final tournament = _mapValue(json['tournament']);
    final schedule = _mapValue(json['schedule']);
    final venue = _mapValue(schedule['venue'] ?? json['venue']);
    final scoringJson = _mapValue(json['scoring']);
    final runtimeJson = _mapValue(scoringJson['runtime']);
    final finalSubmission = _mapValue(
      scoringJson['final_submission'] ?? runtimeJson['final_submission'],
    );
    final progression = _mapValue(json['progression']);
    return RefereeScoreResponse(
      matchId: _intValue(match['id'] ?? json['match_id'] ?? json['id']),
      matchStatus: _nullableInt(match['status'] ?? json['status']),
      matchNumber: _nullableInt(match['match_number']),
      winnerTeamId: _nullableInt(match['winner_team_id']),
      isWalkover: match['is_walkover'] == true ||
          match['is_walkover']?.toString() == '1',
      sportId: _nullableInt(sport['id']),
      sportName: _stringValue(sport['name']),
      formatId: _nullableInt(format['id']),
      formatName: _stringValue(format['name']),
      tournamentId: _nullableInt(tournament['id'] ?? json['tournament_id']),
      tournamentName:
          _stringValue(tournament['name'] ?? json['tournament_name']),
      venueId: _nullableInt(venue['id'] ?? json['venue_id']),
      venueName: _stringValue(venue['name'] ?? venue['venue_name']),
      venueLocation: _stringValue(venue['location']),
      resultStatus: _stringValue(_mapValue(json['result'])['status']),
      teams: _listValue(json['teams'])
          .whereType<Map>()
          .map((item) => RefereeScoreTeamResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      scoring: RefereeScoreStateResponse.fromJson(_mapValue(json['scoring'])),
      toss: _mapValue(json['toss']).isEmpty
          ? null
          : RefereeTossStateResponse.fromJson(_mapValue(json['toss'])),
      finalSubmissionStatus: _stringValue(finalSubmission['status']),
      finalSubmissionNextAction: _stringValue(finalSubmission['next_action']),
      progressionStatus: _stringValue(progression['status']),
      recordedEvent: _mapValue(json['recorded_event']),
      reversedEvent: _mapValue(json['reversed_event']),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

class RefereeScoreUpdateRequest {
  const RefereeScoreUpdateRequest._(this.body);

  final Map<String, dynamic> body;

  factory RefereeScoreUpdateRequest.start() {
    return const RefereeScoreUpdateRequest._(
      {'action': RefereeScoreActions.start},
    );
  }

  factory RefereeScoreUpdateRequest.undoLast({String? reason}) {
    return RefereeScoreUpdateRequest._({
      'action': RefereeScoreActions.undoLast,
      if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
    });
  }

  factory RefereeScoreUpdateRequest.endPeriod() {
    return const RefereeScoreUpdateRequest._(
      {'action': RefereeScoreActions.endPeriod},
    );
  }

  factory RefereeScoreUpdateRequest.complete() {
    return const RefereeScoreUpdateRequest._(
      {'action': RefereeScoreActions.complete},
    );
  }

  factory RefereeScoreUpdateRequest.startSuperOver() {
    return const RefereeScoreUpdateRequest._(
      {'action': RefereeScoreActions.startSuperOver},
    );
  }

  factory RefereeScoreUpdateRequest.setBowler({required int bowlerUserId}) {
    return RefereeScoreUpdateRequest._({
      'action': RefereeScoreActions.setBowler,
      'bowler_user_id': bowlerUserId,
    });
  }

  factory RefereeScoreUpdateRequest.setBatters({
    required int strikerUserId,
    required int nonStrikerUserId,
  }) {
    return RefereeScoreUpdateRequest._({
      'action': RefereeScoreActions.setBatters,
      'striker_user_id': strikerUserId,
      'non_striker_user_id': nonStrikerUserId,
    });
  }

  factory RefereeScoreUpdateRequest.setWicketKeeper({
    required int wicketKeeperUserId,
  }) {
    return RefereeScoreUpdateRequest._({
      'action': RefereeScoreActions.setWicketKeeper,
      'wicket_keeper_user_id': wicketKeeperUserId,
    });
  }

  factory RefereeScoreUpdateRequest.addEvent({
    required String eventCode,
    required int teamId,
    int? playerId,
    int? value,
    String? wicketType,
    String? eventUuid,
    String? runsSource,
    int? fielderUserId,
    int? dismissedUserId,
  }) {
    return RefereeScoreUpdateRequest._({
      'action': RefereeScoreActions.addEvent,
      'event_code': eventCode,
      'team_id': teamId,
      if (playerId != null) 'player_id': playerId,
      if (value != null) 'value': value,
      if (wicketType != null && wicketType.isNotEmpty)
        'wicket_type': wicketType,
      if (eventUuid != null && eventUuid.trim().isNotEmpty)
        'event_uuid': eventUuid.trim(),
      if (runsSource != null && runsSource.trim().isNotEmpty)
        'runs_source': runsSource.trim(),
      if (fielderUserId != null) 'fielder_user_id': fielderUserId,
      if (dismissedUserId != null) 'dismissed_user_id': dismissedUserId,
    });
  }

  Map<String, dynamic> toJson() => body;
}

/// Captain verification state for one canonical side (`A` or `B`).
class RefereeCaptainReadiness {
  const RefereeCaptainReadiness({
    this.teamId,
    this.verified = false,
    this.verifiedAt,
    this.blockingReason,
  });

  final int? teamId;
  final bool verified;
  final String? verifiedAt;
  final String? blockingReason;

  factory RefereeCaptainReadiness.fromJson(Map<String, dynamic> json) {
    return RefereeCaptainReadiness(
      teamId: _nullableInt(json['team_id']),
      verified: json['verified'] == true,
      verifiedAt: _stringValue(json['verified_at']),
      blockingReason: _stringValue(json['blocking_reason']),
    );
  }
}

/// `GET/POST /v1/referee/matches/{id}/session` payload.
class RefereeMatchSessionResponse {
  const RefereeMatchSessionResponse({
    required this.matchId,
    this.matchCode,
    this.sessionStatus = 'NOT_STARTED',
    this.startedAt,
    this.endedAt,
    this.startedVia,
    this.otpVerified = false,
    this.teamsVerified = false,
    this.groundReady = false,
    this.verifiedAt,
    this.status = 'normal',
    this.statusLabel,
    this.delayReason,
    this.weather,
    this.resumeAt,
    this.tossOtpVerified = false,
    this.tossVerifiedAt,
    this.tossOtpIssued = false,
    this.startOtpIssued = false,
    this.endOtpIssued = false,
    this.finalSubmissionStatus,
    this.canCorrectScore,
    this.originalBookingId,
    this.activeServiceBookingId,
    this.activeServiceIsExtension = false,
    this.serviceAuthorized,
    this.serviceRemainingSeconds,
    this.blockingCode,
    this.captainVerificationRequired,
    this.captainA,
    this.captainB,
    this.captainVerificationComplete,
    this.canStartToss,
    this.canStartMatch,
    this.serverTime,
    this.remainingSeconds,
    this.canStartSession,
    this.canStartExtendedSession,
    this.extensionStartDeadlineAt,
    this.extensionStartWindowOpen,
    this.extensionParentServiceCompleted,
    this.extensionStartWindowExpired,
    this.extensionStartReviewReason,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.scheduledEndLocal,
    this.timezone,
    this.durationMinutes,
  });

  final int matchId;
  final String? matchCode;
  final String sessionStatus;
  final String? startedAt;
  final String? endedAt;
  final String? startedVia;
  final bool otpVerified;
  final bool teamsVerified;
  final bool groundReady;
  final String? verifiedAt;
  final String status;
  final String? statusLabel;
  final String? delayReason;
  final String? weather;
  final String? resumeAt;
  final bool tossOtpVerified;
  final String? tossVerifiedAt;
  final bool tossOtpIssued;
  final bool startOtpIssued;
  final bool endOtpIssued;
  final String? finalSubmissionStatus;
  final bool? canCorrectScore;

  // Service / readiness contract (Dec 2026 delta). Nullable because independent
  // tournament matches do not return Partner-specific fields; missing fields
  // mean "not applicable", never "failed".
  final int? originalBookingId;
  final int? activeServiceBookingId;
  final bool activeServiceIsExtension;
  final bool? serviceAuthorized;
  final int? serviceRemainingSeconds;
  final String? blockingCode;
  final bool? captainVerificationRequired;
  final RefereeCaptainReadiness? captainA;
  final RefereeCaptainReadiness? captainB;
  final bool? captainVerificationComplete;
  final bool? canStartToss;
  final bool? canStartMatch;
  final String? serverTime;
  final int? remainingSeconds;
  final bool? canStartSession;
  final bool? canStartExtendedSession;
  final String? extensionStartDeadlineAt;
  final bool? extensionStartWindowOpen;
  final bool? extensionParentServiceCompleted;
  final bool? extensionStartWindowExpired;
  final String? extensionStartReviewReason;
  final String? scheduledStartAt;
  final String? scheduledEndAt;
  final String? scheduledEndLocal;
  final String? timezone;
  final int? durationMinutes;

  bool get isStarted => sessionStatus == 'STARTED';
  bool get isEnded => sessionStatus == 'ENDED';
  bool get isDelayed => status == 'delayed';
  bool get isVerified => teamsVerified && groundReady;

  RefereeCaptainReadiness? captainForSlot(String slot) {
    switch (slot.trim().toUpperCase()) {
      case RefereeCaptainSlots.a:
        return captainA;
      case RefereeCaptainSlots.b:
        return captainB;
      default:
        return null;
    }
  }

  bool get allCaptainsVerified =>
      captainA?.verified == true && captainB?.verified == true;

  factory RefereeMatchSessionResponse.fromJson(Map<String, dynamic> json) {
    final finalSubmission = _mapValue(json['final_submission']);
    final captains = _mapValue(json['captains']);
    final captainA = _mapValue(captains[RefereeCaptainSlots.a]);
    final captainB = _mapValue(captains[RefereeCaptainSlots.b]);
    return RefereeMatchSessionResponse(
      matchId: _intValue(json['match_id']),
      matchCode: _stringValue(json['match_code']),
      sessionStatus: _stringValue(json['session_status']) ?? 'NOT_STARTED',
      startedAt: _stringValue(json['started_at']),
      endedAt: _stringValue(json['ended_at']),
      startedVia: _stringValue(json['started_via']),
      otpVerified: json['otp_verified'] == true,
      teamsVerified: json['teams_verified'] == true,
      groundReady: json['ground_ready'] == true,
      verifiedAt: _stringValue(json['verified_at']),
      status: _stringValue(json['status']) ?? 'normal',
      statusLabel: _stringValue(json['status_label']),
      delayReason: _stringValue(json['delay_reason']),
      weather: _stringValue(json['weather']),
      resumeAt: _stringValue(json['resume_at']),
      tossOtpVerified: json['toss_otp_verified'] == true,
      tossVerifiedAt: _stringValue(json['toss_verified_at']),
      tossOtpIssued: json['toss_otp_issued'] == true,
      startOtpIssued: json['start_otp_issued'] == true,
      endOtpIssued: json['end_otp_issued'] == true,
      finalSubmissionStatus: _stringValue(finalSubmission['status']),
      canCorrectScore: _nullableBool(json['can_correct_score']),
      originalBookingId: _nullableInt(json['original_booking_id']),
      activeServiceBookingId: _nullableInt(json['active_service_booking_id']),
      activeServiceIsExtension: json['active_service_is_extension'] == true,
      serviceAuthorized: _nullableBool(json['service_authorized']),
      serviceRemainingSeconds: _nullableInt(json['service_remaining_seconds']),
      blockingCode: _stringValue(json['blocking_code']),
      captainVerificationRequired:
          _nullableBool(json['captain_verification_required']),
      captainA:
          captainA.isEmpty ? null : RefereeCaptainReadiness.fromJson(captainA),
      captainB:
          captainB.isEmpty ? null : RefereeCaptainReadiness.fromJson(captainB),
      captainVerificationComplete:
          _nullableBool(json['captain_verification_complete']),
      canStartToss: _nullableBool(json['can_start_toss']),
      canStartMatch: _nullableBool(json['can_start_match']),
      serverTime: _stringValue(json['server_time']),
      remainingSeconds: _nullableInt(json['remaining_seconds']),
      canStartSession: _nullableBool(json['can_start_session']),
      canStartExtendedSession:
          _nullableBool(json['can_start_extended_session']),
      extensionStartDeadlineAt:
          _stringValue(json['extension_start_deadline_at']),
      extensionStartWindowOpen:
          _nullableBool(json['extension_start_window_open']),
      extensionParentServiceCompleted:
          _nullableBool(json['extension_parent_service_completed']),
      extensionStartWindowExpired:
          _nullableBool(json['extension_start_window_expired']),
      extensionStartReviewReason:
          _stringValue(json['extension_start_review_reason']),
      scheduledStartAt: _stringValue(json['scheduled_start_at']),
      scheduledEndAt: _stringValue(json['scheduled_end_at']),
      scheduledEndLocal: _stringValue(json['scheduled_end_local']),
      timezone: _stringValue(json['timezone']),
      durationMinutes: _nullableInt(json['duration_minutes']),
    );
  }
}

/// `GET /v1/referee/bookings/{id}/session` and booking OTP verification.
class RefereeBookingSessionResponse {
  const RefereeBookingSessionResponse({
    required this.bookingId,
    this.bookingSource,
    this.bookedByUserId,
    this.refereeId,
    this.matchId,
    this.bookingStatus,
    this.paymentStatus,
    this.refereeFee,
    this.platformFee,
    this.totalAmount,
    this.currency,
    this.sessionStatus = 'NOT_STARTED',
    this.tossVerifiedAt,
    this.startedAt,
    this.endedAt,
    this.earningStatus,
    this.earningWalletTransactionId,
    this.originalBookingId,
    this.extensionOfBookingId,
    this.isExtension,
    this.durationMinutes,
    this.timezone,
    this.scheduledStartAt,
    this.scheduledEndAt,
    this.scheduledStartLocal,
    this.scheduledEndLocal,
    this.serverTime,
    this.remainingSeconds,
    this.canStartSession,
    this.canStartExtendedSession,
    this.extensionStartDeadlineAt,
    this.extensionStartWindowOpen,
    this.extensionParentServiceCompleted,
    this.extensionStartWindowExpired,
    this.extensionStartReviewReason,
    this.canEndSession,
    this.startAuthorizationMethod,
    this.originalStartReviewReason,
    this.actualEarningAmount,
    this.earningRecordId,
    this.refereeWalletCreditAmount,
    this.raw = const {},
  });

  final int bookingId;
  final String? bookingSource;
  final int? bookedByUserId;
  final int? refereeId;
  final int? matchId;
  final String? bookingStatus;
  final String? paymentStatus;
  final String? refereeFee;
  final String? platformFee;
  final String? totalAmount;
  final String? currency;
  final String sessionStatus;
  final String? tossVerifiedAt;
  final String? startedAt;
  final String? endedAt;
  final String? earningStatus;
  final String? earningWalletTransactionId;

  // Linked extension / service readiness fields.
  final int? originalBookingId;
  final int? extensionOfBookingId;
  final bool? isExtension;
  final int? durationMinutes;
  final String? timezone;
  final String? scheduledStartAt;
  final String? scheduledEndAt;
  final String? scheduledStartLocal;
  final String? scheduledEndLocal;
  final String? serverTime;
  final int? remainingSeconds;
  final bool? canStartSession;
  final bool? canStartExtendedSession;
  final String? extensionStartDeadlineAt;
  final bool? extensionStartWindowOpen;
  final bool? extensionParentServiceCompleted;
  final bool? extensionStartWindowExpired;
  final String? extensionStartReviewReason;
  final bool? canEndSession;
  final String? startAuthorizationMethod;

  // Financial/review fields exposed by booking detail/session APIs.
  final String? originalStartReviewReason;
  final double? actualEarningAmount;
  final int? earningRecordId;
  final double? refereeWalletCreditAmount;
  final Map<String, dynamic> raw;

  bool get isStarted => sessionStatus == 'STARTED';
  bool get isEnded => sessionStatus == 'ENDED';
  bool get isCompleted => bookingStatus == 'COMPLETED';
  bool get isChildExtension =>
      isExtension == true || extensionOfBookingId != null;
  int? get rootOriginalBookingId => originalBookingId ?? extensionOfBookingId;

  factory RefereeBookingSessionResponse.fromJson(Map<String, dynamic> json) =>
      RefereeBookingSessionResponse(
        bookingId: _intValue(json['booking_id'] ?? json['id']),
        bookingSource: _stringValue(json['booking_source']),
        bookedByUserId: _nullableInt(json['booked_by_user_id']),
        refereeId: _nullableInt(json['referee_id']),
        matchId: _nullableInt(json['match_id']),
        bookingStatus: _stringValue(json['booking_status']),
        paymentStatus: _stringValue(json['payment_status']),
        refereeFee: _stringValue(json['referee_fee']),
        platformFee: _stringValue(json['platform_fee']),
        totalAmount: _stringValue(json['total_amount']),
        currency: _stringValue(json['currency']),
        sessionStatus: _stringValue(json['session_status']) ?? 'NOT_STARTED',
        tossVerifiedAt: _stringValue(json['toss_verified_at']),
        startedAt: _stringValue(json['started_at']),
        endedAt: _stringValue(json['ended_at']),
        earningStatus: _stringValue(json['earning_status']),
        earningWalletTransactionId:
            _stringValue(json['earning_wallet_transaction_id']),
        originalBookingId: _nullableInt(json['original_booking_id']),
        extensionOfBookingId: _nullableInt(json['extension_of_booking_id']),
        isExtension: _nullableBool(json['is_extension']),
        durationMinutes: _nullableInt(json['duration_minutes']),
        timezone: _stringValue(json['timezone']),
        scheduledStartAt: _stringValue(json['scheduled_start_at']),
        scheduledEndAt: _stringValue(json['scheduled_end_at']),
        scheduledStartLocal: _stringValue(json['scheduled_start_local']),
        scheduledEndLocal: _stringValue(json['scheduled_end_local']),
        serverTime: _stringValue(json['server_time']),
        remainingSeconds: _nullableInt(json['remaining_seconds']),
        canStartSession: _nullableBool(json['can_start_session']),
        canStartExtendedSession:
            _nullableBool(json['can_start_extended_session']),
        extensionStartDeadlineAt:
            _stringValue(json['extension_start_deadline_at']),
        extensionStartWindowOpen:
            _nullableBool(json['extension_start_window_open']),
        extensionParentServiceCompleted:
            _nullableBool(json['extension_parent_service_completed']),
        extensionStartWindowExpired:
            _nullableBool(json['extension_start_window_expired']),
        extensionStartReviewReason:
            _stringValue(json['extension_start_review_reason']),
        canEndSession: _nullableBool(json['can_end_session']),
        startAuthorizationMethod:
            _stringValue(json['start_authorization_method']),
        originalStartReviewReason:
            _stringValue(json['original_start_review_reason']),
        actualEarningAmount: _nullableDouble(json['actual_earning_amount']),
        earningRecordId: _nullableInt(json['earning_record_id']),
        refereeWalletCreditAmount:
            _nullableDouble(json['referee_wallet_credit_amount']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// `PUT /v1/referee/matches/{id}/status`.
class RefereeMatchStatusRequest {
  const RefereeMatchStatusRequest.delayed({
    required this.delayReason,
    this.weather,
    this.resumeAt,
  }) : status = 'delayed';

  const RefereeMatchStatusRequest.resume()
      : status = 'resumed',
        delayReason = null,
        weather = null,
        resumeAt = null;

  final String status;
  final String? delayReason;
  final String? weather;
  final String? resumeAt;

  Map<String, dynamic> toJson() => {
        'status': status,
        if (delayReason != null && delayReason!.trim().isNotEmpty)
          'delay_reason': delayReason!.trim(),
        if (weather != null && weather!.trim().isNotEmpty)
          'weather': weather!.trim(),
        if (resumeAt != null && resumeAt!.trim().isNotEmpty)
          'resume_at': resumeAt!.trim(),
      };
}

/// `GET /v1/referee/matches/{id}/result` payload.
class RefereeMatchResultResponse {
  const RefereeMatchResultResponse({
    required this.matchId,
    this.matchCode,
    this.matchStatus,
    this.status = 'PENDING',
    this.winnerTeamId,
    this.winnerTeamName,
    this.message,
    this.margin,
    this.marginType,
    this.marginValue,
    this.playerOfMatch,
    this.isWalkover = false,
  });

  final int matchId;
  final String? matchCode;
  final int? matchStatus;
  final String status;
  final int? winnerTeamId;
  final String? winnerTeamName;
  final String? message;
  final String? margin;
  final String? marginType;
  final int? marginValue;
  final RefereePlayerOfMatch? playerOfMatch;
  final bool isWalkover;

  bool get isPending => status == 'PENDING';
  bool get hasWinner => winnerTeamId != null || status == 'WIN';

  factory RefereeMatchResultResponse.fromJson(Map<String, dynamic> json) {
    final rawPlayerOfMatch = json['player_of_match'];
    return RefereeMatchResultResponse(
      matchId: _intValue(json['match_id']),
      matchCode: _stringValue(json['match_code']),
      matchStatus: _nullableInt(json['match_status']),
      status: _stringValue(json['status']) ?? 'PENDING',
      winnerTeamId: _nullableInt(json['winner_team_id']),
      winnerTeamName: _stringValue(json['winner_team_name']),
      message: _stringValue(json['message']),
      margin: _stringValue(json['margin']),
      marginType: _stringValue(json['margin_type']),
      marginValue: _nullableInt(json['margin_value']),
      playerOfMatch: rawPlayerOfMatch is Map
          ? RefereePlayerOfMatch.fromJson(
              Map<String, dynamic>.from(rawPlayerOfMatch),
            )
          : null,
      isWalkover: json['is_walkover'] == true,
    );
  }
}

/// A player awarded Player of the Match by the assigned referee.
class RefereePlayerOfMatch {
  const RefereePlayerOfMatch({
    this.userId,
    this.teamId,
    this.name,
    this.awardedAt,
    this.awardedByRefereeId,
    this.raw = const {},
  });

  final int? userId;
  final int? teamId;
  final String? name;
  final String? awardedAt;
  final int? awardedByRefereeId;
  final Map<String, dynamic> raw;

  bool get isEmpty => userId == null && (name == null || name!.isEmpty);

  factory RefereePlayerOfMatch.fromJson(Map<String, dynamic> json) {
    final user = _mapValue(json['user'] ?? json['player']);
    final team = _mapValue(json['team']);
    return RefereePlayerOfMatch(
      userId: _nullableInt(json['user_id'] ?? user['id']),
      teamId: _nullableInt(json['team_id'] ?? team['id']),
      name: _firstText([
        json['name'],
        json['player_name'],
        user['name'],
        user['full_name'],
      ]),
      awardedAt: _stringValue(json['awarded_at']),
      awardedByRefereeId: _nullableInt(json['awarded_by_referee_id']),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

class RefereeScorecardTeam {
  const RefereeScorecardTeam({required this.id, required this.name});

  final int id;
  final String name;

  factory RefereeScorecardTeam.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardTeam(
        id: _intValue(json['id']),
        name: _stringValue(json['name']) ?? 'Team',
      );
}

class RefereeScorecardMatch {
  const RefereeScorecardMatch({
    required this.id,
    this.tournamentId,
    this.status,
    this.winnerTeamId,
    this.teams = const [],
  });

  final int id;
  final int? tournamentId;
  final int? status;
  final int? winnerTeamId;
  final List<RefereeScorecardTeam> teams;

  factory RefereeScorecardMatch.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardMatch(
        id: _intValue(json['id']),
        tournamentId: _nullableInt(json['tournament_id']),
        status: _nullableInt(json['status']),
        winnerTeamId: _nullableInt(json['winner_team_id']),
        teams: _listValue(json['teams'])
            .whereType<Map>()
            .map((item) => RefereeScorecardTeam.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
      );
}

class RefereeScorecardAvailability {
  const RefereeScorecardAvailability({
    this.eventCount = 0,
    this.activeEventCount = 0,
    this.reversedEventCount = 0,
    this.status = 'UNAVAILABLE',
    this.reason,
    this.message,
  });

  final int eventCount;
  final int activeEventCount;
  final int reversedEventCount;
  final String status;
  final String? reason;
  final String? message;

  bool get isComplete => status == 'COMPLETE';

  factory RefereeScorecardAvailability.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardAvailability(
        eventCount: _intValue(json['event_count']),
        activeEventCount: _intValue(json['active_event_count']),
        reversedEventCount: _intValue(json['reversed_event_count']),
        status: _stringValue(json['status']) ?? 'UNAVAILABLE',
        reason: _stringValue(json['reason']),
        message: _stringValue(json['message']),
      );
}

class RefereeScorecardTotals {
  const RefereeScorecardTotals({
    this.runs = 0,
    this.wickets = 0,
    this.legalBalls = 0,
    this.overs,
    this.extras = const {},
  });

  final int runs;
  final int wickets;
  final int legalBalls;
  final String? overs;
  final Map<String, dynamic> extras;

  String get scoreText => '$runs/$wickets';

  factory RefereeScorecardTotals.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardTotals(
        runs: _intValue(json['runs'] ?? json['score']),
        wickets: _intValue(json['wickets']),
        legalBalls: _intValue(json['legal_balls']),
        overs: _stringValue(json['overs']),
        extras: _mapValue(json['extras']),
      );
}

class RefereeScorecardBatting {
  const RefereeScorecardBatting({
    required this.playerId,
    required this.name,
    this.runs = 0,
    this.ballsFaced = 0,
    this.fours = 0,
    this.sixes = 0,
    this.strikeRate,
    this.status,
    this.dismissal,
  });

  final int playerId;
  final String name;
  final int runs;
  final int ballsFaced;
  final int fours;
  final int sixes;
  final String? strikeRate;
  final String? status;
  final String? dismissal;

  factory RefereeScorecardBatting.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardBatting(
        playerId: _intValue(json['player_id'] ?? json['user_id']),
        name: _stringValue(json['name']) ?? 'Player',
        runs: _intValue(json['runs']),
        ballsFaced: _intValue(json['balls_faced']),
        fours: _intValue(json['fours']),
        sixes: _intValue(json['sixes']),
        strikeRate: _stringValue(json['strike_rate']),
        status: _stringValue(json['status']),
        dismissal: _dismissalText(json['dismissal']),
      );
}

/// The scorecard API returns dismissal as an object, e.g.
/// `{wicket_type:'CAUGHT', bowler_name:'X', fielder_name:'Y'}`.
/// Older payloads used a plain string; both are supported.
String? _dismissalText(Object? value) {
  if (value == null) return null;
  if (value is String) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    final type =
        (map['wicket_type'] ?? map['type'] ?? '').toString().toUpperCase();
    final bowler = (map['bowler_name'] ?? '').toString().trim();
    final fielder = (map['fielder_name'] ?? '').toString().trim();
    switch (type) {
      case 'CAUGHT':
        if (fielder.isNotEmpty && bowler.isNotEmpty) {
          return 'c $fielder b $bowler';
        }
        if (bowler.isNotEmpty) return 'c & b $bowler';
        return 'caught';
      case 'CAUGHT_AND_BOWLED':
        return bowler.isNotEmpty ? 'c & b $bowler' : 'caught and bowled';
      case 'BOWLED':
        return bowler.isNotEmpty ? 'b $bowler' : 'bowled';
      case 'LBW':
        return bowler.isNotEmpty ? 'lbw b $bowler' : 'lbw';
      case 'RUN_OUT':
        return fielder.isNotEmpty ? 'run out ($fielder)' : 'run out';
      case 'STUMPED':
        if (fielder.isNotEmpty && bowler.isNotEmpty) {
          return 'st $fielder b $bowler';
        }
        return fielder.isNotEmpty ? 'st $fielder' : 'stumped';
      case 'HIT_WICKET':
        return bowler.isNotEmpty ? 'hit wicket b $bowler' : 'hit wicket';
      case 'RETIRED_HURT':
        return 'retired hurt';
      case 'RETIRED_OUT':
        return 'retired out';
      case 'OBSTRUCTING_THE_FIELD':
        return 'obstructing the field';
      case 'TIMED_OUT':
        return 'timed out';
      case 'MANKAD':
        return 'run out (mankad)';
    }
    final fallback = type.toLowerCase().replaceAll('_', ' ');
    return fallback.isEmpty ? null : fallback;
  }
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

class RefereeScorecardBowling {
  const RefereeScorecardBowling({
    required this.playerId,
    required this.name,
    this.legalBalls = 0,
    this.overs,
    this.runsConceded = 0,
    this.wickets = 0,
    this.maidens = 0,
    this.dotBalls = 0,
    this.wides = 0,
    this.noBalls = 0,
    this.economyRate,
  });

  final int playerId;
  final String name;
  final int legalBalls;
  final String? overs;
  final int runsConceded;
  final int wickets;
  final int maidens;
  final int dotBalls;
  final int wides;
  final int noBalls;
  final String? economyRate;

  factory RefereeScorecardBowling.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardBowling(
        playerId: _intValue(json['player_id'] ?? json['user_id']),
        name: _stringValue(json['name']) ?? 'Player',
        legalBalls: _intValue(json['legal_balls']),
        overs: _stringValue(json['overs']),
        runsConceded: _intValue(json['runs_conceded']),
        wickets: _intValue(json['wickets']),
        maidens: _intValue(json['maidens']),
        dotBalls: _intValue(json['dot_balls']),
        wides: _intValue(json['wides']),
        noBalls: _intValue(json['no_balls']),
        economyRate: _stringValue(json['economy_rate']),
      );
}

class RefereeScorecardFallOfWicket {
  const RefereeScorecardFallOfWicket({
    required this.wicketNumber,
    this.score,
    this.playerId,
    this.playerName,
    this.overNumber,
    this.ballNumber,
    this.eventSequence,
  });

  final int wicketNumber;
  final String? score;
  final int? playerId;
  final String? playerName;
  final String? overNumber;
  final String? ballNumber;
  final int? eventSequence;

  factory RefereeScorecardFallOfWicket.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardFallOfWicket(
        wicketNumber: _intValue(json['wicket_number']),
        score: _stringValue(json['score']),
        playerId: _nullableInt(json['player_id']),
        playerName: _stringValue(json['player_name']),
        overNumber: _stringValue(json['over_number']),
        ballNumber: _stringValue(json['ball_number']),
        eventSequence: _nullableInt(json['event_sequence']),
      );
}

class RefereeScorecardInnings {
  const RefereeScorecardInnings({
    required this.inningsNumber,
    this.inningsType,
    this.superOverRound,
    this.battingTeamId,
    this.battingTeamName,
    this.bowlingTeamId,
    this.bowlingTeamName,
    this.totals = const RefereeScorecardTotals(),
    this.batting = const [],
    this.bowling = const [],
    this.fallOfWickets = const [],
  });

  final int inningsNumber;
  final String? inningsType;
  final int? superOverRound;
  final int? battingTeamId;
  final String? battingTeamName;
  final int? bowlingTeamId;
  final String? bowlingTeamName;
  final RefereeScorecardTotals totals;
  final List<RefereeScorecardBatting> batting;
  final List<RefereeScorecardBowling> bowling;
  final List<RefereeScorecardFallOfWicket> fallOfWickets;

  factory RefereeScorecardInnings.fromJson(Map<String, dynamic> json) =>
      RefereeScorecardInnings(
        inningsNumber: _intValue(
          json['innings_number'] ?? json['inning'] ?? json['number'],
        ),
        inningsType: _stringValue(json['innings_type']),
        superOverRound: _nullableInt(json['super_over_round']),
        battingTeamId: _nullableInt(json['batting_team_id']),
        battingTeamName: _stringValue(json['batting_team_name']),
        bowlingTeamId: _nullableInt(json['bowling_team_id']),
        bowlingTeamName: _stringValue(json['bowling_team_name']),
        totals: RefereeScorecardTotals.fromJson(
          _mapValue(json['totals'] ?? json['score']),
        ),
        batting: _listValue(json['batting'])
            .whereType<Map>()
            .map((item) => RefereeScorecardBatting.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        bowling: _listValue(json['bowling'])
            .whereType<Map>()
            .map((item) => RefereeScorecardBowling.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        fallOfWickets: _listValue(json['fall_of_wickets'])
            .whereType<Map>()
            .map((item) => RefereeScorecardFallOfWicket.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
      );
}

/// `GET /v1/referee/matches/{id}/scorecard` payload.
class RefereeScorecardResponse {
  const RefereeScorecardResponse({
    required this.match,
    this.dataAvailability = const RefereeScorecardAvailability(),
    this.teamTotals = const {},
    this.matchCode,
    this.winnerTeamName,
    this.playerOfMatch,
    this.result = const {},
    this.superOverTotals,
    this.innings = const [],
    this.superOvers = const [],
    this.raw = const {},
  });

  final RefereeScorecardMatch match;
  final RefereeScorecardAvailability dataAvailability;
  final Map<String, RefereeScorecardTotals> teamTotals;
  final String? matchCode;
  final String? winnerTeamName;
  final String? playerOfMatch;
  final Map<String, dynamic> result;
  final Map<String, dynamic>? superOverTotals;
  final List<RefereeScorecardInnings> innings;
  final List<RefereeScorecardInnings> superOvers;
  final Map<String, dynamic> raw;

  factory RefereeScorecardResponse.fromJson(Map<String, dynamic> json) {
    final totals = <String, RefereeScorecardTotals>{};
    final rawTotals = json['team_totals'];
    if (rawTotals is Map) {
      rawTotals.forEach((key, value) {
        totals['$key'] = RefereeScorecardTotals.fromJson(_mapValue(value));
      });
    }
    final result = _mapValue(json['result']);
    final playerOfMatch = json['player_of_match'];
    return RefereeScorecardResponse(
      match: RefereeScorecardMatch.fromJson(_mapValue(json['match'])),
      dataAvailability: RefereeScorecardAvailability.fromJson(
        _mapValue(json['data_availability']),
      ),
      teamTotals: totals,
      matchCode: _stringValue(json['match_code']),
      winnerTeamName: _stringValue(
        json['winner_team_name'] ?? result['winner_team_name'],
      ),
      playerOfMatch: playerOfMatch is Map
          ? _firstText([playerOfMatch['name'], playerOfMatch['display_name']])
          : _firstText([playerOfMatch]),
      result: result,
      superOverTotals: json['super_over_totals'] == null
          ? null
          : _mapValue(json['super_over_totals']),
      innings: _listValue(json['innings'])
          .whereType<Map>()
          .map((item) => RefereeScorecardInnings.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      superOvers: _listValue(json['super_overs'])
          .whereType<Map>()
          .map((item) => RefereeScorecardInnings.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

/// One item from `GET /v1/referee/matches/{id}/score/events`.
class RefereeScoreEventLedgerItem {
  const RefereeScoreEventLedgerItem({
    required this.id,
    this.eventUuid,
    this.eventSequence,
    this.eventType,
    this.eventCategory,
    this.tournamentId,
    this.sportId,
    this.matchId,
    this.teamId,
    this.opponentTeamId,
    this.playerId,
    this.relatedPlayerId,
    this.creditedWicketPlayerId,
    this.dismissedPlayerId,
    this.scoreValue = 0,
    this.playerScoreValue = 0,
    this.extrasValue = 0,
    this.bowlerRunsConceded = 0,
    this.wicketValue = 0,
    this.inningsNumber,
    this.inningsType,
    this.superOverRound,
    this.overNumber,
    this.ballNumber,
    this.isLegalDelivery = false,
    this.countsBallFaced = false,
    this.eventData = const {},
    this.isReversed = false,
    this.reversedAt,
    this.reversalReason,
    this.createdAt,
  });

  final int id;
  final String? eventUuid;
  final int? eventSequence;
  final String? eventType;
  final String? eventCategory;
  final int? tournamentId;
  final int? sportId;
  final int? matchId;
  final int? teamId;
  final int? opponentTeamId;
  final int? playerId;
  final int? relatedPlayerId;
  final int? creditedWicketPlayerId;
  final int? dismissedPlayerId;
  final int scoreValue;
  final int playerScoreValue;
  final int extrasValue;
  final int bowlerRunsConceded;
  final int wicketValue;
  final int? inningsNumber;
  final String? inningsType;
  final int? superOverRound;
  final int? overNumber;
  final int? ballNumber;
  final bool isLegalDelivery;
  final bool countsBallFaced;
  final Map<String, dynamic> eventData;
  final bool isReversed;
  final String? reversedAt;
  final String? reversalReason;
  final String? createdAt;

  bool get isWicket => eventType == 'WICKET';
  bool get isDelivery => eventCategory == 'DELIVERY';
  String? get runsSource => _stringValue(eventData['runs_source']);
  int? get fielderUserId => _nullableInt(eventData['fielder_user_id']);
  int? get eventDismissedUserId => _nullableInt(eventData['dismissed_user_id']);
  int? get eventStrikerUserId => _nullableInt(eventData['striker_user_id']);
  int? get eventBowlerUserId => _nullableInt(eventData['bowler_user_id']);

  factory RefereeScoreEventLedgerItem.fromJson(Map<String, dynamic> json) =>
      RefereeScoreEventLedgerItem(
        id: _intValue(json['id']),
        eventUuid: _stringValue(json['event_uuid']),
        eventSequence: _nullableInt(json['event_sequence']),
        eventType: _stringValue(json['event_type']),
        eventCategory: _stringValue(json['event_category']),
        tournamentId: _nullableInt(json['tournament_id']),
        sportId: _nullableInt(json['sport_id']),
        matchId: _nullableInt(
          json['tournament_match_id'] ?? json['match_id'],
        ),
        teamId: _nullableInt(json['team_id']),
        opponentTeamId: _nullableInt(json['opponent_team_id']),
        playerId: _nullableInt(json['player_id']),
        relatedPlayerId: _nullableInt(json['related_player_id']),
        creditedWicketPlayerId: _nullableInt(json['credited_wicket_player_id']),
        dismissedPlayerId: _nullableInt(json['dismissed_player_id']),
        scoreValue: _intValue(json['score_value']),
        playerScoreValue: _intValue(json['player_score_value']),
        extrasValue: _intValue(json['extras_value']),
        bowlerRunsConceded: _intValue(json['bowler_runs_conceded']),
        wicketValue: _intValue(json['wicket_value']),
        inningsNumber: _nullableInt(json['innings_number']),
        inningsType: _stringValue(json['innings_type']),
        superOverRound: _nullableInt(json['super_over_round']),
        overNumber: _nullableInt(json['over_number']),
        ballNumber: _nullableInt(json['ball_number']),
        isLegalDelivery: json['is_legal_delivery'] == true,
        countsBallFaced: json['counts_ball_faced'] == true,
        eventData: _mapValue(json['event_data']),
        isReversed: json['is_reversed'] == true,
        reversedAt: _stringValue(json['reversed_at']),
        reversalReason: _stringValue(json['reversal_reason']),
        createdAt: _stringValue(json['created_at']),
      );
}

class RefereeScoreEventsPage {
  const RefereeScoreEventsPage({
    this.currentPage = 1,
    this.perPage = 20,
    this.lastPage = 1,
    this.total = 0,
    this.items = const [],
  });

  final int currentPage;
  final int perPage;
  final int lastPage;
  final int total;
  final List<RefereeScoreEventLedgerItem> items;

  factory RefereeScoreEventsPage.fromJson(Map<String, dynamic> json) =>
      RefereeScoreEventsPage(
        currentPage: _intValue(json['current_page']),
        perPage: _intValue(json['per_page']),
        lastPage: _intValue(json['last_page']),
        total: _intValue(json['total']),
        items: _listValue(json['items'])
            .whereType<Map>()
            .map((item) => RefereeScoreEventLedgerItem.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
      );
}

/// `GET /v1/referee/wallet` — spendable/reserved/pending totals.
class RefereeWalletSummary {
  const RefereeWalletSummary({
    this.balance,
    this.reservedBalance,
    this.totalEarned,
    this.pendingEarnings,
    this.simulatedUnfundedEarnings,
    this.currency,
    this.walletExists = false,
    this.earningsAvailable = false,
    this.earningsNote,
  });

  final double? balance;
  final double? reservedBalance;
  final double? totalEarned;
  final double? pendingEarnings;
  final double? simulatedUnfundedEarnings;
  final String? currency;
  final bool walletExists;
  final bool earningsAvailable;
  final String? earningsNote;

  factory RefereeWalletSummary.fromJson(Map<String, dynamic> json) =>
      RefereeWalletSummary(
        balance: _nullableDouble(json['balance']),
        reservedBalance: _nullableDouble(json['reserved_balance']),
        totalEarned: _nullableDouble(json['total_earned']),
        pendingEarnings: _nullableDouble(json['pending_earnings']),
        simulatedUnfundedEarnings:
            _nullableDouble(json['simulated_unfunded_earnings']),
        currency: _stringValue(json['currency']),
        walletExists: _boolValue(json['wallet_exists']),
        earningsAvailable: _boolValue(json['earnings_available']),
        earningsNote: _stringValue(json['earnings_note']),
      );
}

/// `GET /v1/referee/statistics` and the dashboard `stats` block.
class RefereeStatistics {
  const RefereeStatistics({
    this.liveMatches = 0,
    this.upcomingMatches = 0,
    this.completedMatches = 0,
    this.pendingRequests = 0,
    this.pendingTournamentRequests = 0,
    this.pendingBookingRequests = 0,
    this.bookingsConfirmed = 0,
    this.bookingsOngoing = 0,
    this.bookingsCompleted = 0,
    this.totalMatches = 0,
    this.disputesCount,
    this.rating,
  });

  final int liveMatches;
  final int upcomingMatches;
  final int completedMatches;
  final int pendingRequests;
  final int pendingTournamentRequests;
  final int pendingBookingRequests;
  final int bookingsConfirmed;
  final int bookingsOngoing;
  final int bookingsCompleted;
  final int totalMatches;
  final int? disputesCount;
  final double? rating;

  factory RefereeStatistics.fromJson(Map<String, dynamic> json) {
    final bookings = _mapValue(json['bookings']);
    return RefereeStatistics(
      liveMatches: _intValue(json['live_matches']),
      upcomingMatches: _intValue(json['upcoming_matches']),
      completedMatches: _intValue(json['completed_matches']),
      pendingRequests: _intValue(json['pending_requests']),
      pendingTournamentRequests: _intValue(json['pending_tournament_requests']),
      pendingBookingRequests: _intValue(json['pending_booking_requests']),
      bookingsConfirmed: _intValue(
        json['bookings_confirmed'] ?? bookings['confirmed'],
      ),
      bookingsOngoing: _intValue(
        json['bookings_ongoing'] ?? bookings['ongoing'],
      ),
      bookingsCompleted: _intValue(
        json['bookings_completed'] ?? bookings['completed'],
      ),
      totalMatches: _intValue(json['total_matches']),
      disputesCount: _nullableInt(json['disputes_count']),
      rating: _nullableDouble(json['rating']),
    );
  }
}

class RefereeDashboardProfile {
  const RefereeDashboardProfile({
    this.id,
    this.name = 'Referee',
    this.photoUrl,
    this.rating,
  });

  final int? id;
  final String name;
  final String? photoUrl;
  final double? rating;

  String? get photo => photoUrl;

  factory RefereeDashboardProfile.fromJson(Map<String, dynamic> json) =>
      RefereeDashboardProfile(
        id: _nullableInt(json['id']),
        name: _stringValue(json['name']) ?? 'Referee',
        photoUrl: _stringValue(
          json['profile_photo_url'] ?? json['photo_url'] ?? json['avatar'],
        ),
        rating: _nullableDouble(json['rating']),
      );
}

/// A `{items, total}` match-card preview used by the dashboard.
class RefereeMatchPreview {
  const RefereeMatchPreview({this.items = const [], this.total = 0});

  final List<RefereeMatchResponse> items;
  final int total;

  bool get isEmpty => items.isEmpty;

  factory RefereeMatchPreview.fromJson(Map<String, dynamic> json) {
    final items = _listValue(json['items'])
        .whereType<Map>()
        .map((item) => RefereeMatchResponse.fromJson(
              Map<String, dynamic>.from(item),
            ))
        .toList();
    final rawTotal = json['total'];
    return RefereeMatchPreview(
      items: items,
      total: rawTotal == null ? items.length : _intValue(rawTotal),
    );
  }
}

/// `GET /v1/referee/dashboard`.
class RefereeDashboardResponse {
  const RefereeDashboardResponse({
    this.profile = const RefereeDashboardProfile(),
    this.availability =
        const RefereeAvailabilityStatusResponse(isAvailable: false),
    this.statistics = const RefereeStatistics(),
    this.wallet = const RefereeWalletSummary(),
    this.todayMatches = const RefereeMatchPreview(),
    this.todayBookings = const RefereeMatchPreview(),
    this.recentRequests = const [],
    this.recentBookingRequests = const [],
    this.raw = const {},
  });

  final RefereeDashboardProfile profile;
  final RefereeAvailabilityStatusResponse availability;
  final RefereeStatistics statistics;
  final RefereeWalletSummary wallet;
  final RefereeMatchPreview todayMatches;
  final RefereeMatchPreview todayBookings;
  final List<RefereeMatchResponse> recentRequests;
  final List<RefereeMatchResponse> recentBookingRequests;
  final Map<String, dynamic> raw;

  factory RefereeDashboardResponse.fromJson(Map<String, dynamic> json) {
    var todayMatches = RefereeMatchPreview.fromJson(
      _mapValue(json['today_matches']),
    );
    final todayMatch = json['today_match'];
    if (todayMatches.items.isEmpty && todayMatch is Map) {
      final item = RefereeMatchResponse.fromJson(
        Map<String, dynamic>.from(todayMatch),
      );
      todayMatches = RefereeMatchPreview(items: [item], total: 1);
    }
    return RefereeDashboardResponse(
      profile: RefereeDashboardProfile.fromJson(_mapValue(json['profile'])),
      availability: RefereeAvailabilityStatusResponse.fromJson(
        _mapValue(json['availability']),
      ),
      statistics: RefereeStatistics.fromJson(
        _mapValue(json['stats'] ?? json['statistics']),
      ),
      wallet: RefereeWalletSummary.fromJson(_mapValue(json['wallet'])),
      todayMatches: todayMatches,
      todayBookings: RefereeMatchPreview.fromJson(
        _mapValue(json['today_bookings']),
      ),
      recentRequests: _listValue(json['recent_requests'])
          .whereType<Map>()
          .map((item) => RefereeMatchResponse.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      recentBookingRequests: _listValue(json['recent_booking_requests'])
          .whereType<Map>()
          .map((item) => RefereeMatchResponse.fromBookingRequestJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

/// One accepted tournament participation row.
class RefereeTournamentHistoryItem {
  const RefereeTournamentHistoryItem({
    this.id = 0,
    this.name = '',
    this.code,
    this.status,
    this.currency,
    this.raw = const {},
  });

  final int id;
  final String name;
  final String? code;
  final int? status;
  final String? currency;
  final Map<String, dynamic> raw;

  factory RefereeTournamentHistoryItem.fromJson(Map<String, dynamic> json) =>
      RefereeTournamentHistoryItem(
        id: _intValue(json['id']),
        name: _stringValue(json['name']) ?? '',
        code: _stringValue(json['code']),
        status: _nullableInt(json['status']),
        currency: _stringValue(json['currency']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// `GET /v1/referee/tournaments`.
class RefereeTournamentHistoryPage {
  const RefereeTournamentHistoryPage({
    this.items = const [],
    this.page = 1,
    this.lastPage = 1,
    this.total = 0,
  });

  final List<RefereeTournamentHistoryItem> items;
  final int page;
  final int lastPage;
  final int total;

  bool get isEmpty => items.isEmpty;

  factory RefereeTournamentHistoryPage.fromJson(Map<String, dynamic> json) =>
      RefereeTournamentHistoryPage(
        items: _listValue(json['items'] ?? json['data'])
            .whereType<Map>()
            .map((item) => RefereeTournamentHistoryItem.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        page: _nullableInt(json['current_page'] ?? json['page']) ?? 1,
        lastPage: _nullableInt(json['last_page']) ?? 1,
        total: _intValue(json['total']),
      );
}

/// One wallet ledger row. The backend currently returns an empty list, so every
/// field is parsed defensively and remains nullable until the schema ships.
class RefereeWalletTransaction {
  const RefereeWalletTransaction({
    this.id,
    this.reference,
    this.amount,
    this.status,
    this.statusLabel,
    this.type,
    this.category,
    this.description,
    this.title,
    this.tournamentName,
    this.matchId,
    this.createdAt,
    this.direction,
    this.currency,
    this.paymentMethod,
    this.raw = const {},
  });

  final int? id;
  final String? reference;
  final double? amount;
  final String? status;
  final String? statusLabel;
  final String? type;
  final String? category;
  final String? description;
  final String? title;
  final String? tournamentName;
  final int? matchId;
  final String? createdAt;
  final String? direction;
  final String? currency;
  final String? paymentMethod;
  final Map<String, dynamic> raw;

  bool get isCredit => direction?.toUpperCase() == 'CREDIT';
  bool get isDebit => direction?.toUpperCase() == 'DEBIT';

  factory RefereeWalletTransaction.fromJson(Map<String, dynamic> json) {
    final tournament = json['tournament'];
    final match = _mapValue(json['match']);
    final direction = _firstText([
      json['direction'],
      json['credit'] != null ? 'CREDIT' : null,
      json['debit'] != null ? 'DEBIT' : null,
    ]);
    return RefereeWalletTransaction(
      id: _nullableInt(json['id'] ?? json['transaction_id']),
      reference: _stringValue(
        json['reference'] ??
            json['transaction_reference'] ??
            json['reference_id'] ??
            json['uuid'],
      ),
      amount: _nullableDouble(json['amount']),
      status: _stringValue(json['status']),
      statusLabel: _stringValue(json['status_label']),
      type: _stringValue(json['type']),
      category: _stringValue(json['category']),
      description: _stringValue(
        json['description'] ?? json['note'] ?? json['remarks'],
      ),
      title: _stringValue(json['title'] ?? json['label']),
      tournamentName: tournament is Map
          ? _stringValue(tournament['name'])
          : _stringValue(tournament ?? json['tournament_name']),
      matchId: _nullableInt(json['match_id'] ?? match['id']),
      createdAt: _stringValue(json['created_at'] ?? json['date']),
      direction: direction,
      currency: _stringValue(json['currency']),
      paymentMethod: _stringValue(
        json['payment_method'] ?? json['method'],
      ),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

/// `GET /v1/referee/wallet/transactions`.
class RefereeWalletTransactionsPage {
  const RefereeWalletTransactionsPage({
    this.items = const [],
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.perPage,
  });

  final List<RefereeWalletTransaction> items;
  final int total;
  final int currentPage;
  final int lastPage;
  final int? perPage;

  bool get isEmpty => items.isEmpty;
  int get page => currentPage;

  factory RefereeWalletTransactionsPage.fromJson(Map<String, dynamic> json) =>
      RefereeWalletTransactionsPage(
        items: _listValue(json['items'] ?? json['data'])
            .whereType<Map>()
            .map((item) => RefereeWalletTransaction.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        total: _intValue(json['total']),
        currentPage: _nullableInt(json['current_page'] ?? json['page']) ?? 1,
        lastPage: _nullableInt(json['last_page']) ?? 1,
        perPage: _nullableInt(json['per_page']),
      );
}

/// One referee-fee estimate row.
class RefereeEarningItem {
  const RefereeEarningItem({
    this.matchId,
    this.expectedFee,
    this.status,
    this.paidAt,
    this.tournamentName,
    this.matchLabel,
    this.currency,
    this.type,
    this.raw = const {},
  });

  final int? matchId;
  final double? expectedFee;
  final String? status;
  final String? paidAt;
  final String? tournamentName;
  final String? matchLabel;
  final String? currency;
  final String? type;
  final Map<String, dynamic> raw;

  factory RefereeEarningItem.fromJson(Map<String, dynamic> json) {
    final tournament = json['tournament'];
    final match = json['match'];
    final matchMap =
        match is Map ? _mapValue(match) : const <String, dynamic>{};
    return RefereeEarningItem(
      matchId: _nullableInt(json['match_id'] ?? matchMap['id']),
      expectedFee: _nullableDouble(
        json['expected_fee'] ?? json['amount'] ?? json['fee'],
      ),
      status: _firstText([json['status'], json['state']]),
      paidAt: _stringValue(json['paid_at']),
      tournamentName: tournament is Map
          ? _stringValue(tournament['name'])
          : _stringValue(tournament ?? json['tournament_name']),
      matchLabel: _firstText([
        json['match_label'],
        json['match_number'],
        json['match_code'],
        matchMap['name'],
        match is String ? match : null,
        json['label'],
      ]),
      currency: _stringValue(json['currency']),
      type: _stringValue(json['type']),
      raw: Map<String, dynamic>.from(json),
    );
  }
}

/// Shared (sport/platform) rate applied when the referee has no personal
/// rate for a sport + booking type yet.
class RefereeSharedBookingRate {
  const RefereeSharedBookingRate({
    this.source,
    this.unitAmount,
    this.platformFeeBps,
    this.dailyMinutes,
  });

  final String? source;
  final double? unitAmount;
  final int? platformFeeBps;
  final int? dailyMinutes;

  factory RefereeSharedBookingRate.fromJson(Map<String, dynamic> json) =>
      RefereeSharedBookingRate(
        source: _stringValue(json['source']),
        unitAmount: _nullableDouble(json['unit_amount']),
        platformFeeBps: _nullableInt(json['platform_fee_bps']),
        dailyMinutes: _nullableInt(json['daily_minutes']),
      );
}

/// One row of `GET /v1/referee/bookings/rates`: a sport × booking-type
/// (HOURLY/DAILY) rate. [id] is null until the referee creates a personal
/// rate; [unitAmount] is null then and the shared rate applies.
class RefereeBookingRateItem {
  const RefereeBookingRateItem({
    this.id,
    this.sportId,
    this.sportName,
    this.bookingType,
    this.unitAmount,
    this.currency,
    this.status,
    this.sharedRate,
    this.canCreate = false,
    this.canUpdate = false,
  });

  final int? id;
  final int? sportId;
  final String? sportName;
  final String? bookingType;
  final double? unitAmount;
  final String? currency;

  /// 1 = active, 2 = inactive (personal rates only; null for shared-only).
  final int? status;
  final RefereeSharedBookingRate? sharedRate;
  final bool canCreate;
  final bool canUpdate;

  bool get hasPersonalRate => id != null;
  bool get isActive => status == null || status == 1;
  double? get effectiveUnitAmount => unitAmount ?? sharedRate?.unitAmount;

  RefereeBookingRateItem copyWith({
    double? unitAmount,
    int? status,
    bool? canCreate,
    bool? canUpdate,
  }) {
    return RefereeBookingRateItem(
      id: id,
      sportId: sportId,
      sportName: sportName,
      bookingType: bookingType,
      unitAmount: unitAmount ?? this.unitAmount,
      currency: currency,
      status: status ?? this.status,
      sharedRate: sharedRate,
      canCreate: canCreate ?? this.canCreate,
      canUpdate: canUpdate ?? this.canUpdate,
    );
  }

  factory RefereeBookingRateItem.fromJson(Map<String, dynamic> json) =>
      RefereeBookingRateItem(
        id: _nullableInt(json['id']),
        sportId: _nullableInt(json['sport_id']),
        sportName: _stringValue(json['sport_name']),
        bookingType: _stringValue(json['booking_type']),
        unitAmount: _nullableDouble(json['unit_amount']),
        currency: _stringValue(json['currency']),
        status: _nullableInt(json['status']),
        sharedRate: json['shared_rate'] is Map
            ? RefereeSharedBookingRate.fromJson(
                Map<String, dynamic>.from(json['shared_rate'] as Map),
              )
            : null,
        canCreate: _boolValue(json['can_create']),
        canUpdate: _boolValue(json['can_update']),
      );
}

/// `GET /v1/referee/bookings/rates` response page.
class RefereeBookingRatesPage {
  const RefereeBookingRatesPage({
    this.canManage = false,
    this.personalRatesApplyTo,
    this.quickBookingUsesSportRate,
    this.items = const [],
  });

  final bool canManage;
  final String? personalRatesApplyTo;
  final bool? quickBookingUsesSportRate;
  final List<RefereeBookingRateItem> items;

  factory RefereeBookingRatesPage.fromJson(Map<String, dynamic> json) =>
      RefereeBookingRatesPage(
        canManage: _boolValue(json['can_manage']),
        personalRatesApplyTo: _stringValue(json['personal_rates_apply_to']),
        quickBookingUsesSportRate:
            _nullableBool(json['quick_booking_uses_sport_rate']),
        items: _listValue(json['items'] ?? json['data'])
            .whereType<Map>()
            .map((item) => RefereeBookingRateItem.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
      );
}

/// One master switch of `GET /v1/referee/notification-preferences`
/// (ids: match, tournament, team, payments, others). The API has no
/// per-sub-preference granularity (unknown ids are rejected with 422).
class RefereeNotificationCategory {
  const RefereeNotificationCategory({
    this.id,
    this.title,
    this.description,
    this.isEnabled = false,
  });

  final String? id;
  final String? title;
  final String? description;
  final bool isEnabled;

  RefereeNotificationCategory copyWith({bool? isEnabled}) =>
      RefereeNotificationCategory(
        id: id,
        title: title,
        description: description,
        isEnabled: isEnabled ?? this.isEnabled,
      );

  factory RefereeNotificationCategory.fromJson(Map<String, dynamic> json) =>
      RefereeNotificationCategory(
        id: _stringValue(json['id']),
        title: _stringValue(json['title']),
        description: _stringValue(json['description']),
        isEnabled: _boolValue(json['is_enabled']),
      );
}

/// `GET /v1/referee/notification-preferences` response page.
class RefereeNotificationPreferencesPage {
  const RefereeNotificationPreferencesPage({this.categories = const []});

  final List<RefereeNotificationCategory> categories;

  factory RefereeNotificationPreferencesPage.fromJson(
    Map<String, dynamic> json,
  ) =>
      RefereeNotificationPreferencesPage(
        categories: _listValue(json['categories'])
            .whereType<Map>()
            .map((item) => RefereeNotificationCategory.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
      );
}

/// `GET /v1/referee/earnings`.
class RefereeEarningsPage {
  const RefereeEarningsPage({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.totalEarned,
    this.pendingEarnings,
    this.simulatedUnfundedEarnings,
    this.earningsAvailable = false,
    this.currency,
    this.note,
  });

  final List<RefereeEarningItem> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final double? totalEarned;
  final double? pendingEarnings;
  final double? simulatedUnfundedEarnings;
  final bool earningsAvailable;
  final String? currency;
  final String? note;

  bool get isEmpty => items.isEmpty;
  int get page => currentPage;

  factory RefereeEarningsPage.fromJson(Map<String, dynamic> json) =>
      RefereeEarningsPage(
        items: _listValue(json['items'] ?? json['data'])
            .whereType<Map>()
            .map((item) => RefereeEarningItem.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        currentPage: _nullableInt(json['current_page'] ?? json['page']) ?? 1,
        lastPage: _nullableInt(json['last_page']) ?? 1,
        total: _intValue(json['total']),
        totalEarned: _nullableDouble(json['total_earned']),
        pendingEarnings: _nullableDouble(json['pending_earnings']),
        simulatedUnfundedEarnings:
            _nullableDouble(json['simulated_unfunded_earnings']),
        earningsAvailable: _boolValue(json['earnings_available']),
        currency: _stringValue(json['currency']),
        note: _stringValue(json['note']),
      );
}

/// A saved bank account or UPI handle returned by the bank APIs.
class RefereeBankDetails {
  const RefereeBankDetails({
    this.id,
    this.type,
    this.accountHolderName,
    this.accountNumber,
    this.maskedAccountNumber,
    this.ifscCode,
    this.bankName,
    this.branchName,
    this.upiId,
    this.summary,
    this.status,
    this.statusLabel,
    this.isActive = true,
    this.verificationStatus,
    this.verificationStatusLabel,
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
    this.raw = const {},
  });

  final int? id;
  final String? type;
  final String? accountHolderName;
  final String? accountNumber;
  final String? maskedAccountNumber;
  final String? ifscCode;
  final String? bankName;
  final String? branchName;
  final String? upiId;
  final String? summary;
  final int? status;
  final String? statusLabel;
  final bool isActive;
  final int? verificationStatus;
  final String? verificationStatusLabel;
  final bool isDefault;
  final String? createdAt;
  final String? updatedAt;
  final Map<String, dynamic> raw;

  bool get isUpi => (type ?? '').toUpperCase() == 'UPI';
  bool get isBank => (type ?? '').toUpperCase() == 'BANK';

  String get displayName {
    return _firstText([bankName, upiId, summary]) ?? 'Bank details';
  }

  /// Last four digits derived from the masked account string when present.
  String? get lastFour {
    final source = maskedAccountNumber ?? accountNumber;
    if (source == null) return null;
    final digits = source.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return digits.length <= 4 ? digits : digits.substring(digits.length - 4);
  }

  factory RefereeBankDetails.fromJson(Map<String, dynamic> json) =>
      RefereeBankDetails(
        id: _nullableInt(json['id']),
        type: _stringValue(json['type']),
        accountHolderName: _stringValue(
          json['account_holder_name'] ?? json['account_holder'],
        ),
        accountNumber: _stringValue(
          json['account_number'] ?? json['account_no'],
        ),
        maskedAccountNumber: _stringValue(
          json['masked_account_number'] ?? json['account_number_masked'],
        ),
        ifscCode: _stringValue(json['ifsc_code'] ?? json['ifsc']),
        bankName: _stringValue(json['bank_name']),
        branchName: _stringValue(json['branch_name']),
        upiId: _stringValue(json['upi_id'] ?? json['upi']),
        summary: _stringValue(json['summary']),
        status: _nullableInt(json['status']),
        statusLabel: _stringValue(json['status_label']),
        isActive: _boolValue(json['is_active'], fallback: true),
        verificationStatus: _nullableInt(json['verification_status']),
        verificationStatusLabel:
            _stringValue(json['verification_status_label']),
        isDefault: _boolValue(json['is_default']),
        createdAt: _stringValue(json['created_at']),
        updatedAt: _stringValue(json['updated_at']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// Request body for adding or updating a bank account / UPI handle.
class RefereeBankDetailsRequest {
  const RefereeBankDetailsRequest._(this._body);

  factory RefereeBankDetailsRequest.bankAccount({
    required String accountNumber,
    required String accountHolder,
    required String ifsc,
    String? bankName,
    String? branchName,
    bool isDefault = false,
  }) {
    return RefereeBankDetailsRequest._({
      'type': 'BANK',
      'details': {
        'account_number': accountNumber,
        'account_holder': accountHolder,
        'ifsc': ifsc,
      },
      if (bankName != null && bankName.trim().isNotEmpty)
        'bank_name': bankName.trim(),
      if (branchName != null && branchName.trim().isNotEmpty)
        'branch_name': branchName.trim(),
      'is_default': isDefault,
    });
  }

  factory RefereeBankDetailsRequest.upi({required String upi}) {
    return RefereeBankDetailsRequest._({
      'type': 'UPI',
      'details': {'upi': upi.trim()},
    });
  }

  final Map<String, dynamic> _body;

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(_body);
}

class RefereeCommentaryItem {
  const RefereeCommentaryItem({
    this.id,
    this.eventUuid,
    this.sequence,
    this.innings,
    this.inningsType,
    this.superOverRound,
    this.teamId,
    this.over,
    this.ball,
    this.ballLabel,
    this.legalDelivery = false,
    this.eventType,
    this.runs = 0,
    this.batterRuns = 0,
    this.extras = 0,
    this.wickets = 0,
    this.boundaryType,
    this.batterId,
    this.bowlerId,
    this.dismissedPlayerId,
    this.text,
    this.teamScoreAfter,
    this.teamWicketsAfter,
    this.recordedAt,
    this.raw = const {},
  });

  final int? id;
  final String? eventUuid;
  final int? sequence;
  final int? innings;
  final String? inningsType;
  final int? superOverRound;
  final int? teamId;
  final int? over;
  final int? ball;
  final String? ballLabel;
  final bool legalDelivery;
  final String? eventType;
  final int runs;
  final int batterRuns;
  final int extras;
  final int wickets;
  final String? boundaryType;
  final int? batterId;
  final int? bowlerId;
  final int? dismissedPlayerId;
  final String? text;
  final int? teamScoreAfter;
  final int? teamWicketsAfter;
  final String? recordedAt;
  final Map<String, dynamic> raw;

  factory RefereeCommentaryItem.fromJson(Map<String, dynamic> json) =>
      RefereeCommentaryItem(
        id: _nullableInt(json['id']),
        eventUuid: _stringValue(json['event_uuid']),
        sequence: _nullableInt(json['event_sequence'] ?? json['sequence']),
        innings: _nullableInt(json['innings_number'] ?? json['innings']),
        inningsType: _stringValue(json['innings_type']),
        superOverRound: _nullableInt(json['super_over_round']),
        teamId: _nullableInt(json['team_id']),
        over: _nullableInt(json['over_number'] ?? json['over']),
        ball: _nullableInt(json['ball_number'] ?? json['ball']),
        ballLabel: _stringValue(json['ball_label']),
        legalDelivery: _boolValue(json['legal_delivery']),
        eventType: _stringValue(json['event_type']),
        runs: _intValue(json['runs']),
        batterRuns: _intValue(json['batter_runs']),
        extras: _intValue(json['extras']),
        wickets: _intValue(json['wickets']),
        boundaryType: _stringValue(json['boundary_type']),
        batterId: _nullableInt(json['batter_id']),
        bowlerId: _nullableInt(json['bowler_id']),
        dismissedPlayerId: _nullableInt(json['dismissed_player_id']),
        text: _stringValue(json['text']),
        teamScoreAfter: _nullableInt(json['team_score_after']),
        teamWicketsAfter: _nullableInt(json['team_wickets_after']),
        recordedAt: _stringValue(json['recorded_at']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// `GET /v1/referee/matches/{id}/commentary`.
class RefereeCommentaryPage {
  const RefereeCommentaryPage({
    this.matchId,
    this.source,
    this.order,
    this.items = const [],
    this.page = 1,
    this.perPage = 0,
    this.lastPage = 1,
    this.total = 0,
  });

  final int? matchId;
  final String? source;
  final String? order;
  final List<RefereeCommentaryItem> items;
  final int page;
  final int perPage;
  final int lastPage;
  final int total;

  bool get isEmpty => items.isEmpty;

  factory RefereeCommentaryPage.fromJson(Map<String, dynamic> json) {
    final meta = _mapValue(json['meta']);
    return RefereeCommentaryPage(
      matchId: _nullableInt(json['match_id']),
      source: _stringValue(json['source']),
      order: _stringValue(json['order']),
      items: _listValue(json['items'] ?? json['data'])
          .whereType<Map>()
          .map((item) => RefereeCommentaryItem.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList(),
      page: _nullableInt(meta['current_page'] ?? json['current_page']) ?? 1,
      perPage: _nullableInt(meta['per_page'] ?? json['per_page']) ?? 0,
      lastPage: _nullableInt(meta['last_page'] ?? json['last_page']) ?? 1,
      total: _intValue(meta['total'] ?? json['total']),
    );
  }
}

class RefereeManhattanOver {
  const RefereeManhattanOver({
    this.over = 0,
    this.runs = 0,
    this.wickets = 0,
    this.legalBalls = 0,
    this.boundaries = 0,
  });

  final int over;
  final int runs;
  final int wickets;
  final int legalBalls;
  final int boundaries;

  factory RefereeManhattanOver.fromJson(Map<String, dynamic> json) =>
      RefereeManhattanOver(
        over: _intValue(json['over']),
        runs: _intValue(json['runs']),
        wickets: _intValue(json['wickets']),
        legalBalls: _intValue(json['legal_balls']),
        boundaries: _intValue(json['boundaries']),
      );
}

class RefereeWormPoint {
  const RefereeWormPoint({
    this.over = 0,
    this.runs = 0,
    this.wickets = 0,
  });

  final int over;
  final int runs;
  final int wickets;

  factory RefereeWormPoint.fromJson(Map<String, dynamic> json) =>
      RefereeWormPoint(
        over: _intValue(json['over']),
        runs: _intValue(json['runs']),
        wickets: _intValue(json['wickets']),
      );
}

class RefereeInningsGraphSeries {
  const RefereeInningsGraphSeries({
    this.inningsType,
    this.superOverRound,
    this.inningsNumber,
    this.teamId,
    this.runs = 0,
    this.wickets = 0,
    this.legalBalls = 0,
    this.manhattan = const [],
    this.worm = const [],
    this.insights = const {},
    this.oversNotation,
    this.raw = const {},
  });

  final String? inningsType;
  final int? superOverRound;
  final int? inningsNumber;
  final int? teamId;
  final int runs;
  final int wickets;
  final int legalBalls;
  final List<RefereeManhattanOver> manhattan;
  final List<RefereeWormPoint> worm;
  final Map<String, dynamic> insights;
  final String? oversNotation;
  final Map<String, dynamic> raw;

  factory RefereeInningsGraphSeries.fromJson(Map<String, dynamic> json) =>
      RefereeInningsGraphSeries(
        inningsType: _stringValue(json['innings_type']),
        superOverRound: _nullableInt(json['super_over_round']),
        inningsNumber: _nullableInt(json['innings_number']),
        teamId: _nullableInt(json['team_id']),
        runs: _intValue(json['runs']),
        wickets: _intValue(json['wickets']),
        legalBalls: _intValue(json['legal_balls']),
        manhattan: _listValue(json['manhattan'])
            .whereType<Map>()
            .map((item) => RefereeManhattanOver.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        worm: _listValue(json['worm'])
            .whereType<Map>()
            .map((item) => RefereeWormPoint.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        insights: _mapValue(json['insights']),
        oversNotation: _stringValue(json['overs_notation']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// `GET /v1/referee/matches/{id}/graphs`.
class RefereeMatchGraphsResponse {
  const RefereeMatchGraphsResponse({
    this.matchId,
    this.source,
    this.includeSuperOvers = false,
    this.series = const [],
    this.raw = const {},
  });

  final int? matchId;
  final String? source;
  final bool includeSuperOvers;
  final List<RefereeInningsGraphSeries> series;
  final Map<String, dynamic> raw;

  factory RefereeMatchGraphsResponse.fromJson(Map<String, dynamic> json) =>
      RefereeMatchGraphsResponse(
        matchId: _nullableInt(json['match_id']),
        source: _stringValue(json['source']),
        includeSuperOvers: _boolValue(json['include_super_overs']),
        series: _listValue(json['series'])
            .whereType<Map>()
            .map((item) => RefereeInningsGraphSeries.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        raw: Map<String, dynamic>.from(json),
      );
}

class RefereeLeaderboardEntry {
  const RefereeLeaderboardEntry({
    this.rank,
    this.playerId,
    this.name,
    this.teamId,
    this.value,
    this.matchesPlayed = 0,
    this.runs = 0,
    this.ballsFaced = 0,
    this.wickets = 0,
    this.runsConceded = 0,
    this.legalBalls = 0,
    this.fours = 0,
    this.sixes = 0,
    this.dotBalls = 0,
    this.catches = 0,
    this.stumpings = 0,
    this.maidens = 0,
    this.highestScore = 0,
    this.bestBowling,
    this.strikeRate,
    this.battingAverage,
    this.bowlingAverage,
    this.economyRate,
    this.mvpPoints,
    this.raw = const {},
  });

  final int? rank;
  final int? playerId;
  final String? name;
  final int? teamId;
  final double? value;
  final int matchesPlayed;
  final int runs;
  final int ballsFaced;
  final int wickets;
  final int runsConceded;
  final int legalBalls;
  final int fours;
  final int sixes;
  final int dotBalls;
  final int catches;
  final int stumpings;
  final int maidens;
  final int highestScore;
  final String? bestBowling;
  final double? strikeRate;
  final double? battingAverage;
  final double? bowlingAverage;
  final double? economyRate;
  final double? mvpPoints;
  final Map<String, dynamic> raw;

  factory RefereeLeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      RefereeLeaderboardEntry(
        rank: _nullableInt(json['rank']),
        playerId: _nullableInt(json['player_id'] ?? json['user_id']),
        name: _stringValue(json['name'] ?? json['player_name']),
        teamId: _nullableInt(json['team_id']),
        value: _nullableDouble(json['value']),
        matchesPlayed: _intValue(json['matches_played']),
        runs: _intValue(json['runs']),
        ballsFaced: _intValue(json['balls_faced']),
        wickets: _intValue(json['wickets']),
        runsConceded: _intValue(json['runs_conceded']),
        legalBalls: _intValue(json['legal_balls']),
        fours: _intValue(json['fours']),
        sixes: _intValue(json['sixes']),
        dotBalls: _intValue(json['dot_balls']),
        catches: _intValue(json['catches']),
        stumpings: _intValue(json['stumpings']),
        maidens: _intValue(json['maidens']),
        highestScore: _intValue(json['highest_score']),
        bestBowling: _stringValue(json['best_bowling']),
        strikeRate: _nullableDouble(json['strike_rate']),
        battingAverage: _nullableDouble(json['batting_average']),
        bowlingAverage: _nullableDouble(json['bowling_average']),
        economyRate: _nullableDouble(json['economy_rate']),
        mvpPoints: _nullableDouble(json['mvp_points']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// `GET /v1/referee/matches/{id}/leaderboards/{category}`.
class RefereeLeaderboardResponse {
  const RefereeLeaderboardResponse({
    this.category,
    this.metric,
    this.dataAvailability = const RefereeScorecardAvailability(),
    this.entries = const [],
    this.tournamentId,
    this.matchId,
    this.source,
    this.qualification,
    this.includeSuperOvers = false,
    this.raw = const {},
  });

  final String? category;
  final String? metric;
  final RefereeScorecardAvailability dataAvailability;
  final List<RefereeLeaderboardEntry> entries;
  final int? tournamentId;
  final int? matchId;
  final String? source;
  final String? qualification;
  final bool includeSuperOvers;
  final Map<String, dynamic> raw;

  bool get isEmpty => entries.isEmpty;

  factory RefereeLeaderboardResponse.fromJson(Map<String, dynamic> json) =>
      RefereeLeaderboardResponse(
        category: _stringValue(json['category']),
        metric: _stringValue(json['metric']),
        dataAvailability: RefereeScorecardAvailability.fromJson(
          _mapValue(json['data_availability']),
        ),
        entries: _listValue(json['entries'] ?? json['items'])
            .whereType<Map>()
            .map((item) => RefereeLeaderboardEntry.fromJson(
                  Map<String, dynamic>.from(item),
                ))
            .toList(),
        tournamentId: _nullableInt(json['tournament_id']),
        matchId: _nullableInt(json['match_id']),
        source: _stringValue(json['source']),
        qualification: _stringValue(json['qualification']),
        includeSuperOvers: _boolValue(json['include_super_overs']),
        raw: Map<String, dynamic>.from(json),
      );
}

/// Combined pending tournament assignments and independent booking invitations.
class RefereeIncomingRequestsBundle {
  const RefereeIncomingRequestsBundle({
    this.matchRequests = const [],
    this.bookingRequests = const [],
  });

  final List<RefereeMatchRequestResponse> matchRequests;
  final List<RefereeMatchRequestResponse> bookingRequests;

  List<RefereeMatchRequestResponse> get requests => [
        ...matchRequests,
        ...bookingRequests,
      ];

  bool get isEmpty => matchRequests.isEmpty && bookingRequests.isEmpty;

  int get total => matchRequests.length + bookingRequests.length;

  RefereeIncomingRequestsBundle copyWith({
    List<RefereeMatchRequestResponse>? matchRequests,
    List<RefereeMatchRequestResponse>? bookingRequests,
  }) {
    return RefereeIncomingRequestsBundle(
      matchRequests: matchRequests ?? this.matchRequests,
      bookingRequests: bookingRequests ?? this.bookingRequests,
    );
  }
}
