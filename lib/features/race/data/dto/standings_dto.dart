import 'contest_dto.dart';
import 'json_field.dart';

class StandingsDto {
  const StandingsDto({required this.contest, required this.problems, required this.rows});

  factory StandingsDto.fromJson(Map<String, dynamic> json) {
    return StandingsDto(
      contest: ContestDto.fromJson(asMap(json['contest'])),
      problems: asMapList(json['problems']).map(ProblemDto.fromJson).toList(),
      rows: asMapList(json['rows']).map(StandingRowDto.fromJson).toList(),
    );
  }

  final ContestDto contest;
  final List<ProblemDto> problems;
  final List<StandingRowDto> rows;
}

class StandingRowDto {
  const StandingRowDto({
    required this.party,
    required this.rank,
    required this.points,
    required this.results,
  });

  factory StandingRowDto.fromJson(Map<String, dynamic> json) {
    return StandingRowDto(
      party: PartyDto.fromJson(asMap(json['party'])),
      rank: asInt(json['rank']),
      points: asDouble(json['points']),
      results: asMapList(json['problemResults']).map(ProblemResultDto.fromJson).toList(),
    );
  }

  final PartyDto party;
  final int rank;
  final double points;
  final List<ProblemResultDto> results;
}

class PartyDto {
  const PartyDto({
    required this.participantId,
    required this.teamName,
    required this.members,
  });

  factory PartyDto.fromJson(Map<String, dynamic> json) {
    return PartyDto(
      participantId: asInt(json['participantId']),
      teamName: asString(json['teamName']),
      members: asMapList(json['members']).map((Map<String, dynamic> m) => asString(m['handle'])).toList(),
    );
  }

  final int participantId;
  final String teamName;
  final List<String> members;

  String get displayName {
    if (teamName.isNotEmpty) return teamName;
    if (members.isNotEmpty) return members.first;
    return 'Unnamed party';
  }
}

class ProblemResultDto {
  const ProblemResultDto({
    required this.points,
    required this.rejectedAttemptCount,
    this.bestSubmissionTimeSeconds,
  });

  factory ProblemResultDto.fromJson(Map<String, dynamic> json) {
    return ProblemResultDto(
      points: asDouble(json['points']),
      rejectedAttemptCount: asInt(json['rejectedAttemptCount']),
      bestSubmissionTimeSeconds: asIntOrNull(json['bestSubmissionTimeSeconds']),
    );
  }

  final double points;
  final int rejectedAttemptCount;
  final int? bestSubmissionTimeSeconds;
}
