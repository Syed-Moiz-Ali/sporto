import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../../app/router/app_router.dart';
import '../referee_management_screen.dart' show RefereeScheduleMatch;
import 'referee_assigned_success_screen.dart';
import 'referee_tab_data.dart';
import 'referee_tab_widgets.dart';

/// Assign Referee (`redesign/refree_standalone_tab` screen 02).
///
/// Reuses the existing referee sources, in this order:
/// 1. `POST /partner/referee/search` ([discoverAvailableReferees]) when the
///    booking carries a full slot (sport, date, time, duration, venue, city).
/// 2. `GET /partner/tournaments/{tid}/referees` (eligible referees).
/// 3. `GET /partner/referee/directory` (partner roster).
///
/// Select calls `POST /partner/tournaments/{tid}/matches/{mid}/referees`
/// ([assignMatchRefereeData]) and only then opens the success screen. API
/// errors surface the real message in a SnackBar and stay on this screen.
class RefereeTabAssignScreen extends StatefulWidget {
  final RefereeScheduleMatch match;
  final ReadyToAssignBooking? booking;
  final PartnerRemoteDataSource? remoteDataSource;
  final bool loadRemote;
  final List<PartnerEligibleRefereeResponse>? initialReferees;
  final VoidCallback? onBackToHome;

  /// Test seam for the time-aware match label; production uses now.
  final DateTime Function()? clock;

  const RefereeTabAssignScreen({
    super.key,
    required this.match,
    this.booking,
    this.remoteDataSource,
    this.loadRemote = true,
    this.initialReferees,
    this.onBackToHome,
    this.clock,
  });

  @override
  State<RefereeTabAssignScreen> createState() => _RefereeTabAssignScreenState();
}

class _RefereeTabAssignScreenState extends State<RefereeTabAssignScreen> {
  late final PartnerRemoteDataSource _remoteDataSource =
      widget.remoteDataSource ??
          PartnerRemoteDataSource(
            apiClient:
                SportoApiClient(tokenProvider: AuthSessionStore().getToken),
          );

  List<_AssignableReferee>? _referees;
  bool _isLoading = false;
  String? _loadError;
  int? _assigningId;

  @override
  void initState() {
    super.initState();
    if (widget.initialReferees != null) {
      _referees =
          widget.initialReferees!.map(_AssignableReferee.fromEligible).toList();
    }
    if (widget.loadRemote) _loadReferees();
  }

