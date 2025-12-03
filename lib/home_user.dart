import 'package:flutter/material.dart';
import 'home_page.dart';
import 'user_service.dart';
import 'edita_user.dart';
import 'cria_user.dart';


class GerenciarUsuariosPage extends StatefulWidget {
  @override
  State<GerenciarUsuariosPage> createState() => _GerenciarUsuariosPageState();
}

class _GerenciarUsuariosPageState extends State<GerenciarUsuariosPage> {
  List<Map<String, dynamic>> usuarios = [];
  String filtro = "";
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregarUsuarios();
  }
  String traduzirTipo(String codigo) {
    final mapa = {
      "mng0": "Manager",
      "alun": "Aluno",
      "prof": "Professor",
    };

    return mapa[codigo] ?? codigo;
  }

  void carregarUsuarios() async {
    try {
      final data = await UserService.getUsers();

      setState(() {
        usuarios = data.map<Map<String, dynamic>>((u) {
          return {
            "id": u["id_users"],
            "nome": (u["user_name"] ?? "").toString(),
            "inst": (u["institution"] ?? "").toString(),
            "tipo": traduzirTipo((u["user_type"] ?? "").toString()),
            "selected": false,
          };
        }).toList();

        carregando = false;
      });
    } catch (e) {
      print("Erro ao carregar usuários: $e");
      setState(() => carregando = false);
    }
  }
  Future<bool> mostrarConfirmacaoExclusao(
      BuildContext context, List<Map<String, dynamic>> selecionados) async {

    String mensagem;

    if (selecionados.length == 1) {
      final nome = selecionados.first["nome"];
      mensagem = "Tem certeza que deseja excluir o usuário \"$nome\"?";
    } else {
      mensagem =
      "Tem certeza que deseja excluir ${selecionados.length} usuários?";
    }

    return await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Confirmar exclusão"),
          content: Text(mensagem),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Excluir"),
            ),
          ],
        );
      },
    ) ?? false;
  }

  Future<void> excluirUsuariosSelecionados(
      List<Map<String, dynamic>> selecionados) async {
    try {
      final ids = selecionados.map<int>((u) => u["id"] as int).toList();
      await UserService.deleteManyUsers(ids);

      setState(() {
        usuarios.removeWhere((u) => u["selected"]);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Usuário(s) excluído(s) com sucesso")),
      );

    } catch (e) {
      debugPrint("Erro ao excluir usuários: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao excluir usuários")),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filtrados = usuarios
        .where((u) =>
        u["nome"].toLowerCase().contains(filtro.toLowerCase()) ||
        u["inst"].toLowerCase().contains(filtro.toLowerCase()) ||
        u["tipo"].toLowerCase().contains(filtro.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: const Text(
          "Gerenciar Usuários",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: TextField(
                onChanged: (value) => setState(() => filtro = value),
                decoration: InputDecoration(
                  hintText: "Pesquisar Usuário (user, inst)",
                  border: InputBorder.none,
                  suffixIcon: Icon(Icons.search),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Expanded(child: Text("User", style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(child: Text("Instituição", style: TextStyle(fontWeight: FontWeight.bold))),
                Expanded(child: Text("Tipo", style: TextStyle(fontWeight: FontWeight.bold))),
              ],
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: filtrados.length,
                itemBuilder: (context, index) {
                  var user = filtrados[index];

                  // índice real na lista principal
                  int realIndex = usuarios.indexOf(user);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: user["selected"],
                          onChanged: (value) {
                            setState(() {
                              usuarios[realIndex]["selected"] = value!;
                            });
                          },
                        ),
                        Expanded(child: Text(user["nome"])),
                        Expanded(child: Text(user["inst"])),
                        Expanded(child: Text(user["tipo"])),
                      ],
                    ),
                  );
                },
              ),
            ),


            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final criado = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CriarUsuarioPage()),
                  );

                  if (criado == true) {
                    carregarUsuarios(); // recarrega a lista
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  "+ Criar novo usuário",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),


      floatingActionButton: usuarios.any((u) => u["selected"])
          ? Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          if (usuarios.where((u) => u["selected"]).length == 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingActionButton(
                heroTag: "btnEditar",
                backgroundColor: Colors.orange,
                child: const Icon(Icons.edit),
                onPressed: () {
                  final user = usuarios.firstWhere((u) => u["selected"]);

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditarUsuarioPage(
                        userId: user["id"],
                      ),
                    ),
                  );
                },
              ),
            ),


          FloatingActionButton(
            heroTag: "btnExcluir",
            backgroundColor: Colors.red,
            child: const Icon(Icons.delete),
            onPressed: () async {
              final selecionados = usuarios.where((u) => u["selected"]).toList();

              final confirmar =
              await mostrarConfirmacaoExclusao(context, selecionados);

              if (confirmar) {
                excluirUsuariosSelecionados(selecionados);
              }
            },
          ),
        ],
      )
          : null,
    );
  }
}