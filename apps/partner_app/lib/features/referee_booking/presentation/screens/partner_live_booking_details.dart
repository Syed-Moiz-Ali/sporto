import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';
import '../../application/booking_bloc.dart';
import '../widgets/booking_details_payment_block.dart';
import '../widgets/booking_details_referee_header.dart';
import '../widgets/booking_details_schedule_card.dart';
import '../widgets/booking_details_ticket_card.dart';
import '../widgets/details_flow/pf_buttons.dart';
import '../widgets/details_flow/pf_end_session_card.dart';
import '../widgets/details_flow/pf_session_ended_banner.dart';
import '../widgets/details_flow/pf_start_otp_card.dart';
import '../widgets/details_flow/pf_status_pill.dart';

/// Live partner booking details backed by the referee-booking APIs.
///
/// Layout follows Figma 39 (upcoming) / 40 (OTP issued) / 42 (ongoing) /
/// 56 (completed) at 390pt: purple referee card, gold schedule card,
/// optional OTP card, olive tournament + location ticket, Payment block,
/// then the state actions. Every visible value comes from the
/// [PartnerBooking] model/raw payload; fields the API did not send are
/// omitted rather than invented.
///
/// All live behaviour is preserved exactly: start/toss OTP issue,
/// owner-ended session (`session/end`), assign-match dialog,
/// cancel-with-reason dialog, and wallet payment
/// (`payPartnerBookingWallet`). Extend Booking navigates to the existing
/// payment-extension route. There is no rebook flow in the app today
/// (Figma 36 is a title graphic only), so completed bookings show no
/// rebook action instead of a fabricated one.
class PartnerLiveBookingDetails extends StatefulWidget {
  final String bookingId;

  /// Test seam: defaults to the composition-root remote data source.
  final PartnerRemoteDataSource? remote;

  const PartnerLiveBookingDetails({
    super.key,
    required this.bookingId,
    this.remote,
  });

  @override
  State<PartnerLiveBookingDetails> createState() =>
      _PartnerLiveBookingDetailsState();
}

class _PartnerLiveBookingDetailsState extends State<PartnerLiveBookingDetails> {
  PartnerRemoteDataSource get _remote =>
      widget.remote ?? DependencyInjector.instance.partnerRemoteDataSource;

