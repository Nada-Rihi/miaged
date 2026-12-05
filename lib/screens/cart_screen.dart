import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/cloth_image.dart';

class CartScreen extends StatelessWidget {
  static const gold = Color(0xFFB8975A);
  final String login;
  CartScreen({super.key, required this.login});

  final _service = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _service.getCart(login),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 64, color: gold),
                SizedBox(height: 16),
                Text(
                  'Votre panier est vide',
                  style: TextStyle(letterSpacing: 2, fontSize: 14),
                ),
              ],
            ),
          );
        }

        final total = items.fold<double>(
          0,
          (sum, item) => sum + (item['price'] ?? 0).toDouble(),
        );

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
              child: Row(
                children: [
                  const Text(
                    'MA SÉLECTION',
                    style: TextStyle(letterSpacing: 5, fontSize: 12),
                  ),
                  const Spacer(),
                  Text(
                    '${items.length} pièce${items.length > 1 ? 's' : ''}',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Dismissible(
                    key: ValueKey(item['id']),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _service.removeFromCart(item['id']),
                    background: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      color: Colors.red.shade700,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      child: const Icon(Icons.delete_outline,
                          color: Colors.white),
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 90,
                            height: 110,
                            child: ClothImage(
                              source: (item['imageUrl'] ?? '').toString(),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (item['title'] ?? '').toString(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: gold),
                                    ),
                                    child: Text(
                                      'Taille : ${item['size'] ?? ''}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    '${(item['price'] ?? 0).toDouble().toStringAsFixed(2)} €',
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () =>
                                _service.removeFromCart(item['id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              width: double.infinity,
              color: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'TOTAL',
                    style: TextStyle(
                      color: gold,
                      letterSpacing: 6,
                      fontSize: 13,
                    ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: total),
                    duration: const Duration(milliseconds: 500),
                    builder: (context, value, _) => Text(
                      '${value.toStringAsFixed(2)} €',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}