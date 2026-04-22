import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tourist_service_model.dart';

class ApiService {
  // 10.0.2.2 es la IP mágica para que el emulador de Android vea tu localhost
  static const String baseUrl = 'http://10.0.2.2:8000';

  Future<List<TouristService>> fetchServices() async {
    final response = await http.get(Uri.parse('$baseUrl/servicios/'));

    if (response.statusCode == 200) {
      // Para evitar problemas con tildes y caracteres especiales (utf8)
      List jsonResponse = json.decode(utf8.decode(response.bodyBytes));
      return jsonResponse.map((service) => TouristService.fromJson(service)).toList();
    } else {
      throw Exception('Error al cargar los paquetes turísticos');
    }
  }
}