  late Future<PartnerBooking> _future;
  PartnerBookingSessionOtp? _otp;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = _remote.getPartnerBooking(widget.bookingId);
  }

  void _refresh() {
    setState(() {
      _future = _remote.getPartnerBooking(widget.bookingId);
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _issueOtp(String phase) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final otp = await _remote.issuePartnerBookingSessionOtp(
        widget.bookingId,
        phase: phase,
      );
      if (!mounted) return;
      setState(() => _otp = otp);
      _refresh();
    } catch (error) {
      if (!mounted) return;
      _snack('Unable to issue ${phase.toUpperCase()} OTP: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _endSession() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // `session/end` is the owner ending the verified service; it is not
      // an OTP phase. Start (and toss) OTP issuance keep their own path.
      await _remote.endPartnerBookingSession(widget.bookingId);
      _refresh();
      _snack('Session ended.');
    } catch (error) {
      if (!mounted) return;
      _snack('Unable to end session: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pay(PartnerBooking booking) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      // Wallet is the only implemented referee payment method; it debits
      // the partner payer wallet (requires a funded wallet).
      await _remote.payPartnerBookingWallet(
        widget.bookingId,
        idempotencyKey:
            'partner-pay-${widget.bookingId}-${DateTime.now().millisecondsSinceEpoch}',
      );
      _refresh();
      _snack('Payment verified. Finding a referee…');
    } catch (error) {
      if (!mounted) return;
      _snack('Payment failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(PartnerBooking booking) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _CancelReasonDialog(),
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await _remote.cancelPartnerBooking(widget.bookingId, reason);
      _refresh();
      _snack('Booking cancelled.');
    } catch (error) {
      if (!mounted) return;
      _snack('Unable to cancel: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _assignMatch(PartnerBooking booking) async {
    final values = await showDialog<_AssignMatchValues>(
      context: context,
      builder: (dialogContext) => const _AssignMatchDialog(),
    );
    if (values == null) return;
    final teamA = int.tryParse(values.teamA);
    final teamB = int.tryParse(values.teamB);
    final format = int.tryParse(values.format) ?? 1;
    if (teamA == null || teamB == null || teamA == teamB) {
      return;
    }
    setState(() => _busy = true);
    try {
      await _remote.assignBookingMatch(
        widget.bookingId,
        PartnerAssignMatchRequest(
          sportFormatId: format,
          teamIds: [teamA, teamB],
        ),
      );
      _refresh();
      _snack('Scoring match configured.');
    } catch (error) {
      if (!mounted) return;
      _snack('Unable to configure match: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copyOtp() async {
    final otp = _otp?.otp;
    if (otp == null || otp.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: otp));
    if (!mounted) return;
    _snack('OTP copied.');
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: const Color(0xFF090C10),
        appBar: SportoBookingAppBar(
          title: 'Booking Details',
          onBack: () => context.canPop() ? context.pop() : context.go('/'),
          actions: [
            IconButton(
              tooltip: 'Refresh booking details',
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: FutureBuilder<PartnerBooking>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const _DetailsSkeleton();
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return _ErrorView(
                message:
                    snapshot.error?.toString() ?? 'Unable to load the booking.',
                onRetry: _refresh,
              );
            }
            return _buildBody(snapshot.data!);
          },
        ),
      ),
    );
  }

  Widget _buildBody(PartnerBooking booking) {
    final layout = context.sportoLayout;
    final raw = booking.raw;
    final live = _LiveStatus.of(booking);
    final matchId = raw['match_id'];

    final refereeName = _firstText(raw, const [
      'referee_name',
      'selected_referee_name',
    ]);
    final sportName = _firstText(raw, const ['sport_name']);
    final startedAt = _firstDateTime(raw, const [
      'session_started_at',
      'actual_start_at',
      'started_at',
    ]);
    final endedAt = _firstDateTime(raw, const [
      'session_ended_at',
      'actual_end_at',
      'ended_at',
      'completed_at',
    ]);
    final remainingSeconds = _intValue(raw['remaining_seconds']);
    final serverTime = DateTime.tryParse(
      raw['server_time']?.toString() ?? '',
    );

    final scheduleDate = _dateLabel(
      _firstText(raw, const ['booking_date']) ??
          _firstText(raw, const ['scheduled_start_at']),
    );
    final scheduleTime = _timeLabel(
      _firstText(raw, const ['start_time']) ??
          _firstText(raw, const ['scheduled_start_at']),
    );
    final bookingValue = _bookingValue(raw);

    final venue = _firstText(raw, const ['venue_name']);
    final team = _firstText(raw, const ['team_name']);
    final tournament = _firstText(raw, const ['tournament_name']);
    final tournamentDate =
        _dateLabel(_firstText(raw, const ['tournament_date']));
    final location = _firstText(raw, const ['location']) ??
        _joinedText([
          _firstText(raw, const ['area']),
          _firstText(raw, const ['city']),
        ]);

    final currency = booking.currency;
    final refereeFee = _money(_firstText(raw, const ['referee_fee']), currency);
    final platformFee =
        _money(_firstText(raw, const ['platform_fee']), currency);
    final totalAmount = _money(
      booking.totalAmount ?? _firstText(raw, const ['total_amount']),
      currency,
    );
    final paid = live.isPaid;

    final sections = <Widget>[
      BookingDetailsRefereeHeader(
        referee: refereeName ?? '',
        sport: sportName,
        status: live.detailsStatus,
        pillOverride: PFStatusPill(label: live.pillLabel, kind: live.kind),
      ),
    ];

    if (live.isCompleted) {
      final startedLabel = startedAt == null ? null : _timeOfDay(startedAt);
      final endedLabel = endedAt == null ? null : _timeOfDay(endedAt);
      if (startedLabel != null || endedLabel != null) {
        sections.add(PFSessionEndedBanner(
          startedAtLabel: startedLabel,
          endedAtLabel: endedLabel,
        ));
      } else {
        sections.add(const _SuccessCard());
      }
    }

    if (booking.bookingNumber != null ||
        scheduleDate != null ||
        scheduleTime != null ||
        bookingValue != null ||
        live.isOngoing) {
      sections.add(BookingDetailsScheduleCard(
        refId: booking.bookingNumber ?? '#${booking.id}',
        date: scheduleDate,
        startTime: scheduleTime,
        bookingLabel: 'Booking',
        bookingValue: bookingValue,
        actualStart: live.isOngoing && startedAt != null
            ? _actualStartLabel(startedAt)
            : null,
      ));
    }

    if (_otp != null) {
      sections.add(PFStartOtpCard(
        phase: _otp!.phase ?? 'start',
        otp: _otp!.otp,
        delivery: _otp!.delivery,
        onCopy: _copyOtp,
      ));
    }

    if (venue != null ||
        team != null ||
        tournament != null ||
        tournamentDate != null ||
        location != null) {
      sections.add(BookingDetailsTicketCard(
        tournament: tournament,
        tournamentDate: tournamentDate,
        venue: venue,
        team: team,
        location: location,
      ));
    }

    if (booking.paymentStatus != null ||
        refereeFee != null ||
        platformFee != null ||
        totalAmount != null) {
      sections.add(BookingDetailsPaymentBlock(
        refereeFee: refereeFee,
        platformFee: platformFee,
        totalPaid: totalAmount,
        statusLabel: live.paymentLabel,
        statusColor: live.paymentColor(context),
        totalLabel: paid ? 'Total Paid' : 'Total Amount',
      ));
    }

    final actions = _buildActions(
      booking: booking,
      live: live,
      matchConfigured: matchId != null,
      startedAtLabel: startedAt == null ? null : _timeOfDay(startedAt),
      remainingSeconds: remainingSeconds,
      serverTime: serverTime,
    );
    if (actions != null) sections.add(actions);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        layout.space20,
        layout.space10,
        layout.space20,
        layout.space30,
      ),
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          sections[i],
          if (i != sections.length - 1) SizedBox(height: layout.space20),
        ],
      ],
    );
  }

  Widget? _buildActions({
    required PartnerBooking booking,
    required _LiveStatus live,
    required bool matchConfigured,
    required String? startedAtLabel,
    required int? remainingSeconds,
    required DateTime? serverTime,
  }) {
    final layout = context.sportoLayout;
    final busy = _busy;

    if (live.isTerminal) {
      return _TerminalCard(booking: booking, live: live);
    }

    final children = <Widget>[];
    void gap() {
      if (children.isNotEmpty) children.add(SizedBox(height: layout.space16));
    }

    if (live.isPendingPayment) {
      gap();
      children.add(Center(
        child: PFBlueCta(
          label: busy ? 'Processing…' : 'Pay Now',
          onTap: busy ? null : () => _pay(booking),
        ),
      ));
    } else if (live.isConfirmed) {
      gap();
      children.add(Center(
        child: PFBlueCta(
          label: 'Start Session',
          onTap: busy ? null : () => _issueOtp('start'),
        ),
      ));
      gap();
      children.add(Center(
        child: PFExtendBookingButton(
          width: 269,
          onTap: busy
              ? null
              : () => context.go(
                    '/book-referee/payment-extension?id=${widget.bookingId}',
                  ),
        ),
      ));
      if (!matchConfigured) {
        gap();
        children.add(PFSecondaryButton(
          label: 'Configure Scoring Match',
          icon: Icons.link_rounded,
          onTap: busy ? null : () => _assignMatch(booking),
        ));
      }
      gap();
      children.add(PFSecondaryButton(
        label: 'Issue Toss OTP',
        icon: Icons.casino_rounded,
        onTap: busy ? null : () => _issueOtp('toss'),
      ));
    } else if (live.isOngoing) {
      gap();
      children.add(PFExtendBookingButton(
        onTap: busy
            ? null
            : () => context.go(
                  '/book-referee/payment-extension?id=${widget.bookingId}',
                ),
      ));
      gap();
      children.add(PFEndSessionCard(
        onEnd: busy ? null : _endSession,
        startedAtLabel: startedAtLabel,
        remainingSeconds: remainingSeconds,
        serverTime: serverTime,
      ));
    } else if (live.isCompleted) {
      if (live.isPaid) {
        gap();
        children.add(PFSecondaryButton(
          label: 'Rate & Review',
          icon: Icons.star_rate_rounded,
          foregroundColor: const Color(0xFF7AD3FF),
          onTap: busy ? null : () => context.go('/bookings/review'),
        ));
      }
      // No rebook action: the app has no rebook navigation/state today
      // (see class doc). Deliberately omitted instead of faked.
    }

    if (live.canCancel) {
      gap();
      children.add(PFCancelPill(
        onTap: busy ? null : () => _cancel(booking),
      ));
    }

    if (children.isEmpty) return null;
    return Column(mainAxisSize: MainAxisSize.min, children: children);
  }
}

