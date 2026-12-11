import 'package:equatable/equatable.dart';

import 'ghost_timeline.dart';

enum RaceSide { ghost, team }

/// One solve on the clock, from either side.
class TeamSolve extends Equatable {
  const TeamSolve({
    required this.problemIndex,
    required this.atSeconds,
    required this.memberName,
    required this.points,
  });

  final String problemIndex;
  final int atSeconds;
  final String memberName;
  final double points;

  @override
  List<Object?> get props => <Object?>[problemIndex, atSeconds, memberName, points];
}

class RaceFeedItem extends Equatable {
  const RaceFeedItem({
    required this.atSeconds,
    required this.side,
    required this.problemIndex,
    required this.points,
    required this.label,
  });

  final int atSeconds;
  final RaceSide side;
  final String problemIndex;
  final double points;
  final String label;

  @override
  List<Object?> get props => <Object?>[atSeconds, side, problemIndex, points, label];
}

/// Everything the race screen needs for one instant of the clock. Pure data:
/// the engine builds it, the widgets only render it.
class RaceSnapshot extends Equatable {
  const RaceSnapshot({
    required this.elapsedSeconds,
    required this.progress,
    required this.inFinalQuarter,
    required this.finished,
    required this.ghostScore,
    required this.ghostSolved,
    required this.teamScore,
    required this.teamSolved,
    required this.feed,
    this.ghostFocus,
    this.nextGhostEvent,
    this.secondsToNextGhostEvent,
  });

  final int elapsedSeconds;
  final double progress;
  final bool inFinalQuarter;
  final bool finished;

  final double ghostScore;
  final List<String> ghostSolved;
  final double teamScore;
  final List<String> teamSolved;
  final List<RaceFeedItem> feed;

  final GhostFocus? ghostFocus;
  final GhostEvent? nextGhostEvent;
  final int? secondsToNextGhostEvent;

  double get delta => teamScore - ghostScore;

  RaceSide get leader {
    if (delta > 0) return RaceSide.team;
    if (delta < 0) return RaceSide.ghost;
    return teamSolved.length >= ghostSolved.length ? RaceSide.team : RaceSide.ghost;
  }

  @override
  List<Object?> get props => <Object?>[
        elapsedSeconds,
        progress,
        inFinalQuarter,
        finished,
        ghostScore,
        ghostSolved,
        teamScore,
        teamSolved,
        feed,
        ghostFocus,
        nextGhostEvent,
        secondsToNextGhostEvent,
      ];
}
