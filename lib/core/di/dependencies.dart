import 'package:dio/dio.dart';

import '../../features/race/data/repositories/codeforces_race_repository.dart';
import '../../features/race/domain/repositories/race_repository.dart';
import '../network/api_client.dart';

/// Manual composition root. One place where the app is wired, so a test or a
/// future offline build swaps a single line.
class AppDependencies {
  const AppDependencies({required this.raceRepository});

  final RaceRepository raceRepository;

  factory AppDependencies.production() {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: 'https://codeforces.com',
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
        responseType: ResponseType.json,
        headers: const <String, String>{'Accept': 'application/json'},
      ),
    );
    return AppDependencies(raceRepository: CodeforcesRaceRepository(CodeforcesApi(dio)));
  }
}