/// Honest lifecycle classification of a live booking.
class _LiveStatus {
  final String pillLabel;
  final PFStatusKind kind;
  final BookingDetailsStatus detailsStatus;
  final bool isConfirmed;
  final bool isPendingPayment;
  final bool isOngoing;
  final bool isCompleted;
  final bool isTerminal;
  final bool isPaid;
  final String paymentLabel;

  const _LiveStatus({
    required this.pillLabel,
    required this.kind,
    required this.detailsStatus,
    required this.isConfirmed,
    required this.isPendingPayment,
    required this.isOngoing,
    required this.isCompleted,
    required this.isTerminal,
    required this.isPaid,
    required this.paymentLabel,
  });

  bool get canCancel => isPendingPayment || isConfirmed || isOngoing;

  Color paymentColor(BuildContext context) {
    final tokens = context.sporto;
    if (isPaid) return tokens.accentGreen;
    final label = paymentLabel.toUpperCase();
    if (label.contains('FAIL') || label.contains('CANCEL')) {
      return const Color(0xFFFE464B);
    }
    if (label.contains('PENDING') || label.contains('DUE')) {
      return tokens.gold;
    }
    return tokens.muted;
  }

  static const _paidValues = {
    'PAID',
    'CONFIRMED',
    'FUNDED',
    'SUCCESS',
    'SUCCEEDED',
    'COMPLETED',
  };

