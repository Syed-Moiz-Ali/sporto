import 'package:flutter/material.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

enum TournamentListTab {
  applications,
  approved,
  draft,
  live,
  upcoming,
  completed,
  rejected,
}

extension TournamentListTabX on TournamentListTab {
  String get label => switch (this) {
        TournamentListTab.applications => 'Applications',
        TournamentListTab.approved => 'Approved',
        TournamentListTab.draft => 'Draft',
        TournamentListTab.live => 'Live',
        TournamentListTab.upcoming => 'Upcoming',
        TournamentListTab.completed => 'Completed',
        TournamentListTab.rejected => 'Rejected',
      };

  Color color(SportoTournamentTokens t) => switch (this) {
        TournamentListTab.applications => t.underReview,
        TournamentListTab.approved => t.green,
        TournamentListTab.draft => t.draft,
        TournamentListTab.live => t.live,
        TournamentListTab.upcoming => t.upcoming,
        TournamentListTab.completed => t.completed,
        TournamentListTab.rejected => t.red,
      };
}

bool tournamentMatchesTab(
  PartnerTournamentResponse tournament,
  TournamentListTab tab,
) {
  final approval = tournament.approvalStatus;
  return switch (tab) {
    TournamentListTab.applications => approval == 2,
    TournamentListTab.approved => approval == 4,
    TournamentListTab.draft => tournament.status == 1 && approval != 2,
    TournamentListTab.live => tournament.status == 6,
    TournamentListTab.upcoming =>
      tournament.status >= 2 && tournament.status <= 5,
    TournamentListTab.completed => tournament.status == 7,
    TournamentListTab.rejected =>
      approval == 5 || tournament.status == 8 || tournament.status == 9,
  };
}

int tournamentCountFor(
  List<PartnerTournamentResponse> tournaments,
  TournamentListTab tab,
) =>
    tournaments.where((t) => tournamentMatchesTab(t, tab)).length;

bool _hasChangesRequested(PartnerTournamentResponse t) {
  if (t.approvalStatus != 2) return false;
  final text = '${t.description ?? ''}'.toLowerCase();
  return text.contains('change') || text.contains('revision');
}

String tournamentStatusLabel(PartnerTournamentResponse t) {
  final approval = t.approvalStatus;
  if (_hasChangesRequested(t)) return 'Changes Requested';
  if (approval == 2) return 'Under Review';
  if (approval == 5) return 'Rejected';
  return switch (t.status) {
    1 => 'Draft',
    2 => 'Upcoming',
    3 => 'Registration Open',
    4 => 'Registration Closed',
    5 => 'Check In',
    6 => 'Live Now',
    7 => 'Completed',
    8 => 'Cancelled',
    9 => 'Archived',
    _ => t.workflowStatus.label,
  };
}

Color tournamentStatusColor(
  PartnerTournamentResponse t,
  SportoTournamentTokens tokens,
) {
  final approval = t.approvalStatus;
  if (_hasChangesRequested(t)) return tokens.changesRequested;
  if (approval == 2) return tokens.underReview;
  if (approval == 5) return tokens.red;
  return switch (t.status) {
    1 => tokens.draft,
    2 || 3 || 4 || 5 => tokens.upcoming,
    6 => tokens.live,
    7 => tokens.completed,
    8 => tokens.red,
    9 => tokens.dim,
    _ => tokens.muted,
  };
}

/// Gradient of the status badge on the tournament list card.
///
/// Values come from the export (screens 09/14/36): pending = orange,
/// under review = gold, live/rejected = red, completed = blue.
Gradient tournamentStatusGradient(
  SportoTournamentTokens t,
  PartnerTournamentResponse tournament,
) {
  final approval = tournament.approvalStatus;
  if (approval == 5 || tournament.status == 8 || tournament.status == 9) {
    return t.redPillGradient;
  }
  if (approval == 2) {
    return _hasChangesRequested(tournament)
        ? t.orangePillGradient
        : t.goldPillGradient;
  }
  return switch (tournament.status) {
    6 => t.redPillGradient,
    7 => t.bluePillGradient,
    8 || 9 => t.redPillGradient,
    _ => t.orangePillGradient,
  };
}

