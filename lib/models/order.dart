import 'package:equatable/equatable.dart';

class OrderLineItem extends Equatable {
  const OrderLineItem({
    required this.id,
    required this.productTitle,
    required this.productImage,
    required this.size,
    required this.quantity,
    required this.unitPricePaise,
  });

  final String id;
  final String productTitle;
  final String productImage;
  final String size;
  final int quantity;
  final int unitPricePaise;

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    return OrderLineItem(
      id: (json['id'] ?? '').toString(),
      productTitle: (json['product_title'] ?? '').toString(),
      productImage: (json['product_image'] ?? '').toString(),
      size: (json['size'] ?? 'Standard').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPricePaise: (json['unit_price_paise'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, productTitle, size, quantity, unitPricePaise];
}

class OrderModel extends Equatable {
  const OrderModel({
    required this.id,
    required this.status,
    required this.totalPaise,
    required this.createdAt,
    required this.items,
  });

  final String id;
  final String status;
  final int totalPaise;
  final String createdAt;
  final List<OrderLineItem> items;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['order_items'] as List<dynamic>? ?? [])
        .map((e) => OrderLineItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return OrderModel(
      id: (json['id'] ?? '').toString(),
      status: (json['status'] ?? 'PENDING').toString(),
      totalPaise: (json['total_paise'] as num?)?.toInt() ?? 0,
      createdAt: (json['created_at'] ?? '').toString(),
      items: rawItems,
    );
  }

  @override
  List<Object?> get props => [id, status, totalPaise, createdAt, items];
}
