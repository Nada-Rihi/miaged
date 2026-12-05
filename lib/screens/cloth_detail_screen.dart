import 'package:flutter/material.dart';
import '../models/cloth.dart';
import '../models/cloth_colors.dart';
import '../services/firestore_service.dart';
import '../widgets/cloth_image.dart';

class ClothDetailScreen extends StatefulWidget {
  final Cloth cloth;
  final String login;
  const ClothDetailScreen({super.key, required this.cloth, required this.login});

  @override
  State<ClothDetailScreen> createState() => _ClothDetailScreenState();
}

class _ClothDetailScreenState extends State<ClothDetailScreen> {
  static const gold = Color(0xFFB8975A);
  final _service = FirestoreService();
  bool _added = false;
  int _selected = 0;
  String? _selectedSize;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addToCart() async {
    final cloth = widget.cloth;
    if (cloth.sizes.isNotEmpty && _selectedSize == null) {
      _showMessage('Choisissez une taille');
      return;
    }
    final variants = cloth.allVariants;
    final variant = variants.isEmpty ? null : variants[_selected];
    try {
      await _service.addToCart(
        widget.login,
        cloth,
        color: variant?.color,
        imageUrl: variant?.imageUrl,
        size: _selectedSize,
      );
      if (!mounted) return;
      setState(() => _added = true);
      _showMessage('Ajouté au panier');
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
      if (mounted) _showMessage('Erreur lors de l\'ajout');
    }
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _colorSwatches(List<ClothVariant> variants) {
    return Row(
      children: [
        for (var i = 0; i < variants.length; i++)
          GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: i == _selected ? gold : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colorFromName(variants[i].color),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black26),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _sizeSelector(List<String> sizes) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final s in sizes)
          GestureDetector(
            onTap: () => setState(() => _selectedSize = s),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              constraints: const BoxConstraints(minWidth: 48),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: s == _selectedSize ? Colors.black : Colors.white,
                border: Border.all(
                  color: s == _selectedSize ? Colors.black : Colors.black26,
                ),
              ),
              child: Text(
                s,
                style: TextStyle(
                  color: s == _selectedSize ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final cloth = widget.cloth;
    final variants = cloth.allVariants;
    final currentImage =
        variants.isEmpty ? cloth.imageUrl : variants[_selected].imageUrl;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          'DÉTAIL',
          style: TextStyle(color: Colors.black, letterSpacing: 4, fontSize: 16),
        ),
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: Colors.black,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          return Stack(
            children: [
              Positioned(
                top: kToolbarHeight + 16,
                left: 24,
                right: 24,
                height: h * 0.42 - kToolbarHeight - 16,
                child: Hero(
                  tag: 'cloth-${cloth.id}',
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 350),
                    child: SizedBox.expand(
                      key: ValueKey(_selected),
                      child: ClothImage(
                        source: currentImage,
                        fit: BoxFit.contain, // vêtement entier, non rogné
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: h * 0.42,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 12),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cloth.brand.toUpperCase(),
                          style: const TextStyle(
                            letterSpacing: 4,
                            color: gold,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                cloth.title,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            Text(
                              '${cloth.price.toStringAsFixed(2)} €',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (variants.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            'COULEUR : ${variants[_selected].color.toUpperCase()}',
                            style: const TextStyle(
                              letterSpacing: 3,
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _colorSwatches(variants),
                        ],
                        if (cloth.sizes.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          Text(
                            _selectedSize == null
                                ? 'TAILLE'
                                : 'TAILLE : $_selectedSize',
                            style: const TextStyle(
                              letterSpacing: 3,
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _sizeSelector(cloth.sizes),
                        ],
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _chip('Catégorie', cloth.category),
                            _chip('Taille', cloth.size),
                            _chip('Marque', cloth.brand),
                          ],
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Retour'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: gold,
                                  foregroundColor: Colors.black,
                                ),
                                onPressed: _addToCart,
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Icon(
                                    _added
                                        ? Icons.check
                                        : Icons.shopping_bag_outlined,
                                    key: ValueKey(_added),
                                    size: 20,
                                  ),
                                ),
                                label: const Text('Ajouter au panier'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}