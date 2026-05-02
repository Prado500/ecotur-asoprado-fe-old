import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000'; // IP del emulador

  // Clave para guardar el token en el dispositivo
  static const String _tokenKey = 'jwt_token';

  // --- 1. LOGIN ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/token'),
      // OJO: FastAPI espera form-data para el login por defecto (OAuth2PasswordRequestForm)
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'username': email, // FastAPI usa 'username', pero le pasamos el email
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final token = data['access_token'];

      // Guardamos el token en el dispositivo
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);

      // Extraemos la información útil (como el rol)
      return {
        'success': true,
        'token': token,
        'role': _getRoleFromToken(token),
      };
    } else {
      return {
        'success': false,
        'message': 'Credenciales inválidas',
      };
    }
  }

  // --- 2. REGISTRO ---
  Future<Map<String, dynamic>> register(String email, String password, String fullName) async {
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios/registro'),
      headers: {'Content-Type': 'application/json'},
      // Aquí FastAPI sí espera un JSON normal
      body: json.encode({
        'email': email,
        'password': password,
        'full_name': fullName,
      }),
    );

    if (response.statusCode == 201) {
      return {'success': true};
    } else {
      final data = json.decode(response.body);
      return {'success': false, 'message': data['detail'] ?? 'Error al registrar'};
    }
  }

  // --- 3. UTILIDADES ---

  // Saber si hay un usuario conectado
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tokenKey);
  }

  // Cerrar sesión
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  // Truco Ninja: Decodificar JWT en Dart sin librerías pesadas
  String _getRoleFromToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return 'turista'; // Fallback

      String payload = parts[1];
      // Restaurar el padding de base64 si es necesario
      String normalized = base64Url.normalize(payload);
      String decoded = utf8.decode(base64Url.decode(normalized));

      final data = json.decode(decoded);
      return data['role'] ?? 'turista';
    } catch (e) {
      return 'turista';
    }
  }
}