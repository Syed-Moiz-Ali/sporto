import 'package:referee_data/referee_data.dart';

import '../before_toss_widgets.dart';
import 'verify_captain_otp.dart';

/// Extracts only real, server-provided identity and roster fields from a match
/// response. Never falls back to sample names/numbers.
String? _string(Object? value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty || text == 'null') return null;
  return text;
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map) return Map<String, dynamic>.from(value);
  return const {};
}

List<Map<String, dynamic>> _maps(Object? value) {
  if (value is List) {
    return value.whereType<Map>().map(Map<String, dynamic>.from).toList();
  }
  return const [];
}

/// Ordered candidate maps where match detail fields can live.
Iterable<Map<String, dynamic>> _rawLayers(
    RefereeMatchResponse? response) sync* {
  if (response == null) return;
  yield response.raw;
  yield _map(response.raw['match']);
  yield _map(response.raw['booking']);
  yield _map(response.raw['assignment']);
}

String? verifyCustomerName(
  RefereeMatchResponse? response,
  BeforeTossMatch? display,
) {
  for (final layer in _rawLayers(response)) {
    final bookedBy = layer['booked_by'];
    final name = _string(bookedBy is Map
        ? bookedBy['display_name'] ?? bookedBy['name'] ?? bookedBy['full_name']
        : bookedBy);
    final direct = _string(
      layer['customer_name'] ??
          layer['booked_by_name'] ??
          layer['user_name'] ??
          layer['requester_name'] ??
          name,
    );
    if (direct != null) return direct;
  }
  return null;
}

String? verifyCustomerPhone(RefereeMatchResponse? response) {
  for (final layer in _rawLayers(response)) {
    final bookedBy = _map(layer['booked_by']);
    final phone = _string(
      layer['customer_phone'] ??
          layer['customer_mobile'] ??
          layer['booked_by_mobile'] ??
          layer['booked_by_phone'] ??
          layer['mobile_number'] ??
          layer['phone'] ??
          bookedBy['mobile_number'] ??
          bookedBy['phone'],
    );
    if (phone != null) return phone;
  }
  return null;
}

String? verifyDistanceLabel(RefereeMatchResponse? response) {
  for (final layer in _rawLayers(response)) {
    for (final key in const ['distance_km', 'distance']) {
      final value = layer[key];
      final number =
          value is num ? value.toDouble() : double.tryParse('${value ?? ''}');
      if (number != null && number >= 0) {
        return '${number.toStringAsFixed(1)} km';
      }
    }
  }
  return null;
}

String? verifyTournamentTitle(
  RefereeMatchResponse? response,
  BeforeTossMatch? display, {
  bool allowDisplayFallback = true,
}) {
  if (response != null) {
    final direct = _string(response.tournamentName);
    if (direct != null) return direct;
    for (final layer in _rawLayers(response)) {
      final nested = _map(layer['tournament']);
      final title = _string(
        layer['tournament_name'] ?? layer['competition_name'] ?? nested['name'],
      );
      if (title != null) return title;
    }
    if (!allowDisplayFallback) return null;
  }
  final fallback = _string(display?.tournament);
  if (fallback == 'Tournament') return null;
  return fallback;
}

String? verifyVenue(
  RefereeMatchResponse? response,
  BeforeTossMatch? display, {
  bool allowDisplayFallback = true,
}) {
  if (response != null) {
    final direct = _string(response.venueName);
    if (direct != null) return direct;
    for (final layer in _rawLayers(response)) {
      final venue = _map(layer['venue']);
      final name = _string(
        layer['venue_name'] ?? venue['name'] ?? venue['venue_name'],
      );
      if (name != null) return name;
    }
    if (!allowDisplayFallback) return null;
  }
  return _string(display?.venue);
}

String? verifyLocation(
  RefereeMatchResponse? response,
  BeforeTossMatch? display, {
  bool allowDisplayFallback = true,
}) {
  if (response != null) {
    final direct = _string(response.location);
    if (direct != null) return direct;
    for (final layer in _rawLayers(response)) {
      final venue = _map(layer['venue']);
      final location = _string(
        layer['location'] ??
            venue['location'] ??
            venue['address'] ??
            venue['venue_address'],
      );
      if (location != null) return location;
    }
    if (!allowDisplayFallback) return null;
  }
  return _string(display?.location);
}