  factory _LiveStatus.of(PartnerBooking booking) {
    final status = (booking.bookingStatus ?? '').trim().toUpperCase();
    final session =
        (booking.raw['session_status']?.toString() ?? '').trim().toUpperCase();
    final payment = (booking.paymentStatus ?? '').trim().toUpperCase();

    final isCompleted = status == 'COMPLETED';
    final isOngoing = status == 'ONGOING' || session == 'STARTED';
    final isConfirmed = status == 'CONFIRMED' && !isOngoing && !isCompleted;
    final isPendingPayment = status == 'PENDING_PAYMENT';
    final isCancelled = status == 'CANCELLED';
    final isExpired = status == 'EXPIRED';

    final (label, kind, details) = switch ((status, session)) {
      ('COMPLETED', _) => (
          'Completed',
          PFStatusKind.green,
          BookingDetailsStatus.completed,
        ),
      ('ONGOING', _) || (_, 'STARTED') => (
          'Ongoing',
          PFStatusKind.blue,
          BookingDetailsStatus.ongoing,
        ),
      ('CONFIRMED', _) => (
          'Confirmed',
          PFStatusKind.green,
          BookingDetailsStatus.upcoming,
        ),
      ('PENDING_PAYMENT', _) => (
          'Pending Payment',
          PFStatusKind.amber,
          BookingDetailsStatus.upcoming,
        ),
      ('CANCELLED', _) => (
          'Cancelled',
          PFStatusKind.red,
          BookingDetailsStatus.upcoming,
        ),
      ('EXPIRED', _) => (
          'Expired',
          PFStatusKind.red,
          BookingDetailsStatus.upcoming,
        ),
      _ => (
          _humanize(
              booking.displayStatus ?? booking.bookingStatus ?? 'Booking'),
          PFStatusKind.grey,
          BookingDetailsStatus.upcoming,
        ),
    };

    final isPaid = _paidValues.contains(payment);
    final paymentLabel = _paidValues.contains(payment)
        ? 'Confirmed'
        : payment.isEmpty
            ? ''
            : _humanize(payment);

    return _LiveStatus(
      pillLabel: label,
      kind: kind,
      detailsStatus: details,
      isConfirmed: isConfirmed,
      isPendingPayment: isPendingPayment,
      isOngoing: isOngoing,
      isCompleted: isCompleted,
      isTerminal: isCancelled || isExpired,
      isPaid: isPaid,
      paymentLabel: paymentLabel,
    );
  }
}

