import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/order.dart';

class OrdersRepository {
  OrdersRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<OrderModel> checkout({
    required Map<String, dynamic> shippingAddress,
    required String idempotencyKey,
  }) async {
    final res = await _dio.post(
      '/api/v1/orders/checkout',
      data: {
        'shippingAddress': shippingAddress,
        'idempotencyKey': idempotencyKey,
      },
    );
    return OrderModel.fromJson(res.data['order'] as Map<String, dynamic>);
  }

  Future<List<OrderModel>> fetchOrders() async {
    final res = await _dio.get('/api/v1/orders');
    final list = res.data['orders'] as List<dynamic>? ?? [];
    return list.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
