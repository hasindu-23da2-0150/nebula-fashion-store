class ColorVariant {
  final String name;
  final String hex;
  final List<String> imageUrls;

  ColorVariant({
    required this.name,
    required this.hex,
    required this.imageUrls,
  });

  Map<String, dynamic> toMap() {
    return {'name': name, 'hex': hex, 'imageUrls': imageUrls};
  }

  factory ColorVariant.fromMap(Map<String, dynamic> map) {
    return ColorVariant(
      name: map['name'] ?? '',
      hex: map['hex'] ?? '#000000',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final bool featured;
  final List<String> sizes;
  final List<ColorVariant> colors;
  final double rating;
  final int reviews;
  final bool inStock;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.featured,
    required this.sizes,
    required this.colors,
    required this.rating,
    required this.reviews,
    required this.inStock,
  });

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    return Product(
      id: id,
      name: map['name'] ?? 'Unnamed Product',
      description: map['description'] ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      category: map['category'] ?? '',
      featured: map['featured'] ?? false,
      sizes: List<String>.from(map['sizes'] ?? []),
      colors:
          (map['colors'] as List?)
              ?.map((c) => ColorVariant.fromMap(c))
              .toList() ??
          [],
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      reviews: map['reviews'] ?? 0,
      inStock: map['inStock'] ?? true, // default to true if not present
    );
  }
}
