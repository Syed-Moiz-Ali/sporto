import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../partner_api/application/partner_api_bloc.dart';
import '../../application/tournament_bloc.dart';
import '../widgets/home_flow/home_formatters.dart';
import '../widgets/home_flow/home_header.dart';
import '../widgets/home_flow/live_tournament_section.dart';
import '../widgets/home_flow/quick_actions.dart';
import '../widgets/home_flow/stats_tiles.dart';
import '../widgets/home_flow/todays_matches_section.dart';
import '../widgets/home_flow/wallet_card.dart';
import 'tournaments_redesign_screen.dart';
import 'partner_profile_detail_screens.dart';
import 'profile_screen.dart';
import 'referee_management_screen.dart';
import 'referee_tab/referee_tab_screen.dart';
import 'schedule_screen.dart';

/// Partner shell + home tab.
///
/// Home follows the `redesign/partner_home_new` 01_Home export (390 canvas,
/// 20px gutters): header, yellow wallet card, quick actions, status stat
/// tiles, live tournament carousel and today's matches carousel. Every
/// number/name comes from [PartnerApiLoadedState]; Figma elements with no
/// backing data or route (Earnings quick action, Withdraw pill, Admin Run
/// Mega card, Ads Banner) are omitted rather than fabricated.
///
/// The shell has the Figma's 5 tabs (Home / Tournaments / Schedules /
/// Referees / Profile). The Referees tab is the standalone `referee_tab`
/// screen; referee management also stays reachable from the "Assign" quick
/// action (no route exists for it, so it is pushed with Navigator).
class PartnerMainScreen extends StatefulWidget {
  final int initialIndex;
  final bool? isLoading;
  static int activeTabIndex = 0;

  /// Test seam for the time-aware greeting; production uses [DateTime.now].
  final DateTime Function()? clock;

  const PartnerMainScreen({
    super.key,
    this.initialIndex = 0,
    this.isLoading,
    this.clock,
  });

  @override
  State<PartnerMainScreen> createState() => _PartnerMainScreenState();
}

class _PartnerMainScreenState extends State<PartnerMainScreen> {
  /// The Referees tab loads its own data, so it is only built once visited -
  /// hidden IndexedStack tabs are otherwise built (and would fetch) eagerly.
  late bool _refereeTabVisited = PartnerMainScreen.activeTabIndex == 3;

  @override
  void initState() {
    super.initState();
    if (widget.initialIndex != 0) {
      // Legacy deep links may pass 4 (profile) from the old 5-tab shell;
      // the 5-tab shell keeps profile at index 4, so clamp into range.
      PartnerMainScreen.activeTabIndex =
          widget.initialIndex.clamp(0, 4).toInt();
    }
    context.read<TournamentBloc>().add(const LoadTournamentsEvent());
    context.read<PartnerApiBloc>().add(const LoadPartnerApiBootstrapEvent());
  }

