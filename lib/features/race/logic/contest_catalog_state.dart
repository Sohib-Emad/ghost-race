import 'package:equatable/equatable.dart';

import '../domain/entities/contest.dart';

abstract class ContestCatalogState extends Equatable {
  const ContestCatalogState();

  @override
  List<Object?> get props => const <Object?>[];
}

class ContestCatalogLoading extends ContestCatalogState {
  const ContestCatalogLoading();
}

class ContestCatalogFailure extends ContestCatalogState {
  const ContestCatalogFailure(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

class ContestCatalogReady extends ContestCatalogState {
  const ContestCatalogReady(this.contests);

  final List<Contest> contests;

  @override
  List<Object?> get props => <Object?>[contests];
}
