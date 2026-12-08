import 'dart:convert';

MovieCredits movieCreditsFromJson(String str) =>
    MovieCredits.fromJson(json.decode(str));

class MovieCredits {
  final int id;
  final List<CastMember> cast;
  final List<CrewMember> crew;

  MovieCredits({
    required this.id,
    required this.cast,
    required this.crew,
  });

  factory MovieCredits.fromJson(Map<String, dynamic> json) => MovieCredits(
        id: json["id"] ?? 0,
        cast: List<CastMember>.from(
          (json["cast"] as List? ?? []).map((x) => CastMember.fromJson(x)),
        ),
        crew: List<CrewMember>.from(
          (json["crew"] as List? ?? []).map((x) => CrewMember.fromJson(x)),
        ),
      );
}

class CastMember {
  final int id;
  final String name;
  final String character;
  final String? profilePath;
  final int order;

  CastMember({
    required this.id,
    required this.name,
    required this.character,
    required this.profilePath,
    required this.order,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) => CastMember(
        id: json["id"] ?? 0,
        name: json["name"] ?? '',
        character: json["character"] ?? '',
        profilePath: json["profile_path"],
        order: json["order"] ?? 0,
      );
}

class CrewMember {
  final int id;
  final String name;
  final String job;
  final String department;
  final String? profilePath;

  CrewMember({
    required this.id,
    required this.name,
    required this.job,
    required this.department,
    required this.profilePath,
  });

  factory CrewMember.fromJson(Map<String, dynamic> json) => CrewMember(
        id: json["id"] ?? 0,
        name: json["name"] ?? '',
        job: json["job"] ?? '',
        department: json["department"] ?? '',
        profilePath: json["profile_path"],
      );
}
