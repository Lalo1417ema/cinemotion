class CreditsResponse {
  final int id;
  final List<CastMember> cast;

  CreditsResponse({
    required this.id,
    required this.cast,
  });

  factory CreditsResponse.fromJson(Map<String, dynamic> json) =>
      CreditsResponse(
        id: json['id'] ?? 0,
        cast: (json['cast'] as List<dynamic>? ?? [])
            .map((item) => CastMember.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
}

class CastMember {
  final int id;
  final String name;
  final String character;
  final String? profilePath;

  CastMember({
    required this.id,
    required this.name,
    required this.character,
    required this.profilePath,
  });

  factory CastMember.fromJson(Map<String, dynamic> json) => CastMember(
        id: json['id'] ?? 0,
        name: json['name'] ?? '',
        character: json['character'] ?? '',
        profilePath: json['profile_path'] as String?,
      );
}
