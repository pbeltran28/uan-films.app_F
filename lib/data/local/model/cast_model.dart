class CastModel {
  final int id;
  final String name;
  final String character; // Nombre del personaje
  final String? profilePath; // Ruta de la imagen del actor

  CastModel({
    required this.id,
    required this.name,
    required this.character,
    this.profilePath,
  });

  factory CastModel.fromJson(Map<String, dynamic> json) {
    return CastModel(
      id: json['id'] as int,
      name: json['name'] as String,
      character: json['character'] as String,
      profilePath: json['profile_path'] as String?,
    );
  }
}
