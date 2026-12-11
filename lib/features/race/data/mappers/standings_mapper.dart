import '../../domain/entities/contest.dart';
import '../../domain/entities/standing.dart';
import '../dto/contest_dto.dart';
import '../dto/standings_dto.dart';

/// Codeforces gives per-problem points but no problem ceiling and no difficulty,
/// so both are derived from the field itself: the ceiling is the best score
/// anyone earned, and difficulty is how few parties solved it. That keeps the
/// ghost's numbers honest without a second API call.
class StandingsMapper {
  const StandingsMapper._();

  static ContestRace toRace(StandingsDto dto) {
    final Map<String, int> solveCounts = <String, int>{};
    final Map<String, double> bestPoints = <String, double>{};

    for (final StandingRowDto row in dto.rows) {
      for (int i = 0; i < row.results.length && i < dto.problems.length; i++) {
        final ProblemResultDto result = row.results[i];
        final String index = dto.problems[i].index;
        if (result.points > 0) {
          solveCounts[index] = (solveCounts[index] ?? 0) + 1;
          if (result.points > (bestPoints[index] ?? 0)) bestPoints[index] = result.points;
        }
      }
    }

    final List<ContestProblem> problems = <ContestProblem>[
      for (final ProblemDto problem in dto.problems)
        ContestProblem(
          index: problem.index,
          name: problem.name,
          rating: problem.rating,
          maxPoints: bestPoints[problem.index] ?? 0,
          solveCount: solveCounts[problem.index] ?? 0,
        ),
    ];

    final List<StandingRow> standings = <StandingRow>[];
    for (final StandingRowDto row in dto.rows) {
      final List<SolveRecord> results = <SolveRecord>[];
      for (int i = 0; i < row.results.length && i < dto.problems.length; i++) {
        final ProblemResultDto result = row.results[i];
        results.add(
          SolveRecord(
            problemIndex: dto.problems[i].index,
            points: result.points,
            rejectedAttempts: result.rejectedAttemptCount,
            solveSeconds: result.points > 0 ? result.bestSubmissionTimeSeconds : null,
          ),
        );
      }
      standings.add(
        StandingRow(
          participantId: row.party.participantId,
          name: row.party.displayName,
          members: row.party.members,
          rank: row.rank,
          points: row.points,
          results: results,
        ),
      );
    }

    return ContestRace(
      contest: dto.contest.toEntity(),
      problems: problems,
      standings: standings,
      totalParticipants: standings.length,
    );
  }
}
