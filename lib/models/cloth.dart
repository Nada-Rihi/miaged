class Cloth {
  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;

  Cloth({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
  });

  factory Cloth.fromMap(String id, Map<String, dynamic> data) {
    return Cloth(
      id: id,
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      size: data['size'] ?? '',
      brand: data['brand'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
      'imageUrl': imageUrl,
    };
  }
}