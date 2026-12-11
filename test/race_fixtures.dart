import 'package:ghost_race/features/race/domain/entities/contest.dart';
import 'package:ghost_race/features/race/domain/entities/standing.dart';

/// Two-hour round, three problems: A is the easy one, C the hardest.
ContestRace buildFixtureRace() {
  final DateTime start = DateTime.utc(2026, 12, 1, 17, 35);

  const ContestProblem a = ContestProblem(index: 'A', name: 'Domino String', maxPoints: 500, solveCount: 3);
  const ContestProblem b = ContestProblem(index: 'B', name: 'Koshary II', maxPoints: 500, solveCount: 2);
  const ContestProblem c = ContestProblem(index: 'C', name: 'Double Split', maxPoints: 1000, solveCount: 1);

  const StandingRow ghost = StandingRow(
    participantId: 1,
    name: 'ghost_team',
    members: <String>['ghost_one'],
    rank: 3,
    points: 2000,
    results: <SolveRecord>[
      SolveRecord(problemIndex: 'A', points: 500, rejectedAttempts: 0, solveSeconds: 120),
      SolveRecord(problemIndex: 'B', points: 500, rejectedAttempts: 0, solveSeconds: 900),
      SolveRecord(problemIndex: 'C', points: 1000, rejectedAttempts: 2, solveSeconds: 6400),
    ],
  );

  const StandingRow us = StandingRow(
    participantId: 2,
    name: 'us',
    members: <String>['me', 'mate'],
    rank: 9,
    points: 500,
    results: <SolveRecord>[
      SolveRecord(problemIndex: 'A', points: 500, rejectedAttempts: 0, solveSeconds: 300),
      SolveRecord(problemIndex: 'B', points: 0, rejectedAttempts: 1),
      SolveRecord(problemIndex: 'C', points: 0, rejectedAttempts: 0),
    ],
  );

  const StandingRow third = StandingRow(
    participantId: 3,
    name: 'third_party',
    members: <String>['third'],
    rank: 12,
    points: 500,
    results: <SolveRecord>[
      SolveRecord(problemIndex: 'A', points: 500, rejectedAttempts: 1, solveSeconds: 400),
    ],
  );

  return ContestRace(
    contest: Contest(
      id: 1,
      name: 'Codeforces Round 1 (Div. 2)',
      startTime: start,
      durationSeconds: 7200,
      kind: 'CF',
    ),
    problems: const <ContestProblem>[a, b, c],
    standings: const <StandingRow>[ghost, us, third],
    totalParticipants: 3,
  );
}
