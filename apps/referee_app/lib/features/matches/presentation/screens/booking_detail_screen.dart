// Booking Detail with Live / Upcoming / Completed variants.
//
// Figma 36/37/38 are title graphics (`LIVE BOOKING` / `UPCOMING BOOKING` /
// `COMPLETED BOOKING`); this screen uses the same booking card language as
// screens 100-108 and renders only real fields from the existing
// RefereeRemoteDataSource methods (`getBookingDetails`, `getBookingSession`,
// `showMyMatchData`). Missing fields are omitted, never fabricated.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/booking_history/booking_history_helpers.dart';
import '../widgets/booking_history/booking_history_widgets.dart';
import '../widgets/bookings/bookings_common.dart';
import '../widgets/verify/verify_session.dart';
import '../widgets/verify/verify_tokens.dart';

class BookingDetailData {
  const BookingDetailData({
    required this.booking,
    this.session,
    this.match,
  });

  final RefereeMatchResponse booking;
  final RefereeBookingSessionResponse? session;
  final RefereeMatchResponse? match;
}

class BookingDetailScreen extends StatefulWidget {
  static const String routePath = '/booking-detail';

  final String? bookingId;
  final String? matchId;
  final RefereeMatchResponse? initialBooking;
  final Future<BookingDetailData>? payloadFuture;
  final Future<BookingDetailData> Function()? detailLoader;
  final RefereeRemoteDataSource? remoteDataSource;
  final DateTime Function()? clock;
  final VoidCallback? onBack;
  final VoidCallback? onStartSession;
  final VoidCallback? onStartExtension;
  final VoidCallback? onOpenSession;
  final VoidCallback? onOpenScoring;
  final VoidCallback? onOpenResult;

  const BookingDetailScreen({
    super.key,
    this.bookingId,
    this.matchId,
    this.initialBooking,
    this.payloadFuture,
    this.detailLoader,
    this.remoteDataSource,
    this.clock,
    this.onBack,
    this.onStartSession,
    this.onStartExtension,
    this.onOpenSession,
    this.onOpenScoring,
    this.onOpenResult,
  });

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  late Future<BookingDetailData> _future;

