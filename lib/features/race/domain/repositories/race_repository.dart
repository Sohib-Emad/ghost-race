import '../entities/contest.dart';

/// The only way the domain talks to Codeforces. Swappable for a fixture
/// repository in tests, and for a cached or offline source later.
abstract class RaceRepository {
  Future<List<Contest>> recentContests();

  Future<ContestRace> loadRace(int contestId);
}
