enum SportoAppRole {
  partner('partner'),
  referee('referee');

  const SportoAppRole(this.path);

  final String path;
}

class SportoApiEndpoints {
  SportoApiEndpoints._();

  static const String apiBaseUrl = 'https://app.spotoapp.in/api';

  static AuthApiEndpoints auth(SportoAppRole role) => AuthApiEndpoints(role);

  static const partnerDashboard = '/v1/partner/dashboard';

  static final CommonApiEndpoints common = CommonApiEndpoints._();
  static final PartnerProfileApiEndpoints partnerProfile =
      PartnerProfileApiEndpoints._();
  static final PartnerSportsApiEndpoints partnerSports =
      PartnerSportsApiEndpoints._();
  static final PartnerDocumentsApiEndpoints partnerDocuments =
      PartnerDocumentsApiEndpoints._();
  static final PartnerApplicationApiEndpoints partnerApplication =
      PartnerApplicationApiEndpoints._();
  static final PartnerRefereeApiEndpoints partnerReferees =
      PartnerRefereeApiEndpoints._();
  static final PartnerTournamentApiEndpoints partnerTournaments =
      PartnerTournamentApiEndpoints._();
  static final RefereeApplicationApiEndpoints refereeApplication =
      RefereeApplicationApiEndpoints._();
  static final RefereeProfileApiEndpoints refereeProfile =
      RefereeProfileApiEndpoints._();
  static final RefereeMatchApiEndpoints refereeMatches =
      RefereeMatchApiEndpoints._();
  static final RefereeDashboardApiEndpoints dashboard =
      RefereeDashboardApiEndpoints._();
  static final RefereeBankApiEndpoints bank = RefereeBankApiEndpoints._();
  static final RefereeAvailabilityApiEndpoints refereeAvailability =
      RefereeAvailabilityApiEndpoints._();
  static final RefereeBookingApiEndpoints refereeBookings =
      RefereeBookingApiEndpoints._();
  static final PartnerRefereeBookingApiEndpoints partnerRefereeBookings =
      PartnerRefereeBookingApiEndpoints._();
  static final PartnerWalletApiEndpoints partnerWallet =
      PartnerWalletApiEndpoints._();
}

/// `GET /v1/partner/wallet` — payer wallet + per-currency tournament
/// balances. (No partner earnings/settlements/bank endpoints exist.)
class PartnerWalletApiEndpoints {
  PartnerWalletApiEndpoints._();

  String get wallet => '/v1/partner/wallet';

  /// Add-money requests: POST create, POST verify (credit), GET history.
  String get topUps => '/v1/partner/wallet/top-ups';
  String get verifyTopUp => '/v1/partner/wallet/top-ups/verify';
}

class RefereeApplicationApiEndpoints {
  RefereeApplicationApiEndpoints._();

  String get application => '/v1/referee/application';
  String get personal => '/v1/referee/application/personal';
  String get address => '/v1/referee/application/address';
  String get sports => '/v1/referee/application/sports';
  String get availability => '/v1/referee/application/availability';
  String get documents => '/v1/referee/application/documents';
  String document(Object documentId) =>
      '/v1/referee/application/documents/$documentId';
  String get review => '/v1/referee/application/review';
  String get submit => '/v1/referee/application/submit';
  String get status => '/v1/referee/application/status';
}

class RefereeProfileApiEndpoints {
  RefereeProfileApiEndpoints._();
  String get profile => '/v1/referee/profile';
}

class RefereeMatchApiEndpoints {
  RefereeMatchApiEndpoints._();

  String get matchRequests => '/v1/referee/match-requests';
  String acceptMatchRequest(Object requestId) =>
      '/v1/referee/match-requests/$requestId/accept';
  String rejectMatchRequest(Object requestId) =>
      '/v1/referee/match-requests/$requestId/reject';
  String get matches => '/v1/referee/matches';
  String matchById(Object matchId) => '/v1/referee/matches/$matchId';
  String toss(Object matchId) => '/v1/referee/matches/$matchId/toss';
  String score(Object matchId) => '/v1/referee/matches/$matchId/score';
  String scoreEvents(Object matchId) =>
      '/v1/referee/matches/$matchId/score/events';
  String scorecard(Object matchId) => '/v1/referee/matches/$matchId/scorecard';
  String session(Object matchId) => '/v1/referee/matches/$matchId/session';
  String verify(Object matchId) => '/v1/referee/matches/$matchId/verify';
  String sessionStart(Object matchId) =>
      '/v1/referee/matches/$matchId/session/start';
  String sessionEnd(Object matchId) =>
      '/v1/referee/matches/$matchId/session/end';
  String status(Object matchId) => '/v1/referee/matches/$matchId/status';
  String result(Object matchId) => '/v1/referee/matches/$matchId/result';
  String playerOfMatch(Object matchId) =>
      '/v1/referee/matches/$matchId/player-of-match';
  String commentary(Object matchId) =>
      '/v1/referee/matches/$matchId/commentary';
  String graphs(Object matchId) => '/v1/referee/matches/$matchId/graphs';
  String leaderboard(Object matchId, Object category) =>
      '/v1/referee/matches/$matchId/leaderboards/$category';
}

