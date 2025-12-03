import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'inst_service.dart';
import 'dart:convert';

class EditarInstituicaoPage extends StatefulWidget {
  final int institutionId;

  const EditarInstituicaoPage({super.key, required this.institutionId});

  @override
  State<EditarInstituicaoPage> createState() => _EditarInstituicaoPageState();
}

class _EditarInstituicaoPageState extends State<EditarInstituicaoPage> {
  bool loading = true;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController stateCtrl = TextEditingController();
  final TextEditingController cityCtrl = TextEditingController();
  final TextEditingController postalCtrl = TextEditingController();
  final TextEditingController latCtrl = TextEditingController();
  final TextEditingController lngCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController websiteCtrl = TextEditingController();
  final TextEditingController descriptionCtrl = TextEditingController();

  List<dynamic> countries = [];
  dynamic selectedCountryCode;

  @override
  void initState() {
    super.initState();
    carregarCountries();
    carregarDados();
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

  void carregarDados() async {
    try {
      final data = await InstitutionService.getInstitutionById(widget.institutionId);

      setState(() {
        nameCtrl.text = data["institution_name"] ?? "";
        stateCtrl.text = data["institution_state"] ?? "";
        cityCtrl.text = data["institution_city"] ?? "";
        postalCtrl.text = data["postal_code"] ?? "";
        latCtrl.text = data["latitude"]?.toString() ?? "";
        lngCtrl.text = data["longitude"]?.toString() ?? "";
        phoneCtrl.text = data["phone"] ?? "";
        emailCtrl.text = data["email"] ?? "";
        websiteCtrl.text = data["website"] ?? "";
        descriptionCtrl.text = data["description"] ?? "";

        selectedCountryCode = data["institution_country_code"];

        loading = false;
      });
    } catch (e) {
      print(" Erro ao carregar instituição: $e");
      setState(() => loading = false);
    }
  }

  void salvar() async {
    try {
      await InstitutionService.updateInstitution(
        widget.institutionId,
        {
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
        },
      );

      Navigator.pop(context, true);
    } catch (e) {
      print(" Erro ao salvar: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: Text("Editar Instituição")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text("Editar Instituição")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Nome da Instituição (obrigatório)"),
            ),
            const SizedBox(height: 16),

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
              decoration: const InputDecoration(labelText: "Estado (obrigatório)"),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: cityCtrl,
              decoration: const InputDecoration(labelText: "Cidade (obrigatório)"),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: postalCtrl,
              decoration: const InputDecoration(labelText: "CEP (obrigatório)"),
            ),
            const SizedBox(height: 16),


            TextField(
              controller: phoneCtrl,
              decoration: const InputDecoration(labelText: "Telefone (obrigatório)"),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email (obrigatório)"),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: websiteCtrl,
              decoration: const InputDecoration(labelText: "Website"),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: descriptionCtrl,
              decoration: const InputDecoration(labelText: "Descrição"),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            TextField(
              controller: latCtrl,
              decoration: const InputDecoration(labelText: "Latitude"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),

            TextField(
              controller: lngCtrl,
              decoration: const InputDecoration(labelText: "Longitude"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: salvar,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("Salvar Alterações"),
            ),
          ],
        ),
      ),
    );
  }
}