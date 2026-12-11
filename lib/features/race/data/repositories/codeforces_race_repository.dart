import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_failure.dart';
import '../../domain/entities/contest.dart';
import '../../domain/repositories/race_repository.dart';
import '../dto/contest_dto.dart';
import '../dto/standings_dto.dart';
import '../mappers/standings_mapper.dart';

/// Codeforces implementation of [RaceRepository]. Caches per session: standings
/// for a finished round never change, and the public API is rate limited.
class CodeforcesRaceRepository implements RaceRepository {
  CodeforcesRaceRepository(this._api);

  final CodeforcesApi _api;
  List<Contest>? _contestCache;
  final Map<int, ContestRace> _raceCache = <int, ContestRace>{};

  static const int _minDurationSeconds = 1800;
  static const int _maxDurationSeconds = 18000;
  static const int _contestPageSize = 60;

  @override
  Future<List<Contest>> recentContests() async {
    final List<Contest>? cached = _contestCache;
    if (cached != null) return cached;

    final dynamic result = await _api.get('contest.list', query: <String, dynamic>{'gym': false});
    if (result is! List) {
      throw const ApiFailure('Codeforces returned an unexpected contest list.');
    }

    final List<Contest> contests = <Contest>[];
    for (final dynamic entry in result) {
      final ContestDto dto = ContestDto.fromJson(
        entry is Map ? Map<String, dynamic>.from(entry) : <String, dynamic>{},
      );
      if (dto.phase != 'FINISHED') continue;
      if (dto.durationSeconds < _minDurationSeconds || dto.durationSeconds > _maxDurationSeconds) {
        continue;
      }
      contests.add(dto.toEntity());
    }
    contests.sort((Contest a, Contest b) => b.startTime.compareTo(a.startTime));

    final List<Contest> page = contests.take(_contestPageSize).toList(growable: false);
    _contestCache = page;
    return page;
  }

  @override
  Future<ContestRace> loadRace(int contestId) async {
    final ContestRace? cached = _raceCache[contestId];
    if (cached != null) return cached;

    // Anonymous call: Codeforces only serves non-gym standings with contestId alone.
    final dynamic result = await _api.get(
      'contest.standings',
      query: <String, dynamic>{'contestId': contestId},
    );
    if (result is! Map) {
      throw const ApiFailure('Codeforces returned unexpected standings.');
    }
    final ContestRace race = StandingsMapper.toRace(
      StandingsDto.fromJson(Map<String, dynamic>.from(result)),
    );
    if (race.standings.isEmpty || race.problems.isEmpty) {
      throw const ApiFailure('That contest has no standings to replay.');
    }
    _raceCache[contestId] = race;
    return race;
  }
}
