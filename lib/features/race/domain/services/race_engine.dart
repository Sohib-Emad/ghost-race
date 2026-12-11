import '../entities/contest.dart';
import '../entities/ghost_timeline.dart';
import '../entities/race_snapshot.dart';

/// Pure function of the clock: given an elapsed contest time, say exactly where
/// both sides stand. No I/O, no Flutter, no timers, so it is trivially testable
/// and the UI never computes a score itself.
class RaceEngine {
  const RaceEngine({required this.race, required this.ghost, required this.teamSolves});

  final ContestRace race;
  final GhostTimeline ghost;
  final List<TeamSolve> teamSolves;

  RaceSnapshot snapshotAt(int elapsedSeconds) {
    final int duration = race.contest.durationSeconds;
    final int elapsed = elapsedSeconds.clamp(0, duration);

    final List<GhostEvent> ghostEvents = ghost.eventsUpTo(elapsed);
    final List<TeamSolve> teamDone =
        teamSolves.where((TeamSolve solve) => solve.atSeconds <= elapsed).toList()
          ..sort((TeamSolve a, TeamSolve b) => a.atSeconds.compareTo(b.atSeconds));

    final double ghostScore =
        ghostEvents.fold<double>(0, (double sum, GhostEvent event) => sum + event.points);
    final double teamScore =
        teamDone.fold<double>(0, (double sum, TeamSolve solve) => sum + solve.points);

    final List<RaceFeedItem> feed = <RaceFeedItem>[
      for (final GhostEvent event in ghostEvents)
        RaceFeedItem(
          atSeconds: event.atSeconds,
          side: RaceSide.ghost,
          problemIndex: event.problemIndex,
          points: event.points,
          label: '${ghost.partyName} solved ${event.problemIndex}',
        ),
      for (final TeamSolve solve in teamDone)
        RaceFeedItem(
          atSeconds: solve.atSeconds,
          side: RaceSide.team,
          problemIndex: solve.problemIndex,
          points: solve.points,
          label: '${solve.memberName} solved ${solve.problemIndex}',
        ),
    ]..sort((RaceFeedItem a, RaceFeedItem b) => b.atSeconds.compareTo(a.atSeconds));

    final GhostEvent? next = ghost.nextEventAfter(elapsed);

    return RaceSnapshot(
      elapsedSeconds: elapsed,
      progress: duration == 0 ? 0 : elapsed / duration,
      inFinalQuarter: elapsed >= duration * 0.75,
      finished: elapsed >= duration,
      ghostScore: ghostScore,
      ghostSolved: ghostEvents.map((GhostEvent e) => e.problemIndex).toList(),
      teamScore: teamScore,
      teamSolved: teamDone.map((TeamSolve s) => s.problemIndex).toList(),
      feed: feed,
      ghostFocus: _focusAt(elapsed),
      nextGhostEvent: next,
      secondsToNextGhostEvent: next == null ? null : next.atSeconds - elapsed,
    );
  }

  GhostFocus? _focusAt(int elapsed) {
    final AttackInfo? attack = ghost.attack;
    if (attack != null) {
      final int? resolvedAt = attack.resolvedAtSeconds;
      final bool inAttack =
          elapsed >= attack.startedAtSeconds && (resolvedAt == null || elapsed < resolvedAt);
      if (inAttack) {
        return GhostFocus(
          problemIndex: attack.problemIndex,
          sinceSeconds: attack.startedAtSeconds,
          rejectedAttempts: attack.rejectedAttempts,
          isAttack: true,
        );
      }
    }

    final GhostEvent? next = ghost.nextEventAfter(elapsed);
    if (next == null) return null;

    int since = 0;
    for (final GhostEvent event in ghost.events) {
      if (event.atSeconds <= elapsed) since = event.atSeconds;
    }
    return GhostFocus(
      problemIndex: next.problemIndex,
      sinceSeconds: since,
      rejectedAttempts: next.rejectedAttempts,
      isAttack: next.problemIndex == ghost.hardestProblemIndex,
    );
  }
}
