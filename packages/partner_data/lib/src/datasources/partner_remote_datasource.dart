import 'package:core/core.dart';

import '../models/partner_api_response_models.dart';
import '../models/partner_dashboard.dart';
import '../models/partner_referee_booking_models.dart';
import '../models/partner_wallet_models.dart';
import '../models/tournament_workflow_models.dart';
import '../models/tournament_planning_models.dart';

class PartnerRemoteDataSource {
  PartnerRemoteDataSource({SportoApiClient? apiClient})
      : _apiClient = apiClient ?? SportoApiClient();

  final SportoApiClient _apiClient;

  Future<PartnerTournamentResponse> saveTournamentPlanning(
      TournamentPlanningRequest request,
      {int? id}) async {
    final response = id == null
        ? await _apiClient.postJson(
            SportoApiEndpoints.partnerTournaments.drafts,
            body: request.toJson())
        : await _apiClient.putJson(
            SportoApiEndpoints.partnerTournaments.byId(id),
            body: request.toJson());
    if (response['success'] == false)
      throw StateError('${response['message']}');
    return PartnerTournamentResponse.fromJson(_mapData(response['data']));
  }

  Future<List<PlannedTournamentVenue>> getPlannedVenues(Object id) async {
    final response = await showTournament(id);
    final data = _mapData(response.data);
    final venues = workflowList(data['venues'] ?? data['tournament_venues'],
        PlannedTournamentVenue.fromJson);
    final byRound = <int, List<Map<String, dynamic>>>{};
    for (final roundId
        in venues.expand((v) => v.allocations).map((p) => p.roundId).toSet()) {
      final result =
          await tournamentWorkflow(id, 'rounds/$roundId/allocations');
      byRound[roundId] = workflowList(result['data'], (json) => json);
    }
    return venues
        .map((venue) => venue.withAllocations(venue.allocations.map((plan) {
              final matches = (byRound[plan.roundId] ?? []).where((json) =>
                  json['tournament_venue_id'] == venue.id &&
                  (plan.id == null || json['id'] == plan.id));
              return matches.isEmpty
                  ? plan
                  : VenueRoundPlan.fromJson(matches.first);
            }).toList()))
        .toList();
  }

  Future<PlannedTournamentVenue> savePlannedVenue(
      Object tournamentId, PlannedTournamentVenue venue) async {
    if (venue.id != null) {
      final existing = (await getPlannedVenues(tournamentId))
          .firstWhere((v) => v.id == venue.id);
      for (final plan in venue.allocations) {
        final old =
            existing.allocations.where((p) => p.id == plan.id).firstOrNull;
        if (old != null && old.roundId != plan.roundId) {
          throw StateError(
              'Changing the round of an existing allocation is not supported by the update API. Add a venue for the new round instead.');
        }
      }
      final fields = venue.toJson()..remove('round_allocations');
      await tournamentWorkflow(tournamentId, 'venues/${venue.id}',
          method: 'PUT', body: fields);
      for (final plan in venue.allocations) {
        final old =
            existing.allocations.where((p) => p.id == plan.id).firstOrNull;
        if (old != null && old.sameSettings(plan)) continue;
        if (plan.id == null)
          throw StateError(
              'Venue details saved, but an existing allocation ID is missing. Reload before editing its schedule.');
        await tournamentWorkflow(
            tournamentId, 'rounds/${plan.roundId}/allocations/${plan.id}',
            method: 'PUT', body: plan.updateJson(venue.id!));
      }
      return (await getPlannedVenues(tournamentId))
          .firstWhere((v) => v.id == venue.id);
    }
    final response = await tournamentWorkflow(
        tournamentId, 'venues${venue.id == null ? '' : '/${venue.id}'}',
        method: venue.id == null ? 'POST' : 'PUT', body: venue.toJson());
    return PlannedTournamentVenue.fromJson(_mapData(response['data']));
  }

