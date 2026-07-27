import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:8000'; 

  Future<bool> loginOnline(String email, String password) async {
    try {
      final url = Uri.parse('$baseUrl/api/login');
      print('Intentando conectar a: $url'); // <-- Veremos si la URL se arma bien

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email, 
          'password': password,
        }),
      );

      print('Código de estado: ${response.statusCode}'); // <-- Veremos el código HTTP
      print('Respuesta del servidor: ${response.body}'); // <-- Veremos qué dice Laravel

      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Error FATAL de red: $e'); // <-- Veremos si el servidor está apagado
      return false;
    }
  }
}