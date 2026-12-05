import 'package:flutter/material.dart';
import '../widgets/side_menu.dart';
import 'clothes_list_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final String login;
  const HomeScreen({super.key, required this.login});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _filter = 'Tout';

  void _openMenu() {
    showSideMenu(
      context,
      currentFilter: _filter,
      onFilter: (value) => setState(() {
        _filter = value;
        _currentIndex = 0; // retour sur la page Acheter
      }),
      onTab: (i) => setState(() => _currentIndex = i),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ClothesListScreen(login: widget.login, filter: _filter),
      CartScreen(login: widget.login),
      ProfileScreen(login: widget.login),
    ];
    const titles = ['Acheter', 'Panier', 'Mon profil'];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex].toUpperCase()),
        centerTitle: true,
        actions: [
          TextButton.icon(
            onPressed: _openMenu,
            icon: const Icon(Icons.menu, color: Colors.white, size: 20),
            label: const Text(
              'MENU',
              style: TextStyle(color: Colors.white, letterSpacing: 2),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFFB8975A), // or : onglet actif
        unselectedItemColor: Colors.black45,
        type: BottomNavigationBarType.fixed,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.attach_money), label: 'Acheter'),
          BottomNavigationBarItem(
              icon: Icon(Icons.shopping_basket), label: 'Panier'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}