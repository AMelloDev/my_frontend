import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'user_service.dart';

class CriarUsuarioPage extends StatefulWidget {
  const CriarUsuarioPage({super.key});

  @override
  State<CriarUsuarioPage> createState() => _CriarUsuarioPageState();
}

class _CriarUsuarioPageState extends State<CriarUsuarioPage> {
  bool loading = false;

  final TextEditingController nomeCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController senhaCtrl = TextEditingController();
  final TextEditingController confirmarSenhaCtrl = TextEditingController();

  String? selectedInstitutionId;
  String? selectedTipoCode;

  bool statusValue = true;

  List<Map<String, dynamic>> institutions = [];
  List<Map<String, dynamic>> typeUsers = [];

  @override
  void initState() {
    super.initState();
    carregarInstituicoes();
    carregarTiposUsuarios();
  }

  String traduzirTipo(String codigo) {
    final mapa = {
      "mng0": "Manager",
      "alun": "Aluno",
      "prof": "Professor",
    };

    return mapa[codigo] ?? codigo;
  }

  void carregarInstituicoes() async {
    try {
      final res = await http.get(Uri.parse("http://localhost:3000/institutions"));

      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        final normalized = list.map<Map<String, dynamic>>((inst) {
          final map = inst as Map<String, dynamic>;

          final id = map['id'] ?? map['_id'] ?? map['institution_id'] ?? map['institutionName'] ?? map['institution_name'];
          final name = map['institution_name'] ?? map['name'] ?? map['institutionName'] ?? map['institution'];

          return {
            'id': id?.toString() ?? (name?.toString() ?? ''),
            'name': name?.toString() ?? '',
            'raw': map,
          };
        }).toList();

        print('Instituições normalizadas: $normalized');

        setState(() => institutions = normalized);
      } else {
        print("Erro ao carregar instituições: ${res.statusCode}");
      }
    } catch (e) {
      print("Erro carregarInstituicoes: $e");
    }
  }

  void carregarTiposUsuarios() async {
    try {
      final res = await http.get(Uri.parse("http://localhost:3000/type_users"));

      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        final normalized = list.map<Map<String, dynamic>>((t) {
          final map = t as Map<String, dynamic>;
          final code = map['codigo'] ?? map['code'] ?? map['id'];
          final label = map['nome'] ?? map['name'] ?? map['label'];
          return {
            'code': code?.toString() ?? '',
            'label': label?.toString() ?? code?.toString() ?? '',
            'raw': map,
          };
        }).toList();

        print('Tipos normalizados: $normalized');

        setState(() => typeUsers = normalized);
      } else {
        print("Erro ao carregar tipos de usuário: ${res.statusCode}");
      }
    } catch (e) {
      print("Erro carregarTiposUsuarios: $e");
    }
  }

  void criarUsuario() async {
    if (senhaCtrl.text != confirmarSenhaCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("As senhas não coincidem!")),
      );
      return;
    }

    if (selectedInstitutionId == null || selectedTipoCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Selecione instituição e tipo!")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final body = {
        "name": nomeCtrl.text,
        "email": emailCtrl.text,
        "password": senhaCtrl.text,
        "Institution": selectedInstitutionId,
        "user_type": selectedTipoCode,
        "Status": statusValue,
      };

      print('Criando usuário com body: $body');

      await UserService.createUser(body);

      /*
      if (selectedTipoCode == "alun" || selectedTipoCode == "std") {
        Navigator.push(context,
          MaterialPageRoute(builder: (_) => PaginaExtraAluno()),
        );
      } else {
        Navigator.pop(context, true);
      }*/
    } catch (e) {
      print("Erro ao criar usuário: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao criar usuário: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void mostrarErro(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
      ),
    );
  }

  bool validarCampos() {
    if (nomeCtrl.text.trim().isEmpty) {
      mostrarErro("O nome é obrigatório");
      return false;
    }

    if (emailCtrl.text.trim().isEmpty) {
      mostrarErro("O email é obrigatório");
      return false;
    }

    if (senhaCtrl.text.trim().isEmpty) {
      mostrarErro("A senha é obrigatória");
      return false;
    }

    if (confirmarSenhaCtrl.text.trim().isEmpty) {
      mostrarErro("A confirmação da senha é obrigatória");
      return false;
    }

    if (senhaCtrl.text.trim() != confirmarSenhaCtrl.text.trim()) {
      mostrarErro("As senhas não coincidem");
      return false;
    }

    if (selectedInstitutionId == null) {
      mostrarErro("Selecione uma instituição");
      return false;
    }

    if (selectedTipoCode == null) {
      mostrarErro("Selecione o tipo de usuário");
      return false;
    }

    return true;
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Criar Usuário")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nomeCtrl,
              decoration: const InputDecoration(labelText: "Nome *"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email *"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: senhaCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Senha *"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmarSenhaCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Confirmar Senha *"),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: institutions.any((i) => i['id'] == selectedInstitutionId)
                  ? selectedInstitutionId
                  : null,
              decoration: const InputDecoration(
                labelText: "Instituição *",
                border: OutlineInputBorder(),
              ),
              items: institutions.map((inst) {
                return DropdownMenuItem<String>(
                  value: inst['id'] as String,
                  child: Text(inst['name'] as String),
                );
              }).toList(),
              onChanged: (String? v) {
                setState(() {
                  selectedInstitutionId = v;
                });
              },
            ),

            const SizedBox(height: 16),

            // Dropdown Tipo (usa code)
            DropdownButtonFormField<String>(
              value: typeUsers.any((t) => t['code'] == selectedTipoCode)
                  ? selectedTipoCode
                  : null,
              decoration: const InputDecoration(
                labelText: "Tipo de Usuário *",
                border: OutlineInputBorder(),
              ),
              items: typeUsers.map<DropdownMenuItem<String>>((t) {
                return DropdownMenuItem<String>(
                  value: t['code'] as String,
                  child: Text(traduzirTipo(t['code'] as String) == t['code']
                      ? (t['label'] as String)
                      : traduzirTipo(t['code'] as String)),
                );
              }).toList(),
              onChanged: (String? v) {
                setState(() => selectedTipoCode = v);
              },
            ),

            const SizedBox(height: 20),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: () {
                if (validarCampos()) {
                  criarUsuario();
                }
              },
              child: const Text("Criar Usuário"),
            )
          ],
        ),
      ),
    );
  }
}