  Future<List<TournamentRegistration>> getRegistrations(Object id) async =>
      workflowList((await tournamentWorkflow(id, 'registrations'))['data'],
          TournamentRegistration.fromJson);
  Future<TournamentRegistration> getRegistration(
          Object id, int registrationId) async =>
      TournamentRegistration.fromJson(_mapData((await tournamentWorkflow(
          id, 'registrations/$registrationId'))['data']));
  Future<List<TournamentRound>> getRounds(Object id) async => workflowList(
      (await tournamentWorkflow(id, 'rounds'))['data'],
      TournamentRound.fromJson);
  Future<List<TournamentRoundAllocation>> getAllocations(
          Object id, Object roundId) async =>
      workflowList(
          (await tournamentWorkflow(id, 'rounds/$roundId/allocations'))['data'],
          TournamentRoundAllocation.fromJson);
  Future<TournamentSchedule?> getSchedule(Object id) async {
    final data = (await tournamentWorkflow(id, 'schedule'))['data'];
    return data == null ? null : TournamentSchedule.fromJson(_mapData(data));
  }

  Future<void> saveAllocation(
      Object id, Object roundId, TournamentAllocationRequest request,
      {int? allocationId}) async {
    await tournamentWorkflow(id,
        'rounds/$roundId/allocations${allocationId == null ? '' : '/$allocationId'}',
        method: allocationId == null ? 'POST' : 'PUT', body: request.toJson());
  }

  /// Tournament management resources defined by the October backend contract.
  Future<Map<String, dynamic>> tournamentWorkflow(
    Object tournamentId,
    String resource, {
    String method = 'GET',
    Map<String, dynamic>? body,
  }) async {
    final path =
        '${SportoApiEndpoints.partnerTournaments.byId(tournamentId)}/$resource';
    final response = switch (method) {
      'POST' => await _apiClient.postJson(path, body: body ?? {}),
      'PUT' => await _apiClient.putJson(path, body: body ?? {}),
      'DELETE' => await _apiClient.deleteJson(path),
      _ => await _apiClient.getJson(path),
    };
    if (response['success'] == false) {
      throw StateError(response['message']?.toString() ?? 'Operation failed');
    }
    return response;
  }

  /// Issues a one-time match session code the partner shares with the referee.
  ///
  /// [phase] is one of `toss`, `start`, or `end`.
  Future<PartnerMatchSessionOtp> issueMatchSessionOtp({
    required Object tournamentId,
    required Object matchId,
    required String phase,
  }) async {
    final response = await _apiClient.postJson(
      SportoApiEndpoints.partnerTournaments.matchSessionOtp(
        tournamentId,
        matchId,
      ),
      body: {'phase': phase},
    );
    if (response['success'] == false) {
      throw StateError(
        response['message']?.toString() ?? 'Unable to issue match OTP.',
      );
    }
    return PartnerMatchSessionOtp.fromJson(_mapData(response['data']));
  }

