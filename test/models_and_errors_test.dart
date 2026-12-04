import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moonlit/core/api_error.dart';
import 'package:moonlit/models/cart_item.dart';
import 'package:moonlit/models/product.dart';

void main() {
  test('Product.fromJson parses lighting specs and defaults', () {
    final p = Product.fromJson({
      'id': 'prod-1',
      'title': 'Halo Modular Desk Lamp',
      'description': 'Anodized halo desk lamp',
      'image_url': 'https://example.com/halo.jpg',
      'images': ['https://example.com/halo.jpg', 'https://example.com/halo-2.jpg'],
      'varieties': ['Matte Obsidian', 'Brushed Titanium'],
      'sizes': ['Compact', 'Standard'],
      'category_slug': 'desk-lamps',
      'room_type': 'desk',
      'wattage': '12W',
      'color_temp': '2700K–5000K Tunable',
      'material': 'Anodized Aluminum',
      'dimensions': '24 x 14 x 38 cm',
      'price_paise': 429900,
      'stock': 22,
    });

    expect(p.id, 'prod-1');
    expect(p.priceRupees, 4299.0);
    expect(p.images.length, 2);
    expect(p.varieties, ['Matte Obsidian', 'Brushed Titanium']);
    expect(p.roomType, 'desk');
    expect(p.wattage, '12W');
  });

  test('CartItem.fromJson computes lineTotalPaise accurately', () {
    final item = CartItem.fromJson({
      'id': 'c1',
      'product_id': 'p1',
      'quantity': 3,
      'size': 'Standard',
      'products': {
        'id': 'p1',
        'title': 'Arcus Orb',
        'image_url': 'https://example.com/orb.jpg',
        'price_paise': 349900,
        'stock': 10,
      },
    });

    expect(item.lineTotalPaise, 1049700);
    expect(item.size, 'Standard');
  });

  test('AppError.from maps network and HTTP status codes cleanly', () {
    final req = RequestOptions(path: '/api/v1/products');

    final offline = AppError.from(
      DioException(requestOptions: req, type: DioExceptionType.connectionError),
    );
    expect(offline.kind, ApiErrorKind.offline);

    final conflict = AppError.from(
      DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: req,
          statusCode: 409,
          data: {'error': 'Only 2 in stock'},
        ),
      ),
    );
    expect(conflict.kind, ApiErrorKind.conflict);
    expect(conflict.message, 'Only 2 in stock');

    final server = AppError.from(
      DioException(
        requestOptions: req,
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: req, statusCode: 503),
      ),
    );
    expect(server.kind, ApiErrorKind.server);
  });
}
