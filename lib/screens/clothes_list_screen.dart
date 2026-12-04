import 'package:flutter/material.dart';
import '../models/cloth.dart';
import '../services/firestore_service.dart';
import '../widgets/cloth_card.dart';
import 'cloth_detail_screen.dart';

class ClothesListScreen extends StatelessWidget {
  final String login;
  ClothesListScreen({super.key, required this.login});

  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Cloth>>(
      stream: _service.getClothes(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final clothes = snapshot.data!;
        if (clothes.isEmpty) {
          return const Center(child: Text('Aucun vêtement'));
        }
        return ListView.builder(
          itemCount: clothes.length,
          itemBuilder: (context, index) {
            final cloth = clothes[index];
            return ClothCard(
              cloth: cloth,
              onTap: () {
                // US#3 : on branchera le détail ici
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ClothDetailScreen(cloth: cloth, login: login),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}