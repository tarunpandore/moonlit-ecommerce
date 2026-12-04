import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/cart_item.dart';

class CartRepository {
  CartRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<({List<CartItem> items, int subtotalPaise})> fetchCart() async {
    final res = await _dio.get('/api/v1/cart');
    final list = res.data['items'] as List<dynamic>? ?? [];
    return (
      items: list.map((e) => CartItem.fromJson(e as Map<String, dynamic>)).toList(),
      subtotalPaise: (res.data['subtotalPaise'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> addItem({
    required String productId,
    int quantity = 1,
    String size = 'Standard',
  }) async {
    await _dio.post(
      '/api/v1/cart/items',
      data: {'productId': productId, 'quantity': quantity, 'size': size},
    );
  }

  Future<void> updateQuantity({
    required String productId,
    required int quantity,
    String size = 'Standard',
  }) async {
    await _dio.patch(
      '/api/v1/cart/items/$productId',
      data: {'quantity': quantity, 'size': size},
    );
  }

  Future<void> removeItem({required String productId, String? size}) async {
    await _dio.delete(
      '/api/v1/cart/items/$productId',
      queryParameters: size != null ? {'size': size} : null,
    );
  }
}