  Future<void> _loadReferees() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    final items = <_AssignableReferee>[];
    try {
      final slot = widget.booking?.searchSlot;
      if (slot != null) {
        try {
          final page = await _remoteDataSource.discoverAvailableReferees(
            sportId: slot.sportId,
            bookingMethod: 'QUICK',
            bookingType: slot.bookingType,
            bookingDate: slot.bookingDate,
            startTime: slot.startTime,
            durationMinutes: slot.durationMinutes,
            city: slot.city,
            venueName: slot.venueName,
          );
          items.addAll(page.items.map(_AssignableReferee.fromAvailable));
        } catch (_) {
          // Fall through to the tournament roster below.
        }
      }
      final tournamentId = widget.match.tournamentId;
      if (items.isEmpty && tournamentId != null) {
        try {
          final eligible =
              await _remoteDataSource.getEligibleRefereesData(tournamentId);
          items.addAll(eligible.map(_AssignableReferee.fromEligible));
        } catch (_) {
          // Fall through to the partner roster below.
        }
      }
      if (items.isEmpty) {
        final roster = await _remoteDataSource.listPartnerRefereesData();
        items.addAll(roster.map(_AssignableReferee.fromPartnerReferee));
      }
      if (!mounted) return;
      setState(() {
        _referees = items;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _referees ??= items;
        _isLoading = false;
        if (_referees!.isEmpty) _loadError = _readableError(error);
      });
    }
  }

  static String _readableError(Object error) {
    if (error is SportoApiException) return error.message;
    return error.toString();
  }

  Future<void> _onSelect(_AssignableReferee referee) async {
    if (_assigningId != null) return;
    final tournamentId = widget.match.tournamentId;
    final matchId = widget.match.matchId;
    if (tournamentId == null || matchId == null) {
      _snack('This match is not linked to a tournament match, so a referee '
          'cannot be assigned from here.');
      return;
    }
    setState(() => _assigningId = referee.id);
    try {
      await _remoteDataSource.assignMatchRefereeData(
        tournamentId,
        matchId,
        PartnerMatchRefereeAssignmentRequest(refereeId: referee.id),
      );
    } catch (error) {
      if (!mounted) return;
      _snack(_readableError(error));
      setState(() => _assigningId = null);
      return;
    }
    if (!mounted) return;
    setState(() => _assigningId = null);
    final result = RefereeAssignmentResult(
      match: widget.match,
      refereeName: referee.name,
      refereeId: referee.id,
      bookingNumber: widget.booking?.bookingNumber,
      sportName: referee.sportName,
      rating: referee.rating,
      experienceYears: referee.experienceYears,
      level: referee.level,
      matches: referee.matches,
      distanceKm: referee.distanceKm,
      durationLabel: widget.booking?.durationLabel,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => RefereeAssignedSuccessScreen(
          result: result,
          onBackToHome: widget.onBackToHome,
        ),
      ),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final metrics = context.sportoResponsive;
    final referees = _referees ?? const <_AssignableReferee>[];
    final isLoading = _isLoading && _referees == null;

    return MediaQuery.withNoTextScaling(
      child: Scaffold(
        backgroundColor: const Color(0xFF090C10),
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _Header(onBack: () => Navigator.maybePop(context)),
              Expanded(
                child: SportoResponsiveContent(
                  applyHorizontalPadding: false,
                  child: ListView(
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20 * scale,
                      10 * scale,
                      20 * scale,
                      metrics.bottomContentPadding(context) + 24 * scale,
                    ),
                    children: [
                      _MatchSummaryCard(
                        match: widget.match,
                        now: (widget.clock ?? DateTime.now)(),
                      ),
                      const SizedBox(height: 20),
                      const _EligibleHeading(),
                      const SizedBox(height: 16),
                      if (isLoading) ...[
                        const _RefereeRowSkeleton(),
                        const SizedBox(height: 10),
                        const _RefereeRowSkeleton(),
                        const SizedBox(height: 10),
                        const _RefereeRowSkeleton(),
                      ] else if (_loadError != null)
                        _LoadError(message: _loadError!, onRetry: _loadReferees)
                      else if (referees.isEmpty)
                        _EmptyReferees(
                          onRetry: widget.loadRemote ? _loadReferees : null,
                        )
                      else
                        for (var i = 0; i < referees.length; i++) ...[
                          _RefereeRow(
                            referee: referees[i],
                            scheduleDate: widget.booking?.dateLabel,
                            scheduleTime: widget.booking?.timeLabel,
                            duration: widget.booking?.durationLabel,
                            venue: widget.match.ground,
                            isAssigning: _assigningId == referees[i].id,
                            onSelect: () => _onSelect(referees[i]),
                          ),
                          if (i != referees.length - 1)
                            const SizedBox(height: 10),
                        ],
                      const SizedBox(height: 20),
                      _NeedAnotherReferee(
                        onTap: () => context.push(
                          AppRouter.refereeBookingOverviewPath,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;

  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    final horizontal = context.sportoResponsive.horizontalPadding;
    return Padding(
      padding: EdgeInsets.fromLTRB(horizontal, 4, horizontal, 10),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'Back',
            child: GestureDetector(
              onTap: onBack,
              behavior: HitTestBehavior.opaque,
              child: SportoGlassSurface(
                width: 36,
                height: 36,
                radius: 10,
                color: context.sporto.whiteOverlay10,
                shadows: const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
                child: const Center(
                  child: SportoSvgIcon(
                    SportoRefereeBookingIcons.back,
                    height: 14,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Assign Referee',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size18,
                weight: SportoTextStyles.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 350x118 pink glass summary: round + time, teams, tournament + sport.
class _MatchSummaryCard extends StatelessWidget {
  final RefereeScheduleMatch match;
  final DateTime? now;

  const _MatchSummaryCard({required this.match, this.now});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    final sport = match.rawMatch?.raw['sport_name']?.toString();
    final timeLabel = formatMatchTimeLabel(
      date: match.rawMatch?.matchDate ?? match.date,
      time: match.rawMatch?.startTime,
      now: now,
    );
    return SportoGlassSurface(
      radius: 20,
      gradient: const LinearGradient(
        colors: [Color(0x33FF58DD), Color(0x33DC65AC)],
      ),
      borderGradient: const LinearGradient(
        colors: [Color(0x33FF58DD), Color(0x33DC65AC)],
      ),
      borderWidth: 0.5,
      blur: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.round,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.accentGreen,
                  ),
                ),
              ),
              if (timeLabel != null) ...[
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size12,
                    weight: SportoTextStyles.medium,
                    color: tokens.muted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 0.5, color: const Color(0x33FFFFFF)),
          const SizedBox(height: 6),
          MatchTeamsRow(teamA: match.teamA, teamB: match.teamB),
          const SizedBox(height: 6),
          Container(height: 0.5, color: const Color(0x33FFFFFF)),
          const SizedBox(height: 10),
          Text(
            match.tournamentName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size12,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
            ),
          ),
          if (sport != null && sport.trim().isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              sport,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.semiBold,
                color: tokens.accentGreen,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EligibleHeading extends StatelessWidget {
  const _EligibleHeading();

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Column(
      children: [
        SportoGradientText(
          'Eligible Referees',
          gradient: const LinearGradient(
            colors: [Color(0xFF7AD3FF), Color(0xFF4FBAF0)],
          ),
          textAlign: TextAlign.center,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size16,
            weight: SportoTextStyles.semiBold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Only referees booked for this sport, date, and time can be '
          'assigned.',
          textAlign: TextAlign.center,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.regular,
            color: tokens.muted,
          ),
        ),
      ],
    );
  }
}

/// 350x70 referee row: avatar, name, sport · venue, schedule, gold Select.
class _RefereeRow extends StatelessWidget {
  final _AssignableReferee referee;
  final String? scheduleDate;
  final String? scheduleTime;
  final String? duration;
  final String? venue;
  final bool isAssigning;
  final VoidCallback onSelect;

  const _RefereeRow({
    required this.referee,
    required this.scheduleDate,
    required this.scheduleTime,
    required this.duration,
    required this.venue,
    required this.isAssigning,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const RefereeAvatar(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  referee.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SportoTextStyles.text(
                    size: SportoTextStyles.size14,
                    weight: SportoTextStyles.semiBold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                RefereeSportVenueLine(
                  sport: referee.sportName,
                  venue: venue,
                ),
                const SizedBox(height: 2),
                RefereeScheduleLine(
                  duration: duration,
                  date: scheduleDate,
                  time: scheduleTime,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Select ${referee.name}',
            child: GestureDetector(
              onTap: isAssigning ? null : onSelect,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 30,
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tokens.gold,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: isAssigning
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF090C10),
                        ),
                      )
                    : Text(
                        'Select',
                        style: SportoTextStyles.text(
                          size: SportoTextStyles.size14,
                          weight: SportoTextStyles.bold,
                          color: const Color(0xFF090C10),
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedAnotherReferee extends StatelessWidget {
  final VoidCallback onTap;

  const _NeedAnotherReferee({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Need Another Referee?',
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: tokens.gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add_rounded, size: 12, color: tokens.gold),
                  const SizedBox(width: 7),
                  Text(
                    'Need Another Referee?',
                    style: SportoTextStyles.text(
                      size: SportoTextStyles.size14,
                      weight: SportoTextStyles.medium,
                      color: tokens.gold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Book an additional referee for this match.',
          textAlign: TextAlign.center,
          style: SportoTextStyles.text(
            size: SportoTextStyles.size14,
            weight: SportoTextStyles.regular,
            color: tokens.muted,
          ),
        ),
      ],
    );
  }
}

class _RefereeRowSkeleton extends StatelessWidget {
  const _RefereeRowSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF1C2026),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          SportoShimmer(width: 50, height: 50, borderRadius: 13),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SportoShimmer(width: 130, height: 14, borderRadius: 4),
                SizedBox(height: 6),
                SportoShimmer(width: 170, height: 10, borderRadius: 4),
                SizedBox(height: 6),
                SportoShimmer(width: 200, height: 10, borderRadius: 4),
              ],
            ),
          ),
          SizedBox(width: 8),
          SportoShimmer(width: 62, height: 30, borderRadius: 12),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0x59FE464B)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: tokens.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                color: tokens.muted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRetry,
            behavior: HitTestBehavior.opaque,
            child: Text(
              'Retry',
              style: SportoTextStyles.text(
                size: SportoTextStyles.size12,
                weight: SportoTextStyles.bold,
                color: tokens.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyReferees extends StatelessWidget {
  final VoidCallback? onRetry;

  const _EmptyReferees({this.onRetry});

  @override
  Widget build(BuildContext context) {
    final tokens = context.sporto;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(Icons.person_search_rounded,
              size: 24, color: tokens.textTertiary),
          const SizedBox(height: 8),
          Text(
            'No eligible referees for this match yet.',
            textAlign: TextAlign.center,
            style: SportoTextStyles.text(
              size: SportoTextStyles.size13,
              weight: SportoTextStyles.medium,
              color: tokens.muted,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: onRetry,
              behavior: HitTestBehavior.opaque,
              child: Text(
                'Try Again',
                style: SportoTextStyles.text(
                  size: SportoTextStyles.size12,
                  weight: SportoTextStyles.bold,
                  color: tokens.gold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One selectable referee, normalised from the three possible API shapes.
class _AssignableReferee {
  const _AssignableReferee({
    required this.id,
    required this.name,
    this.sportName,
    this.rating,
    this.level,
    this.matches,
    this.experienceYears,
    this.distanceKm,
  });

  final int id;
  final String name;
  final String? sportName;
  final double? rating;
  final int? level;
  final int? matches;
  final int? experienceYears;
  final double? distanceKm;

  factory _AssignableReferee.fromEligible(PartnerEligibleRefereeResponse r) =>
      _AssignableReferee(
        id: r.id,
        name: r.displayName,
        sportName: r.sportName,
        rating: r.rating,
        level: r.level,
        matches: r.matches,
      );

  factory _AssignableReferee.fromPartnerReferee(PartnerRefereeResponse r) =>
      _AssignableReferee(
        id: r.id,
        name: r.name,
        sportName: r.sportName,
        rating: r.rating,
        level: r.level,
        matches: r.matches,
      );

  factory _AssignableReferee.fromAvailable(PartnerAvailableReferee r) =>
      _AssignableReferee(
        id: r.refereeId,
        name: r.displayName,
        sportName: r.sports.isNotEmpty ? r.sports.first.name : null,
        rating: r.ratingAverage,
        matches: r.matchesHandledCount,
        experienceYears: r.experienceYears,
        distanceKm: r.distanceKm,
      );
}
