import 'package:flutter_test/flutter_test.dart';
import 'package:ghost_race/features/race/domain/entities/contest.dart';
import 'package:ghost_race/features/race/domain/entities/ghost_timeline.dart';
import 'package:ghost_race/features/race/domain/entities/race_report.dart';
import 'package:ghost_race/features/race/domain/entities/race_snapshot.dart';
import 'package:ghost_race/features/race/domain/services/ghost_timeline_builder.dart';
import 'package:ghost_race/features/race/domain/services/race_report_builder.dart';

import 'race_fixtures.dart';

void main() {
  const GhostTimelineBuilder timelineBuilder = GhostTimelineBuilder();
  const RaceReportBuilder reportBuilder = RaceReportBuilder();

  RaceReport reportFor(List<TeamSolve> solves) {
    final ContestRace race = buildFixtureRace();
    final GhostTimeline ghost = timelineBuilder.build(race: race, party: race.standings.first);
    return reportBuilder.build(race: race, ghost: ghost, teamSolves: solves, teamName: 'Your team');
  }

  test('compares each problem on both sides', () {
    final RaceReport report = reportFor(<TeamSolve>[
      const TeamSolve(problemIndex: 'A', atSeconds: 300, memberName: 'me', points: 500),
    ]);

    final ProblemBreakdown a = report.problems.firstWhere((ProblemBreakdown p) => p.index == 'A');
    final ProblemBreakdown c = report.problems.firstWhere((ProblemBreakdown p) => p.index == 'C');

    expect(a.ghostSeconds, 120);
    expect(a.teamSeconds, 300);
    expect(a.gapSeconds, 180);
    expect(c.teamSeconds, isNull);
    expect(report.teamSolves, 1);
    expect(report.ghostSolves, 3);
  });

  test('says plainly who won and by how much', () {
    final RaceReport report = reportFor(<TeamSolve>[
      const TeamSolve(problemIndex: 'A', atSeconds: 300, memberName: 'me', points: 500),
    ]);

    expect(report.delta, -1500);
    expect(report.verdict, contains('ghost finished'));
    expect(report.findings, isNotEmpty);
  });

  test('reports the longest stretch without a solve', () {
    final RaceReport report = reportFor(<TeamSolve>[
      const TeamSolve(problemIndex: 'A', atSeconds: 300, memberName: 'me', points: 500),
      const TeamSolve(problemIndex: 'B', atSeconds: 2100, memberName: 'mate', points: 500),
    ]);

    expect(report.longestGapSeconds, 1800);
    expect(report.longestGapProblem, 'B');
    expect(report.teamIdleSeconds, 1800);
    expect(report.teamFirstSolveSeconds, 300);
  });

  test('an empty race still produces a readable report', () {
    final RaceReport report = reportFor(const <TeamSolve>[]);

    expect(report.teamScore, 0);
    expect(report.teamSolves, 0);
    expect(report.verdict, contains('ghost finished'));
    expect(report.findings.any((String f) => f.contains('No solves')), isTrue);
  });
}