  RefereeRemoteDataSource get _remote =>
      widget.remoteDataSource ??
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _future = _load(refresh: false);
  }

  Future<BookingDetailData> _load({required bool refresh}) {
    if (widget.detailLoader != null) {
      return widget.detailLoader!();
    }
    if (!refresh && widget.payloadFuture != null) {
      return widget.payloadFuture!;
    }
    return _fetchRemote();
  }

  Future<BookingDetailData> _fetchRemote() async {
    final idText = widget.bookingId?.trim() ?? '';
    final remote = _remote;
    RefereeMatchResponse? booking = widget.initialBooking;
    if (idText.isNotEmpty) {
      try {
        booking = await remote.getBookingDetails(idText);
      } catch (_) {
        if (booking == null) rethrow;
      }
    }
    if (booking == null) {
      throw const FormatException('Booking id is missing.');
    }
    final sessionKey = idText.isNotEmpty ? idText : '${booking.id}';
    RefereeBookingSessionResponse? session;
    try {
      session = await remote.getBookingSession(sessionKey);
    } catch (_) {
      session = null;
    }

    RefereeMatchResponse? match;
    final resolvedMatchId = session?.matchId ??
        int.tryParse(widget.matchId ?? '') ??
        int.tryParse(booking.bookingMatchId ?? '');
    if (resolvedMatchId != null && resolvedMatchId > 0) {
      try {
        match = await remote.showMyMatchData(resolvedMatchId);
      } catch (_) {
        match = null;
      }
    }
    return BookingDetailData(
      booking: booking,
      session: session,
      match: match,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load(refresh: true);
    });
    await _future;
  }

  void _retry() {
    setState(() {
      _future = _load(refresh: true);
    });
  }

  String _bookingKey(BookingDetailData data) {
    final id = widget.bookingId?.trim() ?? '';
    return id.isNotEmpty ? id : '${data.booking.id}';
  }

  int? _matchIdFor(BookingDetailData data) {
    return data.session?.matchId ??
        int.tryParse(widget.matchId ?? '') ??
        int.tryParse(data.booking.bookingMatchId ?? '');
  }

  void _openSession(BookingDetailData data) {
    final callback = widget.onOpenSession;
    if (callback != null) {
      callback();
      return;
    }
    final matchId = _matchIdFor(data);
    final uri = Uri(
      path: AppRouter.bookingSessionRoute,
      queryParameters: {
        'bookingId': _bookingKey(data),
        if (matchId != null && matchId > 0) 'matchId': '$matchId',
      },
    );
    context.push(uri.toString());
  }

  void _startSession(BookingDetailData data) {
    final callback = widget.onStartSession;
    if (callback != null) {
      callback();
      return;
    }
    _openSession(data);
  }

  void _startExtension(BookingDetailData data) {
    final callback = widget.onStartExtension;
    if (callback != null) {
      callback();
      return;
    }
    // The existing BookingSessionScreen owns the start-extension mutation.
    _openSession(data);
  }

  void _openScoring(BookingDetailData data) {
    final callback = widget.onOpenScoring;
    if (callback != null) {
      callback();
      return;
    }
    final matchId = _matchIdFor(data);
    if (matchId == null || matchId <= 0) return;
    final uri = Uri(
      path: AppRouter.liveScoringRoute,
      queryParameters: {
        'matchId': '$matchId',
        'bookingId': _bookingKey(data),
      },
    );
    context.push(uri.toString());
  }

  void _openResult(BookingDetailData data) {
    final callback = widget.onOpenResult;
    if (callback != null) {
      callback();
      return;
    }
    final matchId = _matchIdFor(data);
    if (matchId == null || matchId <= 0) return;
    context.push('${AppRouter.matchSummaryRoute}?matchId=$matchId');
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: BookingHistoryColors.canvas,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<BookingDetailData>(
          future: _future,
          builder: (context, snapshot) {
            final title = snapshot.hasData
                ? _detailTitle(_variantFor(snapshot.data!))
                : 'Booking Details';
            return Column(
              children: [
                BookingHistoryHeader(
                  scale: scale,
                  title: title,
                  backKey: const ValueKey('booking_detail_back'),
                  onBack:
                      widget.onBack ?? (canPop ? () => context.pop() : null),
                ),
                Expanded(
                  child: _buildBody(
                    context,
                    snapshot: snapshot,
                    scale: scale,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AsyncSnapshot<BookingDetailData> snapshot,
    required double scale,
  }) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _DetailSkeleton(scale: scale);
    }
    if (snapshot.hasError) {
      final missing =
          snapshot.error is FormatException && widget.initialBooking == null;
      return RefreshIndicator(
        color: BookingHistoryColors.amber,
        backgroundColor: BookingHistoryColors.cardRaised,
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            20 * scale,
            24 * scale,
            20 * scale,
            32 * scale,
          ),
          children: [
            _DetailErrorCard(
              scale: scale,
              title: missing
                  ? 'Booking not found'
                  : "Couldn't load booking details",
              message: missing
                  ? 'Open a booking from Booking History.'
                  : 'Check your connection and try again.',
              onRetry: missing ? null : _retry,
            ),
          ],
        ),
      );
    }
    final data = snapshot.data;
    if (data == null) {
      return const SizedBox.shrink();
    }
    final now = (widget.clock ?? DateTime.now)();
    final variant = _variantFor(data);
    final group = historyBookingGroup(data.booking);

    return RefreshIndicator(
      color: BookingHistoryColors.amber,
      backgroundColor: BookingHistoryColors.cardRaised,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          8 * scale,
          20 * scale,
          32 * scale + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _DetailHeroCard(
            scale: scale,
            data: data,
            variant: variant,
            now: now,
          ),
          if (group != null) ...[
            SizedBox(height: 14 * scale),
            BookingGroupBanner(scale: scale, group: group),
          ],
          ..._buildVariantSections(
            context,
            scale: scale,
            data: data,
            variant: variant,
            now: now,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildVariantSections(
    BuildContext context, {
    required double scale,
    required BookingDetailData data,
    required _BookingDetailVariant variant,
    required DateTime now,
  }) {
    final session = data.session;
    final children = <Widget>[];
    final originalReview = originalServiceReviewMessage(
      session?.originalStartReviewReason ??
          data.booking.originalStartReviewReason,
    );
    if (originalReview != null) {
      children.add(SizedBox(height: 14 * scale));
      children.add(_NoteCard(scale: scale, text: originalReview));
    }

    switch (variant) {
      case _BookingDetailVariant.live:
        final remaining = session?.remainingSeconds;
        if (remaining != null) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            VerifyCountdown(
              initialSeconds: remaining,
              builder: (context, seconds) => _TimerCard(
                key: const ValueKey('booking_detail_timer'),
                scale: scale,
                label: 'Session ends in',
                seconds: seconds ?? 0,
                accent: BookingHistoryColors.green,
              ),
            ),
          );
        } else {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _NoteCard(
              scale: scale,
              text: 'No active service timer is available.',
            ),
          );
        }
        final sessionRows = _sessionRows(session);
        if (sessionRows.isNotEmpty) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _SectionCard(
              scale: scale,
              title: 'Session',
              rows: sessionRows,
              rowKeyPrefix: 'booking_detail_session',
            ),
          );
        }
        final matchId = _matchIdFor(data);
        if (session?.canStartSession == true) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_start_session'),
              scale: scale,
              label: 'Start Session',
              primary: true,
              onTap: () => _startSession(data),
            ),
          );
        }
        if (session?.canStartExtendedSession == true) {
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_start_extension'),
              scale: scale,
              label: 'Start Extended Session',
              primary: true,
              gradient: const LinearGradient(
                colors: [
                  BookingHistoryColors.amber,
                  Color(0xFFE5A100),
                ],
              ),
              onTap: () => _startExtension(data),
            ),
          );
        }
        final reviewReason = session?.extensionStartReviewReason?.trim() ?? '';
        if (reviewReason.isNotEmpty) {
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _NoteCard(
              scale: scale,
              text: humanizeApiStatus(reviewReason),
            ),
          );
        }
        if (matchId != null && matchId > 0) {
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_open_scoring'),
              scale: scale,
              label: 'Continue Scoring',
              primary: session?.canStartSession != true &&
                  session?.canStartExtendedSession != true,
              gradient: const LinearGradient(
                colors: [
                  Color(0xFFDF3F00),
                  Color(0xFFF65800),
                ],
              ),
              onTap: () => _openScoring(data),
            ),
          );
        }
        children.add(SizedBox(height: 10 * scale));
        children.add(
          _DetailButton(
            key: const ValueKey('booking_detail_open_session'),
            scale: scale,
            label: 'View Session Details',
            primary: false,
            onTap: () => _openSession(data),
          ),
        );
        break;
      case _BookingDetailVariant.upcoming:
        final start = bookingStartWithTime(data.booking);
        final seconds = start?.difference(now).inSeconds;
        if (seconds != null && seconds > 0) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            VerifyCountdown(
              initialSeconds: seconds,
              builder: (context, remaining) => _TimerCard(
                key: const ValueKey('booking_detail_timer'),
                scale: scale,
                label: 'Starts in',
                seconds: remaining ?? 0,
                accent: BookingHistoryColors.blueA,
              ),
            ),
          );
        }
        if (session == null) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _NoteCard(
              scale: scale,
              text: 'Session details are unavailable right now.',
            ),
          );
        } else if (session.canStartSession == false) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _NoteCard(
              scale: scale,
              text:
                  'Start is not available yet. The organiser must issue a valid Start OTP.',
            ),
          );
        }
        final matchId = _matchIdFor(data);
        if (session?.canStartSession == true) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_start_session'),
              scale: scale,
              label: 'Start Session',
              primary: true,
              onTap: () => _startSession(data),
            ),
          );
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_open_session'),
              scale: scale,
              label: 'View Session Details',
              primary: false,
              onTap: () => _openSession(data),
            ),
          );
        } else if (session?.canStartExtendedSession == true) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_start_extension'),
              scale: scale,
              label: 'Start Extended Session',
              primary: true,
              gradient: const LinearGradient(
                colors: [
                  BookingHistoryColors.amber,
                  Color(0xFFE5A100),
                ],
              ),
              onTap: () => _startExtension(data),
            ),
          );
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_open_session'),
              scale: scale,
              label: 'View Session Details',
              primary: false,
              onTap: () => _openSession(data),
            ),
          );
        } else {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_open_session'),
              scale: scale,
              label: 'Open Session',
              primary: true,
              onTap: () => _openSession(data),
            ),
          );
        }
        if (matchId != null && matchId > 0 && session == null) {
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _NoteCard(
              scale: scale,
              text: 'Scoring match #$matchId is linked to this booking.',
            ),
          );
        }
        break;
      case _BookingDetailVariant.completed:
        final rows = _paymentRows(data);
        children.add(SizedBox(height: 14 * scale));
        if (rows.isEmpty) {
          children.add(
            _NoteCard(
              scale: scale,
              text: 'Earnings and payment details are not available.',
            ),
          );
        } else {
          children.add(
            _SectionCard(
              scale: scale,
              title: 'Earnings & Payment',
              rows: rows,
              rowKeyPrefix: 'booking_detail_payment',
            ),
          );
        }
        final sessionRows = _sessionRows(session);
        if (sessionRows.isNotEmpty) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _SectionCard(
              scale: scale,
              title: 'Session',
              rows: sessionRows,
              rowKeyPrefix: 'booking_detail_completed_session',
            ),
          );
        }
        final matchId = _matchIdFor(data);
        if (matchId != null && matchId > 0) {
          children.add(SizedBox(height: 14 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_view_result'),
              scale: scale,
              label: 'View Result',
              primary: true,
              onTap: () => _openResult(data),
            ),
          );
        }
        if (session != null) {
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_open_session'),
              scale: scale,
              label: 'View Session Details',
              primary: false,
              onTap: () => _openSession(data),
            ),
          );
        }
        break;
      case _BookingDetailVariant.declined:
      case _BookingDetailVariant.expired:
      case _BookingDetailVariant.cancelled:
        final reason = historyBookingReason(data.booking);
        children.add(SizedBox(height: 14 * scale));
        children.add(
          _NoteCard(
            scale: scale,
            text: reason.isNotEmpty
                ? 'Reason: $reason'
                : 'No reason was provided by the server.',
          ),
        );
        if (session != null) {
          children.add(SizedBox(height: 10 * scale));
          children.add(
            _DetailButton(
              key: const ValueKey('booking_detail_open_session'),
              scale: scale,
              label: 'View Session Details',
              primary: false,
              onTap: () => _openSession(data),
            ),
          );
        }
        break;
    }
    return children;
  }
}