class RefereeDashboardApiEndpoints {
  RefereeDashboardApiEndpoints._();

  String get dashboard => '/v1/referee/dashboard';
  String get wallet => '/v1/referee/wallet';
  String get earnings => '/v1/referee/earnings';
  String get statistics => '/v1/referee/statistics';
  String get tournaments => '/v1/referee/tournaments';
  String tournamentById(Object tournamentId) =>
      '/v1/referee/tournaments/$tournamentId';
  String get walletTransactions => '/v1/referee/wallet/transactions';
  String walletTransaction(Object transactionId) =>
      '/v1/referee/wallet/transactions/$transactionId';
  String get walletStatement => '/v1/referee/wallet/statement';
  String get notificationPreferences => '/v1/referee/notification-preferences';
}

class RefereeBankApiEndpoints {
  RefereeBankApiEndpoints._();

  String get list => '/v1/referee/bank/list-bank-details';
  String get add => '/v1/referee/bank/add-bank-details';
  String update(Object bankDetailId) =>
      '/v1/referee/bank/update-bank-details/$bankDetailId';
  String setDefault(Object bankDetailId) =>
      '/v1/referee/bank/set-default-bank/$bankDetailId';
  String delete(Object bankDetailId) =>
      '/v1/referee/bank/delete-bank-details/$bankDetailId';
}

class RefereeAvailabilityApiEndpoints {
  RefereeAvailabilityApiEndpoints._();

  String get days => '/v1/referee/availability/days';
  String get slots => '/v1/referee/availability';
  String get status => '/v1/referee/availability/status';
  String slot(Object slotId) => '/v1/referee/availability/$slotId';
  String day(Object day) => '/v1/referee/availability/days/$day';
}

class RefereeBookingApiEndpoints {
  RefereeBookingApiEndpoints._();

  String get requests => '/v1/referee/bookings/requests';
  String request(Object assignmentId) =>
      '/v1/referee/bookings/requests/$assignmentId';
  String accept(Object assignmentId) =>
      '/v1/referee/bookings/requests/$assignmentId/accept';
  String reject(Object assignmentId) =>
      '/v1/referee/bookings/requests/$assignmentId/reject';
  String get bookings => '/v1/referee/bookings';
  String get rates => '/v1/referee/bookings/rates';
  String rate(Object rateId) => '/v1/referee/bookings/rates/$rateId';
  String booking(Object bookingId) => '/v1/referee/bookings/$bookingId';
  String session(Object bookingId) => '/v1/referee/bookings/$bookingId/session';
  String verifyStart(Object bookingId) =>
      '/v1/referee/bookings/$bookingId/session/start/verify';
  String startExtension(Object bookingId) =>
      '/v1/referee/bookings/$bookingId/session/start-extension';
}

/// Partner referee-booking APIs. Canonical root is
/// `/api/v1/partner/referee` (MD06 integration doc): the old
/// `/partner/referee-bookings` paths were removed server-side with no
/// compatibility aliases (verified live 2026-12-19: old paths 404).
class PartnerRefereeBookingApiEndpoints {
  PartnerRefereeBookingApiEndpoints._();

  String get root => '/v1/partner/referee';

  /// Global referee directory (GET).
  String get directory => '$root/directory';

  /// Sport rates, optional named referee rate (POST `{sport_id}`).
  String get rates => '$root/rates';

  /// Date chips + available start slots (POST).
  String get availability => '$root/availability';

  /// Eligible referee discovery, paging and sorting (POST JSON body).
  String get search => '$root/search';

  /// Named DIRECT referee availability and price (POST).
  String slotQuote(Object refereeId) => '$root/$refereeId/slot-quote';

  /// Public referee profile, ratings, certification, rates (POST).
  String profile(Object refereeId) => '$root/$refereeId/profile';

  /// Visible verified review history (GET, paginated).
  String reviews(Object refereeId) => '$root/$refereeId/reviews';

  /// Previously accepted referees (GET; history, not availability).
  String get lastAssigned => '$root/last-assigned';

  /// Current server-calculated price and eligibility (POST).
  String get quote => '$root/quote';

