import 'package:core/core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:partner_data/partner_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../../app/router/app_router.dart';
import '../referee_management_screen.dart' show RefereeScheduleMatch;
import 'referee_tab_assign_screen.dart';
import 'referee_tab_data.dart';
import 'referee_tab_widgets.dart';

/// Standalone Referees tab (`redesign/refree_standalone_tab` screen 01).
///
/// Sections and their real sources:
/// * Ready to Assign: confirmed bookings without `match_id`
///   (`GET /partner/referee/bookings`).
/// * Needs Referee: matches of the partner's tournaments
///   (`GET /partner/tournaments` -> `GET /partner/tournaments/{id}/matches`),
///   the same aggregation the legacy referee-management screen used.
/// * Search filters both lists locally; By Date / By Venue sort them.
///
/// Elements the API cannot back are omitted instead of invented.
class RefereeTabScreen extends StatefulWidget {
  final PartnerRemoteDataSource? remoteDataSource;
  final bool loadRemote;
  final List<RefereeScheduleMatch>? initialMatches;
  final List<PartnerBooking>? initialBookings;

  /// Test seam for the time-aware match labels; production uses now.
  final DateTime Function()? clock;

  const RefereeTabScreen({
    super.key,
    this.remoteDataSource,
    this.loadRemote = true,
    this.initialMatches,
    this.initialBookings,
    this.clock,
  });

  @override
  State<RefereeTabScreen> createState() => _RefereeTabScreenState();
}

class _RefereeTabScreenState extends State<RefereeTabScreen> {
  final _searchController = TextEditingController();
  final Set<String> _assignedMatchIds = {};
  late final PartnerRemoteDataSource _remoteDataSource =
      widget.remoteDataSource ??
          PartnerRemoteDataSource(
            apiClient:
                SportoApiClient(tokenProvider: AuthSessionStore().getToken),
          );

  List<RefereeScheduleMatch>? _matches;
  List<PartnerBooking>? _bookings;
  bool _loadingMatches = false;
  bool _loadingBookings = false;
  String? _matchesError;
  String? _bookingsError;
  bool _searchOpen = false;
  bool _needsExpanded = false;
  int _segment = 1; // 0 = Book Referee, 1 = Assign Referee (Figma default).
  RefereeTabSort _sort = RefereeTabSort.none;

  @override
  void initState() {
    super.initState();
    if (widget.initialMatches != null) {
      _matches = List.of(widget.initialMatches!);
    }
    if (widget.initialBookings != null) {
      _bookings = List.of(widget.initialBookings!);
    }
    if (widget.loadRemote) {
      _loadMatches();
      _loadBookings();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMatches() async {
    setState(() {
      _loadingMatches = true;
      _matchesError = null;
    });
    try {
      final matches = await loadNeedingRefereeMatches(_remoteDataSource);
      if (!mounted) return;
      setState(() {
        _matches = matches;
        _loadingMatches = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _matches ??= [];
        _loadingMatches = false;
        _matchesError = _readableError(error);
      });
    }
  }

  Future<void> _loadBookings() async {
    setState(() {
      _loadingBookings = true;
      _bookingsError = null;
    });
    try {
      final page = await _remoteDataSource.listPartnerBookings(
        filter: 'all',
        perPage: 50,
      );
      if (!mounted) return;
      setState(() {
        _bookings = page.items;
        _loadingBookings = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _bookings ??= [];
        _loadingBookings = false;
        _bookingsError = _readableError(error);
      });
    }
  }

  static String _readableError(Object error) {
    if (error is SportoApiException) return error.message;
    return error.toString();
  }

  void _backToHome() {
    final shell = context.findAncestorStateOfType<SportoBottomTabShellState>();
    shell?.setIndex(0);
  }

  Future<void> _openAssign(RefereeScheduleMatch match) async {
    final assigned = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => RefereeTabAssignScreen(
          match: match,
          remoteDataSource: _remoteDataSource,
          loadRemote: widget.loadRemote,
          onBackToHome: _backToHome,
        ),
      ),
    );
    if (assigned == true && mounted) {
      setState(() => _assignedMatchIds.add(match.id));
      if (widget.loadRemote) await _loadMatches();
    }
  }