enum _BookingDetailVariant {
  live,
  upcoming,
  completed,
  declined,
  expired,
  cancelled
}

_BookingDetailVariant _variantFor(BookingDetailData data) {
  final booking = data.booking;
  final session = data.session;
  final sessionStatus = (session?.bookingStatus ?? '').toUpperCase();
  if (historyIsExpired(booking) || sessionStatus == 'EXPIRED') {
    return _BookingDetailVariant.expired;
  }
  if (historyIsDeclined(booking)) return _BookingDetailVariant.declined;
  if (historyIsCancelled(booking) || sessionStatus == 'CANCELLED') {
    return _BookingDetailVariant.cancelled;
  }
  if (historyIsCompleted(booking) || session?.isCompleted == true) {
    return _BookingDetailVariant.completed;
  }
  if (session?.isStarted == true ||
      session?.sessionStatus == 'STARTED' ||
      historyIsLive(booking) ||
      (session?.remainingSeconds ?? 0) > 0) {
    return _BookingDetailVariant.live;
  }
  return _BookingDetailVariant.upcoming;
}

String _detailTitle(_BookingDetailVariant variant) => switch (variant) {
      _BookingDetailVariant.live => 'Live Booking',
      _BookingDetailVariant.upcoming => 'Upcoming Booking',
      _BookingDetailVariant.completed => 'Completed Booking',
      _BookingDetailVariant.declined => 'Declined Booking',
      _BookingDetailVariant.expired => 'Expired Booking',
      _BookingDetailVariant.cancelled => 'Cancelled Booking',
    };

