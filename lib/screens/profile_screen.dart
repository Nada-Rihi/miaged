import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'login_screen.dart';
import 'add_cloth_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String login;
  const ProfileScreen({super.key, required this.login});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const gold = Color(0xFFB8975A);
  final _service = FirestoreService();
  late final _loginController = TextEditingController(text: widget.login);
  final _passwordController = TextEditingController();
  final _birthdayController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _birthdayController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    try {
      final user = await _service.getUser(widget.login);
      if (user != null) {
        _passwordController.text = user.password;
        _birthdayController.text = user.birthday;
        _addressController.text = user.address;
        _postalCodeController.text = user.postalCode;
        _cityController.text = user.city;
      }
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final user = UserModel(
      login: widget.login,
      password: _passwordController.text,
      birthday: _birthdayController.text,
      address: _addressController.text,
      postalCode: _postalCodeController.text,
      city: _cityController.text,
    );
    try {
      await _service.updateUser(user);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil enregistré')),
      );
    } catch (e) {
      debugPrint('Erreur enregistrement profil : $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l\'enregistrement')),
        );
      }
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => const LoginScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
      (route) => false,
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool obscure = false,
    bool readOnly = false,
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        readOnly: readOnly,
        keyboardType: numeric ? TextInputType.number : null,
        inputFormatters:
            numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
        style: TextStyle(color: readOnly ? Colors.black45 : Colors.black),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: gold),
          filled: true,
          fillColor: const Color(0xFFF5F3EF),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: gold, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    final initial =
        widget.login.isNotEmpty ? widget.login[0].toUpperCase() : '?';

    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: gold,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 38,
                      color: Colors.black,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.login.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    letterSpacing: 6,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'MEMBRE MIAGED',
                  style: TextStyle(color: gold, letterSpacing: 4, fontSize: 10),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _field('Login', _loginController, Icons.badge_outlined,
                    readOnly: true),
                _field('Password', _passwordController, Icons.lock_outline,
                    obscure: true),
                _field('Anniversaire', _birthdayController,
                    Icons.cake_outlined),
                _field('Adresse', _addressController, Icons.home_outlined),
                _field('Code Postal', _postalCodeController,
                    Icons.markunread_mailbox_outlined,
                    numeric: true),
                _field('Ville', _cityController,
                    Icons.location_city_outlined),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: _save,
                    child: const Text('Valider'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AddClothScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter un vêtement'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade700,
                    ),
                    onPressed: _logout,
                    child: const Text('Se déconnecter'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}