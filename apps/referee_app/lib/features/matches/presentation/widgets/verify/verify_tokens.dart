// Tokens and formatting helpers for the rebuilt Verify Teams / Start Match
// screens (Figma `redesign/full_refree_figma`, screens 18/21/28/31/32/50/51/52).
//
// Values mirror `redesign/full_refree_figma/tokens/tokens.css` and the exact
// node styles in the exported screen JSON. Nothing here fabricates data: the
// formatters only render fields returned by the Referee API.
import 'package:flutter/material.dart';

abstract final class VerifyColors {
  static const background = Color(0xFF090C10);
  static const card = Color(0xFF12161C);
  static const cardRaised = Color(0xFF1C2026);
  static const white = Color(0xFFFFFFFF);
  static const muted = Color(0xFFA0A0A0);

  // Figma token #666666 is only 2.85:1 on the raised card surface; lifted to
  // #8A8A8A (4.74:1 on #1C2026, 5.68:1 on #090C10) to meet WCAG AA for small
  // labels while keeping the same subdued hierarchy.
  static const faint = Color(0xFF8A8A8A);
  static const divider = Color(0xFFAAAAAA);

  static const green = Color(0xFF2BB673);
  static const greenBright = Color(0xFF99FFA3);
  static const greenBrightEnd = Color(0xFF68EE76);
  static const amber = Color(0xFFF4B41A);
  static const amberDeep = Color(0xFFED7B00);
  static const gold = Color(0xFFFFD572);
  static const goldEnd = Color(0xFFFEBD38);
  static const blue = Color(0xFF7AD3FF);
  static const blueEnd = Color(0xFF4FBAF0);
  static const pink = Color(0xFFFF58DD);
  static const pinkEnd = Color(0xFFDC65AC);
  static const orange = Color(0xFFFF9364);
  static const orangeEnd = Color(0xFFF25F33);
  static const red = Color(0xFFFE6C6C);
  static const redEnd = Color(0xFFFE464B);
  static const disabled = Color(0xFF373435);
  static const disabledText = Color(0xFF8A8A8A);
  static const disabledSurface = Color(0x33373435);
  static const error = Color(0xFFFE464B);
}

abstract final class VerifyGradients {
  static const greenText = LinearGradient(
    colors: [VerifyColors.greenBright, VerifyColors.greenBrightEnd],
  );
  static const blueText = LinearGradient(
    colors: [VerifyColors.blue, VerifyColors.blueEnd],
  );
  static const pinkText = LinearGradient(
    colors: [VerifyColors.pink, VerifyColors.pinkEnd],
  );
  static const goldText = LinearGradient(
    colors: [VerifyColors.gold, VerifyColors.goldEnd],
  );
  static const orangeText = LinearGradient(
    colors: [VerifyColors.orange, VerifyColors.orangeEnd],
  );
  static const redText = LinearGradient(
    colors: [VerifyColors.red, VerifyColors.redEnd],
  );
  static const primaryButton = LinearGradient(
    colors: [VerifyColors.amberDeep, Color(0xFFCF9E24)],
  );

  // Washes at the exact Figma fill opacities.
  static const pinkWash = LinearGradient(
    colors: [Color(0x1AFF58DD), Color(0x1ADC65AC)],
  );
  static const blueWash = LinearGradient(
    colors: [Color(0x0F7AD3FF), Color(0x0F4FBAF0)],
  );
  static const blueWashFaint = LinearGradient(
    colors: [Color(0x1F7AD3FF), Color(0x1F4FBAF0)],
  );
  static const greenWash = LinearGradient(
    colors: [Color(0x0D2BB673), Color(0x0D2BB673)],
  );
  static const goldWash = LinearGradient(
    colors: [Color(0x0FFFD572), Color(0x0FFEBD38)],
  );
  static const redWash = LinearGradient(
    colors: [Color(0x0DFE6C6C), Color(0x0DFE464B)],
  );
  static const locationWash = LinearGradient(
    colors: [
      Color(0x1F00D816),
      Color(0x334FBAF0),
      Color(0x1FFEBD38),
    ],
  );
  static const blueBorder = LinearGradient(
    colors: [Color(0x337AD3FF), Color(0x004FBAF0)],
  );
  static const headerWash = LinearGradient(
    colors: [Color(0x337AD3FF), Color(0x004FBAF0)],
  );
}

TextStyle verifyText({
  double size = 14,
  FontWeight weight = FontWeight.w500,
  Color color = VerifyColors.white,
  double? height,
  double letterSpacing = 0,
}) =>
    TextStyle(
      fontFamily: 'packages/ui_kit/Quicksand',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );

