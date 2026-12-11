import 'package:equatable/equatable.dart';

import '../domain/entities/contest.dart';
import '../domain/entities/ghost_timeline.dart';
import '../domain/entities/race_report.dart';
import '../domain/entities/race_snapshot.dart';
import '../domain/entities/team_member.dart';

/// What the app is doing right now. The UI is a pure function of this.
abstract class RaceSessionState extends Equatable {
  const RaceSessionState();

  @override
  List<Object?> get props => const <Object?>[];
}

class RaceSessionIdle extends RaceSessionState {
  const RaceSessionIdle();
}

class RaceSessionLoading extends RaceSessionState {
  const RaceSessionLoading({required this.contestId});

  final int contestId;

  @override
  List<Object?> get props => <Object?>[contestId];
}

class RaceSessionFailure extends RaceSessionState {
  const RaceSessionFailure(this.message, {this.contestId});

  final String message;
  final int? contestId;

  @override
  List<Object?> get props => <Object?>[message, contestId];
}

/// A contest is loaded and the user is choosing who to race.
class RaceSessionLoaded extends RaceSessionState {
  const RaceSessionLoaded(this.race);

  final ContestRace race;

  @override
  List<Object?> get props => <Object?>[race];
}

/// Both sides are fixed and the clock is (or can be) running.
class RaceSessionReady extends RaceSessionState {
  const RaceSessionReady({
    required this.race,
    required this.ghost,
    required this.members,
    required this.teamSolves,
    required this.elapsedSeconds,
    required this.running,
    required this.speed,
    required this.manualTeam,
    required this.showingReport,
    required this.snapshot,
    this.teamLabel = teamName,
    this.report,
  });

  final ContestRace race;
  final GhostTimeline ghost;
  final List<TeamMember> members;
  final List<TeamSolve> teamSolves;
  final int elapsedSeconds;
  final bool running;
  final double speed;
  final bool manualTeam;
  final bool showingReport;
  final RaceSnapshot snapshot;

  /// 'Manual entry' or the mirrored party's name, shown on your scoreboard.
  final String teamLabel;
  final RaceReport? report;

  static const String teamName = 'Your team';

  @override
  List<Object?> get props => <Object?>[
        race,
        ghost,
        members,
        teamSolves,
        elapsedSeconds,
        running,
        speed,
        manualTeam,
        showingReport,
        snapshot,
        teamLabel,
        report,
      ];
}
