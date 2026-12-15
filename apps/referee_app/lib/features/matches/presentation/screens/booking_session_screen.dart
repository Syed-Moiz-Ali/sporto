import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../widgets/bookings/bookings_common.dart';
import '../widgets/referee_request_widgets.dart';
import '../widgets/verify/verify_cards.dart';
import '../widgets/verify/verify_chrome.dart';
import '../widgets/verify/verify_match_mapper.dart';
import '../widgets/verify/verify_session.dart';
import '../widgets/verify/verify_tokens.dart';

class _BookingSessionData {
  const _BookingSessionData({
    required this.session,
    this.bookingDetails,
    this.match,
    this.originalSession,
  });

  final RefereeBookingSessionResponse session;
  final RefereeMatchResponse? bookingDetails;
  final RefereeMatchResponse? match;
  final RefereeBookingSessionResponse? originalSession;

  RefereeMatchResponse? get displaySource => match ?? bookingDetails;
}

/// Figma `28 Session Details` / `32` session-active layout, rebuilt with real
/// countdown fields (`remaining_seconds`, `server_time`, `scheduled_end_at`)
/// and the linked-extension OTP-free Start (`POST .../session/start-extension`).
/// Existing booking Toss/Start OTP actions are preserved.
class BookingSessionScreen extends StatefulWidget {
  final String? bookingId;
  final String? matchId;

  /// Optional injection point for tests; production resolves DI.
  final RefereeRemoteDataSource? remoteDataSource;

  const BookingSessionScreen({
    super.key,
    this.bookingId,
    this.matchId,
    this.remoteDataSource,
  });

  @override
  State<BookingSessionScreen> createState() => _BookingSessionScreenState();
}

class _BookingSessionScreenState extends State<BookingSessionScreen> {
  _BookingSessionData? _data;
  bool _loading = true;
  Object? _error;
  bool _busy = false;
  bool _startingExtension = false;
  String? _extensionError;

