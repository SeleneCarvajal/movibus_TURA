import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart';


class ApiService {
  final String baseUrl = "https://rickandmortyapi.com/api/character";

  /// Devuelve el JSON completo de la página solicitada.
  Future<Map<String, dynamic>> obtenerPersonajesPagina(int page) async {
    final uri = Uri.parse("$baseUrl?page=$page");
    final response = await http.get(uri);

    // DEBUG: imprime respuesta para consola
    debugPrint("API STATUS: ${response.statusCode}");
    // print("API BODY: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception("Error al obtener datos: ${response.statusCode}");
    }
  }
}
