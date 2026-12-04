import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  const CartItem({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.size,
    required this.title,
    required this.imageUrl,
    required this.pricePaise,
    required this.stock,
  });

  final String id;
  final String productId;
  final int quantity;
  final String size;
  final String title;
  final String imageUrl;
  final int pricePaise;
  final int stock;

  int get lineTotalPaise => pricePaise * quantity;

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final prod = (json['products'] as Map<String, dynamic>?) ?? {};
    return CartItem(
      id: (json['id'] ?? '').toString(),
      productId: (json['product_id'] ?? prod['id'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      size: (json['size'] ?? 'Standard').toString(),
      title: (prod['title'] ?? '').toString(),
      imageUrl: (prod['image_url'] ?? '').toString(),
      pricePaise: (prod['price_paise'] as num?)?.toInt() ?? 0,
      stock: (prod['stock'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, productId, quantity, size, pricePaise];
}
