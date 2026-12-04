import 'package:flutter/material.dart';
import '../models/cloth.dart';

class ClothCard extends StatelessWidget {
  final Cloth cloth;
  final VoidCallback onTap;

  const ClothCard({super.key, required this.cloth, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: SizedBox(
          width: 60,
          height: 60,
          child: Image.network(
            cloth.imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
          ),
        ),
        title: Text(cloth.title),
        subtitle: Text('Taille : ${cloth.size}'),
        trailing: Text(
          '${cloth.price.toStringAsFixed(2)} €',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}