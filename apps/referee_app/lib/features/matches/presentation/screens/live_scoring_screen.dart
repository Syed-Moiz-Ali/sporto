import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../app/router/app_router.dart';
import '../../../../core/di/dependency_injector.dart';
import '../../application/live_scoring/live_scoring_bloc.dart';
import '../widgets/scoring_redesign_widgets.dart';
import 'referee_scoring_tab_screen.dart';

// ============================================================
// LIVE SCORING SCREEN
// ============================================================

class LiveScoringScreen extends StatefulWidget {
  /// Test-only override for the score config fetch.
  static Future<RefereeScoreResponse?> Function(int matchId)?
      debugFetchOverride;

  final String? matchId;
  final String? matchCode;
  final String? bookingId;

  /// Innings over limit. 0 means "not provided" — the UI then shows no over
  /// limit. The authoritative value comes from the API
  /// (`scoring.overs_per_innings`) and always wins.
  final int totalOvers;

  const LiveScoringScreen({
    super.key,
    this.matchId,
    this.matchCode,
    this.bookingId,
    this.totalOvers = 0,
  });

  @override
  State<LiveScoringScreen> createState() => _LiveScoringScreenState();
}

class _LiveScoringScreenState extends State<LiveScoringScreen> {
  late final Future<RefereeScoreResponse?> _scoreFuture;
  final ValueNotifier<String> _finalHeaderTitle =
      ValueNotifier<String>('Cricket Score Entry');

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  @override
  void initState() {
    super.initState();
    _scoreFuture = _loadScoreConfig();
  }

  @override
  void dispose() {
    _finalHeaderTitle.dispose();
    super.dispose();
  }