  @override
  Widget build(BuildContext context) {
    return SportoBottomTabShell(
      initialIndex: PartnerMainScreen.activeTabIndex,
      onIndexChanged: (index) {
        PartnerMainScreen.activeTabIndex = index;
        if (index == 3 && !_refereeTabVisited) {
          setState(() => _refereeTabVisited = true);
        }
      },
      tabs: [
        _buildHomeTab(context),
        TournamentsRedesignScreen(embedded: true, isLoading: widget.isLoading),
        ScheduleScreen(embedded: true, isLoading: widget.isLoading),
        if (_refereeTabVisited)
          RefereeTabScreen(loadRemote: !(widget.isLoading ?? false))
        else
          const SizedBox.shrink(),
        const PartnerProfileScreen(),
      ],
      items: const [
        SportoNavItem.asset(
          asset: SportoAssets.home,
          label: 'Home',
        ),
        SportoNavItem.asset(
          asset: SportoAssets.tournaments,
          label: 'Tournaments',
        ),
        SportoNavItem.asset(
          asset: SportoAssets.matches,
          label: 'Schedules',
        ),
        // The Figma Referees tab reuses the "Scoring" whistle glyph, which
        // has no exported partner asset; Material's whistle icon stands in.
        SportoNavItem(Icons.sports_rounded, 'Referees'),
        SportoNavItem.asset(
          asset: SportoAssets.profile,
          label: 'Profile',
        ),
      ],
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final scale = context.sportoScale;
    final metrics = context.sportoResponsive;
    final horizontalPadding = metrics.horizontalPadding;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<PartnerApiBloc, PartnerApiState>(
        builder: (context, state) {
          final loaded = state is PartnerApiLoadedState ? state : null;
          final errorMessage =
              state is PartnerApiErrorState ? state.message : null;
          final isError = errorMessage != null;
          final effectiveLoading =
              widget.isLoading ?? (loaded == null && !isError);

          final tournaments = loaded?.tournaments ?? const [];
          final liveTournaments = loaded?.liveTournaments ?? const [];
          final upcomingTournaments = loaded?.upcomingTournaments ?? const [];
          final completedTournaments = loaded?.completedTournaments ?? const [];
          final inReviewCount =
              tournaments.where((t) => t.approvalStatus == 2).length;

          // Wallet figures: a dedicated wallet key wins; otherwise the
          // dashboard revenue total is shown honestly as total earnings.
          // No amount at all -> the card is omitted (never fabricated).
          final dashboard = loaded?.dashboard;
          final walletBalance =
              dashboard?.value('wallet_balance') ?? dashboard?.value('balance');
          final totalEarnings = dashboard?.value('total_earnings') ??
              dashboard?.value('earnings') ??
              dashboardRevenueAmount(dashboard);
          final walletLabel =
              walletBalance != null ? 'Wallet balance' : 'Total earnings';
          final walletAmount = walletBalance ?? totalEarnings;
          final walletSubline = (walletBalance != null && totalEarnings != null)
              ? '${formatInr(totalEarnings)} Total earnings'
              : null;
          final showWallet = effectiveLoading || walletAmount != null;

          final inlineError =
              loaded?.dashboardError ?? loaded?.tournamentsError;

          return Column(
            children: [
              PartnerHomeHeader(
                displayName: loaded?.displayName,
                greeting: _greeting(),
                isLoading: effectiveLoading,
                onAnnouncements: () => _notice('Announcements'),
                onNotifications: () => _notice('Notifications'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: 8 * scale,
                    bottom: metrics.bottomContentPadding(context) + 16 * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isError && widget.isLoading != true)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                          ),
                          child: _HomeErrorCard(
                            message: errorMessage,
                            onRetry: () => context
                                .read<PartnerApiBloc>()
                                .add(const LoadPartnerApiBootstrapEvent()),
                          ),
                        )
                      else ...[
                        if (inlineError != null &&
                            widget.isLoading != true) ...[
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              0,
                              horizontalPadding,
                              12 * scale,
                            ),
                            child: _InlineErrorBanner(
                              message: inlineError,
                              onRetry: () => context
                                  .read<PartnerApiBloc>()
                                  .add(const LoadPartnerApiBootstrapEvent()),
                            ),
                          ),
                        ],
                        if (showWallet)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              0,
                              horizontalPadding,
                              16 * scale,
                            ),
                            child: PartnerHomeWalletCard(
                              label: walletLabel,
                              amountText: walletAmount != null
                                  ? formatInr(walletAmount)
                                  : '',
                              sublineText: walletSubline,
                              isLoading: effectiveLoading,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const PartnerWalletScreen(),
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding),
                          child: PartnerHomeQuickActions(
                            onCreate: _openCreateTournament,
                            onBookReferee: _openBookReferee,
                            onAssign: _openAssignReferee,
                          ),
                        ),
                        SizedBox(height: 14 * scale),
                        Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: horizontalPadding),
                          child: PartnerHomeStatsTiles(
                            live: liveTournaments.length,
                            upcoming: upcomingTournaments.length,
                            completed: completedTournaments.length,
                            inReview: inReviewCount,
                            isLoading: effectiveLoading,
                          ),
                        ),
                        SizedBox(height: 8 * scale),
                        PartnerHomeLiveSection(
                          liveTournaments: liveTournaments,
                          upcomingCount: upcomingTournaments.length,
                          liveCount: liveTournaments.length,
                          completedCount: completedTournaments.length,
                          isLoading: effectiveLoading,
                          onOpenTournament: _openTournament,
                          onMonitor: () =>
                              context.push(AppRouter.liveTournamentsRoute),
                        ),
                        SizedBox(height: 6 * scale),
                        PartnerHomeTodaysMatches(
                          tournaments: upcomingTournaments,
                          isLoading: effectiveLoading,
                          onViewAll: _viewAllMatches,
                          onOpenTournament: _openTournament,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _greeting() {
    final hour = (widget.clock ?? DateTime.now)().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _notice(String label) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label will be available soon.')),
    );
  }

  Future<void> _openCreateTournament() async {
    final refreshed = await context.push<bool>(AppRouter.createTournamentRoute);
    if (refreshed == true && mounted) {
      context.read<TournamentBloc>().add(const LoadTournamentsEvent());
      context.read<PartnerApiBloc>().add(const LoadPartnerApiBootstrapEvent());
    }
  }

  void _openBookReferee() {
    context.push(AppRouter.refereeBookingOverviewPath);
  }

  void _openAssignReferee() {
    // No route exists for referee management; push it directly, matching
    // the old tab's construction (remote load suppressed under test hook).
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RefereeManagementScreen(
          loadRemote: !(widget.isLoading ?? false),
        ),
      ),
    );
  }

  void _openTournament(int tournamentId) {
    context.push(AppRouter.tournamentDetailRoute('$tournamentId'));
  }

  void _viewAllMatches() {
    final shell = context.findAncestorStateOfType<SportoBottomTabShellState>();
    if (shell != null) {
      shell.setIndex(2); // Schedules tab in the 4-tab shell.
    } else {
      context.go(AppRouter.scheduleRoute);
    }
  }
}

class _HomeErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _HomeErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(16 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x59FE464B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.error_outline_rounded,
                  color: cs.error, size: 20 * scale),
              SizedBox(width: 8 * scale),
              Expanded(
                child: Text(
                  'Could not load your tournaments',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8 * scale),
          Text(
            message,
            style: TextStyle(
              color: const Color(0xFFA0A0A0),
              fontSize: 12 * scale,
            ),
          ),
          SizedBox(height: 12 * scale),
          TextButton(
            onPressed: onRetry,
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _InlineErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding:
          EdgeInsets.symmetric(horizontal: 12 * scale, vertical: 8 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFF17191E),
        borderRadius: BorderRadius.circular(12 * scale),
        border: Border.all(color: const Color(0x59FE464B)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: cs.error, size: 18 * scale),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: const Color(0xFFA0A0A0),
                fontSize: 12 * scale,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
