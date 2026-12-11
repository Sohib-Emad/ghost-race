import '../../domain/entities/contest.dart';
import 'json_field.dart';

class ContestDto {
  const ContestDto({
    required this.id,
    required this.name,
    required this.phase,
    required this.type,
    required this.durationSeconds,
    required this.startTimeSeconds,
  });

  factory ContestDto.fromJson(Map<String, dynamic> json) {
    return ContestDto(
      id: asInt(json['id']),
      name: asString(json['name']),
      phase: asString(json['phase']),
      type: asString(json['type']),
      durationSeconds: asInt(json['durationSeconds']),
      startTimeSeconds: asInt(json['startTimeSeconds']),
    );
  }

  final int id;
  final String name;
  final String phase;
  final String type;
  final int durationSeconds;
  final int startTimeSeconds;

  Contest toEntity() {
    return Contest(
      id: id,
      name: name,
      startTime: DateTime.fromMillisecondsSinceEpoch(startTimeSeconds * 1000, isUtc: true).toLocal(),
      durationSeconds: durationSeconds,
      kind: type,
    );
  }
}

class ProblemDto {
  const ProblemDto({required this.index, required this.name, this.rating});

  factory ProblemDto.fromJson(Map<String, dynamic> json) {
    return ProblemDto(
      index: asString(json['index']),
      name: asString(json['name']),
      rating: asIntOrNull(json['rating']),
    );
  }

  final String index;
  final String name;
  final int? rating;
}