String _humanize(String raw) {
  final words =
      raw.trim().split(RegExp(r'[_\s]+')).where((w) => w.isNotEmpty).map((w) {
    final lower = w.toLowerCase();
    return lower.isEmpty
        ? lower
        : '${lower[0].toUpperCase()}${lower.substring(1)}';
  });
  return words.join(' ');
}

String? _firstText(Map<String, dynamic> raw, List<String> keys) {
  for (final key in keys) {
    final value = raw[key]?.toString().trim();
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}

String? _joinedText(List<String?> parts) {
  final present = parts.whereType<String>().where((p) => p.isNotEmpty).toList();
  return present.isEmpty ? null : present.join(', ');
}

int? _intValue(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _firstDateTime(Map<String, dynamic> raw, List<String> keys) {
  for (final key in keys) {
    final parsed = DateTime.tryParse(raw[key]?.toString() ?? '');
    if (parsed != null) return parsed;
  }
  return null;
}

const _monthNames = [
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

String _timeOfDay(DateTime value) {
  final local = value.toLocal();
  final hour12 = ((local.hour + 11) % 12) + 1;
  final suffix = local.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:${local.minute.toString().padLeft(2, '0')} $suffix';
}

String _actualStartLabel(DateTime value) {
  final local = value.toLocal();
  final now = DateTime.now();
  final time = _timeOfDay(local);
  final isToday = local.year == now.year &&
      local.month == now.month &&
      local.day == now.day;
  if (isToday) return 'Today, $time';
  return '${local.day} ${_monthNames[local.month - 1]}, $time';
}

/// `2026-10-13…` -> `13 Oct 2026`; already-human strings pass through.
String? _dateLabel(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final parsed = DateTime.tryParse(raw.trim());
  if (parsed == null) return raw.trim();
  final local = parsed.toLocal();
  return '${local.day} ${_monthNames[local.month - 1]} ${local.year}';
}

/// `17:00[:00]` -> `5:00 PM`; ISO datetimes -> their time; human strings
/// (`5:00 PM`) pass through untouched.
String? _timeLabel(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final value = raw.trim();
  final parsed = DateTime.tryParse(value);
  if (parsed != null && value.contains('T')) return _timeOfDay(parsed);
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::\d{2})?$').firstMatch(value);
  if (match == null) return value;
  final hour = int.parse(match.group(1)!);
  final minute = match.group(2)!;
  if (hour > 23) return value;
  final hour12 = ((hour + 11) % 12) + 1;
  return '$hour12:$minute ${hour >= 12 ? 'PM' : 'AM'}';
}

String? _bookingValue(Map<String, dynamic> raw) {
  final type = _firstText(raw, const ['booking_type'])?.toUpperCase();
  if (type == 'DAILY') return 'Full Day';
  final minutes = _intValue(raw['duration_minutes']);
  if (minutes != null && minutes > 0) {
    if (minutes % 60 == 0) {
      final hours = minutes ~/ 60;
      return hours == 1 ? '1 Hour' : '$hours Hours';
    }
    return '$minutes Min';
  }
  return null;
}

/// Amounts arrive as decimal strings (`2500.00`). Integral values render
/// without decimals; the ₹ symbol is used only for INR, other currencies
/// render as a suffix code, and no currency renders the bare number.
String? _money(String? amount, String? currency) {
  if (amount == null || amount.trim().isEmpty) return null;
  final value = amount.trim();
  final parsed = double.tryParse(value);
  final number = parsed == null
      ? value
      : parsed == parsed.roundToDouble()
          ? parsed.toInt().toString()
          : parsed.toStringAsFixed(2);
  final code = (currency ?? '').trim().toUpperCase();
  if (code.isEmpty) return number;
  if (code == 'INR' || code == '₹') return '₹$number';
  return '$number $code';
}

class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    final layout = context.sportoLayout;
    return Semantics(
      label: 'Loading booking details',
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          layout.space20,
          layout.space10,
          layout.space20,
          layout.space20,
        ),
        children: [
          const SportoSkeletonCard(height: 92),
          SizedBox(height: layout.space20),
          const SportoSkeletonCard(height: 82),
          SizedBox(height: layout.space20),
          const SportoSkeletonCard(height: 156),
          SizedBox(height: layout.space20),
          const SportoSkeletonCard(height: 131),
        ],
      ),
    );
  }
}

