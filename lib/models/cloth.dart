class ClothVariant {
  final String color;
  final String imageUrl;

  const ClothVariant({required this.color, required this.imageUrl});

  factory ClothVariant.fromMap(Map<String, dynamic> data) {
    return ClothVariant(
      color: data['color'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'color': color, 'imageUrl': imageUrl};
}

class Cloth {
  final String id;
  final String title;
  final String category;
  final String size; // texte affiché (ex. "XS – XL")
  final List<String> sizes; // tailles disponibles
  final String brand;
  final double price;
  final String imageUrl;
  final String color;
  final List<ClothVariant> variants;

  Cloth({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    this.sizes = const [],
    required this.brand,
    required this.price,
    required this.imageUrl,
    this.color = '',
    this.variants = const [],
  });

  /// Toutes les couleurs disponibles (principale en premier).
  List<ClothVariant> get allVariants {
    if (color.isEmpty && variants.isEmpty) return [];
    return [
      ClothVariant(color: color.isEmpty ? 'Standard' : color, imageUrl: imageUrl),
      ...variants,
    ];
  }

  factory Cloth.fromMap(String id, Map<String, dynamic> data) {
    final rawVariants = data['variants'];
    final rawSizes = data['sizes'];
    return Cloth(
      id: id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      size: data['size'] ?? '',
      sizes: rawSizes is List ? rawSizes.map((s) => s.toString()).toList() : [],
      brand: data['brand'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      color: data['color'] ?? '',
      variants: rawVariants is List
          ? rawVariants
              .map((v) => ClothVariant.fromMap(Map<String, dynamic>.from(v)))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'size': size,
      'sizes': sizes,
      'brand': brand,
      'price': price,
      'imageUrl': imageUrl,
      'color': color,
      'variants': variants.map((v) => v.toMap()).toList(),
    };
  }
}