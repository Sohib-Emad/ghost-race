import 'package:equatable/equatable.dart';

/// A person on your side and the problem they are currently on.
class TeamMember extends Equatable {
  const TeamMember({required this.id, required this.name, this.problemIndex});

  final int id;
  final String name;
  final String? problemIndex;

  TeamMember copyWith({String? name, String? problemIndex, bool clearProblem = false}) {
    return TeamMember(
      id: id,
      name: name ?? this.name,
      problemIndex: clearProblem ? null : (problemIndex ?? this.problemIndex),
    );
  }

  @override
  List<Object?> get props => <Object?>[id, name, problemIndex];
}
