import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const gold = Color(0xFFB8975A);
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
        debugPrint('Connexion refusée pour "$login"');
        _showMessage('Login ou mot de passe incorrect');
      } else {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 700),
            pageBuilder: (_, _, _) => HomeScreen(login: user.login),
            transitionsBuilder: (_, animation, _, child) =>
                FadeTransition(opacity: animation, child: child),
          ),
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

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54, letterSpacing: 1),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.white24),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: gold, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('MIAGED')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOut,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - value)),
                  child: child,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'MIAGED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      letterSpacing: 14,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(width: 60, height: 1, color: gold),
                  const SizedBox(height: 12),
                  const Text(
                    'MAISON DE MODE',
                    style: TextStyle(
                      color: gold,
                      fontSize: 11,
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: 56),
                  TextField(
                    controller: _loginController,
                    style: const TextStyle(color: Colors.white),
                    cursorColor: gold,
                    decoration: _decoration('Login'),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    cursorColor: gold,
                    decoration: _decoration('Password'),
                    onSubmitted: (_) => _onLoginPressed(),
                  ),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: _loading
                        ? const Center(
                            child: CircularProgressIndicator(color: gold),
                          )
                        : ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: gold,
                              foregroundColor: Colors.black,
                            ),
                            onPressed: _onLoginPressed,
                            child: const Text('Se connecter'),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}