  String get bookings => '$root/bookings';
  String booking(Object bookingId) => '$root/bookings/$bookingId';
  String payWallet(Object bookingId) => '$root/bookings/$bookingId/pay-wallet';
  String payments(Object bookingId) => '$root/bookings/$bookingId/payments';
  String assignMatch(Object bookingId) =>
      '$root/bookings/$bookingId/assign-match';
  String session(Object bookingId) => '$root/bookings/$bookingId/session';
  String sessionOtp(Object bookingId) =>
      '$root/bookings/$bookingId/session/otp';
  String sessionEnd(Object bookingId) =>
      '$root/bookings/$bookingId/session/end';
  String cancel(Object bookingId) => '$root/bookings/$bookingId/cancel';
  String extensionQuote(Object bookingId) =>
      '$root/bookings/$bookingId/extension-quote';
  String extend(Object bookingId) => '$root/bookings/$bookingId/extend';
  String review(Object bookingId) => '$root/bookings/$bookingId/review';
}

class CommonApiEndpoints {
  CommonApiEndpoints._();

  String get upload => '/v1/common/upload';
}

class AuthApiEndpoints {
  const AuthApiEndpoints(this.role);

  final SportoAppRole role;

  String get sendOtp => '/v1/${role.path}/send-otp';
  String get verifyOtp => '/v1/${role.path}/verify-otp';
  String get logout => '/v1/${role.path}/logout';
}

class PartnerProfileApiEndpoints {
  PartnerProfileApiEndpoints._();

  String get profile => '/v1/partner/profile';
}

class PartnerSportsApiEndpoints {
  PartnerSportsApiEndpoints._();

  String get available => '/v1/partner/sports/available';
  String get selected => '/v1/partner/sports';
  String byId(Object partnerSportId) => '/v1/partner/sports/$partnerSportId';
}

class PartnerDocumentsApiEndpoints {
  PartnerDocumentsApiEndpoints._();

  String get documents => '/v1/partner/documents';
  String byId(Object partnerDocumentId) =>
      '/v1/partner/documents/$partnerDocumentId';
}

class PartnerApplicationApiEndpoints {
  PartnerApplicationApiEndpoints._();

  String get application => '/v1/partner/application';
  String get submit => '/v1/partner/submit';
}

class PartnerRefereeApiEndpoints {
  PartnerRefereeApiEndpoints._();

  /// Global referee directory. The old `/v1/partner/referees` path was
  /// removed server-side (verified live: 404) when the partner referee
  /// APIs moved under `/v1/partner/referee` (MD06).
  String get referees => '/v1/partner/referee/directory';
}

class PartnerTournamentApiEndpoints {
  PartnerTournamentApiEndpoints._();

  String get types => '/v1/partner/tournaments/types';
  String get sports => '/v1/partner/tournaments/sports';
  String formats(Object sportId) =>
      '/v1/partner/tournaments/sports/$sportId/formats';
  String get formConfig => '/v1/partner/tournaments/form-config';
  String get prizeCategories => '/v1/partner/tournaments/prize-categories';
  String get drafts => '/v1/partner/tournaments/';
  String byId(Object tournamentId) => '/v1/partner/tournaments/$tournamentId';
  String rules(Object tournamentId) =>
      '/v1/partner/tournaments/$tournamentId/rules';
  String venues(Object tournamentId) =>
      '/v1/partner/tournaments/$tournamentId/venues';
  String venueById(Object tournamentId, Object venueId) =>
      '/v1/partner/tournaments/$tournamentId/venues/$venueId';
  String budget(Object tournamentId) =>
      '/v1/partner/tournaments/$tournamentId/budget';
  String review(Object tournamentId) =>
      '/v1/partner/tournaments/$tournamentId/review';
  String submit(Object tournamentId) =>
      '/v1/partner/tournaments/$tournamentId/submit';
  String matches(Object tournamentId) =>
      '/v1/partner/tournaments/$tournamentId/matches';
  String matchById(Object tournamentId, Object matchId) =>
      '/v1/partner/tournaments/$tournamentId/matches/$matchId';
  // NOTE: Postman still lists `/tournaments/{id}/matches/referees`, but the
  // live backend currently routes that through `{matchId}` and returns 500.
  // The old `/v1/partner/referees` route was removed (404 live) when the
  // partner referee APIs moved under `/v1/partner/referee` (MD06); the
  // canonical eligible-referee list is the global directory.
  String eligibleReferees(Object tournamentId) =>
      '/v1/partner/referee/directory';
  String matchReferees(Object tournamentId, Object matchId) =>
      '/v1/partner/tournaments/$tournamentId/matches/$matchId/referees';
  String matchRefereeAssignment(
    Object tournamentId,
    Object matchId,
    Object assignmentId,
  ) =>
      '/v1/partner/tournaments/$tournamentId/matches/$matchId/referees/$assignmentId';
  String matchSessionOtp(Object tournamentId, Object matchId) =>
      '/v1/partner/tournaments/$tournamentId/matches/$matchId/session/otp';
}
