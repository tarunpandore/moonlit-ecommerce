import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/product.dart';

class FavoritesRepository {
  FavoritesRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<Product>> fetchFavorites() async {
    final res = await _dio.get('/api/v1/favorites');
    final list = res.data['favorites'] as List<dynamic>? ?? [];
    return list
        .where((e) => e['products'] != null)
        .map((e) => Product.fromJson(e['products'] as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFavorite(String productId) async {
    await _dio.post('/api/v1/favorites/$productId');
  }

  Future<void> removeFavorite(String productId) async {
    await _dio.delete('/api/v1/favorites/$productId');
  }
}
