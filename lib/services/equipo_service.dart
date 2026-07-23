import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/equipo_model.dart';
import '../models/jugador_model.dart';

class EquipoService {
  static const String _baseUrl = '${Config.baseUrl}/api/equipos';

  static Future<List<EquipoModel>> getAll() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return data
          .map((e) => EquipoModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('No se pudo cargar la lista de equipos.');
  }

  static Future<EquipoModel> getById(int id) async {
    final response = await http.get(Uri.parse('$_baseUrl/$id'));

    if (response.statusCode == 200) {
      return EquipoModel.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('No se pudo cargar el equipo con id: $id.');
  }

  /// Jugadores que pertenecen a un equipo.
  static Future<List<JugadorModel>> getJugadores(int equipoId) async {
    final response = await http.get(Uri.parse('$_baseUrl/$equipoId/jugadores'));

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body) as List<dynamic>;
      return data
          .map((e) => JugadorModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('No se pudieron cargar los jugadores del equipo.');
  }

  static Future<EquipoModel> create(EquipoModel equipo) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(equipo.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return EquipoModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('No se pudo crear el equipo.');
  }

  static Future<EquipoModel> update(int id, EquipoModel equipo) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(equipo.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return EquipoModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('No se pudo actualizar el equipo con id: $id.');
  }

  static Future<void> delete(int id) async {
    final response = await http.delete(Uri.parse('$_baseUrl/$id'));

    if (!(response.statusCode == 200 || response.statusCode == 204)) {
      throw Exception('No se pudo borrar el equipo con id: $id.');
    }
  }
}
