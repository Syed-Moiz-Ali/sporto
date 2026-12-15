import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:referee_data/referee_data.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../../core/di/dependency_injector.dart';
import '../widgets/scorecard_redesign_widgets.dart';

/// Completed-match result / scorecard (Figma 43/45 + 87/104/105 visual
/// language). Data still comes from the same three referee endpoints:
/// `GET /matches/{id}/result`, `/scorecard` and `/score/events`.
class MatchResultScreen extends StatefulWidget {
  /// Test-only overrides; production leaves them null so every value is
  /// loaded from [DependencyInjector.instance.refereeRemoteDataSource].
  static Future<RefereeMatchResultResponse?> Function(int matchId)?
      debugResultOverride;
  static Future<RefereeScorecardResponse?> Function(int matchId)?
      debugScorecardOverride;
  static Future<RefereeScoreEventsPage?> Function(int matchId)?
      debugEventsOverride;

  final String? matchId;

  const MatchResultScreen({super.key, this.matchId});

  @override
  State<MatchResultScreen> createState() => _MatchResultScreenState();
}

class _MatchResultScreenState extends State<MatchResultScreen> {
  RefereeRemoteDataSource get _remote =>
      DependencyInjector.instance.refereeRemoteDataSource;

  late Future<_ResultPayload> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_ResultPayload> _load() async {
    final id = int.tryParse(widget.matchId ?? '');
    if (id == null) {
      throw const FormatException('Match id is missing.');
    }
    RefereeMatchResultResponse? result;
    RefereeScorecardResponse? scorecard;
    RefereeScoreEventsPage? events;
    try {
      final override = MatchResultScreen.debugResultOverride;
      result = override != null
          ? await override(id)
          : await _remote.getMatchResult(id);
    } catch (_) {}
    try {
      final override = MatchResultScreen.debugScorecardOverride;
      scorecard = override != null
          ? await override(id)
          : await _remote.getMatchScorecard(id);
    } catch (_) {}
    try {
      final override = MatchResultScreen.debugEventsOverride;
      events = override != null
          ? await override(id)
          : await _remote.listMatchScoreEvents(
              id,
              perPage: 100,
              order: 'desc',
            );
    } catch (_) {}
    return _ResultPayload(
      result: result,
      scorecard: scorecard,
      events: events,
    );
  }

