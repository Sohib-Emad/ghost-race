import 'package:equatable/equatable.dart';

/// One party's result on one problem.
class SolveRecord extends Equatable {
  const SolveRecord({
    required this.problemIndex,
    required this.points,
    required this.rejectedAttempts,
    this.solveSeconds,
  });

  final String problemIndex;
  final double points;
  final int rejectedAttempts;

  /// Seconds after the contest started when the accepted submission landed.
  final int? solveSeconds;

  bool get solved => points > 0 && solveSeconds != null;

  @override
  List<Object?> get props => <Object?>[problemIndex, points, rejectedAttempts, solveSeconds];
}

/// A row of the standings: one party (single competitor or team).
class StandingRow extends Equatable {
  const StandingRow({
    required this.participantId,
    required this.name,
    required this.members,
    required this.rank,
    required this.points,
    required this.results,
  });

  final int participantId;
  final String name;
  final List<String> members;
  final int rank;
  final double points;
  final List<SolveRecord> results;

  int get solvedCount => results.where((SolveRecord r) => r.solved).length;

  int get rejectedCount =>
      results.fold<int>(0, (int sum, SolveRecord r) => sum + r.rejectedAttempts);

  SolveRecord? resultFor(String index) {
    for (final SolveRecord record in results) {
      if (record.problemIndex == index) return record;
    }
    return null;
  }

  bool get isTeam => members.length > 1;

  @override
  List<Object?> get props => <Object?>[participantId, name, members, rank, points, results];
}