class _TerminalCard extends StatelessWidget {
  final PartnerBooking booking;
  final _LiveStatus live;

  const _TerminalCard({required this.booking, required this.live});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    final reason = booking.cancellationReason;
    final subtitle = (reason != null && reason.trim().isNotEmpty)
        ? reason.trim()
        : live.pillLabel == 'Cancelled'
            ? 'This booking was cancelled.'
            : 'This booking has expired.';

    return SportoGlassSurface(
      radius: layout.radius16,
      color: tokens.cardElevated.withValues(alpha: 0.4),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PFStatusPill(label: live.pillLabel, kind: live.kind),
          SizedBox(height: layout.space10),
          Text(
            subtitle,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  const _SuccessCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return SportoGlassSurface(
      radius: layout.radius16,
      color: tokens.accentGreen.withValues(alpha: 0.08),
      borderColor: tokens.accentGreen.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.verified_rounded, color: tokens.accentGreen),
          SizedBox(width: layout.space10),
          Expanded(
            child: Text(
              'Booking completed. The referee finished the session and the result is live.',
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final layout = context.sportoLayout;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFFE464B)),
            SizedBox(height: layout.space10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.medium,
                color: tokens.muted,
                letterSpacing: 0,
              ),
            ),
            SizedBox(height: layout.space14),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: tokens.accentGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(layout.radius14),
                ),
              ),
              child: Text(
                'Retry',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size14,
                  weight: SportoTextStyles.semiBold,
                  color: const Color(0xFF090C10),
                  letterSpacing: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cancel-reason dialog. Owns its controller so disposal happens in
/// `State.dispose` (after the exit animation), not when the dialog future
/// completes — disposing earlier crashed the still-animating dialog.
class _CancelReasonDialog extends StatefulWidget {
  const _CancelReasonDialog();

  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1C2026),
      title: const Text(
        'Cancel booking?',
        style: TextStyle(color: Colors.white),
      ),
      content: TextField(
        controller: _controller,
        style: const TextStyle(color: Colors.white),
        decoration: const InputDecoration(
          labelText: 'Reason',
          labelStyle: TextStyle(color: Color(0xFFA0A0A0)),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Keep'),
        ),
        TextButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isNotEmpty) Navigator.pop(context, text);
          },
          child: const Text('Cancel booking'),
        ),
      ],
    );
  }
}

class _AssignMatchValues {
  final String teamA;
  final String teamB;
  final String format;

  const _AssignMatchValues({
    required this.teamA,
    required this.teamB,
    required this.format,
  });
}

/// Assign-match dialog. Owns its controllers (see [_CancelReasonDialog]).
class _AssignMatchDialog extends StatefulWidget {
  const _AssignMatchDialog();

  @override
  State<_AssignMatchDialog> createState() => _AssignMatchDialogState();
}

class _AssignMatchDialogState extends State<_AssignMatchDialog> {
  final TextEditingController _teamAController = TextEditingController();
  final TextEditingController _teamBController = TextEditingController();
  final TextEditingController _formatController =
      TextEditingController(text: '1');

  @override
  void dispose() {
    _teamAController.dispose();
    _teamBController.dispose();
    _formatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1C2026),
      title: const Text(
        'Configure scoring match',
        style: TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _teamAController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Team A id'),
          ),
          TextField(
            controller: _teamBController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Team B id'),
          ),
          TextField(
            controller: _formatController,
            keyboardType: TextInputType.number,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(labelText: 'Sport format id'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            _AssignMatchValues(
              teamA: _teamAController.text.trim(),
              teamB: _teamBController.text.trim(),
              format: _formatController.text.trim(),
            ),
          ),
          child: const Text('Assign'),
        ),
      ],
    );
  }
}
