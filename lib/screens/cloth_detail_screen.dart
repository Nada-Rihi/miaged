import 'package:flutter/material.dart';
import '../models/cloth.dart';
import '../services/firestore_service.dart';

class ClothDetailScreen extends StatelessWidget {
  final Cloth cloth;
  final String login;
  ClothDetailScreen({super.key, required this.cloth, required this.login});

  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détail'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: SizedBox(
                height: 250,
                child: Image.network(
                  cloth.imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.image_not_supported, size: 80),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(cloth.title,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Catégorie : ${cloth.category}'),
            Text('Taille : ${cloth.size}'),
            Text('Marque : ${cloth.brand}'),
            const SizedBox(height: 8),
            Text('${cloth.price.toStringAsFixed(2)} €',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Retour'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await _service.addToCart(login, cloth);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ajouté au panier')),
                    );
                  },
                  child: const Text('Ajouter au panier'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}