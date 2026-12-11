import 'package:equatable/equatable.dart';

/// A ghost solve, placed on the contest clock.
class GhostEvent extends Equatable {
  const GhostEvent({
    required this.atSeconds,
    required this.problemIndex,
    required this.points,
    required this.rejectedAttempts,
  });

  final int atSeconds;
  final String problemIndex;
  final double points;
  final int rejectedAttempts;

  @override
  List<Object?> get props => <Object?>[atSeconds, problemIndex, points, rejectedAttempts];
}

/// The ghost's push on the hardest problem, which is what makes the last
/// quarter tense. Either resolved (they cracked it) or still open.
class AttackInfo extends Equatable {
  const AttackInfo({
    required this.problemIndex,
    required this.startedAtSeconds,
    required this.rejectedAttempts,
    required this.inFinalQuarter,
    this.resolvedAtSeconds,
  });

  final String problemIndex;
  final int startedAtSeconds;
  final int rejectedAttempts;
  final bool inFinalQuarter;
  final int? resolvedAtSeconds;

  bool get resolved => resolvedAtSeconds != null;

  @override
  List<Object?> get props =>
      <Object?>[problemIndex, startedAtSeconds, rejectedAttempts, inFinalQuarter, resolvedAtSeconds];
}

/// What the ghost is doing right now.
class GhostFocus extends Equatable {
  const GhostFocus({
    required this.problemIndex,
    required this.sinceSeconds,
    required this.rejectedAttempts,
    required this.isAttack,
  });

  final String problemIndex;
  final int sinceSeconds;
  final int rejectedAttempts;
  final bool isAttack;

  @override
  List<Object?> get props => <Object?>[problemIndex, sinceSeconds, rejectedAttempts, isAttack];
}

/// The ghost's whole race, precomputed from the real submission history so the
/// UI can ask "where were they at second N?" for any N.
class GhostTimeline extends Equatable {
  const GhostTimeline({
    required this.partyName,
    required this.partyRank,
    required this.memberCount,
    required this.events,
    required this.totalPoints,
    required this.hardestProblemIndex,
    required this.notes,
    this.attack,
  });

  final String partyName;
  final int partyRank;
  final int memberCount;

  /// Accepted solves, ordered by the clock.
  final List<GhostEvent> events;
  final double totalPoints;
  final String hardestProblemIndex;

  /// Human-readable facts the UI shows under "ghost activity".
  final List<String> notes;
  final AttackInfo? attack;

  double scoreAt(int second) {
    double total = 0;
    for (final GhostEvent event in events) {
      if (event.atSeconds <= second) total += event.points;
    }
    return total;
  }

  List<GhostEvent> eventsUpTo(int second) =>
      events.where((GhostEvent event) => event.atSeconds <= second).toList();

  GhostEvent? nextEventAfter(int second) {
    for (final GhostEvent event in events) {
      if (event.atSeconds > second) return event;
    }
    return null;
  }

  List<String> get solvedIndexes =>
      events.map((GhostEvent event) => event.problemIndex).toList();

  @override
  List<Object?> get props => <Object?>[
        partyName,
        partyRank,
        memberCount,
        events,
        totalPoints,
        hardestProblemIndex,
        notes,
        attack,
      ];
}