class VerifyGradientText extends StatelessWidget {
  final String text;
  final Gradient gradient;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const VerifyGradientText(
    this.text, {
    super.key,
    required this.gradient,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient
          .createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
      child: Text(
        text,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        style: (style ?? verifyText()).copyWith(color: Colors.white),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Formatters (pure, deterministic)
// ---------------------------------------------------------------------------

/// Countdown clock clamped at 0. `MM:SS`, or `HH:MM:SS` when >= 1 hour.
String formatCountdown(int seconds) {
  final safe = seconds < 0 ? 0 : seconds;
  final hours = safe ~/ 3600;
  final minutes = (safe % 3600) ~/ 60;
  final secs = safe % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = secs.toString().padLeft(2, '0');
  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
  }
  return '$mm:$ss';
}

/// `02:00 hr` style compact hour duration from whole minutes.
String? formatDurationHrCompact(int? minutes) {
  if (minutes == null || minutes < 0) return null;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} hr';
}

/// `02:30:00 mins` style total duration from whole minutes.
String? formatTotalDurationMinutes(int? minutes) {
  if (minutes == null || minutes < 0) return null;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return '${h.toString().padLeft(2, '0')}:'
      '${m.toString().padLeft(2, '0')}:00 mins';
}

/// `2 hr 0 min` style duration from whole minutes.
String? formatDurationLabel(int? minutes) {
  if (minutes == null || minutes < 0) return null;
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m min';
  return '$h hr $m min';
}

int? minutesBetweenIso(String? startIso, String? endIso) {
  final start = DateTime.tryParse(startIso?.trim() ?? '');
  final end = DateTime.tryParse(endIso?.trim() ?? '');
  if (start == null || end == null) return null;
  final minutes = end.difference(start).inMinutes;
  return minutes > 0 ? minutes : null;
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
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

/// `Mon, 13 Oct`.
String formatVerifyDate(DateTime? date) {
  if (date == null) return '—';
  return '${_weekdays[date.weekday - 1]}, ${date.day} ${_months[date.month - 1]}';
}

/// `5:00 PM`.
String formatVerifyTime(DateTime? date) {
  if (date == null) return '—';
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '$hour:${date.minute.toString().padLeft(2, '0')} $period';
}

/// Reads the wall-clock `HH:MM` inside an ISO string without converting zones
/// (used for API fields that explicitly end in the booking timezone offset).
String? _wallClockTime(DateTime? parsed, String? raw) {
  final iso = raw?.trim() ?? '';
  if (iso.isEmpty) return null;
  final tIndex = iso.indexOf('T');
  if (tIndex != -1 && iso.length >= tIndex + 6) {
    final hhmm = iso.substring(tIndex + 1, tIndex + 6);
    final parts = hhmm.split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        return _formatHm(hour, minute);
      }
    }
  }
  if (parsed != null) {
    final local = parsed.toLocal();
    return _formatHm(local.hour, local.minute);
  }
  return null;
}

String _formatHm(int hour24, int minute) {
  final hour = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  return '$hour:${minute.toString().padLeft(2, '0')} $period';
}

/// Formats a time from a local ISO timestamp (wall clock preserved) or a UTC
/// ISO timestamp converted to device local time.
String? formatIsoTime(String? iso, {String? localIso}) {
  final localText = localIso?.trim() ?? '';
  if (localText.isNotEmpty) {
    return _wallClockTime(DateTime.tryParse(localText), localText);
  }
  final text = iso?.trim() ?? '';
  if (text.isEmpty) return null;
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return null;
  return _formatHm(parsed.toLocal().hour, parsed.toLocal().minute);
}

DateTime? parseApiDate(String? iso) {
  final text = iso?.trim() ?? '';
  if (text.isEmpty) return null;
  return DateTime.tryParse(text);
}

/// Seconds until an exclusive deadline based on the returned server snapshot.
int? secondsUntilIso(String? deadlineIso, String? serverTimeIso) {
  final deadline = DateTime.tryParse(deadlineIso?.trim() ?? '');
  final server = DateTime.tryParse(serverTimeIso?.trim() ?? '');
  if (deadline == null || server == null) return null;
  return deadline.difference(server).inSeconds;
}

/// Neutral, non-accusatory copy for extension review reasons. Never implies a
/// refund or cancellation unless the server confirms it through status fields.
String? extensionReviewMessage(String? reason) {
  switch (reason?.trim().toUpperCase()) {
    case 'MISSED_START_WINDOW':
      return 'The extension start window was missed. Review is required.';
    case 'INCONSISTENT_SERVICE_EVIDENCE':
      return 'Service records need review before the extension can start.';
    case 'PARENT_INVALID':
      return 'The original booking is not eligible for this extension.';
    case 'CHILD_PAYMENT_INVALID':
      return 'The extension payment could not be validated.';
    default:
      return null;
  }
}

/// Neutral read-only copy for `original_start_review_reason` on booking cards
/// and session state. Never assigns fault or implies a refund.
String? originalServiceReviewMessage(String? reason) {
  switch (reason?.trim().toUpperCase()) {
    case 'SERVICE_NOT_STARTED':
      return 'Service not started - review required.';
    case 'INCONSISTENT_BOOKING_EVIDENCE':
      return 'Booking records need review.';
    default:
      return null;
  }
}
