import 'dart:convert';
import 'package:http/http.dart' as http;

class UserService {
  static const String apiUrl = "http://localhost:3000/users";

  static Future<List<dynamic>> getUsers() async {
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erro ao carregar usuários");
    }
  }

  static Future<Map<String, dynamic>> getUserById(int id) async {
    final response = await http.get(Uri.parse("$apiUrl/$id"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);

    } else {
      throw Exception("Erro ao carregar usuário por ID");
    }
  }

  static Future<void> updateUser(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse("$apiUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (response.statusCode != 200) {
      throw Exception("Erro ao atualizar usuário");
    }
  }


  static Future<void> createUser(Map<String, dynamic> data) async {
    final url = Uri.parse("http://localhost:3000/users");

    print("📤 ENVIANDO PARA API:");
    print(jsonEncode(data));

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    print("📥 STATUS: ${response.statusCode}");
    print("📥 BODY: ${response.body}");

    Map<String, dynamic>? decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      decoded = null;
    }

    if (response.statusCode == 409) {
      throw Exception(decoded?["message"] ?? "Email já cadastrado.");
    }

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Erro ao criar usuário");
    }
  }

  static Future<void> deleteUser(int id) async {
    final response = await http.delete(Uri.parse("$apiUrl/$id"));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Erro ao excluir usuário $id");
    }
  }

  static Future<void> deleteManyUsers(List<int> ids) async {
    for (var id in ids) {
      await deleteUser(id);
    }
  }
}