  RefereeRemoteDataSource get _remote =>
      widget.remoteDataSource ??
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<_BookingSessionData> _fetch() async {
    final id = widget.bookingId?.trim() ?? '';
    if (id.isEmpty) {
      throw const FormatException('Booking id is missing.');
    }
    final remote = _remote;
    final session = await remote.getBookingSession(id);

    RefereeMatchResponse? bookingDetails;
    try {
      bookingDetails = await remote.getBookingDetails(id);
    } catch (_) {
      bookingDetails = null;
    }

    RefereeMatchResponse? match;
    final matchId = session.matchId ?? int.tryParse(widget.matchId ?? '');
    if (matchId != null && matchId > 0) {
      try {
        match = await remote.showMyMatchData(matchId);
      } catch (_) {
        match = null;
      }
    }

    RefereeBookingSessionResponse? original;
    final rootId = session.rootOriginalBookingId;
    if (session.isChildExtension &&
        rootId != null &&
        rootId != session.bookingId) {
      try {
        original = await remote.getBookingSession(rootId);
      } catch (_) {
        original = null;
      }
    }

    return _BookingSessionData(
      session: session,
      bookingDetails: bookingDetails,
      match: match,
      originalSession: original,
    );
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final data = await _fetch();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
        _error = null;
        _extensionError = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (silent && _data != null) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  void _refresh() => _load();

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startExtension() async {
    final session = _data?.session;
    if (session == null || _startingExtension) return;
    if (session.canStartExtendedSession != true) return;
    setState(() {
      _startingExtension = true;
      _extensionError = null;
    });
    try {
      final updated = await _remote.startExtendedSession(session.bookingId);
      if (!mounted) return;
      setState(() {
        _data = _BookingSessionData(
          session: updated,
          bookingDetails: _data?.bookingDetails,
          match: _data?.match,
          originalSession: _data?.originalSession,
        );
        _startingExtension = false;
      });
      _snack('Extended session started.');
    } catch (error) {
      if (!mounted) return;
      final message = verifyErrorMessage(error);
      setState(() {
        _startingExtension = false;
        _extensionError = message;
      });
      _snack('Unable to start extension: $message');
      _load(silent: true);
    }
  }

  Future<void> _verifyTossOtp(RefereeBookingSessionResponse session) async {
    final otp = await _askOtp(
      title: 'Toss OTP',
      message: 'Ask the organiser for the booking Toss OTP.',
    );
    if (otp == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final updated = await _remote.verifyBookingTossOtp(
        session.bookingId,
        otp: otp,
      );
      if (!mounted) return;
      _openToss(updated.matchId ?? session.matchId);
    } catch (error) {
      if (!mounted) return;
      _snack('Unable to verify Toss OTP: ${verifyErrorMessage(error)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openToss(int? matchId) async {
    if (matchId == null || matchId <= 0) {
      _snack('The organiser has not configured a scoring match yet.');
      return;
    }
    await context.push(
      '${AppRouter.conductTossRoute}?matchId=$matchId'
      '&bookingId=${widget.bookingId}&skipTossOtp=true',
    );
    if (mounted) _refresh();
  }

  Future<void> _openStartOtp(RefereeBookingSessionResponse session) async {
    final matchId = session.matchId;
    if (matchId == null || matchId <= 0) {
      _snack('The organiser has not configured a scoring match yet.');
      return;
    }
    await context.push(
      '${AppRouter.startMatchRoute}?matchId=$matchId'
      '&bookingId=${widget.bookingId}',
    );
    if (mounted) _refresh();
  }

  Future<void> _openScoring(RefereeBookingSessionResponse session) async {
    final matchId = session.matchId ?? int.tryParse(widget.matchId ?? '');
    if (matchId == null || matchId <= 0) {
      _snack('The scoring match is not available yet.');
      return;
    }
    await context.push(
      '${AppRouter.liveScoringRoute}?matchId=$matchId'
      '&bookingId=${widget.bookingId}',
    );
    if (mounted) _refresh();
  }

  void _openResult(int? matchId) {
    if (matchId == null || matchId <= 0) return;
    context.push('${AppRouter.matchResultRoute}?matchId=$matchId');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VerifyColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            VerifyHeader(
              title: 'Session Details',
              onBack: () {
                if (context.canPop()) context.pop();
              },
            ),
            Expanded(
              child: _loading
                  ? const VerifySkeleton()
                  : _error != null || _data == null
                      ? VerifyErrorView(
                          message: _error != null
                              ? verifyErrorMessage(_error!)
                              : 'Unable to load the booking session.',
                          onRetry: _refresh,
                        )
                      : _buildBody(context, _data!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, _BookingSessionData data) {
    final scale = context.sportoScale;
    final session = data.session;
    final source = data.displaySource;
    final matchId = session.matchId ?? int.tryParse(widget.matchId ?? '');
    final completed =
        session.isCompleted || session.bookingStatus == 'COMPLETED';
    final started = session.isStarted || session.bookingStatus == 'ONGOING';
    final terminal = session.bookingStatus == 'EXPIRED' ||
        session.bookingStatus == 'CANCELLED';
    final extended = session.isChildExtension ||
        session.startAuthorizationMethod == 'LINKED_EXTENSION_START';
    final tossDone = session.tossVerifiedAt != null;

    final sourceLabel = _sourceLabel(session, source);
    final statusLabel = verifySessionStatusLabel(
      readiness: null,
      bookingSession: session,
      match: source,
    );
    final sport = source != null ? bookingSport(source) : '';
    final code = source != null ? bookingCode(source) : '';
    final customerName = verifyCustomerName(source, null);
    final customerPhone = verifyCustomerPhone(source);
    final venue = verifyVenue(source, null, allowDisplayFallback: false);
    final location = verifyLocation(source, null, allowDisplayFallback: false);
    final distanceLabel = verifyDistanceLabel(source);

    final scheduleSource = session.scheduledStartLocal ??
        session.scheduledStartAt ??
        source?.scheduledAt;
    final dateText =
        _dateFromIso(scheduleSource) ?? _dateFromIso(source?.matchDate);
    final startTimeText = formatIsoTime(
          session.scheduledStartAt,
          localIso: session.scheduledStartLocal,
        ) ??
        formatIsoTime(source?.scheduledAt) ??
        formatVerifyTime(requestDateTime(source ?? _emptyMatch));
    final durationText = formatDurationLabel(session.durationMinutes) ??
        (source != null ? requestDurationText(source) : '');

    final remaining = session.remainingSeconds;
    final hasTimer = remaining != null && (started || (remaining > 0));
    final endsAtText = _endsAtText(session, remaining);
    final currentMinutes = minutesBetweenIso(
          session.scheduledStartAt,
          session.scheduledEndAt,
        ) ??
        session.durationMinutes;
    final originalMinutes = minutesBetweenIso(
          data.originalSession?.scheduledStartAt,
          data.originalSession?.scheduledEndAt,
        ) ??
        data.originalSession?.durationMinutes;
    final currentDurationLabel = formatDurationHrCompact(
      extended ? (originalMinutes ?? currentMinutes) : currentMinutes,
    );
    final totalMinutes = extended && originalMinutes != null
        ? (currentMinutes ?? 0) + originalMinutes
        : currentMinutes;
    final totalDurationLabel = formatTotalDurationMinutes(totalMinutes);

    final showExtensionCard = session.isChildExtension &&
        !session.isStarted &&
        !session.isEnded &&
        !completed;

    final children = <Widget>[
      VerifySportCard(
        sport: sport,
        code: code,
        sourceLabel: sourceLabel,
        statusLabel: statusLabel,
      ),
      SizedBox(height: 16 * scale),
    ];

    if (showExtensionCard) {
      children.add(
        VerifyExtensionStartCard(
          canStart: session.canStartExtendedSession == true,
          windowOpen: session.extensionStartWindowOpen,
          windowExpired: session.extensionStartWindowExpired,
          parentCompleted: session.extensionParentServiceCompleted,
          reviewReason: session.extensionStartReviewReason,
          deadlineAt: session.extensionStartDeadlineAt,
          serverTime: session.serverTime,
          busy: _startingExtension,
          actionError: _extensionError,
          onStart:
              session.canStartExtendedSession == true ? _startExtension : null,
          onElapsed: () => _load(silent: true),
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    if (hasTimer) {
      children.add(
        VerifySessionBanner(
          extended: extended,
          remainingSeconds: remaining,
          endsAtText: endsAtText,
          currentDurationLabel: currentDurationLabel,
          totalDurationLabel: totalDurationLabel,
          onElapsed: () => _load(silent: true),
        ),
      );
      children.add(SizedBox(height: 16 * scale));
      if (remaining <= 0) {
        children.add(
          const VerifyInfoCard(
            title: 'Service cutoff reached',
            description:
                'The booked service time has reached 0. Service changes remain blocked until an active service is available.',
            icon: Icons.timer_off_outlined,
            iconColor: VerifyColors.amber,
          ),
        );
        children.add(SizedBox(height: 16 * scale));
      }
    } else if (started) {
      children.add(
        const VerifyInfoCard(
          title: 'Your Session has been started',
          description: 'Remaining time is not reported by the server.',
          icon: Icons.play_circle_fill_rounded,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    if (customerName != null && customerName.trim().isNotEmpty) {
      children.add(
        VerifyBookedByCard(
          customerName: customerName.trim(),
          onCall: () => _callCustomer(customerPhone, customerName),
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    final hasVenue = venue != null && venue.trim().isNotEmpty;
    final hasLocation = location != null && location.trim().isNotEmpty;
    if (hasVenue || hasLocation) {
      children.add(
        VerifyLocationCard(
          venue: venue ?? '',
          location: location ?? '',
          distanceLabel: distanceLabel,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    if (dateText != null ||
        startTimeText.isNotEmpty ||
        durationText.isNotEmpty) {
      children.add(
        VerifyBookingDetailsCard(
          date: dateText ?? '—',
          startTime: startTimeText,
          duration: durationText.isEmpty ? '—' : durationText,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    final originalReview = originalServiceReviewMessage(
      session.originalStartReviewReason,
    );
    if (originalReview != null) {
      children.add(
        VerifyInfoCard(
          title: 'Service review',
          description: originalReview,
          icon: Icons.info_outline_rounded,
          iconColor: VerifyColors.amber,
        ),
      );
      children.add(SizedBox(height: 16 * scale));
    }

    if (terminal) {
      children.add(
        VerifyInfoCard(
          title: 'Booking ${session.bookingStatus ?? 'inactive'}',
          description:
              'This booking is no longer active and cannot be started from this screen.',
          iconColor: VerifyColors.amber,
        ),
      );
    } else if (!showExtensionCard) {
      if (completed) {
        children.add(
          Center(
            child: VerifyPrimaryButton(
              label: 'VIEW RESULT',
              onTap: () => _openResult(matchId),
            ),
          ),
        );
      } else if (started) {
        children.add(
          Center(
            child: VerifyPrimaryButton(
              label: 'CONTINUE SCORING',
              onTap: () => _openScoring(session),
            ),
          ),
        );
      } else if (session.isChildExtension) {
        // Child extension start is handled by the OTP-free extension card.
      } else if (tossDone) {
        children.add(
          Center(
            child: VerifyPrimaryButton(
              label: 'START SESSION (START OTP)',
              onTap: _busy ? null : () => _openStartOtp(session),
            ),
          ),
        );
        children.add(SizedBox(height: 12 * scale));
        children.add(
          Center(
            child: _SecondaryActionButton(
              label: 'CONDUCT TOSS',
              onTap: () => _openToss(matchId),
            ),
          ),
        );
      } else {
        children.add(
          Center(
            child: VerifyPrimaryButton(
              label: 'VERIFY TOSS OTP',
              onTap: _busy ? null : () => _verifyTossOtp(session),
            ),
          ),
        );
        children.add(SizedBox(height: 12 * scale));
        children.add(
          Center(
            child: _SecondaryActionButton(
              label: 'OPEN TOSS',
              onTap: matchId == null ? null : () => _openToss(matchId),
            ),
          ),
        );
      }
    }

    if (!showExtensionCard) {
      children.add(SizedBox(height: 14 * scale));
      children.add(
        Center(
          child: Text(
            'Session OTPs are issued by the booking owner in their app.',
            textAlign: TextAlign.center,
            style: verifyText(
              size: 11 * scale,
              weight: FontWeight.w400,
              color: VerifyColors.muted,
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        10 * scale,
        20 * scale,
        24 * scale,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  static final RefereeMatchResponse _emptyMatch = const RefereeMatchResponse(
    id: 0,
    raw: {},
  );

  String _sourceLabel(
    RefereeBookingSessionResponse session,
    RefereeMatchResponse? source,
  ) {
    final raw = source?.raw ?? const <String, dynamic>{};
    final bookingSource =
        (session.bookingSource ?? raw['booking_source']?.toString() ?? '')
            .toLowerCase();
    if (bookingSource.contains('partner')) return 'by Partner';
    if (bookingSource.contains('user')) return 'by User';
    return source != null ? requestSourceLabel(source) : '';
  }

  String? _dateFromIso(String? iso) {
    final text = iso?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = DateTime.tryParse(text);
    if (parsed == null) return null;
    final tIndex = text.indexOf('T');
    if (tIndex >= 10) {
      final dateOnly = DateTime.tryParse(text.substring(0, 10));
      if (dateOnly != null) return formatVerifyDate(dateOnly);
    }
    return formatVerifyDate(parsed.toLocal());
  }

  String? _endsAtText(
    RefereeBookingSessionResponse session,
    int? remaining,
  ) {
    final direct = formatIsoTime(
      session.scheduledEndAt,
      localIso: session.scheduledEndLocal,
    );
    if (direct != null) return direct;
    final server = DateTime.tryParse(session.serverTime?.trim() ?? '');
    if (server != null && remaining != null) {
      final end = server.toUtc().add(Duration(seconds: remaining));
      return formatIsoTime(end.toIso8601String());
    }
    return null;
  }

  void _callCustomer(String? phone, String? name) {
    if (phone != null && phone.trim().isNotEmpty) {
      _snack('Call ${name ?? 'customer'}: ${phone.trim()}');
    } else {
      _snack('Phone number is not available for this booking.');
    }
  }

  Future<String?> _askOtp({
    required String title,
    required String message,
  }) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: VerifyColors.cardRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          title,
          style: verifyText(size: 18, weight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: verifyText(
                size: 13,
                weight: FontWeight.w400,
                color: VerifyColors.muted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              maxLength: 6,
              autofocus: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Enter 6-digit OTP',
                hintStyle: TextStyle(color: VerifyColors.muted),
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.length == 6) {
                Navigator.of(dialogContext).pop(text);
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    controller.dispose();
    return result;
  }
}

class _SecondaryActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _SecondaryActionButton({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 270 * scale,
          height: 48 * scale,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16 * scale),
            color: const Color(0x1A283040),
            border: Border.all(color: const Color(0x66FFFFFF)),
          ),
          child: Text(
            label,
            style: verifyText(
              size: 14 * scale,
              weight: FontWeight.w600,
              color: onTap == null ? VerifyColors.muted : VerifyColors.white,
            ),
          ),
        ),
      ),
    );
  }
}
