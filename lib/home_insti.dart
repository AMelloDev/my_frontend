import 'package:flutter/material.dart';
import 'inst_service.dart';
import 'cria_inst.dart';
import 'edita_inst.dart';

class ConfigurarInstituicoesPage extends StatefulWidget {
  @override
  State<ConfigurarInstituicoesPage> createState() => _GerenciarInstituicoesPageState();
}

class _GerenciarInstituicoesPageState extends State<ConfigurarInstituicoesPage> {
  List<Map<String, dynamic>> instituicoes = [];
  String filtro = "";
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregarInstituicoes();
  }

  void carregarInstituicoes() async {
    try {
      final data = await InstitutionService.getInstitutions();

      setState(() {
        instituicoes = data.map<Map<String, dynamic>>((inst) {
          return {
            "id_institution": inst["id_institution"],
            "nome": (inst["institution_name"] ?? "").toString(),
            "cidade": (inst["institution_city"] ?? "").toString(),
            "pais": (inst["institution_country_code"] ?? "").toString(),
            "selected": false,
          };
        }).toList();

        carregando = false;
      });
    } catch (e) {
      print("Erro ao carregar instituições: $e");
      setState(() => carregando = false);
    }
  }

  Future<bool> mostrarConfirmacaoExclusao(
      BuildContext context, List<Map<String, dynamic>> selecionadas) async {

    String mensagem = selecionadas.length == 1
        ? 'Excluir "${selecionadas.first["nome"]}"?'
        : "Tem certeza que deseja excluir ${selecionadas.length} instituições?";

    return await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Confirmar exclusão"),
        content: Text(mensagem),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Navigator.pop(context, false),
          ),
          ElevatedButton(
            child: Text("Excluir"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    ) ?? false;
  }

  Future<void> excluirInstituicoesSelecionadas(
      List<Map<String, dynamic>> selecionadas) async {
    try {
      final ids = selecionadas.map<int>((i) => i["id_institution"] as int).toList();
      await InstitutionService.deleteManyInstitutions(ids);

      setState(() {
        instituicoes.removeWhere((i) => i["selected"]);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Instituições excluídas com sucesso.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll("Exception: ", "")),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filtradas = instituicoes
        .where((i) =>
        i["pais"].toLowerCase().contains(filtro.toLowerCase()) ||
        i["nome"].toLowerCase().contains(filtro.toLowerCase()) ||
        i["cidade"].toLowerCase().contains(filtro.toLowerCase()))
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Text(
          "Gerenciar Instituições",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: IconThemeData(color: Colors.white),
      ),

      body: carregando
          ? Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16),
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
                  hintText: "Pesquisar Instituição (nome, cidade, país)",
                  border: InputBorder.none,
                  suffixIcon: Icon(Icons.search),
                ),
              ),
            ),

            SizedBox(height: 20),

            Row(
              children: const [
                Expanded(
                  flex: 4,
                  child: Text("Nome", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  flex: 2,
                  child: Text("Cidade", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text("País", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),

            SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: filtradas.length,
                itemBuilder: (context, index) {
                  var inst = filtradas[index];
                  int realIndex = instituicoes.indexOf(inst);

                  return Container(
                    margin: EdgeInsets.only(bottom: 10),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: inst["selected"],
                          onChanged: (value) {
                            setState(() {
                              instituicoes[realIndex]["selected"] = value!;
                            });
                          },
                        ),
                        Expanded(flex:4, child: Text(inst["nome"])),
                        Expanded(flex:3, child: Text(inst["cidade"])),
                        Expanded(flex:2, child: Align( alignment: Alignment.centerRight, child: Text(inst["pais"]))),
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
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CriarInstituicaoPage(),
                      ),
                    );

                    carregarInstituicoes();
                  },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  "+ Criar nova instituição",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),

      // FLOATING BUTTONS
      floatingActionButton: instituicoes.any((i) => i["selected"])
          ? Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (instituicoes.where((i) => i["selected"]).length == 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FloatingActionButton(
                backgroundColor: Colors.orange,
                heroTag: "editarInst",
                child: Icon(Icons.edit),
                onPressed: () {
                  final inst =
                  instituicoes.firstWhere((i) => i["selected"]);
                  Navigator.push(

                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EditarInstituicaoPage(institutionId: inst["id_institution"]),
                    ),
                  );


                },
              ),
            ),

          FloatingActionButton(
            backgroundColor: Colors.red,
            heroTag: "excluirInst",
            child: Icon(Icons.delete),
              onPressed: () async {
                final selecionadas = instituicoes.where((i) => i["selected"]).toList();

                final confirmar = await mostrarConfirmacaoExclusao(context, selecionadas);

                if (confirmar) {
                  excluirInstituicoesSelecionadas(selecionadas);
                }
              },
          ),
        ],
      )
          : null,
    );
  }
}