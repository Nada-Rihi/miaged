import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _service = FirestoreService();
  bool _loading = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    final login = _loginController.text.trim();
    final password = _passwordController.text;

    // Critère #6 : champs vides -> l'app reste fonctionnelle
    if (login.isEmpty || password.isEmpty) {
      debugPrint('Login ou password vide');
      _showMessage('Veuillez remplir les deux champs');
      return;
    }

    setState(() => _loading = true);
    try {
      final user = await _service.login(login, password);
      if (!mounted) return;

      if (user == null) {
        // Critère #5 : utilisateur inconnu -> log console
        debugPrint('Connexion refusée pour "$login"');
        _showMessage('Login ou mot de passe incorrect');
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(login: user.login)),
        );
      }
    } catch (e) {
      debugPrint('Erreur de connexion : $e');
      if (mounted) _showMessage('Erreur de connexion');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MIAGED'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _loginController,
              decoration: const InputDecoration(labelText: 'Login'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true, // Critère #3
              decoration: const InputDecoration(labelText: 'Password'),
              onSubmitted: (_) => _onLoginPressed(),
            ),
            const SizedBox(height: 24),
            _loading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _onLoginPressed,
                    child: const Text('Se connecter'), // Critère #4
                  ),
          ],
        ),
      ),
    );
  }
}