  void _openBooking(ReadyToAssignBooking booking) {
    // `/bookings/:id` is the existing booking details route.
    final path = AppRouter.bookingDetailsPath
        .replaceFirst(':id', '${booking.booking.id}');
    context.push(path);
  }

  void _bookNow() {
    context.push(AppRouter.refereeBookingOverviewPath);
  }

  List<ReadyToAssignBooking> _readyBookings(String query) {
    final ready = (_bookings ?? const <PartnerBooking>[])
        .map(ReadyToAssignBooking.new)
        .where((booking) => booking.isReady)
        .where(
          (booking) => matchesQuery(query, [
            booking.refereeName,
            booking.sportName,
            booking.venueName,
            booking.bookingNumber,
          ]),
        )
        .toList();
    switch (_sort) {
      case RefereeTabSort.none:
        break;
      case RefereeTabSort.date:
        ready.sort((a, b) {
          final da = a.sortDate;
          final db = b.sortDate;
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
      case RefereeTabSort.venue:
        ready.sort((a, b) => a.sortVenue.compareTo(b.sortVenue));
    }
    return ready;
  }

  List<RefereeScheduleMatch> _needsMatches(String query) {
    final matches = (_matches ?? const <RefereeScheduleMatch>[])
        .where((match) => !_assignedMatchIds.contains(match.id))
        .where(
          (match) => matchesQuery(query, [
            match.tournamentName,
            match.round,
            match.teamA,
            match.teamB,
            match.ground,
            match.badge,
          ]),
        )
        .toList();
    switch (_sort) {
      case RefereeTabSort.none:
        break;
      case RefereeTabSort.date:
        matches.sort((a, b) {
          final da = DateTime.tryParse(a.rawMatch?.matchDate ?? '');
          final db = DateTime.tryParse(b.rawMatch?.matchDate ?? '');
          if (da == null && db == null) return 0;
          if (da == null) return 1;
          if (db == null) return -1;
          return da.compareTo(db);
        });
      case RefereeTabSort.venue:
        matches.sort(
          (a, b) => a.ground.toLowerCase().compareTo(b.ground.toLowerCase()),
        );
    }
    return matches;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.sportoResponsive;
    final query = _searchController.text;
    final ready = _readyBookings(query);
    final needs = _needsMatches(query);

    return MediaQuery.withNoTextScaling(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            RefereeTabHeader(
              searchOpen: _searchOpen,
              controller: _searchController,
              onOpenSearch: () => setState(() => _searchOpen = true),
              onCloseSearch: () {
                _searchController.clear();
                setState(() => _searchOpen = false);
              },
              onQueryChanged: (_) => setState(() {}),
            ),
            Expanded(
              child: SportoResponsiveContent(
                applyHorizontalPadding: false,
                child: ListView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    10,
                    20,
                    metrics.bottomContentPadding(context) + 20,
                  ),
                  children: [
                    Center(
                      child: RefereeSegmented(
                        selected: _segment,
                        onChanged: (value) => setState(() => _segment = value),
                      ),
                    ),
                    const SizedBox(height: 20),
                    BookRefereeBanner(onBookNow: _bookNow),
                    const SizedBox(height: 20),
                    ReadyToAssignSection(
                      isLoading: _loadingBookings && _bookings == null,
                      error: _bookingsError,
                      bookings: ready,
                      onRetry: _loadBookings,
                      onOpen: _openBooking,
                    ),
                    if (_segment == 1) ...[
                      const SizedBox(height: 20),
                      RefereeFilterRow(
                        sort: _sort,
                        onChanged: (value) => setState(() => _sort = value),
                      ),
                      const SizedBox(height: 10),
                      NeedsRefereeSection(
                        isLoading: _loadingMatches && _matches == null,
                        error: _matchesError,
                        matches: needs,
                        expanded: _needsExpanded,
                        onRetry: _loadMatches,
                        onToggleExpand: () =>
                            setState(() => _needsExpanded = !_needsExpanded),
                        onAssign: _openAssign,
                        now: (widget.clock ?? DateTime.now)(),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
