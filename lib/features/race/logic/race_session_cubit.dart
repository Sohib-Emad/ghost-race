import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_failure.dart';
import '../domain/entities/contest.dart';
import '../domain/entities/ghost_timeline.dart';
import '../domain/entities/race_report.dart';
import '../domain/entities/race_snapshot.dart';
import '../domain/entities/standing.dart';
import '../domain/entities/team_member.dart';
import '../domain/repositories/race_repository.dart';
import '../domain/services/ghost_timeline_builder.dart';
import '../domain/services/race_engine.dart';
import '../../../core/deeplink/race_deep_link.dart';
import '../domain/services/race_report_builder.dart';
import 'race_session_state.dart';

/// Drives the race: loads a contest, builds the ghost, runs the clock and logs
/// your team's solves. It owns no widgets and the widgets own no state.
class RaceSessionCubit extends Cubit<RaceSessionState> {
  RaceSessionCubit({
    required RaceRepository repository,
    GhostTimelineBuilder timelineBuilder = const GhostTimelineBuilder(),
    RaceReportBuilder reportBuilder = const RaceReportBuilder(),
  })  : _repository = repository,
        _timelineBuilder = timelineBuilder,
        _reportBuilder = reportBuilder,
        super(const RaceSessionIdle());

  final RaceRepository _repository;
  final GhostTimelineBuilder _timelineBuilder;
  final RaceReportBuilder _reportBuilder;

  static const double _tickMilliseconds = 200;
  static const List<double> speeds = <double>[1, 4, 16, 60];

  ContestRace? _race;
  GhostTimeline? _ghost;
  List<TeamMember> _members = const <TeamMember>[];
  List<TeamSolve> _teamSolves = const <TeamSolve>[];
  double _elapsedExact = 0;
  double _speed = 16;
  bool _running = false;
  bool _manualTeam = true;
  String _teamLabel = RaceSessionReady.teamName;
  bool _showingReport = false;
  RaceReport? _report;
  Timer? _ticker;

  Future<void> loadContest(int contestId) async {
    _stopTicker();
    emit(RaceSessionLoading(contestId: contestId));
    try {
      final ContestRace race = await _repository.loadRace(contestId);
      if (isClosed) return;
      emit(RaceSessionLoaded(race));
    } on ApiFailure catch (failure) {
      if (isClosed) return;
      emit(RaceSessionFailure(failure.message, contestId: contestId));
    } catch (_) {
      if (isClosed) return;
      emit(RaceSessionFailure('Could not load contest $contestId from Codeforces.', contestId: contestId));
    }
  }

  void backToSetup() {
    _stopTicker();
    final ContestRace? race = _race;
    if (race != null) {
      _resetRace();
      emit(RaceSessionLoaded(race));
    } else {
      emit(const RaceSessionIdle());
    }
  }

  /// Opens a race straight from a link: load, pick sides, jump to a time.
  Future<void> openFromLink(RaceDeepLink link) async {
    final int? contestId = link.contestId;
    if (contestId == null) return;
    await loadContest(contestId);
    final RaceSessionState loaded = state;
    if (loaded is! RaceSessionLoaded) return;
    final int? ghostId = link.ghostId ?? _defaultGhostId(loaded.race);
    if (ghostId == null) return;
    startRace(
      ghostId: ghostId,
      mirrorId: link.mirrorId,
      autoplay: link.atSeconds == null && !link.showReport,
    );
    if (link.atSeconds != null) seekTo(link.atSeconds!);
    if (link.showReport) openReport();
  }

  int? _defaultGhostId(ContestRace race) {
    final List<StandingRow> candidates = race.ghostCandidates;
    if (candidates.isEmpty) return null;
    final int index = candidates.length > 5 ? 5 : 0;
    return candidates[index].participantId;
  }

  void startRace({required int ghostId, int? mirrorId, bool autoplay = true}) {
    final RaceSessionState current = state;
    if (current is! RaceSessionLoaded) return;
    final ContestRace race = current.race;

    final StandingRow? ghostRow = race.rowByParticipant(ghostId);
    if (ghostRow == null) return;

    final GhostTimeline ghost = _timelineBuilder.build(race: race, party: ghostRow);
    final StandingRow? mirror = mirrorId == null ? null : race.rowByParticipant(mirrorId);

    final List<TeamMember> members = <TeamMember>[];
    final List<TeamSolve> teamSolves = <TeamSolve>[];

    if (mirror != null) {
      final List<String> names =
          mirror.members.isEmpty ? <String>[mirror.name] : mirror.members;
      for (int i = 0; i < names.length; i++) {
        members.add(TeamMember(id: i, name: names[i]));
      }
      for (final SolveRecord record in mirror.results.where((SolveRecord r) => r.solved)) {
        teamSolves.add(
          TeamSolve(
            problemIndex: record.problemIndex,
            atSeconds: record.solveSeconds!,
            memberName: mirror.name,
            points: record.points,
          ),
        );
      }
      teamSolves.sort((TeamSolve a, TeamSolve b) => a.atSeconds.compareTo(b.atSeconds));
    } else {
      members.addAll(const <TeamMember>[
        TeamMember(id: 0, name: 'Sohib'),
        TeamMember(id: 1, name: 'Teammate 2'),
        TeamMember(id: 2, name: 'Teammate 3'),
      ]);
    }

    _race = race;
    _ghost = ghost;
    _members = members;
    _teamSolves = teamSolves;
    _elapsedExact = 0;
    _speed = 16;
    _manualTeam = mirror == null;
    _teamLabel = mirror == null ? 'Manual entry' : mirror.name;
    _showingReport = false;
    _report = null;
    if (autoplay) {
      _startTicker();
    } else {
      _stopTicker();
    }
    _emitReady();
  }