  Future<RefereeScoreResponse?> _loadScoreConfig() async {
    final numericMatchId = int.tryParse(widget.matchId ?? '');
    if (numericMatchId == null) return null;
    final override = LiveScoringScreen.debugFetchOverride;
    if (override != null) return override(numericMatchId);
    try {
      return await _remote.getMatchScoreData(numericMatchId);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.matchId == null || widget.matchId!.isEmpty) {
      return RefereeScoringTabScreen(
        onNavigateToScoring: (matchId, matchCode) {
          context.push(
            '${AppRouter.liveScoringPath}?matchId=$matchId&matchCode=$matchCode',
          );
        },
      );
    }

    return FutureBuilder<RefereeScoreResponse?>(
      future: _scoreFuture,
      builder: (context, snapshot) {
        final scoreConfig = snapshot.data;
        if (scoreConfig == null) {
          final scale = context.sportoScale;
          void back() {
            if (context.canPop()) context.pop();
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              backgroundColor: const Color(0xFF090C10),
              body: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    ScoringRedesignHeader(
                      scale: scale,
                      title: 'Cricket Score Entry',
                      onBack: back,
                    ),
                    const Expanded(
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFED7B00),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Scaffold(
            backgroundColor: const Color(0xFF090C10),
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  ScoringRedesignHeader(
                    scale: scale,
                    title: 'Cricket Score Entry',
                    onBack: back,
                  ),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20 * scale),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Unable to load live match data.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: const Color(0xFFAAAAAA),
                                fontSize: 16 * scale,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(height: 20 * scale),
                            ScoringRedesignPrimaryButton(
                              scale: scale,
                              label: 'Retry',
                              width: 160 * scale,
                              onTap: () {
                                setState(() {
                                  _scoreFuture = _loadScoreConfig();
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final teams = _teamsFromScore(scoreConfig);
        final scoringRuntime = scoreConfig.scoring.runtime;
        final tossRuntime = scoreConfig.toss?.runtime;
        final inningsNumber = scoringRuntime.currentInning ?? 1;
        final currentBattingTeamId =
            scoringRuntime.currentBattingTeamId?.toString();
        final currentBowlingTeamId =
            scoringRuntime.currentBowlingTeamId?.toString();
        // Before START the runtime has no teams yet; resolve the innings-1
        // batting side from the toss result (winner + decision) so the
        // correct roster is shown for openers.
        String? tossBattingTeamId() {
          final winnerId = tossRuntime?.winnerTeamId;
          final decision = tossRuntime?.decision;
          if (winnerId == null || decision == null) return null;
          final winner = winnerId.toString();
          if (decision == RefereeTossDecisions.batFirst) return winner;
          if (decision == RefereeTossDecisions.bowlFirst) {
            return winner == teams.$1.id ? teams.$2.id : teams.$1.id;
          }
          return null;
        }

        // The bloc's firstBattingTeamId is the innings-1 batting team. When
        // resuming during innings 2, that is the team currently bowling.
        final firstBattingTeamId = inningsNumber == 2 &&
                currentBattingTeamId != null &&
                currentBowlingTeamId != null
            ? currentBowlingTeamId
            : currentBattingTeamId ??
                tossBattingTeamId() ??
                tossRuntime?.battingTeamId?.toString() ??
                teams.$1.id;
        final initialStrikerId =
            scoringRuntime.currentStriker.userId?.toString() ??
                tossRuntime
                    ?.startingUserId(RefereeStartingRoles.striker)
                    ?.toString();
        final initialNonStrikerId =
            scoringRuntime.currentNonStriker.userId?.toString() ??
                tossRuntime
                    ?.startingUserId(RefereeStartingRoles.nonStriker)
                    ?.toString();
        final initialBowlerId =
            scoringRuntime.currentBowler.userId?.toString() ??
                tossRuntime
                    ?.startingUserId(RefereeStartingRoles.openingBowler)
                    ?.toString();

        return BlocProvider(
          create: (_) {
            final bloc = LiveScoringBloc(
              teamA: teams.$1,
              teamB: teams.$2,
              firstBattingTeamId: firstBattingTeamId,
              initialInningsNumber: inningsNumber,
              initialFirstInningsRuns: inningsNumber == 2
                  ? scoreConfig.scoring.teamScore(firstBattingTeamId)
                  : null,
              regulationOvers:
                  scoreConfig.scoring.oversPerInnings ?? widget.totalOvers,
              maxWickets: _maxWicketsFor(teams),
              initialStrikerId: initialStrikerId,
              initialNonStrikerId: initialNonStrikerId,
              initialBowlerId: initialBowlerId,
              initialRuns: scoreConfig.scoring.teamScore(
                currentBattingTeamId ?? firstBattingTeamId,
              ),
            );
            // Seed the bloc from the authoritative server state and let it
            // derive the correct screen from runtime flags/events.
            bloc.add(ApplyServerScoreEvent(scoreConfig));
            return bloc;
          },
          child: _LiveScoringView(
            matchId: widget.matchId!,
            matchCode: widget.matchCode ?? 'Match ${widget.matchId}',
            bookingId: widget.bookingId,
            scoreConfig: scoreConfig,
            finalHeaderTitle: _finalHeaderTitle,
          ),
        );
      },
    );
  }

  (ScoringTeam, ScoringTeam) _teamsFromScore(RefereeScoreResponse? score) {
    if (score == null || score.teams.length < 2) {
      return (
        const ScoringTeam(id: '', name: '', bowlers: []),
        const ScoringTeam(id: '', name: '', bowlers: []),
      );
    }
    return (
      _teamFromScore(score.teams[0]),
      _teamFromScore(score.teams[1]),
    );
  }

  int _maxWicketsFor((ScoringTeam, ScoringTeam) teams) {
    final teamAPlayers = teams.$1.bowlers.length;
    final teamBPlayers = teams.$2.bowlers.length;
    final players = teamAPlayers > teamBPlayers ? teamAPlayers : teamBPlayers;
    return players > 0 ? players - 1 : 0;
  }

  ScoringTeam _teamFromScore(RefereeScoreTeamResponse team) {
    final players = team.players
        .map((player) => ScoringBowler(
              id: player.userId.toString(),
              name: player.name,
            ))
        .toList();
    return ScoringTeam(
      id: team.id.toString(),
      name: team.name,
      bowlers: players,
    );
  }
}

// ============================================================
// MAIN VIEW
// ============================================================

class _LiveScoringView extends StatelessWidget {
  final String matchId;
  final String matchCode;
  final String? bookingId;
  final RefereeScoreResponse? scoreConfig;
  final ValueNotifier<String> finalHeaderTitle;
  final ValueNotifier<bool> _scoreApiLoading = ValueNotifier<bool>(false);

  _LiveScoringView({
    required this.matchId,
    required this.matchCode,
    this.bookingId,
    required this.scoreConfig,
    required this.finalHeaderTitle,
  });

  bool _isActionAllowed(BuildContext context, String action) {
    // Empty means nothing is allowed (e.g. pre-toss PENDING) — never
    // treat "no data" as "everything allowed".
    final actions = context.read<LiveScoringBloc>().state.allowedActions;
    return actions.contains(action);
  }

  bool _matchAlreadyLive(BuildContext context) =>
      context.read<LiveScoringBloc>().state.matchLive;

  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  bool get _scoreApiEnabled => scoreConfig?.scoring.enabled ?? true;
  bool get _readOnly => scoreConfig?.isReadOnly ?? false;
  Set<String> get _availableEventCodes => {
        for (final event in scoreConfig?.scoring.availableEvents ?? const [])
          event.code,
      };
  List<int> get _allowedRunValues {
    for (final event in scoreConfig?.scoring.availableEvents ?? const []) {
      if (event.code == RefereeCricketEventCodes.run &&
          event.allowedValues.isNotEmpty) {
        return event.allowedValues;
      }
    }
    // No values are invented locally; without config the run buttons are
    // hidden and the UI relies on available_events from the backend.
    return const [];
  }

  int? get _numericMatchId => int.tryParse(matchId);

  Future<bool> _syncScore(
    BuildContext context,
    RefereeScoreUpdateRequest request,
  ) async {
    final numericMatchId = _numericMatchId;
    if (scoreConfig == null || numericMatchId == null) return true;
    if (_readOnly) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This match is read-only.')),
      );
      return false;
    }
    if (!_scoreApiEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Scoring API is disabled for this match.')),
      );
      return false;
    }
    _scoreApiLoading.value = true;
    try {
      final response =
          await _remote.updateMatchScoreData(numericMatchId, request);
      _applyServerScoreState(context, response);
      return true;
    } catch (error) {
      // Reconcile with the authoritative backend state (e.g. on HTTP 409).
      var recoveredLiveStart = false;
      try {
        final fresh = await _remote.getMatchScoreData(numericMatchId);
        _applyServerScoreState(context, fresh);
        recoveredLiveStart =
            request.body['action'] == RefereeScoreActions.start &&
                (fresh.isLive || fresh.scoring.runtime.state == 'LIVE');
      } catch (_) {}
      if (context.mounted && !recoveredLiveStart) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Score sync failed: $error')),
        );
      }
      return false;
    } finally {
      _scoreApiLoading.value = false;
    }
  }

  Future<void> _reload(BuildContext context) async {
    final numericMatchId = _numericMatchId;
    if (numericMatchId == null) return;
    try {
      final fresh = await _remote.getMatchScoreData(numericMatchId);
      _applyServerScoreState(context, fresh);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reload failed: $error')),
        );
      }
    }
  }

  Widget _missingStepData(BuildContext context) {
    final scale = context.sportoScale;
    return Column(
      children: [
        SizedBox(height: 30 * scale),
        const SportoLiveNoticeBar(
          text: 'Match data is incomplete. Refresh to sync the latest state.',
        ),
        SizedBox(height: 16 * scale),
        SportoLivePrimaryButton(
          text: 'Refresh',
          onTap: () => _reload(context),
        ),
      ],
    );
  }

  void _applyServerScoreState(
    BuildContext context,
    RefereeScoreResponse? response,
  ) {
    if (response == null) return;
    // The bloc keeps allowed_actions / match-live in its state so gating
    // survives widget rebuilds; just forward the authoritative response.
    if (context.mounted) {
      context.read<LiveScoringBloc>().add(ApplyServerScoreEvent(response));
    }
  }

  int? _teamId(String teamId) => int.tryParse(teamId);

  int? _selectedPlayerId(LiveScoringState state, String eventCode) {
    final requiresPlayer = scoreConfig?.scoring.availableEvents
        .where((event) => event.code == eventCode)
        .map((event) => event.requiresPlayer)
        .firstWhere((value) => true,
            orElse: () =>
                eventCode == RefereeCricketEventCodes.run ||
                eventCode == RefereeCricketEventCodes.wicket);
    if (requiresPlayer != true) return null;
    final playerId = eventCode == RefereeCricketEventCodes.run ||
            eventCode == RefereeCricketEventCodes.wicket
        ? state.strikerId
        : state.selectedBowlerId;
    return int.tryParse(playerId ?? '');
  }

  Future<void> _startOver(BuildContext context) async {
    if (_scoreApiLoading.value) return;
    final state = context.read<LiveScoringBloc>().state;
    final bowlerId = int.tryParse(state.selectedBowlerId ?? '');
    if (bowlerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a valid bowler first.')),
      );
      return;
    }
    if (state.currentOverIndex == 0 && !_matchAlreadyLive(context)) {
      if (!_isActionAllowed(context, RefereeScoreActions.start)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cannot start the match yet.'),
          ),
        );
        return;
      }
      final started = await _syncScore(
        context,
        RefereeScoreUpdateRequest.start(),
      );
      if (!context.mounted) return;
      // A 409 here means the backend already started the match (e.g. the
      // screen held a stale snapshot after resume). The reconciliation GET
      // inside _syncScore marks the match live, so continue into scoring.
      if (!started && !_matchAlreadyLive(context)) return;
    }

    final strikerId = int.tryParse(state.strikerId ?? '');
    final nonStrikerId = int.tryParse(state.nonStrikerId ?? '');
    if (strikerId == null ||
        nonStrikerId == null ||
        strikerId == nonStrikerId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select both batters first.')),
      );
      return;
    }

    // START reveals the authoritative teams. Make sure the locally selected
    // players belong to the correct sides before pushing SET_BATTERS.
    await Future<void>.delayed(Duration.zero);
    if (!context.mounted) return;
    final refreshed = context.read<LiveScoringBloc>().state;
    final battingRoster =
        refreshed.currentBattingTeam.bowlers.map((p) => p.id).toSet();
    final bowlingRoster =
        refreshed.currentBowlingTeam.bowlers.map((p) => p.id).toSet();
    if (!battingRoster.contains(strikerId.toString()) ||
        !battingRoster.contains(nonStrikerId.toString()) ||
        !bowlingRoster.contains(bowlerId.toString())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'The batting side has changed. Please re-select batters and bowler.',
          ),
        ),
      );
      return;
    }

    final battersSynced = await _syncScore(
      context,
      RefereeScoreUpdateRequest.setBatters(
        strikerUserId: strikerId,
        nonStrikerUserId: nonStrikerId,
      ),
    );
    if (!context.mounted || !battersSynced) return;

    // Bowler selection is a server-side scoring action. Persist it before
    // entering the over so ADD_EVENT uses the backend's current bowler.
    final bowlerSynced = await _syncScore(
      context,
      RefereeScoreUpdateRequest.setBowler(bowlerUserId: bowlerId),
    );
    if (!context.mounted || !bowlerSynced) return;
    context.read<LiveScoringBloc>().add(StartSelectedOverEvent());
  }

  /// WICKET requires a dismissal type from the backend; ask the referee
  /// before sending the event.
  Future<void> _pickWicketType(
    BuildContext context,
    LiveScoringState state,
  ) async {
    final type = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF12161C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 8, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'How was the batter out?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            ...RefereeWicketTypes.selectable.map(
              (option) => Semantics(
                button: true,
                label: option.label,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(sheetContext).pop(option.code),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Color(0xFFA0A0A0),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (type == null || !context.mounted) return;
    await _addScoreEvent(
      context,
      state,
      eventCode: RefereeCricketEventCodes.wicket,
      wicketType: type,
    );
  }

  Future<void> _addScoreEvent(
    BuildContext context,
    LiveScoringState state, {
    required String eventCode,
    int? value,
    String? wicketType,
  }) async {
    if (_scoreApiLoading.value) return;
    RefereeScoreEventResponse? configuredEvent;
    if (!_isActionAllowed(context, RefereeScoreActions.addEvent)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Scoring is not allowed right now.'),
        ),
      );
      return;
    }
    for (final event in scoreConfig?.scoring.availableEvents ?? const []) {
      if (event.code == eventCode) {
        configuredEvent = event;
        break;
      }
    }
    if (scoreConfig != null &&
        scoreConfig!.scoring.availableEvents.isNotEmpty &&
        configuredEvent == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$eventCode is not available for this match.')),
      );
      return;
    }
    if (configuredEvent != null &&
        configuredEvent.allowedValues.isNotEmpty &&
        value != null &&
        !configuredEvent.allowedValues.contains(value)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Invalid value for $eventCode.')),
      );
      return;
    }
    final teamId = _teamId(state.currentBattingTeam.id);
    if (teamId == null) return;
    final playerId = _selectedPlayerId(state, eventCode);
    if (configuredEvent?.requiresPlayer == true && playerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Set the striker and bowler before scoring.'),
        ),
      );
      return;
    }
    final synced = await _syncScore(
      context,
      RefereeScoreUpdateRequest.addEvent(
        eventCode: eventCode,
        teamId: teamId,
        playerId: playerId,
        value: value,
        wicketType: wicketType,
        eventUuid: newScoreEventUuid(),
      ),
    );
    if (!context.mounted || !synced) return;
    // The backend applies the ball (score, ball count, strike rotation,
    // wickets, over completion) and the returned state is applied above.
  }

  Future<void> _endPeriod(BuildContext context) async {
    if (_scoreApiLoading.value) return;
    if (!_isActionAllowed(context, RefereeScoreActions.endPeriod)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot end the period right now.'),
        ),
      );
      return;
    }
    await _syncScore(
      context,
      RefereeScoreUpdateRequest.endPeriod(),
    );
  }

  Future<void> _startSuperOver(BuildContext context) async {
    if (_scoreApiLoading.value) return;
    await _syncScore(
      context,
      RefereeScoreUpdateRequest.startSuperOver(),
    );
  }

  Future<bool> _submitFinalScore(BuildContext context) async {
    if (_scoreApiLoading.value) return false;
    // COMPLETE is only advertised once every period is closed. When the
    // second innings was finished locally the current period may still be
    // open, so close it first and then complete.
    var synced = await _syncScore(
      context,
      RefereeScoreUpdateRequest.complete(),
    );
    if (!context.mounted) return false;
    if (!synced) {
      final endSynced = await _syncScore(
        context,
        RefereeScoreUpdateRequest.endPeriod(),
      );
      if (!context.mounted || !endSynced) return false;
      synced = await _syncScore(
        context,
        RefereeScoreUpdateRequest.complete(),
      );
      if (!context.mounted || !synced) return false;
    }
    return true;
  }

  Future<bool> _endSession(BuildContext context, String otp) async {
    final numericMatchId = _numericMatchId;
    if (numericMatchId == null) return false;
    final bookingId = this.bookingId?.trim();
    try {
      if (bookingId != null && bookingId.isNotEmpty) {
        await _remote.verifyBookingEndOtp(bookingId, otp: otp);
      } else {
        await _remote.endMatchSession(numericMatchId, otp: otp);
      }
      if (!context.mounted) return true;
      context.read<LiveScoringBloc>().add(SubmitFinalResultEvent());
      try {
        final fresh = await _remote.getMatchScoreData(numericMatchId);
        if (context.mounted) _applyServerScoreState(context, fresh);
      } catch (_) {}
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to end session: $error')),
        );
      }
      return false;
    }
  }

  Future<bool> _withdrawFinalScore(BuildContext context) async {
    final numericMatchId = _numericMatchId;
    if (numericMatchId == null) return false;
    try {
      await _remote.withdrawMatchSession(numericMatchId);
      if (!context.mounted) return true;
      await _reload(context);
      return true;
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unable to withdraw score: $error')),
        );
      }
      return false;
    }
  }

  Future<void> _complete(BuildContext context) async {
    final ok = await _submitFinalScore(context);
    if (!context.mounted || !ok) return;
    context.read<LiveScoringBloc>().add(SubmitFinalResultEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LiveScoringBloc, LiveScoringState>(
      listener: (context, state) {
        // Add API/save-error listener here later if needed.
      },
      builder: (context, state) {
        final submitted = state.step == LiveScoringStep.resultSubmitted;

        final finalResult = state.step == LiveScoringStep.finalResult ||
            state.step == LiveScoringStep.superOverFinalResult;

        // Guard accidental back-outs while the match is LIVE. Resume is
        // always safe: the backend holds the authoritative state.
        final needsGuard =
            state.matchLive && state.step != LiveScoringStep.resultSubmitted;

        return PopScope(
          canPop: !needsGuard,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && needsGuard) {
              _confirmExit(context);
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xFF090C10),
            body: SafeArea(
              bottom: false,
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  20 * context.sportoScale,

                  // Result submitted screenshot does not
                  // contain the normal header.
                  submitted
                      ? 16 * context.sportoScale
                      : 10 * context.sportoScale,

                  20 * context.sportoScale,

                  40 * context.sportoScale,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ===========================================
                    // HEADER
                    // ===========================================

                    if (!submitted) ...[
                      ValueListenableBuilder<String>(
                        valueListenable: finalHeaderTitle,
                        builder: (context, finalTitle, _) {
                          final title =
                              finalResult ? finalTitle : 'Cricket Score Entry';
                          return ScoringRedesignHeader(
                            scale: context.sportoScale,
                            title: title,
                            onBack: () {
                              if (context.canPop()) {
                                context.pop();
                              }
                            },
                          );
                        },
                      ),
                      SizedBox(
                        height: 6 * context.sportoScale,
                      ),
                      if (scoreConfig != null && !_scoreApiEnabled) ...[
                        const SportoLiveNoticeBar(
                          text:
                              'Scoring is disabled for this match by backend.',
                        ),
                        SizedBox(
                          height: 16 * context.sportoScale,
                        ),
                      ],
                    ],

                    // ===========================================
                    // CURRENT STEP
                    // ===========================================

                    AnimatedSwitcher(
                      duration: const Duration(
                        milliseconds: 220,
                      ),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: KeyedSubtree(
                        key: ValueKey(
                          '${state.step}-'
                          '${state.inningsNumber}-'
                          '${state.superOverInningsNumber}-'
                          '${state.currentOverIndex}',
                        ),
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _scoreApiLoading,
                          builder: (context, loading, _) => _buildStep(
                            context,
                            state,
                            apiLoading: loading,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF1C2026),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text(
          'Leave live scoring?',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'The match is LIVE. Your progress is safe — the backend keeps '
          'the authoritative state and you can resume from Matches.',
          style: TextStyle(color: Color(0xFFAAAAAA)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Leave',
              style: TextStyle(color: Color(0xFFFE464B)),
            ),
          ),
        ],
      ),
    );
    if (leave == true && context.mounted && context.canPop()) {
      context.pop();
    }
  }

  // ==========================================================
  // STEP ROUTER
  // ==========================================================

  Widget _buildStep(
    BuildContext context,
    LiveScoringState state, {
    bool apiLoading = false,
  }) {
    switch (state.step) {
      case LiveScoringStep.selectBowler:
        return _redesignedSelectBowler(
          context,
          state,
          apiLoading: apiLoading,
        );

      case LiveScoringStep.scoring:
        return _redesignedScoring(
          context,
          state,
        );

      case LiveScoringStep.overComplete:
        return _redesignedOverComplete(
          context,
          state,
        );

      case LiveScoringStep.inningsBreak:
        return _redesignedInningsBreak(
          context,
          state,
        );

      case LiveScoringStep.finalResult:
        return _redesignedFinalResult(
          context,
          state,
        );

      case LiveScoringStep.superOverReady:
        return _redesignedSuperOverReady(
          context,
          state,
        );

      case LiveScoringStep.superOverSelectBowler:
        return _redesignedSuperOverSelectBowler(
          context,
          state,
          apiLoading: apiLoading,
        );

      case LiveScoringStep.superOverScoring:
        return _redesignedScoring(
          context,
          state,
        );

      case LiveScoringStep.superOverComplete:
        return _redesignedSuperOverComplete(
          context,
          state,
        );

      case LiveScoringStep.superOverBreak:
        return _redesignedSuperOverBreak(
          context,
          state,
        );

      case LiveScoringStep.superOverFinalResult:
        return _redesignedSuperOverFinalResult(
          context,
          state,
        );

      case LiveScoringStep.resultSubmitted:
        return _redesignedResultSubmitted(
          context,
          state,
        );
    }
  }

  // ==========================================================
  // ==========================================================
  // REDESIGNED (scoring_redesign package) STEP WIDGETS
  // ==========================================================

  String get _sportLabel {
    final value = scoreConfig?.sportName?.trim() ?? '';
    return value.isEmpty ? 'Cricket' : value;
  }

  /// Booking source from the score payload (`booking_source` /
  /// `source_type`), or `''` when the backend sent none. Never assumed.
  String get _sourceLabel {
    final raw = scoreConfig?.raw ?? const <String, dynamic>{};
    final match = raw['match'] is Map
        ? Map<String, dynamic>.from(raw['match'] as Map)
        : const <String, dynamic>{};
    final text = [
      raw['booking_source'],
      raw['source_type'],
      match['booking_source'],
      match['source_type'],
      match['source'],
    ]
        .whereType<Object>()
        .map((value) => value.toString().trim().toLowerCase())
        .join(' ');
    if (text.contains('partner')) return 'by Partner';
    if (text.contains('tournament')) return 'by Tournament';
    if (text.contains('user') || text.contains('player')) return 'by User';
    return '';
  }

  String get _codeLabel {
    final number = scoreConfig?.matchNumber;
    if (number != null) return 'SP-$number';
    return matchCode.replaceFirst('Match ', 'SP-');
  }

  String get _stageLabel => scoreConfig?.formatName?.trim() ?? '';

  String get _tournamentLabel => scoreConfig?.tournamentName?.trim() ?? '';

  String get _venueLabel {
    final venue = scoreConfig?.venueName?.trim() ?? '';
    if (venue.isNotEmpty) return venue;
    return scoreConfig?.venueLocation?.trim() ?? '';
  }

  String _overProgress(LiveScoringState state) {
    final limit = state.regulationOvers > 0 ? '/${state.regulationOvers}' : '';
    return 'Over ${state.displayOver}$limit';
  }

  String _completedOverProgress(LiveScoringState state) {
    final limit = state.regulationOvers > 0 ? '/${state.regulationOvers}' : '';
    return 'Over ${state.regulationOvers > 0 ? state.regulationOvers : state.displayOver - 1}$limit';
  }

  List<ScoringRedesignBall> _redesignBalls(LiveScoringState state) {
    final legal = state.currentOverDeliveries
        .where((delivery) => delivery.isLegal)
        .take(6)
        .toList();
    final balls = <ScoringRedesignBall>[];
    for (final delivery in legal) {
      switch (delivery.type) {
        case ScoringDeliveryType.wicket:
          balls.add(
            const ScoringRedesignBall(
              label: 'W',
              style: ScoringRedesignBallStyle.wicket,
            ),
          );
          break;
        case ScoringDeliveryType.run:
          if (delivery.runs == 4) {
            balls.add(
              const ScoringRedesignBall(
                label: '4',
                style: ScoringRedesignBallStyle.four,
              ),
            );
          } else if (delivery.runs == 6) {
            balls.add(
              const ScoringRedesignBall(
                label: '6',
                style: ScoringRedesignBallStyle.six,
              ),
            );
          } else {
            balls.add(
              ScoringRedesignBall.run('${delivery.runs}'),
            );
          }
          break;
        case ScoringDeliveryType.wide:
        case ScoringDeliveryType.noBall:
          break;
      }
    }
    while (balls.length < 6) {
      balls.add(const ScoringRedesignBall.empty());
    }
    return balls;
  }

  Widget _redesignedSportCard(BuildContext context) => ScoringRedesignSportCard(
        scale: context.sportoScale,
        sport: _sportLabel,
        code: _codeLabel,
        source: _sourceLabel,
        status: 'Ongoing',
      );

  Widget _redesignedSummary(
    BuildContext context,
    LiveScoringState state, {
    bool showScores = false,
    String? leftTeam,
    String? rightTeam,
    String? leftScore,
    String? rightScore,
  }) {
    return ScoringRedesignMatchSummary(
      scale: context.sportoScale,
      stage: _stageLabel,
      tournament: _tournamentLabel,
      venue: _venueLabel,
      leftTeam: leftTeam ?? state.currentBattingTeam.name,
      leftRole: 'Batting',
      leftScore: leftScore ?? state.scoreText,
      rightTeam: rightTeam ?? state.currentBowlingTeam.name,
      rightRole: 'Bowling',
      rightScore: rightScore,
      showScores: showScores,
    );
  }

  Widget _redesignedSelectBowler(
    BuildContext context,
    LiveScoringState state, {
    bool apiLoading = false,
  }) {
    final scale = context.sportoScale;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(context, state),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          title: state.isSuperOver
              ? 'Super Over - ${state.currentBattingTeam.name}'
              : null,
          score: state.scoreText,
          overText: _overProgress(state),
          ballText: 'Ball ${state.legalBallCount}/6',
          showOverText: !state.isSuperOver,
        ),
        SizedBox(height: 21 * scale),
        _RedesignedBowlerStep(
          state: state,
          apiLoading: apiLoading,
          isSuperOver: state.isSuperOver,
          onSelectStriker: (id) =>
              context.read<LiveScoringBloc>().add(SelectStrikerEvent(id)),
          onSelectNonStriker: (id) =>
              context.read<LiveScoringBloc>().add(SelectNonStrikerEvent(id)),
          onSelectBowler: (id) =>
              context.read<LiveScoringBloc>().add(SelectBowlerEvent(id)),
          onStartOver: () => _startOver(context),
        ),
      ],
    );
  }

  Widget _redesignedScoring(
    BuildContext context,
    LiveScoringState state,
  ) {
    final scale = context.sportoScale;
    final runValues = _allowedRunValues;
    final eventCodes = _availableEventCodes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(context, state),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          title: state.isSuperOver
              ? 'Super Over - ${state.currentBattingTeam.name}'
              : null,
          score: state.scoreText,
          overText: _overProgress(state),
          ballText: 'Ball ${state.legalBallCount}/6',
          showOverText: !state.isSuperOver,
          showThisOver: true,
          bowlerName: state.currentBowlerName,
          balls: _redesignBalls(state),
        ),
        if (state.target != null) ...[
          SizedBox(height: 12 * scale),
          _chaseNotice(
            scale,
            'Target ${state.target} · ${state.runsRequired} runs required',
          ),
        ],
        SizedBox(height: 21 * scale),
        if (state.awaitingReplacement)
          _replacementBatters(context, state)
        else
          ScoringRedesignRunPad(
            scale: scale,
            bowlerName: state.currentBowlerName,
            runValues: runValues,
            showWicket: eventCodes.contains(RefereeCricketEventCodes.wicket),
            showWide: eventCodes.contains(RefereeCricketEventCodes.wide),
            showNoBall: eventCodes.contains(RefereeCricketEventCodes.noBall),
            onRun: (runs) => _addScoreEvent(
              context,
              state,
              eventCode: RefereeCricketEventCodes.run,
              value: runs,
            ),
            onWicket: () => _pickWicketType(context, state),
            onWide: () => _addScoreEvent(
              context,
              state,
              eventCode: RefereeCricketEventCodes.wide,
            ),
            onNoBall: () => _addScoreEvent(
              context,
              state,
              eventCode: RefereeCricketEventCodes.noBall,
            ),
          ),
        if (state.strikerId == null || state.currentBowlerName.isEmpty) ...[
          SizedBox(height: 16 * scale),
          _missingStepData(context),
        ],
      ],
    );
  }

  Widget _chaseNotice(double scale, String text) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 12 * scale,
        vertical: 8 * scale,
      ),
      decoration: BoxDecoration(
        color: const Color(0x1A7AD3FF),
        borderRadius: BorderRadius.circular(10 * scale),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12 * scale,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF7AD3FF),
        ),
      ),
    );
  }

  Widget _replacementBatters(
    BuildContext context,
    LiveScoringState state,
  ) {
    return ScoringRedesignBowlerList(
      scale: context.sportoScale,
      title: 'Select Replacement Batter',
      options: state.replacementBatters
          .map(
            (player) => ScoringRedesignBowlerOption(
              id: player.id,
              name: player.displayName,
              selected: false,
              enabled: true,
            ),
          )
          .toList(),
      onSelected: (playerId) async {
        if (_scoreApiLoading.value) return;
        final striker = int.tryParse(playerId);
        final nonStriker = int.tryParse(state.nonStrikerId ?? '');
        if (striker == null || nonStriker == null) return;
        await _syncScore(
          context,
          RefereeScoreUpdateRequest.setBatters(
            strikerUserId: striker,
            nonStrikerUserId: nonStriker,
          ),
        );
      },
    );
  }

  Widget _redesignedOverComplete(
    BuildContext context,
    LiveScoringState state,
  ) {
    final scale = context.sportoScale;
    final completedOver = state.displayOver - 1;
    final nextOver = state.displayOver;
    final nextIsLastOver =
        state.regulationOvers > 0 && nextOver == state.regulationOvers;
    final buttonText = nextIsLastOver
        ? 'Let’s Begin $nextOver Last Over'
        : 'Select Bowler for Over $nextOver';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(context, state),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          score: state.scoreText,
          overText:
              'Over $completedOver${state.regulationOvers > 0 ? '/${state.regulationOvers}' : ''}',
          ballText: 'Ball ${state.legalBallCount}/6',
          showThisOver: true,
          bowlerName: state.currentBowlerName,
          balls: _redesignBalls(state),
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignNoticePill(
          scale: scale,
          text: 'Over $completedOver completed.',
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignPrimaryButton(
          scale: scale,
          label: buttonText,
          onTap: () {
            context.read<LiveScoringBloc>().add(ContinueAfterOverEvent());
          },
        ),
      ],
    );
  }

  Widget _redesignedInningsBreak(
    BuildContext context,
    LiveScoringState state,
  ) {
    final scale = context.sportoScale;
    final first = state.firstInnings;
    if (first == null) return _missingStepData(context);
    final chasingTeam = state.firstBowlingTeam;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(
          context,
          state,
          showScores: true,
          leftTeam: first.battingTeamName,
          rightTeam: chasingTeam.name,
          leftScore: first.scoreText,
          rightScore: 'Yet to Bat',
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          title: first.battingTeamName,
          score: first.scoreText,
          overText: _completedOverProgress(state),
          ballText: 'Ball 6/6',
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignInningsCompletedCard(
          scale: scale,
          leftTeam: first.battingTeamName,
          leftRole: 'Batting',
          leftScore: first.scoreText,
          rightTeam: chasingTeam.name,
          rightRole: 'Bowling',
          rightScore: 'Yet to Bat',
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignPrimaryButton(
          scale: scale,
          label: 'Start 2nd Innings',
          onTap: () => _endPeriod(context),
        ),
      ],
    );
  }

  Widget _redesignedFinalResult(
    BuildContext context,
    LiveScoringState state,
  ) {
    final first = state.firstInnings;
    final second = state.secondInnings;
    if (first == null || second == null) {
      return _missingStepData(context);
    }
    final scale = context.sportoScale;
    return ScoringRedesignFinalFlow(
      scale: scale,
      sport: _sportLabel,
      code: _codeLabel,
      source: _sourceLabel,
      stage: _stageLabel,
      tournament: _tournamentLabel,
      venue: _venueLabel,
      leftTeam: first.battingTeamName,
      rightTeam: second.battingTeamName,
      leftScore: first.scoreText,
      rightScore: second.scoreText,
      winner: state.regulationWinner ?? 'Match Tied',
      scoreOverText: state.regulationOvers > 0
          ? 'Over ${state.regulationOvers}/${state.regulationOvers}'
          : 'Over ${state.displayOver}',
      scoreBallText: 'Ball 6/6',
      sessionStartedText: _sessionStartedText(),
      expectedOtp: _expectedEndOtp(),
      onSubmit: () => _submitFinalScore(context),
      onComplete: (otp) => _endSession(context, otp),
      onWithdraw: bookingId == null ? () => _withdrawFinalScore(context) : null,
      onHeaderTitle: (title) => finalHeaderTitle.value = title,
    );
  }

  Widget _redesignedSuperOverReady(
    BuildContext context,
    LiveScoringState state,
  ) {
    final scale = context.sportoScale;
    final first = state.firstInnings;
    final second = state.secondInnings;
    final hasSuperOverScores = state.firstSuperOverInnings != null &&
        state.secondSuperOverInnings != null;
    final tiedLine = hasSuperOverScores
        ? 'Tied ${state.firstSuperOverInnings!.runs}'
            '\u2013${state.secondSuperOverInnings!.runs} \u2014 '
            'Super Over required.'
        : (first != null && second != null
            ? 'Tied ${first.runs}\u2013${second.runs} \u2014 Super Over required.'
            : 'Scores are level \u2014 a Super Over is required.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(
          context,
          state,
          showScores: true,
          leftTeam: first?.battingTeamName,
          rightTeam: second?.battingTeamName,
          leftScore: first?.scoreText,
          rightScore: second?.scoreText,
        ),
        if (first != null) ...[
          SizedBox(height: 20 * scale),
          ScoringRedesignScoreCard(
            scale: scale,
            score: first.scoreText,
            overText: state.regulationOvers > 0
                ? 'Over ${state.regulationOvers}/${state.regulationOvers}'
                : 'Innings completed',
            ballText: 'Ball 6/6',
          ),
        ],
        SizedBox(height: 20 * scale),
        ScoringRedesignTieWarning(scale: scale, message: tiedLine),
        if (hasSuperOverScores) ...[
          SizedBox(height: 20 * scale),
          ScoringRedesignInningsCompletedCard(
            scale: scale,
            title: 'Super Over Innings Completed',
            showRoles: false,
            leftTeam: state.firstSuperOverInnings!.battingTeamName,
            leftRole: '',
            leftScore: state.firstSuperOverInnings!.scoreText,
            rightTeam: state.secondSuperOverInnings!.battingTeamName,
            rightRole: '',
            rightScore: state.secondSuperOverInnings!.scoreText,
          ),
        ],
        SizedBox(height: 20 * scale),
        ScoringRedesignPrimaryButton(
          scale: scale,
          label: state.superOverRound == 0
              ? 'Start Super Over'
              : 'Start Another Super Over',
          onTap: () => _startSuperOver(context),
        ),
      ],
    );
  }

  Widget _redesignedSuperOverSelectBowler(
    BuildContext context,
    LiveScoringState state, {
    bool apiLoading = false,
  }) {
    final scale = context.sportoScale;
    final first = state.firstInnings;
    final second = state.secondInnings;
    final firstSuperOver = state.firstSuperOverInnings;
    final opponentSuperOver = state.superOverInningsNumber == 2 &&
            firstSuperOver != null
        ? '${firstSuperOver.battingTeamName}\u2019s Super Over already posted '
            '${firstSuperOver.scoreText}.'
        : '';
    final tieBreaker = first != null && second != null
        ? 'Regulation tied ${first.runs}-${second.runs}. '
            'One extra over each, ${state.currentBattingTeam.name} batting.'
            '${opponentSuperOver.isEmpty ? '' : ' $opponentSuperOver'}'
        : 'Scores are level. One extra over each.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(
          context,
          state,
          showScores: true,
          leftTeam: first?.battingTeamName,
          rightTeam: second?.battingTeamName,
          leftScore: first?.scoreText,
          rightScore: second?.scoreText,
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignTieBreakerCard(scale: scale, message: tieBreaker),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          title: 'Super Over - ${state.currentBattingTeam.name}',
          score: state.scoreText,
          overText: '',
          ballText: 'Ball ${state.legalBallCount}/6',
          showOverText: false,
        ),
        SizedBox(height: 21 * scale),
        _RedesignedBowlerStep(
          state: state,
          apiLoading: apiLoading,
          isSuperOver: true,
          onSelectStriker: (id) =>
              context.read<LiveScoringBloc>().add(SelectStrikerEvent(id)),
          onSelectNonStriker: (id) =>
              context.read<LiveScoringBloc>().add(SelectNonStrikerEvent(id)),
          onSelectBowler: (id) =>
              context.read<LiveScoringBloc>().add(SelectBowlerEvent(id)),
          onStartOver: () => _startOver(context),
        ),
      ],
    );
  }

  Widget _redesignedSuperOverBreak(
    BuildContext context,
    LiveScoringState state,
  ) {
    final scale = context.sportoScale;
    final first = state.firstSuperOverInnings;
    if (first == null) return _missingStepData(context);
    final chasingTeam = state.currentBowlingTeam;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        _redesignedSummary(
          context,
          state,
          showScores: true,
          leftTeam: state.firstInnings?.battingTeamName,
          rightTeam: state.secondInnings?.battingTeamName,
          leftScore: state.firstInnings?.scoreText,
          rightScore: state.secondInnings?.scoreText,
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          title: 'Super Over - ${first.battingTeamName}',
          score: first.scoreText,
          overText: '',
          ballText: 'Ball 6/6',
          showOverText: false,
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignInningsCompletedCard(
          scale: scale,
          title: 'Super Over Innings Completed',
          showRoles: false,
          leftTeam: first.battingTeamName,
          leftRole: '',
          leftScore: first.scoreText,
          rightTeam: chasingTeam.name,
          rightRole: '',
          rightScore: 'Yet to Bat',
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignPrimaryButton(
          scale: scale,
          label: 'Start Super Over 2nd Innings',
          onTap: () => _endPeriod(context),
        ),
      ],
    );
  }

  Widget _redesignedSuperOverComplete(
    BuildContext context,
    LiveScoringState state,
  ) {
    final scale = context.sportoScale;
    final first = state.firstSuperOverInnings;
    final second = state.secondSuperOverInnings;
    if (first == null || second == null) {
      return _missingStepData(context);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _redesignedSportCard(context),
        SizedBox(height: 20 * scale),
        ScoringRedesignScoreCard(
          scale: scale,
          title: 'Super Over - ${second.battingTeamName}',
          score: second.scoreText,
          overText: '',
          ballText: 'Ball 6/6',
          showOverText: false,
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignInningsCompletedCard(
          scale: scale,
          title: 'Super Over Innings Completed',
          showRoles: false,
          leftTeam: first.battingTeamName,
          leftRole: '',
          leftScore: first.scoreText,
          rightTeam: second.battingTeamName,
          rightRole: '',
          rightScore: second.scoreText,
        ),
        SizedBox(height: 20 * scale),
        ScoringRedesignPrimaryButton(
          scale: scale,
          label: 'Proceed to Submit Result',
          onTap: () => _complete(context),
        ),
      ],
    );
  }

  Widget _redesignedSuperOverFinalResult(
    BuildContext context,
    LiveScoringState state,
  ) {
    final first = state.firstInnings;
    final second = state.secondInnings;
    final firstSuperOver = state.firstSuperOverInnings;
    final secondSuperOver = state.secondSuperOverInnings;
    if (first == null || second == null) {
      return _missingStepData(context);
    }
    if (firstSuperOver == null || secondSuperOver == null) {
      return _redesignedFinalResult(context, state);
    }
    final scale = context.sportoScale;
    return ScoringRedesignFinalFlow(
      scale: scale,
      sport: _sportLabel,
      code: _codeLabel,
      source: _sourceLabel,
      stage: _stageLabel,
      tournament: _tournamentLabel,
      venue: _venueLabel,
      leftTeam: first.battingTeamName,
      rightTeam: second.battingTeamName,
      leftScore: first.scoreText,
      rightScore: second.scoreText,
      winner: state.superOverWinner ?? 'Match Tied',
      scoreOverText: 'Over 1/1',
      scoreBallText: 'Ball 6/6',
      sessionStartedText: _sessionStartedText(),
      expectedOtp: _expectedEndOtp(),
      superOverLeftTeam: firstSuperOver.battingTeamName,
      superOverRightTeam: secondSuperOver.battingTeamName,
      superOverLeftScore: firstSuperOver.scoreText,
      superOverRightScore: secondSuperOver.scoreText,
      onSubmit: () => _submitFinalScore(context),
      onComplete: (otp) => _endSession(context, otp),
      onWithdraw: bookingId == null ? () => _withdrawFinalScore(context) : null,
      onHeaderTitle: (title) => finalHeaderTitle.value = title,
    );
  }

  Widget _redesignedResultSubmitted(
    BuildContext context,
    LiveScoringState state,
  ) {
    final first = state.firstInnings;
    final second = state.secondInnings;
    if (first == null || second == null) {
      return _missingStepData(context);
    }
    final hasSuperOver = state.firstSuperOverInnings != null &&
        state.secondSuperOverInnings != null;
    final winner =
        hasSuperOver ? state.superOverWinner : state.regulationWinner;
    return ScoringRedesignResultSubmitted(
      scale: context.sportoScale,
      sport: _sportLabel,
      code: _codeLabel,
      source: _sourceLabel,
      stage: _stageLabel,
      tournament: _tournamentLabel,
      venue: _venueLabel,
      leftTeam: first.battingTeamName,
      leftScore: first.scoreText,
      rightTeam: second.battingTeamName,
      rightScore: second.scoreText,
      winner: winner ?? 'Result pending',
      superOverLeftTeam:
          hasSuperOver ? state.firstSuperOverInnings!.battingTeamName : null,
      superOverRightTeam:
          hasSuperOver ? state.secondSuperOverInnings!.battingTeamName : null,
      superOverLeftScore:
          hasSuperOver ? state.firstSuperOverInnings!.scoreText : null,
      superOverRightScore:
          hasSuperOver ? state.secondSuperOverInnings!.scoreText : null,
      onViewHistory: () => context.go(AppRouter.matchHistoryPath),
    );
  }

  String? _expectedEndOtp() {
    const keys = ['match_otp', 'session_otp', 'end_otp', 'otp'];
    String? read(Map<String, dynamic> raw) {
      for (final key in keys) {
        final value = raw[key];
        if (value is String && value.trim().isNotEmpty) return value.trim();
        if (value is num) return value.toString();
      }
      for (final nestedKey in ['match', 'booking', 'assignment', 'session']) {
        final nested = raw[nestedKey];
        if (nested is Map) {
          final found = read(Map<String, dynamic>.from(nested));
          if (found != null) return found;
        }
      }
      return null;
    }

    return read(scoreConfig?.raw ?? const {});
  }

  String _sessionStartedText() {
    final raw = scoreConfig?.raw ?? const {};
    const keys = [
      'session_started_at',
      'started_at',
      'started_time',
      'start_time',
    ];
    Object? value;
    for (final key in keys) {
      value = raw[key];
      if (value != null) break;
    }
    if (value == null) {
      for (final nestedKey in ['match', 'schedule']) {
        final nested = raw[nestedKey];
        if (nested is Map) {
          for (final key in keys) {
            value = nested[key];
            if (value != null) break;
          }
        }
        if (value != null) break;
      }
    }
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return 'Session Started via OTP';
    String? formatted;
    final parsed = DateTime.tryParse(text.replaceFirst(' ', 'T'));
    if (parsed != null) {
      final hour = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
      final minute = parsed.minute.toString().padLeft(2, '0');
      final period = parsed.hour >= 12 ? 'PM' : 'AM';
      formatted = '$hour:$minute $period';
    } else {
      final match = RegExp(r'(\d{1,2}):(\d{2})').firstMatch(text);
      if (match != null) {
        var hour = int.tryParse(match.group(1)!) ?? 0;
        final minute = match.group(2)!;
        final period = hour >= 12 ? 'PM' : 'AM';
        if (hour > 12) hour -= 12;
        if (hour == 0) hour = 12;
        formatted = '$hour:$minute $period';
      }
    }
    return formatted == null
        ? 'Session Started via OTP'
        : 'Session Started via OTP at $formatted';
  }
}

