import 'package:flutter/material.dart';
import 'troca_senha.dart';
import 'home_insti.dart';
import 'home_user.dart';
import'meine_user.dart';
import 'main.dart';

class HomePage extends StatefulWidget {
  final int userId;
  final String userName;
  final bool firstLogin;

  const HomePage({
    super.key,
    required this.userId,
    required this.userName,
    this.firstLogin = false,
  });

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _popupMostrado = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.firstLogin && !_popupMostrado) {
        _popupMostrado = true;
        _mostrarPopupTrocaSenha();
      }
    });
  }

  void _mostrarPopupTrocaSenha() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Primeiro acesso"),
        content: const Text("Por favor, altere sua senha para continuar."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TrocarSenhaPage(
                    userId: widget.userId,
                  ),
                ),
              );
            },
            child: const Text("Ok"),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, IconData icon, VoidCallback onPressed) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: Icon(icon, size: 28),
      label: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Bem-vindo, ${widget.userName}'),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),

      // Menu lateral
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.deepOrange),
              child: Text(
                'Menu',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            // -----
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Meu usuário'),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => MeineUserPage(),
                ),
                );
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.group),
              title: const Text('Gerenciar Usuários'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => GerenciarUsuariosPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.apartment),
              title: const Text('Gerenciar Instituições'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ConfigurarInstituicoesPage(),
                  ),
                );
              },
            ),

            const Divider(),

            // -----
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () {
                Navigator.pop(context);

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                      (route) => false,
                );
              },
            ),
          ],
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
          Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: AssetImage("assets/HomeBanner.png"),
              fit: BoxFit.cover,
            ),
          ),
        ),
            const SizedBox(height: 40),
            _buildButton(
                "Configurar Instituições",
                Icons.school,
                  () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ConfigurarInstituicoesPage(),
                        ),
                    );
                    },
            ),
            const SizedBox(height: 16),
            _buildButton(
                "Gerenciar Usuários",
                Icons.group,
                    () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder:  (_) => GerenciarUsuariosPage(),
                          ),
                      );
                    }),
            //const SizedBox(height: 16),
           // _buildButton("Ver Meu Intercâmbio", Icons.airplane_ticket, () {}),
          ],
        ),
      ),
    );
  }
}