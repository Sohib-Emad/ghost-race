import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/api_failure.dart';
import '../domain/entities/contest.dart';
import '../domain/repositories/race_repository.dart';
import 'contest_catalog_state.dart';

/// Owns the list of finished contests shown on the setup screen.
class ContestCatalogCubit extends Cubit<ContestCatalogState> {
  ContestCatalogCubit(this._repository) : super(const ContestCatalogLoading());

  final RaceRepository _repository;

  Future<void> load() async {
    emit(const ContestCatalogLoading());
    try {
      final List<Contest> contests = await _repository.recentContests();
      if (isClosed) return;
      emit(ContestCatalogReady(contests));
    } on ApiFailure catch (failure) {
      if (isClosed) return;
      emit(ContestCatalogFailure(failure.message));
    } catch (_) {
      if (isClosed) return;
      emit(const ContestCatalogFailure('Could not load the contest list from Codeforces.'));
    }
  }
}
