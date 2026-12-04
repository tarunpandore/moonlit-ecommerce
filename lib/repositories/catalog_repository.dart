import 'package:dio/dio.dart';

import '../core/api_client.dart';
import '../models/category.dart';
import '../models/product.dart';

class CatalogRepository {
  CatalogRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<List<Category>> fetchCategories() async {
    final res = await _dio.get('/api/v1/categories');
    final list = res.data['categories'] as List<dynamic>? ?? [];
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<Product>> fetchProducts({
    String? category,
    String? roomType,
    String? query,
    String sort = 'newest',
    int page = 1,
  }) async {
    final res = await _dio.get(
      '/api/v1/products',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        if (roomType != null && roomType.isNotEmpty) 'roomType': roomType,
        if (query != null && query.isNotEmpty) 'q': query,
        'sort': sort,
        'page': page,
      },
    );
    final list = res.data['products'] as List<dynamic>? ?? [];
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }
}