  void _retry() {
    final next = _load();
    setState(() {
      _future = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = context.sportoScale;
    return Scaffold(
      backgroundColor: const Color(0xFF090C10),
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<_ResultPayload>(
          future: _future,
          builder: (context, snapshot) {
            final payload = snapshot.data;
            final header = ScorecardRedesignHeader(
              scale: scale,
              title: _headerTitle(payload),
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                }
              },
            );
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Column(
                children: [
                  header,
                  Expanded(child: ScorecardRedesignSkeleton(scale: scale)),
                ],
              );
            }
            if (snapshot.hasError ||
                payload == null ||
                (payload.result == null &&
                    payload.scorecard == null &&
                    (payload.events == null ||
                        payload.events!.items.isEmpty))) {
              return Column(
                children: [
                  header,
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(
                        20 * scale,
                        20 * scale,
                        20 * scale,
                        40 * scale,
                      ),
                      children: [
                        ScorecardRedesignErrorCard(
                          scale: scale,
                          message: snapshot.error?.toString() ??
                              'Unable to load the match result.',
                          onRetry: _retry,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: [
                header,
                Expanded(child: _ResultBody(payload: payload, scale: scale)),
              ],
            );
          },
        ),
      ),
    );
  }

  String _headerTitle(_ResultPayload? payload) {
    final scorecard = payload?.scorecard;
    final raw = scorecard?.raw ?? const <String, dynamic>{};
    for (final key in const [
      'tournament_name',
      'tournament',
      'match_name',
      'title'
    ]) {
      final value = raw[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return 'Match Result';
  }
}

class _ResultPayload {
  const _ResultPayload({this.result, this.scorecard, this.events});

  final RefereeMatchResultResponse? result;
  final RefereeScorecardResponse? scorecard;
  final RefereeScoreEventsPage? events;
}

class _ResultBody extends StatelessWidget {
  final _ResultPayload payload;
  final double scale;

  const _ResultBody({required this.payload, required this.scale});

  @override
  Widget build(BuildContext context) {
    final result = payload.result;
    final scorecard = payload.scorecard;
    final events = payload.events;
    final raw = scorecard?.raw ?? const <String, dynamic>{};

    final sport = _firstText([raw['sport_name'], raw['sport']]);
    final code = _firstText([
      scorecard?.matchCode,
      result?.matchCode,
    ]);
    final sourceRaw = _firstText([raw['booking_source']])?.toLowerCase();
    final source = sourceRaw == 'partner'
        ? 'by Partner'
        : sourceRaw == 'direct' || sourceRaw == 'user'
            ? 'Direct'
            : null;
    final status = _statusLabel(scorecard, result);

    final teams = scorecard == null
        ? const <RefereeScorecardTeam>[]
        : scorecardTeams(scorecard, null);
    final left = teams.isNotEmpty ? teams[0] : null;
    final right = teams.length > 1 ? teams[1] : null;

    final winner = _winnerName(scorecard, result);
    final winnerSubtitle = _winnerSubtitle(scorecard, result, winner);
    final superRows = <ScorecardRedesignSuperOverRow>[];
    if (scorecard != null && left != null && right != null) {
      final leftSuper = scorecardSuperOverScore(scorecard, left.id);
      final rightSuper = scorecardSuperOverScore(scorecard, right.id);
      if (leftSuper != null || rightSuper != null) {
        superRows.add(
          ScorecardRedesignSuperOverRow(
            leftScore: leftSuper ?? '\u2014',
            rightScore: rightSuper ?? '\u2014',
          ),
        );
      }
    }

    final player = _playerOfMatch(scorecard, result);
    final playerRuns = player == null || scorecard == null
        ? null
        : _playerRuns(scorecard, player);
    final playerWickets = player == null || scorecard == null
        ? null
        : _playerWickets(scorecard, player);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20 * scale,
        4 * scale,
        20 * scale,
        40 * scale,
      ),
      children: [
        if (sport != null || code != null || source != null || status != null)
          Padding(
            padding: EdgeInsets.only(bottom: 20 * scale),
            child: ScorecardRedesignMetaPills(
              scale: scale,
              sport: sport ?? '',
              code: code ?? '',
              source: source ?? '',
              status: status ?? '',
            ),
          ),
        if (scorecard != null && left != null && right != null) ...[
          ScorecardRedesignMatchSummaryCard(
            scale: scale,
            leftTeam: left.name,
            leftScore: scorecardTeamScore(scorecard, left.id, null),
            rightTeam: right.name,
            rightScore: scorecardTeamScore(scorecard, right.id, null),
            superOvers: superRows,
            winnerName: winner,
            winnerSubtitle: winnerSubtitle,
            showWinner: winner != null && winner.trim().isNotEmpty,
          ),
          SizedBox(height: 20 * scale),
        ] else if (winner != null && winner.trim().isNotEmpty) ...[
          ScorecardRedesignWinnerPill(
            scale: scale,
            winner: winner,
            subtitle: winnerSubtitle ?? winner,
          ),
          SizedBox(height: 20 * scale),
        ],
        if (result != null && result.isPending) ...[
          _StatusNotice(
            scale: scale,
            message: result.message?.trim().isNotEmpty == true
                ? result.message!.trim()
                : 'Result pending.',
          ),
          SizedBox(height: 20 * scale),
        ],
        if (scorecard != null) ...[
          if (scorecard.dataAvailability.isComplete ||
              (scorecard.dataAvailability.message?.trim().isNotEmpty ??
                  false)) ...[
            _AvailabilityNotice(
              scale: scale,
              availability: scorecard.dataAvailability,
            ),
            SizedBox(height: 20 * scale),
          ],
          for (final innings in scorecard.innings) ...[
            _InningsSection(scale: scale, innings: innings),
            SizedBox(height: 20 * scale),
          ],
          for (final innings in scorecard.superOvers) ...[
            _InningsSection(
              scale: scale,
              innings: innings,
              superOver: true,
            ),
            SizedBox(height: 20 * scale),
          ],
          if (player != null && player.isNotEmpty) ...[
            ScorecardRedesignPlayerOfMatchCard(
              scale: scale,
              name: player,
              runs: playerRuns,
              wickets: playerWickets,
            ),
            SizedBox(height: 20 * scale),
          ],
        ],
        if (events != null && events.items.isNotEmpty)
          _EventsCard(scale: scale, events: events),
      ],
    );
  }

  String? _firstText(Iterable<Object?> values) {
    for (final value in values) {
      final text = value?.toString().trim();
      if (text != null && text.isNotEmpty) return text;
    }
    return null;
  }

  String? _statusLabel(
    RefereeScorecardResponse? scorecard,
    RefereeMatchResultResponse? result,
  ) {
    final status = scorecard?.match.status ?? result?.matchStatus;
    if (status == 3) return 'Completed';
    if (status == 2) return 'Ongoing';
    if (result?.isPending == true) return 'Pending';
    if (status != null) return 'Status $status';
    return null;
  }

  String? _winnerName(
    RefereeScorecardResponse? scorecard,
    RefereeMatchResultResponse? result,
  ) {
    final direct = result?.winnerTeamName?.trim();
    if (direct != null && direct.isNotEmpty) return direct;
    if (scorecard != null) {
      return scorecardWinnerName(scorecard, result: result);
    }
    return null;
  }

  String? _winnerSubtitle(
    RefereeScorecardResponse? scorecard,
    RefereeMatchResultResponse? result,
    String? winner,
  ) {
    if (winner == null || winner.trim().isEmpty) return null;
    if (scorecard != null) {
      final computed =
          scorecardWinnerSubtitle(scorecard, result: result, winner: winner);
      if (computed != null && computed.trim().isNotEmpty) return computed;
    }
    final margin = result?.margin?.trim();
    if (margin != null && margin.isNotEmpty) {
      if (margin.toLowerCase().contains('won by')) return '$winner $margin';
      return '$winner won by $margin';
    }
    final message = result?.message?.trim();
    if (message != null && message.isNotEmpty) return message;
    return null;
  }

  String? _playerOfMatch(
    RefereeScorecardResponse? scorecard,
    RefereeMatchResultResponse? result,
  ) {
    final pom = scorecard?.playerOfMatch?.trim();
    if (pom != null && pom.isNotEmpty) return pom;
    final fromResult = result?.playerOfMatch?.name?.trim();
    if (fromResult != null && fromResult.isNotEmpty) return fromResult;
    return null;
  }

  int? _playerRuns(RefereeScorecardResponse scorecard, String name) {
    final target = name.trim().toLowerCase();
    for (final innings in scorecard.innings) {
      for (final bat in innings.batting) {
        if (bat.name.trim().toLowerCase() == target) return bat.runs;
      }
    }
    return null;
  }

  int? _playerWickets(RefereeScorecardResponse scorecard, String name) {
    final target = name.trim().toLowerCase();
    for (final innings in scorecard.innings) {
      for (final bowl in innings.bowling) {
        if (bowl.name.trim().toLowerCase() == target) return bowl.wickets;
      }
    }
    return null;
  }
}

class _InningsSection extends StatelessWidget {
  final double scale;
  final RefereeScorecardInnings innings;
  final bool superOver;

  const _InningsSection({
    required this.scale,
    required this.innings,
    this.superOver = false,
  });

  @override
  Widget build(BuildContext context) {
    final title = superOver
        ? 'Super Over ${innings.inningsNumber}'
        : 'Innings ${innings.inningsNumber}';
    final battingTeam = innings.battingTeamName?.trim() ?? '';
    final heading = battingTeam.isEmpty ? title : '$title \u00b7 $battingTeam';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ScorecardRedesignSectionLabel(scale: scale, text: heading),
        SizedBox(height: 8 * scale),
        ScorecardRedesignInningsHeader(
          scale: scale,
          scoreLine: '${innings.totals.scoreText} '
              '(${scorecardOversShort(innings.totals)} overs)',
        ),
        SizedBox(height: 8 * scale),
        ScorecardRedesignSectionLabel(scale: scale, text: 'Batting'),
        SizedBox(height: 8 * scale),
        ScorecardRedesignBattingTable(scale: scale, innings: innings),
        SizedBox(height: 20 * scale),
        ScorecardRedesignSectionLabel(scale: scale, text: 'Bowling'),
        SizedBox(height: 8 * scale),
        if (innings.bowling.isNotEmpty)
          ScorecardRedesignBowlingTable(scale: scale, innings: innings)
        else
          ScorecardRedesignEmptyCard(
            scale: scale,
            message: 'Bowling figures are not available for this innings.',
          ),
      ],
    );
  }
}

