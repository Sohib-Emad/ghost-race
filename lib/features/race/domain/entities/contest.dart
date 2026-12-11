import 'package:equatable/equatable.dart';

import 'standing.dart';

/// A finished Codeforces contest the app can replay.
class Contest extends Equatable {
  const Contest({
    required this.id,
    required this.name,
    required this.startTime,
    required this.durationSeconds,
    required this.kind,
  });

  final int id;
  final String name;
  final DateTime startTime;
  final int durationSeconds;

  /// `CF` for individual rounds, `ICPC` for team-style ones.
  final String kind;

  String get division {
    final RegExpMatch? match = RegExp(r'\((Div\.\s*\d)\)').firstMatch(name);
    return match?.group(1) ?? kind;
  }

  @override
  List<Object?> get props => <Object?>[id, name, startTime, durationSeconds, kind];
}

/// One problem of the contest, enriched with what the field did on it.
class ContestProblem extends Equatable {
  const ContestProblem({
    required this.index,
    required this.name,
    required this.maxPoints,
    required this.solveCount,
    this.rating,
  });

  final String index;
  final String name;

  /// Highest score any party earned on this problem. Used as the ceiling.
  final double maxPoints;

  /// How many parties in the field solved it. Lower means harder.
  final int solveCount;

  final int? rating;

  @override
  List<Object?> get props => <Object?>[index, name, maxPoints, solveCount, rating];
}

/// A contest with its problems and full standings: the read model the race runs on.
class ContestRace extends Equatable {
  const ContestRace({
    required this.contest,
    required this.problems,
    required this.standings,
    required this.totalParticipants,
  });

  final Contest contest;
  final List<ContestProblem> problems;
  final List<StandingRow> standings;
  final int totalParticipants;

  ContestProblem problemByIndex(String index) {
    for (final ContestProblem problem in problems) {
      if (problem.index == index) return problem;
    }
    return ContestProblem(index: index, name: index, maxPoints: 0, solveCount: 0);
  }

  StandingRow? rowByParticipant(int participantId) {
    for (final StandingRow row in standings) {
      if (row.participantId == participantId) return row;
    }
    return null;
  }

  /// Hardest problem by how few parties solved it, then by points on offer.
  ContestProblem get hardestProblem {
    ContestProblem hardest = problems.first;
    for (final ContestProblem problem in problems) {
      if (problem.solveCount < hardest.solveCount) {
        hardest = problem;
      } else if (problem.solveCount == hardest.solveCount && problem.maxPoints > hardest.maxPoints) {
        hardest = problem;
      }
    }
    return hardest;
  }

  /// Hardest first: index 0 is the problem the fewest parties solved.
  List<ContestProblem> get problemsByHardness {
    final List<ContestProblem> sorted = List<ContestProblem>.of(problems);
    sorted.sort((ContestProblem a, ContestProblem b) {
      final int bySolves = a.solveCount.compareTo(b.solveCount);
      if (bySolves != 0) return bySolves;
      return a.index.compareTo(b.index);
    });
    return sorted;
  }

  /// 1 is the hardest problem of the round.
  int difficultyRankOf(String index) {
    final List<ContestProblem> sorted = problemsByHardness;
    for (int i = 0; i < sorted.length; i++) {
      if (sorted[i].index == index) return i + 1;
    }
    return sorted.length;
  }

  double solveShareOf(String index) {
    if (totalParticipants == 0) return 0;
    return problemByIndex(index).solveCount / totalParticipants;
  }

  /// Ghost candidates: the parties worth racing against, best placed first.
  List<StandingRow> get ghostCandidates {
    final List<StandingRow> sorted = List<StandingRow>.of(standings)
      ..sort((StandingRow a, StandingRow b) => a.rank.compareTo(b.rank));
    return sorted;
  }

  @override
  List<Object?> get props => <Object?>[contest, problems, standings, totalParticipants];
}
