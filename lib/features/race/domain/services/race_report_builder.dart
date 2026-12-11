import '../../../../core/format/clock_format.dart';
import '../entities/contest.dart';
import '../entities/ghost_timeline.dart';
import '../entities/race_report.dart';
import '../entities/race_snapshot.dart';

/// Builds the after-action report: per-problem comparison plus the few numbers
/// that actually explain where the time went.
class RaceReportBuilder {
  const RaceReportBuilder();

  RaceReport build({
    required ContestRace race,
    required GhostTimeline ghost,
    required List<TeamSolve> teamSolves,
    required String teamName,
  }) {
    final List<TeamSolve> ours = List<TeamSolve>.of(teamSolves)
      ..sort((TeamSolve a, TeamSolve b) => a.atSeconds.compareTo(b.atSeconds));

    final List<ProblemBreakdown> breakdown = <ProblemBreakdown>[
      for (final ContestProblem problem in race.problems)
        ProblemBreakdown(
          index: problem.index,
          name: problem.name,
          pointsPossible: problem.maxPoints,
          difficultyRank: race.difficultyRankOf(problem.index),
          ghostSeconds: _ghostSeconds(ghost, problem.index),
          teamSeconds: _teamSeconds(ours, problem.index),
          teamMember: _teamMember(ours, problem.index),
        ),
    ];

    final double ghostScore = ghost.totalPoints;
    final double teamScore =
        ours.fold<double>(0, (double sum, TeamSolve solve) => sum + solve.points);

    int idle = 0;
    int? longestGap;
    String? longestGapProblem;
    for (int i = 1; i < ours.length; i++) {
      final int gap = ours[i].atSeconds - ours[i - 1].atSeconds;
      idle += gap;
      if (longestGap == null || gap > longestGap) {
        longestGap = gap;
        longestGapProblem = ours[i].problemIndex;
      }
    }

    final List<String> findings = <String>[];
    final int? ourFirst = ours.isEmpty ? null : ours.first.atSeconds;
    final int? ghostFirst = ghost.events.isEmpty ? null : ghost.events.first.atSeconds;

    if (ourFirst != null && ghostFirst != null) {
      final int gap = ourFirst - ghostFirst;
      findings.add(
        gap >= 0
            ? 'The ghost scored first, ${formatClock(gap)} before your first solve.'
            : 'Your first solve landed ${formatClock(-gap)} before the ghost scored.',
      );
    } else if (ourFirst == null) {
      findings.add('No solves on your side: the race was over on problem one.');
    }

    final List<ProblemBreakdown> missed = breakdown
        .where((ProblemBreakdown p) => p.ghostSeconds != null && p.teamSeconds == null)
        .toList()
      ..sort((ProblemBreakdown a, ProblemBreakdown b) =>
          b.pointsPossible.compareTo(a.pointsPossible));
    if (missed.isNotEmpty) {
      final double lost = missed.fold<double>(
        0,
        (double sum, ProblemBreakdown p) => sum + p.pointsPossible,
      );
      findings.add(
        'The ghost banked ${formatPoints(lost)} on '
        '${missed.map((ProblemBreakdown p) => p.index).take(3).join(', ')}, which you never solved.',
      );
    }

    final List<ProblemBreakdown> slow = breakdown
        .where((ProblemBreakdown p) => p.gapSeconds != null && p.gapSeconds! > 0)
        .toList()
      ..sort((ProblemBreakdown a, ProblemBreakdown b) => b.gapSeconds!.compareTo(a.gapSeconds!));
    if (slow.isNotEmpty) {
      findings.add(
        'Slowest problem against the ghost: ${slow.first.index} '
        '(${formatClock(slow.first.gapSeconds!)} later).',
      );
    }

    if (longestGap != null && longestGapProblem != null) {
      findings.add(
        'Longest stretch without a solve: ${formatClock(longestGap)} before $longestGapProblem.',
      );
    }

    final double delta = teamScore - ghostScore;
    final String verdict = delta > 0
        ? '$teamName finished ${formatPoints(delta)} points ahead of the ghost.'
        : delta < 0
            ? 'The ghost finished ${formatPoints(-delta)} points ahead of $teamName.'
            : 'Dead heat: both sides finished on ${formatPoints(teamScore)} points.';

    return RaceReport(
      contestName: race.contest.name,
      durationSeconds: race.contest.durationSeconds,
      ghostName: ghost.partyName,
      teamName: teamName,
      ghostScore: ghostScore,
      teamScore: teamScore,
      ghostSolves: ghost.events.length,
      teamSolves: ours.length,
      problems: breakdown,
      verdict: verdict,
      findings: findings,
      teamFirstSolveSeconds: ourFirst,
      ghostFirstSolveSeconds: ghostFirst,
      teamIdleSeconds: idle,
      longestGapSeconds: longestGap,
      longestGapProblem: longestGapProblem,
    );
  }

  int? _ghostSeconds(GhostTimeline ghost, String index) {
    for (final GhostEvent event in ghost.events) {
      if (event.problemIndex == index) return event.atSeconds;
    }
    return null;
  }

  int? _teamSeconds(List<TeamSolve> ours, String index) {
    for (final TeamSolve solve in ours) {
      if (solve.problemIndex == index) return solve.atSeconds;
    }
    return null;
  }

  String? _teamMember(List<TeamSolve> ours, String index) {
    for (final TeamSolve solve in ours) {
      if (solve.problemIndex == index) return solve.memberName;
    }
    return null;
  }
}
