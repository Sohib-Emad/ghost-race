import 'dart:math' as math;

import '../../../../core/format/clock_format.dart';
import '../entities/contest.dart';
import '../entities/ghost_timeline.dart';
import '../entities/standing.dart';

/// Turns a real standings row into a replayable ghost.
///
/// This is the core of the idea: the ghost is not a simulation, it is what a
/// real party actually did, with the timestamps Codeforces recorded. The builder
/// also works out the hardest problem of the round and how the ghost treated it,
/// which is the story the last quarter of the race tells.
class GhostTimelineBuilder {
  const GhostTimelineBuilder();

  /// Window before an accepted solve that we attribute to work on that problem.
  static const int attackWindowSeconds = 900;

  GhostTimeline build({required ContestRace race, required StandingRow party}) {
    final List<GhostEvent> events = <GhostEvent>[];
    for (final SolveRecord record in party.results) {
      final int? seconds = record.solveSeconds;
      if (record.points > 0 && seconds != null) {
        events.add(
          GhostEvent(
            atSeconds: seconds,
            problemIndex: record.problemIndex,
            points: record.points,
            rejectedAttempts: record.rejectedAttempts,
          ),
        );
      }
    }
    events.sort((GhostEvent a, GhostEvent b) => a.atSeconds.compareTo(b.atSeconds));

    final ContestProblem hardest = race.hardestProblem;
    final int finalQuarterStart = (race.contest.durationSeconds * 0.75).floor();
    final SolveRecord? hardestRecord = party.resultFor(hardest.index);
    final List<String> notes = <String>[];
    AttackInfo? attack;

    if (hardestRecord != null && hardestRecord.solved) {
      final int at = hardestRecord.solveSeconds!;
      attack = AttackInfo(
        problemIndex: hardest.index,
        startedAtSeconds: math.max(0, at - attackWindowSeconds),
        rejectedAttempts: hardestRecord.rejectedAttempts,
        inFinalQuarter: at >= finalQuarterStart,
        resolvedAtSeconds: at,
      );
      notes.add(
        attack.inFinalQuarter
            ? 'Cracked ${hardest.index}, the hardest problem in the field, in the last quarter at ${formatClock(at)}.'
            : 'Cracked ${hardest.index}, the hardest problem in the field, at ${formatClock(at)}.',
      );
    } else if (hardestRecord != null && hardestRecord.rejectedAttempts > 0) {
      attack = AttackInfo(
        problemIndex: hardest.index,
        startedAtSeconds: finalQuarterStart,
        rejectedAttempts: hardestRecord.rejectedAttempts,
        inFinalQuarter: true,
      );
      notes.add(
        'Pushed ${hardest.index} from the last quarter: ${hardestRecord.rejectedAttempts} rejected, never accepted.',
      );
    } else {
      notes.add('Never opened ${hardest.index}, the hardest problem in the field.');
    }

    if (party.rejectedCount > 0) {
      notes.add(
        '${party.rejectedCount} rejected submission${party.rejectedCount == 1 ? '' : 's'} across the round.',
      );
    }

    if (events.isNotEmpty) {
      notes.add(
        'First solve at ${formatClock(events.first.atSeconds)}; '
        '${events.length} solved in ${formatClock(events.last.atSeconds - events.first.atSeconds)}.',
      );
    } else {
      notes.add('No accepted submission in this contest.');
    }

    notes.add(
      '${hardest.index} was solved by ${hardest.solveCount} of ${race.totalParticipants} parties.',
    );

    return GhostTimeline(
      partyName: party.name,
      partyRank: party.rank,
      memberCount: party.members.length,
      events: events,
      totalPoints: party.points,
      hardestProblemIndex: hardest.index,
      notes: notes,
      attack: attack,
    );
  }
}