Color _variantAccent(_BookingDetailVariant variant) => switch (variant) {
      _BookingDetailVariant.live => BookingHistoryColors.orangeA,
      _BookingDetailVariant.upcoming => BookingHistoryColors.blueA,
      _BookingDetailVariant.completed => BookingHistoryColors.green,
      _BookingDetailVariant.declined => BookingHistoryColors.redA,
      _BookingDetailVariant.expired => BookingHistoryColors.goldB,
      _BookingDetailVariant.cancelled => BookingHistoryColors.redA,
    };

({Color a, Color b}) _variantPillColors(_BookingDetailVariant variant) =>
    switch (variant) {
      _BookingDetailVariant.live => (
          a: BookingHistoryColors.orangeA,
          b: BookingHistoryColors.orangeB,
        ),
      _BookingDetailVariant.upcoming => (
          a: BookingHistoryColors.blueA,
          b: BookingHistoryColors.blueB,
        ),
      _BookingDetailVariant.completed => (
          a: BookingHistoryColors.blueA,
          b: BookingHistoryColors.blueB,
        ),
      _BookingDetailVariant.declined => (
          a: BookingHistoryColors.redA,
          b: BookingHistoryColors.redB,
        ),
      _BookingDetailVariant.expired => (
          a: BookingHistoryColors.goldA,
          b: BookingHistoryColors.goldB,
        ),
      _BookingDetailVariant.cancelled => (
          a: BookingHistoryColors.redA,
          b: BookingHistoryColors.redB,
        ),
    };

