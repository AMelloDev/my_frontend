import 'package:http/http.dart' as http;
import 'home_insti.dart';
import 'dart:convert';

class InstitutionService {
  static const String baseUrl = "http://localhost:3000/institutions";
  static const String countriesUrl = "http://localhost:3000/countries";



  static Future<List<dynamic>> getInstitutions() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Erro ao carregar instituições");
  }


  static Future<dynamic> getInstitutionById(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/$id"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("Erro ao buscar instituição ID: $id");
  }

  static Future<void> createInstitution(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception("Erro ao criar instituição");
    }
  }

  static Future<void> updateInstitution(
      int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    if (response.statusCode != 200) {
      print(response.body);
      throw Exception("Erro ao atualizar instituição ID: $id");
    }
  }

  static Future<void> deleteManyInstitutions(List<int> ids) async {
    for (final id in ids) {
      final response = await http.delete(Uri.parse("$baseUrl/$id"));

      if (response.statusCode == 409) {
        final msg = json.decode(response.body)["error"] ?? "Erro de conflito.";
        throw Exception(msg);
      }

      if (response.statusCode != 200) {
        throw Exception("Erro ao excluir instituição.");
      }
    }
  }
}