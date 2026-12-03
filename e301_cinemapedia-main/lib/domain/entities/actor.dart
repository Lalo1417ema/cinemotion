class Actor {
  final int id;
  final String name;
  final String character;
  final String profilePath;
  final String knownFor;

  const Actor({
    required this.id,
    required this.name,
    required this.character,
    required this.profilePath,
    this.knownFor = '',
  });
}