String _statusLabelFor(_BookingDetailVariant variant) {
  return switch (variant) {
    _BookingDetailVariant.live => 'Live',
    _BookingDetailVariant.upcoming => 'Accepted',
    _BookingDetailVariant.completed => 'Completed',
    _BookingDetailVariant.declined => 'Declined',
    _BookingDetailVariant.expired => 'Expired',
    _BookingDetailVariant.cancelled => 'Cancelled',
  };
}

class _DetailHeroCard extends StatelessWidget {
  final double scale;
  final BookingDetailData data;
  final _BookingDetailVariant variant;
  final DateTime now;

  const _DetailHeroCard({
    required this.scale,
    required this.data,
    required this.variant,
    required this.now,
  });

  @override
  Widget build(BuildContext context) {
    final booking = data.booking;
    final statusLabel = _statusLabelFor(variant);
    final pill = _variantPillColors(variant);
    final source = bookingSourcePillLabel(booking, capitalizePartner: true);
    final subtitle = historySubtitle(booking);
    final sport = bookingSport(booking);
    final code = bookingCode(booking);
    final schedule = _detailScheduleLine(booking, variant, now);
    final venue = bookingVenueTitle(booking);
    final address = bookingAddressText(booking);
    final distance = bookingDistanceText(booking);
    final fee = bookingFeeText(booking);
    final rows = <({String label, String value})>[
      if (schedule.isNotEmpty) (label: 'Schedule', value: schedule),
      if (venue.isNotEmpty && venue != address) (label: 'Venue', value: venue),
      if (address.isNotEmpty) (label: 'Location', value: address),
      if (distance != null) (label: 'Distance', value: distance),
      if (fee != null) (label: 'Referee Fee', value: fee),
    ];
    final isExtension = historyIsExtension(booking);
    final parentId = historyParentBookingId(booking);

    return Container(
      key: const ValueKey('booking_detail_hero'),
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: BookingHistoryColors.card,
        borderRadius: BorderRadius.circular(16 * scale),
        border:
            Border.all(color: _variantAccent(variant).withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8 * scale,
                  runSpacing: 4 * scale,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BookingsWashPill(
                      scale: scale,
                      label: statusLabel,
                      height: 22,
                      radius: 80,
                      fontWeight: FontWeight.w600,
                      colorA: pill.a,
                      colorB: pill.b,
                    ),
                    if (source.isNotEmpty)
                      BookingsSourcePill(scale: scale, label: source),
                    if (isExtension)
                      BookingsWashPill(
                        scale: scale,
                        label: parentId != null
                            ? 'Extension of #$parentId'
                            : 'Extension',
                        colorA: BookingHistoryColors.amber,
                        colorB: BookingHistoryColors.goldB,
                      ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * scale),
          _DetailTitle(scale: scale, match: booking),
          if (subtitle.isNotEmpty) ...[
            SizedBox(height: 4 * scale),
            Text(
              subtitle,
              style: bookingStyle(
                scale: scale,
                size: 12,
                weight: FontWeight.w400,
                color: BookingHistoryColors.muted,
                lineHeight: 18,
              ),
            ),
          ],
          if (sport.isNotEmpty || code.isNotEmpty) ...[
            SizedBox(height: 8 * scale),
            Align(
              alignment: Alignment.centerLeft,
              child: BookingsSportCode(scale: scale, sport: sport, code: code),
            ),
          ],
          if (rows.isNotEmpty) ...[
            SizedBox(height: 12 * scale),
            Container(height: 0.5, color: BookingHistoryColors.hairline),
            SizedBox(height: 10 * scale),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) SizedBox(height: 8 * scale),
              _DetailInfoRow(
                scale: scale,
                label: rows[i].label,
                value: rows[i].value,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

String _detailScheduleLine(
  RefereeMatchResponse booking,
  _BookingDetailVariant variant,
  DateTime now,
) {
  if (variant == _BookingDetailVariant.completed) {
    final completed = bookingCompletedDateTimeLabel(booking);
    if (completed.isNotEmpty) return completed;
  }
  final date = bookingDateLabel(booking);
  final range = bookingTimeRange(booking);
  if (date.isNotEmpty && range.isNotEmpty) return '$date, $range';
  if (date.isNotEmpty) return date;
  if (range.isNotEmpty) return range;
  return bookingScheduleLabel(booking, now);
}

class _DetailTitle extends StatelessWidget {
  final double scale;
  final RefereeMatchResponse match;

  const _DetailTitle({required this.scale, required this.match});

  @override
  Widget build(BuildContext context) {
    final a = historyTeamA(match);
    final b = historyTeamB(match);
    final style = bookingStyle(
      scale: scale,
      size: 18,
      weight: FontWeight.w700,
      color: BookingHistoryColors.white,
      lineHeight: 23,
    );
    if (a.isNotEmpty && b.isNotEmpty && a != b) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8 * scale,
        runSpacing: 2 * scale,
        children: [
          Text(a, style: style),
          Text(
            'Vs',
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w600,
              color: BookingHistoryColors.faint,
              lineHeight: 15,
            ),
          ),
          Text(b, style: style),
        ],
      );
    }
    return Text(historyPrimaryTitle(match), style: style);
  }
}

class _DetailInfoRow extends StatelessWidget {
  final double scale;
  final String label;
  final String value;

  const _DetailInfoRow({
    super.key,
    required this.scale,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 104 * scale,
          child: Text(
            label,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: BookingHistoryColors.muted,
              lineHeight: 16,
            ),
          ),
        ),
        SizedBox(width: 8 * scale),
        Expanded(
          child: Text(
            value,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w600,
              color: BookingHistoryColors.white,
              lineHeight: 16,
            ),
          ),
        ),
      ],
    );
  }
}

