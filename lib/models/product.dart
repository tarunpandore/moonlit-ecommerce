import 'package:equatable/equatable.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.images,
    required this.varieties,
    required this.sizes,
    required this.seller,
    required this.categorySlug,
    required this.roomType,
    required this.wattage,
    required this.colorTemp,
    required this.material,
    required this.dimensions,
    required this.pricePaise,
    required this.stock,
    required this.rating,
    required this.reviewCount,
  });

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> images;
  final List<String> varieties;
  final List<String> sizes;
  final String seller;
  final String categorySlug;
  final String roomType;
  final String wattage;
  final String colorTemp;
  final String material;
  final String dimensions;
  final int pricePaise;
  final int stock;
  final double rating;
  final int reviewCount;

  double get priceRupees => pricePaise / 100.0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawImages = (json['images'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final primary = (json['image_url'] ?? '').toString();
    return Product(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      imageUrl: primary.isNotEmpty ? primary : (rawImages.isNotEmpty ? rawImages.first : ''),
      images: rawImages.isNotEmpty ? rawImages : (primary.isNotEmpty ? [primary] : []),
      varieties: (json['varieties'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      sizes: (json['sizes'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      seller: (json['seller'] ?? 'MoonLit Studio').toString(),
      categorySlug: (json['category_slug'] ?? '').toString(),
      roomType: (json['room_type'] ?? json['audience'] ?? 'desk').toString(),
      wattage: (json['wattage'] ?? '12W').toString(),
      colorTemp: (json['color_temp'] ?? '2700K Warm').toString(),
      material: (json['material'] ?? 'Anodized Aluminum & Opal Glass').toString(),
      dimensions: (json['dimensions'] ?? '').toString(),
      pricePaise: (json['price_paise'] as num?)?.toInt() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, title, pricePaise, stock, roomType, categorySlug];
}
