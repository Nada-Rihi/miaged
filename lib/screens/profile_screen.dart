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
  final _service = FirestoreService();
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
    _passwordController.dispose();
    _birthdayController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await _service.getUser(widget.login);
    if (user != null) {
      _passwordController.text = user.password;
      _birthdayController.text = user.birthday;
      _addressController.text = user.address;
      _postalCodeController.text = user.postalCode;
      _cityController.text = user.city;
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
    await _service.updateUser(user);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil enregistré')),
    );
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: TextEditingController(text: widget.login),
            readOnly: true, // login non modifiable
            decoration: const InputDecoration(labelText: 'Login'),
          ),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          TextField(
            controller: _birthdayController,
            decoration: const InputDecoration(labelText: 'Anniversaire'),
          ),
          TextField(
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Adresse'),
          ),
          TextField(
            controller: _postalCodeController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Code Postal'),
          ),
          TextField(
            controller: _cityController,
            decoration: const InputDecoration(labelText: 'Ville'),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _save,
            child: const Text('Valider'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddClothScreen()),
            ),
            child: const Text('Ajouter un vêtement'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: _logout,
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}