List<({String label, String value})> _sessionRows(
  RefereeBookingSessionResponse? session,
) {
  if (session == null) return const [];
  final rows = <({String label, String value})>[];
  final status = humanizeApiStatus(session.sessionStatus);
  if (status.isNotEmpty) rows.add((label: 'Session Status', value: status));
  final start = formatIsoDateTime(
    session.scheduledStartLocal ?? session.scheduledStartAt,
  );
  if (start != null) rows.add((label: 'Scheduled Start', value: start));
  final end = formatIsoDateTime(
    session.scheduledEndLocal ?? session.scheduledEndAt,
  );
  if (end != null) rows.add((label: 'Scheduled End', value: end));
  final duration = formatBookingMinutes(session.durationMinutes);
  if (duration != null) rows.add((label: 'Duration', value: duration));
  final started = formatIsoDateTime(session.startedAt);
  if (started != null) rows.add((label: 'Started', value: started));
  final ended = formatIsoDateTime(session.endedAt);
  if (ended != null) rows.add((label: 'Ended', value: ended));
  return rows;
}

List<({String label, String value})> _paymentRows(BookingDetailData data) {
  final session = data.session;
  final booking = data.booking;
  final rows = <({String label, String value})>[];
  final fee = _formatMoney(session?.refereeFee ?? bookingFeeText(booking));
  if (fee != null) rows.add((label: 'Referee Fee', value: fee));
  final total = _formatMoney(session?.totalAmount, currency: session?.currency);
  if (total != null) rows.add((label: 'Total Amount', value: total));
  final payment = humanizeApiStatus(
    session?.paymentStatus ?? historyPaymentStatusRaw(booking),
  );
  if (payment.isNotEmpty) rows.add((label: 'Payment Status', value: payment));
  final earning = humanizeApiStatus(
    session?.earningStatus ?? historyEarningStatusRaw(booking),
  );
  if (earning.isNotEmpty) rows.add((label: 'Earning Status', value: earning));
  final actualEarning = _formatMoney(
    session?.actualEarningAmount?.toString() ??
        booking.actualEarningAmount?.toString(),
    currency: session?.currency,
  );
  if (actualEarning != null) {
    rows.add((label: 'Actual Earning', value: actualEarning));
  }
  final walletCredit = _formatMoney(
    session?.refereeWalletCreditAmount?.toString() ??
        booking.refereeWalletCreditAmount?.toString(),
    currency: session?.currency,
  );
  if (walletCredit != null) {
    rows.add((label: 'Wallet Credit', value: walletCredit));
  }
  return rows;
}