class _EventsCard extends StatelessWidget {
  final double scale;
  final RefereeScoreEventsPage events;

  const _EventsCard({required this.scale, required this.events});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: const Color(0x991B2335),
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: const Color(0x4D7BD0FA), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ball-by-Ball',
                  style: TextStyle(
                    color: const Color(0xFFFFFFFF),
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${events.total}',
                style: TextStyle(
                  color: const Color(0xFF2BB673),
                  fontSize: 14 * scale,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * scale),
          for (final event in events.items.take(30))
            Padding(
              padding: EdgeInsets.symmetric(vertical: 5 * scale),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 48 * scale,
                    child: Text(
                      event.inningsNumber == null
                          ? '\u2014'
                          : '${event.inningsNumber}.${event.overNumber ?? 0}'
                              '.${event.ballNumber ?? 0}',
                      style: TextStyle(
                        color: const Color(0xFF8A8A8A),
                        fontSize: 11 * scale,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _eventLabel(event),
                      style: TextStyle(
                        color: event.isReversed
                            ? const Color(0xFF8A8A8A)
                            : const Color(0xFFFFFFFF),
                        fontSize: 12 * scale,
                        fontWeight: FontWeight.w500,
                        decoration: event.isReversed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  SizedBox(width: 8 * scale),
                  Text(
                    event.isReversed ? 'reversed' : _eventValue(event),
                    style: TextStyle(
                      color: event.isReversed
                          ? const Color(0xFF8A8A8A)
                          : const Color(0xFF2BB673),
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (events.items.length > 30)
            Padding(
              padding: EdgeInsets.only(top: 8 * scale),
              child: Text(
                'Showing the latest 30 events',
                style: TextStyle(
                  color: const Color(0xFF8A8A8A),
                  fontSize: 11 * scale,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _eventLabel(RefereeScoreEventLedgerItem event) {
    final type = event.eventType ?? '';
    final wicketType = event.eventData['wicket_type']?.toString();
    if (event.isWicket && wicketType != null && wicketType.isNotEmpty) {
      return 'WICKET \u00b7 $wicketType';
    }
    return type.replaceAll('_', ' ');
  }

  String _eventValue(RefereeScoreEventLedgerItem event) {
    if (event.isWicket) return 'W';
    if (event.extrasValue > 0) return '+${event.extrasValue}';
    return '${event.scoreValue}';
  }
}

class _AvailabilityNotice extends StatelessWidget {
  final double scale;
  final RefereeScorecardAvailability availability;

  const _AvailabilityNotice({required this.scale, required this.availability});

  @override
  Widget build(BuildContext context) {
    final complete = availability.isComplete;
    final color = complete ? const Color(0xFF2BB673) : const Color(0xFFF4B41A);
    final message = availability.message?.trim();
    final text = message != null && message.isNotEmpty
        ? message
        : complete
            ? 'Scorecard verified from the ball-by-ball ledger.'
            : 'Player statistics are not available for this match.';
    return Container(
      padding: EdgeInsets.all(12 * scale),
      decoration: BoxDecoration(
        color: complete ? const Color(0x142BB673) : const Color(0x14F4B41A),
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(
          color: complete ? const Color(0x802BB673) : const Color(0x80F4B41A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            complete ? Icons.verified_rounded : Icons.info_outline_rounded,
            color: color,
            size: 18 * scale,
          ),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: const Color(0xFFA0A0A0),
                fontSize: 12 * scale,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusNotice extends StatelessWidget {
  final double scale;
  final String message;

  const _StatusNotice({required this.scale, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14 * scale),
      decoration: BoxDecoration(
        color: const Color(0x14F4B41A),
        borderRadius: BorderRadius.circular(14 * scale),
        border: Border.all(color: const Color(0x80F4B41A)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.hourglass_top_rounded,
            color: const Color(0xFFF4B41A),
            size: 18 * scale,
          ),
          SizedBox(width: 8 * scale),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: const Color(0xFFF3EEE2),
                fontSize: 13 * scale,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
