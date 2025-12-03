import 'package:flutter/material.dart';
import 'user_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EditarUsuarioPage extends StatefulWidget {
  final int userId;

  const EditarUsuarioPage({super.key, required this.userId});

  @override
  State<EditarUsuarioPage> createState() => _EditarUsuarioPageState();
}

class _EditarUsuarioPageState extends State<EditarUsuarioPage> {
  bool loading = true;

  TextEditingController nomeCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController tipoCtrl = TextEditingController();

  bool statusValue = false;

  List<dynamic> institutions = [];
  dynamic selectedInstitution;

  List<dynamic> typeUsers = [];


  @override
  void initState() {
    super.initState();
    carregarInstituicoes();
    carregarTiposUsuarios();
    carregarDadosUsuario();

  }

  void carregarInstituicoes() async {
    final url = Uri.parse("http://localhost:3000/institutions");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        institutions = jsonDecode(response.body);
      });
    } else {
      print("Erro ao carregar instituições");
    }
  }

  String traduzirTipo(String codigo) {
    final mapa = {
      "mng0": "Manager",
      "alun": "Aluno",
      "prof": "Professor"
    };

    return mapa[codigo] ?? codigo;
  }

  void carregarDadosUsuario() async {
    try {
      final data = await UserService.getUserById(widget.userId);

      setState(() {
        nomeCtrl.text = data["user_name"] ?? "";
        emailCtrl.text = data["email"] ?? "";

        selectedInstitution = data["institution"];

        tipoCtrl.text = data["user_type"] ?? "";
        statusValue = data["Status"] ?? false;

        loading = false;
      });
    } catch (e) {
      print("Erro ao carregar usuário: $e");
      setState(() => loading = false);
    }
  }

  void carregarTiposUsuarios() async {
    final url = Uri.parse("http://localhost:3000/type_users");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        typeUsers = jsonDecode(response.body);
      });
    } else {
      print("Erro ao carregar tipos de usuário");
    }
  }

  void salvarAlteracoes() async {
    try {
      await UserService.updateUser(widget.userId, {
        "user_name": nomeCtrl.text,
        "email": emailCtrl.text,
        "Institution": selectedInstitution,
        "user_type": tipoCtrl.text,
        //"Status": statusValue, usar depois para fazer lógica de desativar usuário
      });

      Navigator.pop(context, true);
    } catch (e) {
      print("Erro ao salvar: $e");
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

    if (selectedInstitution == null) {
      mostrarErro("Selecione uma instituição");
      return false;
    }

    if (tipoCtrl == null) {
      mostrarErro("Selecione o tipo de usuário");
      return false;
    }

    return true;
  }
  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: Text("Editar Usuário")),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Editar Usuário")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nomeCtrl,
              decoration: InputDecoration(labelText: "Nome"),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: emailCtrl,
              decoration: InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 16),

          DropdownButtonFormField(
            value: institutions.any((i) => i['institution_name'] == selectedInstitution)
                ? selectedInstitution
                : null,
            decoration: InputDecoration(
              labelText: "Instituição",
              isDense: true,
              contentPadding: const EdgeInsets.fromLTRB(12, 30, 12, 30),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: institutions.map((inst) {
              return DropdownMenuItem(
                value: inst['institution_name'],
                child: Text(inst['institution_name']),


              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedInstitution = value;
              });
            },
          ),

            const SizedBox(height: 16),

            DropdownButtonFormField(
              value: tipoCtrl.text.isNotEmpty ? tipoCtrl.text : null,
              decoration: const InputDecoration(labelText: "Tipo de Usuário"),
              items: typeUsers.map<DropdownMenuItem<String>>((t) {
                return DropdownMenuItem(
                  value: t['codigo'],
                  child: Text(traduzirTipo(t['codigo'])),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  tipoCtrl.text = value!;
                });
              },
            ),

            const SizedBox(height: 20),
            /*
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Status", style: TextStyle(fontSize: 16)),
                Switch(
                  value: statusValue,
                  onChanged: (v) => setState(() => statusValue = v),
                ),
              ],
            ),*/

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: () {
                if (validarCampos()) {
                  salvarAlteracoes();
                }
              },
              child: const Text("Salvar Alterações"),
            )
          ],
        ),
      ),
    );
  }
}