String? _formatMoney(String? raw, {String? currency}) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty) return null;
  final isRupee = text.startsWith('\u20B9');
  final cleaned = text.replaceAll('\u20B9', '').replaceAll(',', '').trim();
  final value = double.tryParse(cleaned);
  if (value == null) return text;
  final whole = value == value.roundToDouble();
  final numeric = whole
      ? formatRupeeAmount(value.round()).substring(1)
      : value.toStringAsFixed(2);
  final code = (currency ?? '').trim();
  if (code.isNotEmpty && code.toUpperCase() != 'INR') {
    return '$code $numeric';
  }
  if (isRupee || code.isEmpty || code.toUpperCase() == 'INR') {
    return '\u20B9$numeric';
  }
  return '$code $numeric';
}

class _TimerCard extends StatelessWidget {
  final double scale;
  final String label;
  final int seconds;
  final Color accent;

  const _TimerCard({
    super.key,
    required this.scale,
    required this.label,
    required this.seconds,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 16 * scale,
        vertical: 16 * scale,
      ),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(
            formatCountdown(seconds),
            style: bookingStyle(
              scale: scale,
              size: 34,
              weight: FontWeight.w700,
              color: BookingHistoryColors.white,
              lineHeight: 40,
            ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          ),
          SizedBox(height: 4 * scale),
          Text(
            label,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: BookingHistoryColors.muted,
              lineHeight: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final double scale;
  final String title;
  final List<({String label, String value})> rows;
  final String rowKeyPrefix;

  const _SectionCard({
    required this.scale,
    required this.title,
    required this.rows,
    required this.rowKeyPrefix,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: BookingHistoryColors.card,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x1AFFFFFF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: bookingStyle(
              scale: scale,
              size: 14,
              weight: FontWeight.w700,
              color: BookingHistoryColors.white,
              lineHeight: 18,
            ),
          ),
          SizedBox(height: 10 * scale),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) SizedBox(height: 8 * scale),
            _DetailInfoRow(
              key: ValueKey('${rowKeyPrefix}_$i'),
              scale: scale,
              label: rows[i].label,
              value: rows[i].value,
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final double scale;
  final String text;

  const _NoteCard({required this.scale, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF12161C),
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(color: const Color(0x33F4B41A)),
      ),
      child: Text(
        text,
        style: bookingStyle(
          scale: scale,
          size: 12,
          weight: FontWeight.w500,
          color: BookingHistoryColors.muted,
          lineHeight: 18,
        ),
      ),
    );
  }
}

class _DetailButton extends StatelessWidget {
  final double scale;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final Gradient? gradient;

  const _DetailButton({
    super.key,
    required this.scale,
    required this.label,
    required this.onTap,
    required this.primary,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final activeGradient = primary
        ? (gradient ??
            const LinearGradient(
              colors: [Color(0xFFED7B00), Color(0xFFCF9E24)],
            ))
        : null;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          height: math.max(44.0, 48 * scale),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: activeGradient,
            color: primary ? null : BookingHistoryColors.cardRaised,
            borderRadius: BorderRadius.circular(16 * scale),
            border: primary ? null : Border.all(color: const Color(0x337BD0FA)),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bookingStyle(
              scale: scale,
              size: 14,
              weight: FontWeight.w700,
              color: primary
                  ? BookingHistoryColors.white
                  : BookingHistoryColors.blueA,
              lineHeight: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  final double scale;

  const _DetailSkeleton({required this.scale});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
          width: width * scale,
          height: height * scale,
          decoration: BoxDecoration(
            color: const Color(0x33283040),
            borderRadius: BorderRadius.circular(6 * scale),
          ),
        );
    return Semantics(
      container: true,
      label: 'Loading booking details',
      child: ListView(
        key: const ValueKey('booking_detail_skeleton'),
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20 * scale,
          8 * scale,
          20 * scale,
          32 * scale,
        ),
        children: [
          Container(
            height: 210 * scale,
            padding: EdgeInsets.all(14 * scale),
            decoration: BoxDecoration(
              color: BookingHistoryColors.card,
              borderRadius: BorderRadius.circular(16 * scale),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(120, 20),
                SizedBox(height: 14 * scale),
                bar(220, 18),
                SizedBox(height: 10 * scale),
                bar(160, 14),
                SizedBox(height: 24 * scale),
                bar(280, 12),
                SizedBox(height: 10 * scale),
                bar(240, 12),
                SizedBox(height: 10 * scale),
                bar(200, 12),
              ],
            ),
          ),
          SizedBox(height: 14 * scale),
          Container(
            height: 110 * scale,
            decoration: BoxDecoration(
              color: BookingHistoryColors.card,
              borderRadius: BorderRadius.circular(16 * scale),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailErrorCard extends StatelessWidget {
  final double scale;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const _DetailErrorCard({
    required this.scale,
    required this.title,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: BookingHistoryColors.cardRaised,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x33F4B41A)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44 * scale,
            height: 44 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0x1AF4B41A),
              border: Border.all(color: const Color(0x33F4B41A)),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.cloud_off_rounded,
              size: 22 * scale,
              color: BookingHistoryColors.amber,
            ),
          ),
          SizedBox(height: 12 * scale),
          Text(
            title,
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 15,
              weight: FontWeight.w700,
              color: BookingHistoryColors.white,
              lineHeight: 20,
            ),
          ),
          SizedBox(height: 4 * scale),
          Text(
            message,
            textAlign: TextAlign.center,
            style: bookingStyle(
              scale: scale,
              size: 12,
              weight: FontWeight.w500,
              color: BookingHistoryColors.muted,
              lineHeight: 18,
            ),
          ),
          if (onRetry != null) ...[
            SizedBox(height: 14 * scale),
            Semantics(
              button: true,
              label: 'Retry loading booking details',
              excludeSemantics: true,
              child: GestureDetector(
                key: const ValueKey('booking_detail_retry_button'),
                behavior: HitTestBehavior.opaque,
                onTap: onRetry,
                child: Container(
                  height: math.max(44.0, 44 * scale),
                  constraints: BoxConstraints(
                    minWidth: math.max(44.0, 120 * scale),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24 * scale),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: BookingHistoryColors.amber,
                    borderRadius: BorderRadius.circular(14 * scale),
                  ),
                  child: Text(
                    'Retry',
                    maxLines: 1,
                    style: bookingStyle(
                      scale: scale,
                      size: 14,
                      weight: FontWeight.w700,
                      color: const Color(0xFF0E0C08),
                      lineHeight: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