class _RedesignedBowlerStep extends StatefulWidget {
  final LiveScoringState state;
  final bool apiLoading;
  final bool isSuperOver;
  final ValueChanged<String> onSelectStriker;
  final ValueChanged<String> onSelectNonStriker;
  final ValueChanged<String> onSelectBowler;
  final VoidCallback onStartOver;

  const _RedesignedBowlerStep({
    required this.state,
    required this.apiLoading,
    this.isSuperOver = false,
    required this.onSelectStriker,
    required this.onSelectNonStriker,
    required this.onSelectBowler,
    required this.onStartOver,
  });

  @override
  State<_RedesignedBowlerStep> createState() => _RedesignedBowlerStepState();
}

class _RedesignedBowlerStepState extends State<_RedesignedBowlerStep> {
  late bool _openersDone;

  @override
  void initState() {
    super.initState();
    _openersDone = widget.state.openersConfigured;
  }

  @override
  void didUpdateWidget(covariant _RedesignedBowlerStep oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.state.openersConfigured) {
      _openersDone = false;
    }
  }

  List<ScoringRedesignBowlerOption> _batterOptions({String? excludeId}) {
    final state = widget.state;
    return state.currentBattingTeam.bowlers
        .where((player) => !state.dismissedPlayerIds.contains(player.id))
        .map(
          (player) => ScoringRedesignBowlerOption(
            id: player.id,
            name: player.name,
            selected:
                player.id == state.strikerId || player.id == state.nonStrikerId,
            enabled: player.id != excludeId,
          ),
        )
        .toList();
  }

  List<ScoringRedesignBowlerOption> _bowlerOptions() {
    final state = widget.state;
    return state.availableBowlers.map((bowler) {
      return ScoringRedesignBowlerOption(
        id: bowler.id,
        name: bowler.displayName,
        selected: state.selectedBowlerId == bowler.id,
        enabled: state.currentOverDeliveries.isEmpty
            ? state.isBowlerEligible(bowler)
            : state.selectedBowlerId == bowler.id,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    final state = widget.state;

    if (!state.openersConfigured || !_openersDone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScoringRedesignBowlerList(
            scale: scale,
            title: 'Select Striker',
            options: _batterOptions(excludeId: state.nonStrikerId),
            onSelected: widget.onSelectStriker,
          ),
          SizedBox(height: 20 * scale),
          ScoringRedesignBowlerList(
            scale: scale,
            title: 'Select Non-Striker',
            options: _batterOptions(excludeId: state.strikerId),
            onSelected: widget.onSelectNonStriker,
          ),
          SizedBox(height: 20 * scale),
          ScoringRedesignPrimaryButton(
            scale: scale,
            label: 'Continue',
            onTap: state.openersConfigured
                ? () => setState(() => _openersDone = true)
                : null,
          ),
        ],
      );
    }

    final buttonIdle = widget.isSuperOver
        ? 'Start Super Over'
        : 'Start Over ${state.displayOver}';
    return ScoringRedesignBowlerList(
      scale: scale,
      title: widget.isSuperOver
          ? 'Select Super Over Bowler'
          : 'Select Bowler for — Over ${state.displayOver}',
      options: _bowlerOptions(),
      onSelected: widget.onSelectBowler,
      actionLabel: widget.apiLoading ? 'Starting…' : buttonIdle,
      actionEnabled: state.selectedBowler != null &&
          state.openersConfigured &&
          !widget.apiLoading,
      onAction: widget.onStartOver,
    );
  }
}
