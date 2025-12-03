import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'home_insti.dart';
import 'inst_service.dart';

class CriarInstituicaoPage extends StatefulWidget {
  const CriarInstituicaoPage({super.key});

  @override
  State<CriarInstituicaoPage> createState() => _CriarInstituicaoPageState();
}

class _CriarInstituicaoPageState extends State<CriarInstituicaoPage> {
  bool loading = false;

  TextEditingController nameCtrl = TextEditingController();
  TextEditingController stateCtrl = TextEditingController();
  TextEditingController cityCtrl = TextEditingController();
  TextEditingController postalCtrl = TextEditingController();
  TextEditingController latCtrl = TextEditingController();
  TextEditingController lngCtrl = TextEditingController();
  TextEditingController phoneCtrl = TextEditingController();
  TextEditingController emailCtrl = TextEditingController();
  TextEditingController websiteCtrl = TextEditingController();
  TextEditingController descriptionCtrl = TextEditingController();

  List<dynamic> countries = [];
  dynamic selectedCountryCode;

  @override
  void initState() {
    super.initState();
    carregarCountries();
  }

  void carregarCountries() async {
    final url = Uri.parse("http://localhost:3000/countries");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      setState(() {
        countries = jsonDecode(response.body);
      });
    } else {
      print(" Erro ao carregar países");
    }
  }

  void criarInstituicao() async {
    if (nameCtrl.text.isEmpty || cityCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Preencha os campos obrigatórios!")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final body = {
        "institution_name": nameCtrl.text,
        "institution_country_code": selectedCountryCode,
        "institution_state": stateCtrl.text,
        "institution_city": cityCtrl.text,
        "postal_code": postalCtrl.text,
        "latitude": double.tryParse(latCtrl.text),
        "longitude": double.tryParse(lngCtrl.text),
        "phone": phoneCtrl.text,
        "email": emailCtrl.text,
        "website": websiteCtrl.text,
        "description": descriptionCtrl.text,
      };

      await InstitutionService.createInstitution(body);

      Navigator.pop(context, true);

    } catch (e) {
      print("Erro ao criar instituição: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao criar instituição.")),
      );
    } finally {
      setState(() => loading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Criar Instituição"),
        backgroundColor: Colors.orange,
      ),
      body: loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: "Nome da Instituição (obrigatório)",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: selectedCountryCode,
              decoration: const InputDecoration(labelText: "Country (obrigatório)"),
              items: countries.map<DropdownMenuItem<String>>((c) {
                return DropdownMenuItem<String>(
                  value: c["code"],
                  child: Text("${c["name"]} (${c["code"]})"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCountryCode = value;
                });
              },
            ),
            const SizedBox(height: 16),

            TextField(
              controller: stateCtrl,
              decoration: InputDecoration(
                labelText: "Estado (obrigatório)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: cityCtrl,
              decoration: InputDecoration(
                labelText: "Cidade (obrigatório)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(
                  labelText: "Email (obrigatório)",
                  border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(
                  labelText: "Telefone (obrigatório)",
                  border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: postalCtrl,
              decoration: const InputDecoration(
                  labelText: "CEP (obrigatório)",
                  border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: websiteCtrl,
              decoration: const InputDecoration(
                  labelText: "Website",
                  border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: descriptionCtrl,
              decoration: const InputDecoration(
                  labelText: "Descrição",
                  border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 30),

            TextField(
              controller: latCtrl,
              decoration: const InputDecoration(
                  labelText: "Latitude",
                  border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            TextField(
              controller: lngCtrl,
              decoration: const InputDecoration(
                  labelText: "Longitude",
                  border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: criarInstituicao,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  "Criar Instituição",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}