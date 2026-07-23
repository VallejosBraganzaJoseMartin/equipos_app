class JugadorModel {
  final int? id;
  final int? equipoId;
  final String? nombre;
  final String? posicion;
  final int? dorsal;
  final String? nacionalidad;
  final String? imagenUrl;

  JugadorModel({
    this.id,
    this.equipoId,
    this.nombre,
    this.posicion,
    this.dorsal,
    this.nacionalidad,
    this.imagenUrl,
  });

  factory JugadorModel.fromJson(Map<String, dynamic> json) => JugadorModel(
        id: json['id'] as int?,
        equipoId: json['equipo_id'] as int?,
        nombre: json['nombre'] as String?,
        posicion: json['posicion'] as String?,
        dorsal: json['dorsal'] as int?,
        nacionalidad: json['nacionalidad'] as String?,
        imagenUrl: json['imagen_url'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'equipo_id': equipoId,
        'nombre': nombre,
        'posicion': posicion,
        'dorsal': dorsal,
        'nacionalidad': nacionalidad,
        'imagen_url': imagenUrl,
      };
}