Map<String, dynamic> _teamMapForSlot(
  RefereeMatchResponse? response,
  String slot,
) {
  final isA = slot.toUpperCase() == RefereeCaptainSlots.a;
  for (final layer in _rawLayers(response)) {
    final participants = _map(layer['participants']);
    final candidates = [
      participants[isA ? 'team_a' : 'team_b'],
      layer[isA ? 'team_a' : 'team_b'],
      if (isA) layer['team1'] else layer['team2'],
      if (isA) layer['home_team'] else layer['away_team'],
      _map(layer['teams'])[isA ? 'A' : 'B'],
    ];
    for (final candidate in candidates) {
      final map = _map(candidate);
      if (map.isNotEmpty) return map;
    }
    final teams = _maps(layer['teams']);
    if (teams.length >= 2) {
      return teams[isA ? 0 : 1];
    }
  }
  return const {};
}

/// Real captain display name for the given slot if the server provided one.
String? verifyCaptainName({
  required RefereeMatchResponse? response,
  required BeforeTossMatch? display,
  required String slot,
}) {
  final roster = verifyRosterForSlot(response, slot);
  for (final player in roster) {
    if (player.isCaptain) return player.name;
  }
  final isA = slot.toUpperCase() == RefereeCaptainSlots.a;
  for (final layer in _rawLayers(response)) {
    final fromKeys = _string(
      isA
          ? layer['team_a_captain'] ?? layer['captain_a_name']
          : layer['team_b_captain'] ?? layer['captain_b_name'],
    );
    if (fromKeys != null) return fromKeys;
    final team = _teamMapForSlot(response, slot);
    final captain = team['captain'];
    final captainName = _string(
      captain is Map ? captain['name'] ?? captain['display_name'] : captain,
    );
    if (captainName != null) return captainName;
    final captainObject = _map(team['captain']);
    if (captainObject.isNotEmpty) {
      final name = _string(captainObject['name']);
      if (name != null) return name;
    }
  }
  if (display != null) {
    final fallback = isA ? display.player1Name : display.player2Name;
    final clean = _string(fallback);
    if (clean != null) return clean;
  }
  return null;
}

/// Real roster rows if the match payload includes them; otherwise empty.
List<VerifyRosterPlayer> verifyRosterForSlot(
  RefereeMatchResponse? response,
  String slot,
) {
  final team = _teamMapForSlot(response, slot);
  final rawPlayers = team['members'] ??
      team['players'] ??
      team['roster'] ??
      team['playing_xi'] ??
      team['playing_11'];
  final players = _maps(rawPlayers);
  final result = <VerifyRosterPlayer>[];
  for (final player in players) {
    final user = _map(player['user'] ?? player['player']);
    final name = _string(
      player['name'] ??
          player['player_name'] ??
          user['name'] ??
          user['full_name'] ??
          player['display_name'],
    );
    if (name == null) continue;
    final role = (_string(player['role'] ?? user['role']) ?? '').toLowerCase();
    final isCaptain = player['is_captain'] == true ||
        player['is_captain']?.toString() == '1' ||
        role.contains('captain');
    final isLibero = player['is_libero'] == true || role.contains('libero');
    result.add(
      VerifyRosterPlayer(name, isCaptain: isCaptain, isLibero: isLibero),
    );
  }
  return result;
}

String verifySessionStatusLabel({
  required RefereeMatchSessionResponse? readiness,
  required RefereeBookingSessionResponse? bookingSession,
  required RefereeMatchResponse? match,
}) {
  final bookingStatus = bookingSession?.bookingStatus?.toUpperCase();
  if (bookingStatus == 'EXPIRED') return 'Expired';
  if (bookingStatus == 'CANCELLED') return 'Cancelled';
  if (bookingStatus == 'COMPLETED') return 'Completed';
  if (bookingStatus == 'ONGOING' ||
      bookingSession?.isStarted == true ||
      readiness?.isStarted == true) {
    return 'Ongoing';
  }
  if (match?.isCompleted == true) return 'Completed';
  if (match?.isLive == true) return 'Ongoing';
  return 'Upcoming';
}

String verifyMatchStatusLabel(
    {required bool started, RefereeMatchResponse? match}) {
  if (started) return 'Ongoing';
  if (match?.isCompleted == true) return 'Completed';
  if (match?.isLive == true) return 'Ongoing';
  return 'Upcoming';
}

/// Human-readable message from an API failure (`SportoApiException.toString()`
/// appends the HTTP code; the server message itself is what the referee needs).
String verifyErrorMessage(Object error) {
  return error.toString().replaceFirst(RegExp(r'\s*\(HTTP \d+\)$'), '').trim();
}
