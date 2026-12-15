import 'package:referee_data/referee_data.dart';

/// Strict raw-field extraction for Home cards.
///
/// Unlike the legacy shared helpers, these return an empty string when the
/// API did not provide a value. Nothing is fabricated for display.
String homeSport(RefereeMatchResponse match) {
  final rawSport = match.raw['sport'] ?? match.raw['sport_name'];
  if (rawSport is Map) {
    final name = rawSport['name']?.toString().trim() ?? '';
    if (name.isNotEmpty) return name;
  }
  final direct = match.raw['sport_name']?.toString().trim() ?? '';
  return direct;
}

String homeCode(RefereeMatchResponse match) {
  for (final value in [
    match.raw['match_code'],
    match.matchNumber,
    match.raw['fixture_code'],
    match.raw['code'],
  ]) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return '';
}

/// Strict request flag reader for Home cards. Null stays null (never allowed).
bool? homeBookingFlag(RefereeMatchResponse match, String key) {
  for (final map in [
    match.raw,
    match.raw['booking'] is Map
        ? Map<String, dynamic>.from(match.raw['booking'] as Map)
        : const <String, dynamic>{},
    match.raw['match'] is Map
        ? Map<String, dynamic>.from(match.raw['match'] as Map)
        : const <String, dynamic>{},
    match.raw['assignment'] is Map
        ? Map<String, dynamic>.from(match.raw['assignment'] as Map)
        : const <String, dynamic>{},
  ]) {
    if (!map.containsKey(key)) continue;
    final value = map[key];
    if (value is bool) return value;
    final text = value?.toString().trim().toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
  }
  return null;
}
