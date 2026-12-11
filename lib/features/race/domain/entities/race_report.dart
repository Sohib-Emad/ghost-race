import 'package:equatable/equatable.dart';

/// How one problem went for both sides.
class ProblemBreakdown extends Equatable {
  const ProblemBreakdown({
    required this.index,
    required this.name,
    required this.pointsPossible,
    required this.difficultyRank,
    this.ghostSeconds,
    this.teamSeconds,
    this.teamMember,
  });

  final String index;
  final String name;
  final double pointsPossible;
  final int difficultyRank;
  final int? ghostSeconds;
  final int? teamSeconds;
  final String? teamMember;

  int? get gapSeconds {
    if (ghostSeconds == null || teamSeconds == null) return null;
    return teamSeconds! - ghostSeconds!;
  }

  @override
  List<Object?> get props =>
      <Object?>[index, name, pointsPossible, difficultyRank, ghostSeconds, teamSeconds, teamMember];
}

/// The after-action report: where the time went.
class RaceReport extends Equatable {
  const RaceReport({
    required this.contestName,
    required this.durationSeconds,
    required this.ghostName,
    required this.teamName,
    required this.ghostScore,
    required this.teamScore,
    required this.ghostSolves,
    required this.teamSolves,
    required this.problems,
    required this.verdict,
    required this.findings,
    this.teamFirstSolveSeconds,
    this.ghostFirstSolveSeconds,
    this.teamIdleSeconds = 0,
    this.longestGapSeconds,
    this.longestGapProblem,
  });

  final String contestName;
  final int durationSeconds;
  final String ghostName;
  final String teamName;
  final double ghostScore;
  final double teamScore;
  final int ghostSolves;
  final int teamSolves;
  final List<ProblemBreakdown> problems;
  final String verdict;

  /// Short, factual lines: what cost the race.
  final List<String> findings;

  final int? teamFirstSolveSeconds;
  final int? ghostFirstSolveSeconds;
  final int teamIdleSeconds;
  final int? longestGapSeconds;
  final String? longestGapProblem;

  double get delta => teamScore - ghostScore;

  @override
  List<Object?> get props => <Object?>[
        contestName,
        durationSeconds,
        ghostName,
        teamName,
        ghostScore,
        teamScore,
        ghostSolves,
        teamSolves,
        problems,
        verdict,
        findings,
        teamFirstSolveSeconds,
        ghostFirstSolveSeconds,
        teamIdleSeconds,
        longestGapSeconds,
        longestGapProblem,
      ];
}