  Future<PartnerAvailableRefereesPage> discoverAvailableReferees({
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String city,
    required String venueName,
    String? addressLine,
    String timezone = 'Asia/Kolkata',
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _get(
      SportoApiEndpoints.partnerRefereeBookings.discoverReferees,
      queryParameters: {
        'sport_id': sportId,
        'booking_method': bookingMethod,
        'booking_type': bookingType,
        'booking_date': bookingDate,
        'start_time': startTime,
        'duration_minutes': durationMinutes,
        'city': city,
        'timezone': timezone,
        'venue_name': venueName,
        if (addressLine != null && addressLine.trim().isNotEmpty)
          'address_line': addressLine.trim(),
        'page': page,
        'per_page': perPage,
      },
    );
    return PartnerAvailableRefereesPage.fromJson(_mapData(response.data));
  }

  Future<PartnerAvailableReferee> getAvailableReferee(
    Object refereeId, {
    required int sportId,
    required String bookingMethod,
    required String bookingType,
    required String bookingDate,
    required String startTime,
    required int durationMinutes,
    required String city,
    required String venueName,
    String? addressLine,
    String timezone = 'Asia/Kolkata',
  }) async {
    final response = await _get(
      SportoApiEndpoints.partnerRefereeBookings.referee(refereeId),
      queryParameters: {
        'sport_id': sportId,
        'booking_method': bookingMethod,
        'booking_type': bookingType,
        'booking_date': bookingDate,
        'start_time': startTime,
        'duration_minutes': durationMinutes,
        'city': city,
        'timezone': timezone,
        'venue_name': venueName,
        if (addressLine != null && addressLine.trim().isNotEmpty)
          'address_line': addressLine.trim(),
        if (bookingMethod.toUpperCase() == 'DIRECT') 'referee_id': refereeId,
      },
    );
    return PartnerAvailableReferee.fromJson(_mapData(response.data));
  }

  Future<PartnerBookingQuote> calculateBookingQuote(
    PartnerBookingQuoteRequest request,
  ) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.quote,
      body: request.toJson(),
    );
    return PartnerBookingQuote.fromJson(_mapData(response.data));
  }

  Future<PartnerBooking> createPartnerBooking(
    PartnerBookingCreateRequest request,
  ) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.bookings,
      body: request.toJson(),
    );
    return PartnerBooking.fromJson(_mapData(response.data));
  }

  Future<PartnerBookingPage> listPartnerBookings({
    String filter = 'all',
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _get(
      SportoApiEndpoints.partnerRefereeBookings.bookings,
      queryParameters: {
        'filter': filter,
        'page': page,
        'per_page': perPage,
      },
    );
    return PartnerBookingPage.fromJson(_mapData(response.data));
  }

  Future<PartnerAvailableRefereesPage> listLastAssignedReferees({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _get(
      SportoApiEndpoints.partnerRefereeBookings.lastAssigned,
      queryParameters: {'page': page, 'per_page': perPage},
    );
    return PartnerAvailableRefereesPage.fromJson(_mapData(response.data));
  }

  Future<PartnerBooking> getPartnerBooking(Object bookingId) async {
    final response = await _get(
      SportoApiEndpoints.partnerRefereeBookings.booking(bookingId),
    );
    return PartnerBooking.fromJson(_mapData(response.data));
  }

  Future<PartnerBooking> cancelPartnerBooking(
    Object bookingId,
    String reason,
  ) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.cancel(bookingId),
      body: PartnerBookingCancelRequest(reason: reason).toJson(),
    );
    return PartnerBooking.fromJson(_mapData(response.data));
  }

  /// Extends a confirmed/active partner booking
  /// (`POST /v1/partner/referee-bookings/{id}/extend` with
  /// `{additional_hours}`). The backend creates a linked child booking in
  /// `PENDING_PAYMENT` with its own fee/total ("Extension created. The
  /// linked booking requires separate payment and referee acceptance.") —
  /// the caller must pay the returned booking next. Unpaid/unconfirmed
  /// parents return 409.
  Future<PartnerBooking> extendPartnerBooking(
    Object bookingId, {
    required int additionalHours,
  }) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.extend(bookingId),
      body: {'additional_hours': additionalHours},
    );
    return PartnerBooking.fromJson(_mapData(response.data));
  }

  Future<PartnerBookingPaymentResult> initiatePartnerBookingPayment(
    Object bookingId,
    PartnerBookingPaymentInitiateRequest request,
  ) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.initiatePayment(bookingId),
      body: request.toJson(),
    );
    return PartnerBookingPaymentResult.fromJson(_mapData(response.data));
  }

  Future<PartnerBookingPaymentResult> verifyPartnerBookingPayment(
    Object bookingId,
    PartnerBookingPaymentVerifyRequest request,
  ) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.verifyPayment(bookingId),
      body: request.toJson(),
    );
    return PartnerBookingPaymentResult.fromJson(_mapData(response.data));
  }

  /// Pays a partner booking from the payer wallet
  /// (`POST /v1/partner/referee-bookings/{id}/pay-wallet`).
  ///
  /// The documented mock `payment/initiate` + `payment/verify` routes return
  /// 404 on the live backend (verified 2026-12-15), so wallet payment is the
  /// working path; it requires a funded payer wallet.
  Future<PartnerBookingPaymentResult> payPartnerBookingWallet(
    Object bookingId, {
    required String idempotencyKey,
  }) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.payWallet(bookingId),
      body: {'idempotency_key': idempotencyKey},
    );
    return PartnerBookingPaymentResult.fromJson(_mapData(response.data));
  }

  Future<PartnerBookingPaymentPage> listPartnerBookingPayments(
    Object bookingId, {
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await _get(
      SportoApiEndpoints.partnerRefereeBookings.payments(bookingId),
      queryParameters: {'page': page, 'per_page': perPage},
    );
    return PartnerBookingPaymentPage.fromJson(_mapData(response.data));
  }

  Future<PartnerBookingSessionOtp> issuePartnerBookingSessionOtp(
    Object bookingId, {
    String phase = 'start',
  }) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.sessionOtp(bookingId),
      body: {'phase': phase},
    );
    return PartnerBookingSessionOtp.fromJson(_mapData(response.data));
  }

  Future<PartnerBooking> assignBookingMatch(
    Object bookingId,
    PartnerAssignMatchRequest request,
  ) async {
    final response = await _post(
      SportoApiEndpoints.partnerRefereeBookings.assignMatch(bookingId),
      body: request.toJson(),
    );
    return PartnerBooking.fromJson(
      _mapData(_mapData(response.data)['booking']),
    );
  }

  Future<PartnerDashboard> getDashboardData(
      {int page = 1, int perPage = 15}) async {
    final response = await _get(SportoApiEndpoints.partnerDashboard,
        queryParameters: {'page': page, 'per_page': perPage});
    return PartnerDashboard.fromJson(_mapData(response.data));
  }

  /// `GET /v1/partner/wallet` — payer wallet + tournament balances.
  Future<PartnerWalletSummary> getPartnerWalletData() async {
    final response = await _get(SportoApiEndpoints.partnerWallet.wallet);
    return PartnerWalletSummary.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> getProfile() {
    return _get(SportoApiEndpoints.partnerProfile.profile);
  }

  Future<PartnerProfileResponseData> getProfileData() async {
    final response = await getProfile();
    return PartnerProfileResponseData.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> saveProfile(PartnerProfileRequest request) {
    return _post(
      SportoApiEndpoints.partnerProfile.profile,
      body: request.toJson(),
    );
  }

  Future<PartnerProfileResponseData> saveProfileData(
    PartnerProfileRequest request,
  ) async {
    final response = await saveProfile(request);
    return PartnerProfileResponseData.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> updateProfile(
    PartnerProfileUpdateRequest request,
  ) {
    return _put(
      SportoApiEndpoints.partnerProfile.profile,
      body: request.toJson(),
    );
  }

  Future<PartnerProfileResponseData> updateProfileData(
    PartnerProfileUpdateRequest request,
  ) async {
    final response = await updateProfile(request);
    return PartnerProfileResponseData.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> getAvailableSports() {
    return _get(SportoApiEndpoints.partnerSports.available);
  }

  Future<List<SportMasterResponse>> getAvailableSportsData() async {
    final response = await getAvailableSports();
    return _listData(response.data).map(SportMasterResponse.fromJson).toList();
  }

  Future<SportoApiResponse> getSelectedSports() {
    return _get(SportoApiEndpoints.partnerSports.selected);
  }

  Future<List<PartnerSportResponse>> getSelectedSportsData() async {
    final response = await getSelectedSports();
    return _listData(response.data).map(PartnerSportResponse.fromJson).toList();
  }

  Future<SportoApiResponse> addSports(PartnerAddSportsRequest request) {
    return _post(
      SportoApiEndpoints.partnerSports.selected,
      body: request.toJson(),
    );
  }

  Future<List<PartnerSportResponse>> addSportsData(
    PartnerAddSportsRequest request,
  ) async {
    final response = await addSports(request);
    return _listData(response.data).map(PartnerSportResponse.fromJson).toList();
  }

  Future<SportoApiResponse> updateSport(
    Object partnerSportId,
    PartnerUpdateSportRequest request,
  ) {
    return _put(
      SportoApiEndpoints.partnerSports.byId(partnerSportId),
      body: request.toJson(),
    );
  }

  Future<SportoApiResponse> removeSport(Object partnerSportId) {
    return _delete(SportoApiEndpoints.partnerSports.byId(partnerSportId));
  }

  Future<SportoApiResponse> getDocuments() {
    return _get(SportoApiEndpoints.partnerDocuments.documents);
  }

  Future<List<PartnerDocumentResponse>> getDocumentsData() async {
    final response = await getDocuments();
    return _listData(response.data)
        .map(PartnerDocumentResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> addDocument(PartnerDocumentRequest request) {
    return _post(
      SportoApiEndpoints.partnerDocuments.documents,
      body: request.toJson(),
    );
  }

  Future<PartnerDocumentResponse> addDocumentData(
    PartnerDocumentRequest request,
  ) async {
    final response = await addDocument(request);
    return PartnerDocumentResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> removeDocument(Object partnerDocumentId) {
    return _delete(
      SportoApiEndpoints.partnerDocuments.byId(partnerDocumentId),
    );
  }

  Future<SportoApiResponse> getApplication() {
    return _get(SportoApiEndpoints.partnerApplication.application);
  }

  Future<PartnerApplicationStateResponse> getApplicationData() async {
    final response = await getApplication();
    return PartnerApplicationStateResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> submitApplication(
    PartnerApplicationSubmitRequest request,
  ) {
    return _post(
      SportoApiEndpoints.partnerApplication.submit,
      body: request.toJson(),
    );
  }

  Future<PartnerApplicationSubmitResponse> submitApplicationData(
    PartnerApplicationSubmitRequest request,
  ) async {
    final response = await submitApplication(request);
    return PartnerApplicationSubmitResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> listPartnerReferees({
    int page = 1,
    int perPage = 20,
  }) {
    return _get(
      SportoApiEndpoints.partnerReferees.referees,
      queryParameters: {
        'page': page,
        'per_page': perPage,
      },
    );
  }

  Future<List<PartnerRefereeResponse>> listPartnerRefereesData({
    int page = 1,
    int perPage = 20,
  }) async {
    final response = await listPartnerReferees(page: page, perPage: perPage);
    return _listOrPaginatedData(response.data)
        .map(PartnerRefereeResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> getTournamentTypes() {
    return _get(SportoApiEndpoints.partnerTournaments.types);
  }

  Future<List<TournamentTypeResponse>> getTournamentTypesData() async {
    final response = await getTournamentTypes();
    return _listData(response.data)
        .map(TournamentTypeResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> getTournamentSports() {
    return _get(SportoApiEndpoints.partnerTournaments.sports);
  }

  Future<List<SportMasterResponse>> getTournamentSportsData() async {
    final response = await getTournamentSports();
    return _listData(response.data).map(SportMasterResponse.fromJson).toList();
  }

  Future<SportoApiResponse> getTournamentFormats(Object sportId) {
    return _get(SportoApiEndpoints.partnerTournaments.formats(sportId));
  }

  Future<List<SportFormatResponse>> getTournamentFormatsData(
    Object sportId,
  ) async {
    final response = await getTournamentFormats(sportId);
    return _listData(response.data).map(SportFormatResponse.fromJson).toList();
  }

  Future<SportoApiResponse> getTournamentFormConfig({
    required int sportId,
    required int sportFormatId,
  }) {
    return _get(
      SportoApiEndpoints.partnerTournaments.formConfig,
      queryParameters: {
        'sport_id': sportId,
        'sport_format_id': sportFormatId,
      },
    );
  }

  Future<List<TournamentFormConfigFieldResponse>> getTournamentFormConfigData({
    required int sportId,
    required int sportFormatId,
  }) async {
    final response = await getTournamentFormConfig(
      sportId: sportId,
      sportFormatId: sportFormatId,
    );
    return _listData(response.data)
        .map(TournamentFormConfigFieldResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> getTournamentPrizeCategories() {
    return _get(SportoApiEndpoints.partnerTournaments.prizeCategories);
  }

  Future<List<TournamentPrizeCategoryResponse>>
      getTournamentPrizeCategoriesData() async {
    final response = await getTournamentPrizeCategories();
    return _listData(response.data)
        .map(TournamentPrizeCategoryResponse.fromJson)
        .toList()
      ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
  }

  Future<SportoApiResponse> storeTournamentDraft(
    TournamentDraftRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.drafts,
      fields: request.toJson(),
    );
  }

  Future<PartnerTournamentResponse> storeTournamentDraftData(
    TournamentDraftRequest request,
  ) async {
    final response = await storeTournamentDraft(request);
    return PartnerTournamentResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> listTournaments({
    int? status,
    String? search,
    int page = 1,
    int perPage = 50,
  }) {
    return _get(
      SportoApiEndpoints.partnerTournaments.drafts,
      queryParameters: {
        if (status != null) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'per_page': perPage,
      },
    );
  }

  Future<List<PartnerTournamentResponse>> listTournamentsData({
    int? status,
    String? search,
    int page = 1,
    int perPage = 50,
  }) async {
    final response = await listTournaments(
      status: status,
      search: search,
      page: page,
      perPage: perPage,
    );
    // API may return { data: [...] } paginated or data directly as a list
    final raw = response.data;
    if (raw is Map) {
      // Paginated: { current_page, data: [...], total, ... }
      final inner = raw['data'];
      if (inner is List) {
        return inner
            .whereType<Map>()
            .map((item) => PartnerTournamentResponse.fromJson(
                Map<String, dynamic>.from(item)))
            .toList();
      }
    }
    return _listData(response.data)
        .map(PartnerTournamentResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> showTournament(Object tournamentId) {
    return _get(SportoApiEndpoints.partnerTournaments.byId(tournamentId));
  }

  Future<PartnerTournamentResponse> showTournamentData(
    Object tournamentId,
  ) async {
    final response = await showTournament(tournamentId);
    final data = _mapData(response.data);
    final approval = data['approval'];
    if (approval is Map && data['approval_status'] == null) {
      data['approval_status'] = approval['status'];
    }
    return PartnerTournamentResponse.fromJson(data);
  }

  Future<SportoApiResponse> updateTournamentDetails(
    Object tournamentId,
    TournamentDetailsRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.byId(tournamentId),
      fields: request.toJson(),
      methodOverride: 'PUT',
    );
  }

  /// Persists the scheduler constraints as the backend's nested JSON object.
  Future<SportoApiResponse> updateTournamentMatchConfiguration(
    Object tournamentId,
    Map<String, dynamic> configuration,
  ) {
    return _put(
      SportoApiEndpoints.partnerTournaments.byId(tournamentId),
      body: {'match_configuration': configuration},
    );
  }

  Future<PartnerTournamentResponse> updateTournamentDetailsData(
    Object tournamentId,
    TournamentDetailsRequest request,
  ) async {
    final response = await updateTournamentDetails(tournamentId, request);
    return PartnerTournamentResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> deleteTournament(Object tournamentId) {
    return _delete(SportoApiEndpoints.partnerTournaments.byId(tournamentId));
  }

  Future<SportoApiResponse> updateTournamentRules(
    Object tournamentId,
    TournamentRuleRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.rules(tournamentId),
      fields: {
        'rules': request.rules.map((r) => r.toJson()).toList(),
      },
      methodOverride: 'PUT',
    );
  }

  Future<PartnerTournamentResponse> updateTournamentRulesData(
    Object tournamentId,
    TournamentRuleRequest request,
  ) async {
    final response = await updateTournamentRules(tournamentId, request);
    return PartnerTournamentResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> storeTournamentVenue(
    Object tournamentId,
    TournamentVenueRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.venues(tournamentId),
      fields: request.toJson()
        ..remove('date')
        ..remove('start_time')
        ..remove('round_name'),
    );
  }

  Future<PartnerTournamentVenueResponse> storeTournamentVenueData(
    Object tournamentId,
    TournamentVenueRequest request,
  ) async {
    final response = await storeTournamentVenue(tournamentId, request);
    return PartnerTournamentVenueResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> updateTournamentVenue(
    Object tournamentId,
    Object venueId,
    TournamentVenueRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.venueById(tournamentId, venueId),
      fields: request.toJson()
        ..remove('date')
        ..remove('start_time')
        ..remove('round_name'),
      methodOverride: 'PUT',
    );
  }

  Future<PartnerTournamentVenueResponse> updateTournamentVenueData(
    Object tournamentId,
    Object venueId,
    TournamentVenueRequest request,
  ) async {
    final response =
        await updateTournamentVenue(tournamentId, venueId, request);
    return PartnerTournamentVenueResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> removeTournamentVenue(
    Object tournamentId,
    Object venueId,
  ) {
    return _delete(
      SportoApiEndpoints.partnerTournaments.venueById(tournamentId, venueId),
    );
  }

  Future<SportoApiResponse> updateTournamentBudget(
    Object tournamentId,
    TournamentBudgetRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.budget(tournamentId),
      fields: {
        'registration_fee': request.registrationFee,
        'currency': request.currency,
        'prizes': request.prizes.map((p) => p.toJson()).toList(),
        if (request.sponsors.isNotEmpty)
          'sponsors': request.sponsors.map((s) => s.toJson()).toList(),
      },
      methodOverride: 'PUT',
    );
  }

  Future<PartnerTournamentResponse> updateTournamentBudgetData(
    Object tournamentId,
    TournamentBudgetRequest request,
  ) async {
    final response = await updateTournamentBudget(tournamentId, request);
    return PartnerTournamentResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> reviewTournament(Object tournamentId) {
    return _get(SportoApiEndpoints.partnerTournaments.review(tournamentId));
  }

  Future<PartnerTournamentReviewData> reviewTournamentData(
    Object tournamentId,
  ) async {
    final response = await reviewTournament(tournamentId);
    return PartnerTournamentReviewData.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> submitTournament(
    Object tournamentId,
    TournamentSubmitRequest request,
  ) {
    return _postForm(
      SportoApiEndpoints.partnerTournaments.submit(tournamentId),
      fields: request.toJson(),
    );
  }

  Future<PartnerTournamentResponse> submitTournamentData(
    Object tournamentId,
    TournamentSubmitRequest request,
  ) async {
    final response = await submitTournament(tournamentId, request);
    return PartnerTournamentResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> listTournamentMatches(Object tournamentId) {
    return _get(SportoApiEndpoints.partnerTournaments.matches(tournamentId));
  }

  Future<List<PartnerTournamentMatchResponse>> listTournamentMatchesData(
    Object tournamentId,
  ) async {
    final response = await listTournamentMatches(tournamentId);
    return _listOrPaginatedData(response.data)
        .map(PartnerTournamentMatchResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> showTournamentMatch(
    Object tournamentId,
    Object matchId,
  ) {
    return _get(
      SportoApiEndpoints.partnerTournaments.matchById(tournamentId, matchId),
    );
  }

  Future<PartnerTournamentMatchResponse> showTournamentMatchData(
    Object tournamentId,
    Object matchId,
  ) async {
    final response = await showTournamentMatch(tournamentId, matchId);
    return PartnerTournamentMatchResponse.fromJson(_mapData(response.data));
  }

  Future<SportoApiResponse> getEligibleReferees(Object tournamentId) {
    return _get(
      SportoApiEndpoints.partnerTournaments.eligibleReferees(tournamentId),
    );
  }

  Future<List<PartnerEligibleRefereeResponse>> getEligibleRefereesData(
    Object tournamentId,
  ) async {
    final response = await getEligibleReferees(tournamentId);
    return _listOrPaginatedData(response.data)
        .map(PartnerEligibleRefereeResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> listMatchRefereeAssignments(
    Object tournamentId,
    Object matchId,
  ) {
    return _get(
      SportoApiEndpoints.partnerTournaments.matchReferees(
        tournamentId,
        matchId,
      ),
    );
  }

  Future<List<PartnerMatchRefereeAssignmentResponse>>
      listMatchRefereeAssignmentsData(
    Object tournamentId,
    Object matchId,
  ) async {
    final response = await listMatchRefereeAssignments(tournamentId, matchId);
    return _listOrPaginatedData(response.data)
        .map(PartnerMatchRefereeAssignmentResponse.fromJson)
        .toList();
  }

  Future<SportoApiResponse> assignMatchReferee(
    Object tournamentId,
    Object matchId,
    PartnerMatchRefereeAssignmentRequest request,
  ) {
    return _post(
      SportoApiEndpoints.partnerTournaments.matchReferees(
        tournamentId,
        matchId,
      ),
      body: request.toJson(),
    );
  }

  Future<PartnerMatchRefereeAssignmentResponse> assignMatchRefereeData(
    Object tournamentId,
    Object matchId,
    PartnerMatchRefereeAssignmentRequest request,
  ) async {
    final response = await assignMatchReferee(tournamentId, matchId, request);
    return PartnerMatchRefereeAssignmentResponse.fromJson(
      _mapData(response.data),
    );
  }

  Future<SportoApiResponse> showMatchRefereeAssignment(
    Object tournamentId,
    Object matchId,
    Object assignmentId,
  ) {
    return _get(
      SportoApiEndpoints.partnerTournaments.matchRefereeAssignment(
        tournamentId,
        matchId,
        assignmentId,
      ),
    );
  }

  Future<PartnerMatchRefereeAssignmentResponse> showMatchRefereeAssignmentData(
    Object tournamentId,
    Object matchId,
    Object assignmentId,
  ) async {
    final response = await showMatchRefereeAssignment(
      tournamentId,
      matchId,
      assignmentId,
    );
    return PartnerMatchRefereeAssignmentResponse.fromJson(
      _mapData(response.data),
    );
  }

  Future<SportoApiResponse> updateMatchRefereeAssignment(
    Object tournamentId,
    Object matchId,
    Object assignmentId,
    PartnerMatchRefereeAssignmentUpdateRequest request,
  ) {
    return _put(
      SportoApiEndpoints.partnerTournaments.matchRefereeAssignment(
        tournamentId,
        matchId,
        assignmentId,
      ),
      body: request.toJson(),
    );
  }

  Future<PartnerMatchRefereeAssignmentResponse>
      updateMatchRefereeAssignmentData(
    Object tournamentId,
    Object matchId,
    Object assignmentId,
    PartnerMatchRefereeAssignmentUpdateRequest request,
  ) async {
    final response = await updateMatchRefereeAssignment(
      tournamentId,
      matchId,
      assignmentId,
      request,
    );
    return PartnerMatchRefereeAssignmentResponse.fromJson(
      _mapData(response.data),
    );
  }

  Future<SportoApiResponse> removeMatchRefereeAssignment(
    Object tournamentId,
    Object matchId,
    Object assignmentId,
  ) {
    return _delete(
      SportoApiEndpoints.partnerTournaments.matchRefereeAssignment(
        tournamentId,
        matchId,
        assignmentId,
      ),
    );
  }

  Future<SportoApiResponse> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _parse(await _apiClient.getJson(
      path,
      queryParameters: queryParameters,
    ));
  }

  Future<SportoApiResponse> _post(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _parse(await _apiClient.postJson(path, body: body));
  }

  Future<SportoApiResponse> _postForm(
    String path, {
    required Map<String, dynamic> fields,
    String? methodOverride,
  }) async {
    return _parse(await _apiClient.postForm(
      path,
      fields: fields,
      methodOverride: methodOverride,
    ));
  }

  Future<SportoApiResponse> _put(
    String path, {
    Map<String, dynamic>? body,
  }) async {
    return _parse(await _apiClient.putJson(path, body: body));
  }

  Future<SportoApiResponse> _delete(String path) async {
    return _parse(await _apiClient.deleteJson(path));
  }

  SportoApiResponse _parse(Map<String, dynamic> json) {
    return SportoApiResponse.fromJson(json);
  }

  Map<String, dynamic> _mapData(Object? data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    return <String, dynamic>{};
  }

  List<Map<String, dynamic>> _listData(Object? data) {
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  List<Map<String, dynamic>> _listOrPaginatedData(Object? data) {
    if (data is Map) {
      final inner = data['data'];
      if (inner is List) return _listData(inner);
      return [Map<String, dynamic>.from(data)];
    }
    return _listData(data);
  }
}