/// Short badge label of the tournament list card (export 09/14/36).
///
/// The badge carries the coarse state (`Upcoming`, `Live Now`, `Completed`,
/// `Rejected`, `Cancelled`, `Draft`, `Under Review`) while the card body shows
/// the finer status (`Registration Open`, `Registration Closed`, ...).
String tournamentBadgeLabel(PartnerTournamentResponse t) {
  final approval = t.approvalStatus;
  if (approval == 5) return 'Rejected';
  if (approval == 2) return 'Under Review';
  return switch (t.status) {
    1 => 'Draft',
    6 => 'Live Now',
    7 => 'Completed',
    8 => 'Cancelled',
    9 => 'Cancelled',
    _ => 'Upcoming',
  };
}

/// `₹400 entry` from `registration_fee`; null when the API has no fee.
String? tournamentEntryLabel(PartnerTournamentResponse tournament) {
  final fee = tournament.registrationFee?.trim();
  if (fee == null || fee.isEmpty) return null;
  return '${formatCurrency(fee)} entry';
}

/// `₹25,000 prize` from `total_prize_money`; null when the API has none.
String? tournamentPrizeLabel(PartnerTournamentResponse tournament) {
  final prize = tournament.totalPrizeMoney?.trim();
  if (prize == null || prize.isEmpty) return null;
  return '${formatCurrency(prize)} prize';
}

/// Strip date used by the detail/venue headers: `05 Aug 2026, 9:00 AM`
/// (export 06/13; the hour is not zero-padded).
String formatTournamentStripDate(String? raw, {String fallback = '--'}) {
  if (raw == null || raw.isEmpty) return fallback;
  try {
    final dt = DateTime.parse(raw).toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day.toString().padLeft(2, '0')} '
        '${months[dt.month - 1]} ${dt.year}, $hour:$minute $period';
  } catch (_) {
    return raw;
  }
}

String formatTournamentDate(String? raw, {String fallback = '--'}) {
  if (raw == null || raw.isEmpty) return fallback;
  try {
    final dt = DateTime.parse(raw).toLocal();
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
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}, '
        '${hour.toString().padLeft(2, '0')}:$minute $period';
  } catch (_) {
    return raw;
  }
}

String formatTournamentDay(String? raw, {String fallback = '--'}) {
  if (raw == null || raw.isEmpty) return fallback;
  try {
    final dt = DateTime.parse(raw).toLocal();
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
    return '${dt.day.toString().padLeft(2, '0')} '
        '${months[dt.month - 1]} ${dt.year}';
  } catch (_) {
    return raw;
  }
}

String tournamentCode(PartnerTournamentResponse tournament) {
  final code = tournament.code?.trim();
  if (code != null && code.isNotEmpty) return code;
  return 'TA-2026-${tournament.id.toString().padLeft(4, '0')}';
}

String tournamentVenueLabel(PartnerTournamentResponse tournament) {
  if (tournament.tournamentVenues.isEmpty) return 'Venue not set';
  final venue = tournament.tournamentVenues.first;
  return venue.venueName;
}

String tournamentLocationLabel(PartnerTournamentResponse tournament) {
  if (tournament.tournamentVenues.isEmpty) return '';
  return tournament.tournamentVenues.first.location ?? '';
}

String tournamentSportLabel(PartnerTournamentResponse tournament) =>
    tournament.sport?.name ?? 'Sport';

String formatCurrency(String? raw, {String fallback = '₹0'}) {
  if (raw == null || raw.trim().isEmpty) return fallback;
  final numeric = double.tryParse(raw.replaceAll(RegExp(r'[^0-9.]'), ''));
  if (numeric == null) return raw;
  return '₹${_groupThousands(numeric.round())}';
}

String formatCurrencyValue(num value) => '₹${_groupThousands(value.round())}';

String _groupThousands(int value) {
  final text = value.abs().toString();
  if (text.length <= 3) return value < 0 ? '-$text' : text;
  final last3 = text.substring(text.length - 3);
  var rest = text.substring(0, text.length - 3);
  final chunks = <String>[];
  while (rest.length > 2) {
    chunks.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) chunks.insert(0, rest);
  final joined = '${chunks.join(',')},$last3';
  return value < 0 ? '-$joined' : joined;
}

