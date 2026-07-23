class EquipoModel {
  final int? id;
  final String? nombre;
  final String? ciudad;
  final String? estadio;
  final int? fundacion;
  final String? imagenUrl;

  EquipoModel({
    this.id,
    this.nombre,
    this.ciudad,
    this.estadio,
    this.fundacion,
    this.imagenUrl,
  });

  factory EquipoModel.fromJson(Map<String, dynamic> json) => EquipoModel(
        id: json['id'] as int?,
        nombre: json['nombre'] as String?,
        ciudad: json['ciudad'] as String?,
        estadio: json['estadio'] as String?,
        fundacion: json['fundacion'] as int?,
        imagenUrl: json['imagen_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombre': nombre,
        'ciudad': ciudad,
        'estadio': estadio,
        'fundacion': fundacion,
        'imagen_url': imagenUrl,
      };
}