  void toggleRunning() {
    if (_running) {
      _stopTicker();
      _emitReady();
    } else {
      final ContestRace? race = _race;
      if (race == null) return;
      if (_elapsedExact >= race.contest.durationSeconds) _elapsedExact = 0;
      _startTicker();
      _emitReady();
    }
  }

  void setSpeed(double speed) {
    _speed = speed;
    _emitReady();
  }

  void seekTo(int seconds) {
    final ContestRace? race = _race;
    if (race == null) return;
    _elapsedExact = seconds.toDouble().clamp(0, race.contest.durationSeconds.toDouble());
    _emitReady();
  }

  void restart() {
    _elapsedExact = 0;
    _showingReport = false;
    _report = null;
    _startTicker();
    _emitReady();
  }

  /// Logs a solve for your side at the current clock time.
  void markSolved(String problemIndex) {
    final ContestRace? race = _race;
    if (race == null) return;
    for (final TeamSolve solve in _teamSolves) {
      if (solve.problemIndex == problemIndex) return;
    }

    TeamMember? owner;
    for (final TeamMember member in _members) {
      if (member.problemIndex == problemIndex) {
        owner = member;
        break;
      }
    }
    owner ??= _members.isEmpty ? null : _members.first;

    final ContestProblem problem = race.problemByIndex(problemIndex);
    _teamSolves = <TeamSolve>[
      ..._teamSolves,
      TeamSolve(
        problemIndex: problemIndex,
        atSeconds: _elapsedExact.floor(),
        memberName: owner?.name ?? 'Team',
        points: problem.maxPoints,
      ),
    ]..sort((TeamSolve a, TeamSolve b) => a.atSeconds.compareTo(b.atSeconds));

    final int? ownerId = owner?.id;
    if (ownerId != null) {
      _members = <TeamMember>[
        for (final TeamMember member in _members)
          member.id == ownerId ? member.copyWith(clearProblem: true) : member,
      ];
    }
    _emitReady();
  }

  void assignProblem(int memberId, String? problemIndex) {
    _members = <TeamMember>[
      for (final TeamMember member in _members)
        member.id == memberId
            ? member.copyWith(problemIndex: problemIndex, clearProblem: problemIndex == null)
            : member,
    ];
    _emitReady();
  }

  void renameMember(int memberId, String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _members = <TeamMember>[
      for (final TeamMember member in _members)
        member.id == memberId ? member.copyWith(name: trimmed) : member,
    ];
    _emitReady();
  }

  void openReport() {
    final ContestRace? race = _race;
    final GhostTimeline? ghost = _ghost;
    if (race == null || ghost == null) return;
    _stopTicker();
    _report = _reportBuilder.build(
      race: race,
      ghost: ghost,
      teamSolves: _teamSolves,
      teamName: RaceSessionReady.teamName,
    );
    _showingReport = true;
    _emitReady();
  }

  void closeReport() {
    _showingReport = false;
    _emitReady();
  }

  void _resetRace() {
    _stopTicker();
    _race = null;
    _ghost = null;
    _members = const <TeamMember>[];
    _teamSolves = const <TeamSolve>[];
    _elapsedExact = 0;
    _running = false;
    _manualTeam = true;
    _teamLabel = RaceSessionReady.teamName;
    _showingReport = false;
    _report = null;
  }

  void _startTicker() {
    _ticker?.cancel();
    _running = true;
    _ticker = Timer.periodic(
      const Duration(milliseconds: 200),
      (Timer timer) => _onTick(),
    );
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _running = false;
  }

  void _onTick() {
    final ContestRace? race = _race;
    if (race == null) return;
    final int duration = race.contest.durationSeconds;
    _elapsedExact += _tickMilliseconds / 1000 * _speed;
    if (_elapsedExact >= duration) {
      _elapsedExact = duration.toDouble();
      _stopTicker();
    }
    _emitReady();
  }

  void _emitReady() {
    final ContestRace? race = _race;
    final GhostTimeline? ghost = _ghost;
    if (race == null || ghost == null || isClosed) return;

    final int elapsed = _elapsedExact.floor().clamp(0, race.contest.durationSeconds);
    final RaceEngine engine = RaceEngine(race: race, ghost: ghost, teamSolves: _teamSolves);

    emit(
      RaceSessionReady(
        race: race,
        ghost: ghost,
        members: List<TeamMember>.unmodifiable(_members),
        teamSolves: List<TeamSolve>.unmodifiable(_teamSolves),
        elapsedSeconds: elapsed,
        running: _running,
        speed: _speed,
        manualTeam: _manualTeam,
        showingReport: _showingReport,
        snapshot: engine.snapshotAt(elapsed),
        teamLabel: _teamLabel,
        report: _report,
      ),
    );
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
