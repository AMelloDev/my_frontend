import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:3000';

  Future<Map<String, dynamic>> login(String email, String senha) async {
    final url = Uri.parse('$baseUrl/userslogin');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': email,
        'password': senha,
      }),
    );

    final data = jsonDecode(response.body);

    return {
      "statusCode": response.statusCode,
      ...data,
    };
  }

  Future<Map<String, dynamic>> atualizarSenha(int id,
      String senhaAtual,
      String novaSenha,) async {
    final url = Uri.parse('$baseUrl/users/senha/$id');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'password': senhaAtual,
        'novaSenha': novaSenha,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
      print(response.statusCode);
      print(response.body);
    } else {
      print(response.statusCode);
      print(response.body);
      throw Exception('Erro ao atualizar senha (${response.statusCode})');
    }
  }
}