import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'user_service.dart';
import 'package:intl/intl.dart';
import 'troca_senha.dart';

class MeineUserPage extends StatefulWidget {
  @override
  State<MeineUserPage> createState() => _MeineUserPageState();
}

class _MeineUserPageState extends State<MeineUserPage> {
  Map<String, dynamic>? usuario;
  bool carregando = true;
  String? _avatarPath;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    carregarUsuarioLogado();
  }

  String traduzirTipo(String codigo) {
    final mapa = {
      "mng0": "Manager",
      "alun": "Aluno",
      "prof": "Professor",
    };

    return mapa[codigo] ?? codigo;
  }

  Future<void> carregarUsuarioLogado() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? userId = prefs.getInt("userId");

      if (userId == null) {
        print("Nenhum usuário logado encontrado");
        setState(() => carregando = false);
        return;
      }

      final data = await UserService.getUserById(userId);
      print("RESPOSTA API: $data");

      setState(() {
        usuario = {
          "id": data["id_users"],
          "nome": data["user_name"],
          "email": data["email"],
          "inst": data["institution"],
          "tipo": data["user_type"],
          "criadoem": data["created_at"],
        };
        carregando = false;
      });
    } catch (e) {
      print("Erro ao carregar usuário logado: $e");
      setState(() => carregando = false);
    }
  }

  Future<void> _escolherImagem(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return; // usuário cancelou

      // Salva o caminho no SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      int userId = prefs.getInt("userId")!;
      await prefs.setString('userAvatarPath_$userId', pickedFile.path);

      setState(() {
        _avatarPath = pickedFile.path;
      });
    } catch (e) {
      print("Erro ao escolher imagem: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao escolher imagem')),
      );
    }
  }

  void _mostrarEscolhaImagem() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Escolher da galeria'),
                onTap: () {
                  Navigator.of(context).pop();
                  _escolherImagem(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Tirar foto'),
                onTap: () {
                  Navigator.of(context).pop();
                  _escolherImagem(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.close),
                title: const Text('Cancelar'),
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatar() {
    final double size = 110;
    if (_avatarPath != null && _avatarPath!.isNotEmpty) {
      final File file = File(_avatarPath!);
      if (file.existsSync()) {
        return GestureDetector(
          onTap: _mostrarEscolhaImagem,
          child: CircleAvatar(
            radius: size / 2,
            backgroundImage: FileImage(file),
            backgroundColor: Colors.grey[200],
            child: Align(
              alignment: Alignment.bottomRight,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.orange,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                padding: const EdgeInsets.all(6),
                child: const Icon(Icons.edit, size: 18, color: Colors.white),
              ),
            ),
          ),
        );
      }
    }

    return GestureDetector(
      onTap: _mostrarEscolhaImagem,
      child: CircleAvatar(
        radius: size / 2,
        backgroundColor: Colors.grey[200],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.person, size: 42, color: Colors.grey),
            SizedBox(height: 6),
            Text("Adicionar foto",
                style: TextStyle(fontSize: 12, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  String formatarData(String iso) {
    final date = DateTime.parse(iso).toLocal();
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.orange,
        title: Text(
          usuario != null ? "Seus dados, ${usuario!["nome"]}" : "Carregando...",
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : usuario == null
          ? const Center(child: Text("Nenhum usuário logado encontrado."))
          : SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _buildAvatar()),
              const SizedBox(height: 50),

              // Dados do usuário
              _campo("Nome", usuario!["nome"]),
              _campo("Email", usuario!["email"]),
              _campo("Instituição", usuario!["inst"]),
              _campo("Tipo de usuário", traduzirTipo(usuario!["tipo"])),
              _campo("Criado em", formatarData(usuario!["criadoem"])),

              const SizedBox(height: 30),

              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => TrocarSenhaPage(userId: usuario!["id"],)),
                    );
                  },
                  icon: const Icon(Icons.lock_reset, color: Colors.white),
                  label: const Text(
                    "Alterar senha",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _campo(String titulo, dynamic valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            valor?.toString() ?? "-",
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
        ],
      ),
    );
  }
}