import 'package:flutter/material.dart';
import '../models/cloth.dart';
import 'cloth_image.dart';

class ClothCard extends StatelessWidget {
  final Cloth cloth;
  final VoidCallback onTap;

  const ClothCard({super.key, required this.cloth, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: ClipRect(
                child: Hero(
                  tag: 'cloth-${cloth.id}',
                  child: ClothImage(
                    source: cloth.imageUrl,
                    fit: BoxFit.cover, // l'image remplit tout le cadre
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            cloth.brand.toUpperCase(),
            style: const TextStyle(
              fontSize: 10,
              letterSpacing: 2,
              color: Color(0xFFB8975A),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            cloth.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 2),
          Text(
            'Taille ${cloth.size}  ·  ${cloth.price.toStringAsFixed(2)} €',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}