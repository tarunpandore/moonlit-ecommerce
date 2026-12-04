import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'config.dart';

class ApiClient {
  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 20),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final path = options.path;
          final isPublicAuth = path.endsWith('/auth/login') ||
              path.endsWith('/auth/register') ||
              path.endsWith('/auth/refresh') ||
              path.endsWith('/auth/forgot-password');

          if (!isPublicAuth) {
            final token = await getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final status = error.response?.statusCode;
          final req = error.requestOptions;
          final alreadyRetried = req.extra['retried'] == true;
          final isRefreshCall = req.path.endsWith('/auth/refresh');

          if (status == 401 && !alreadyRetried && !isRefreshCall) {
            final refreshed = await _tryRefreshToken();
            if (refreshed != null) {
              req.extra['retried'] = true;
              req.headers['Authorization'] = 'Bearer $refreshed';
              try {
                final cloned = await dio.fetch(req);
                return handler.resolve(cloned);
              } catch (retryErr) {
                return handler.next(
                  retryErr is DioException ? retryErr : error,
                );
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const _kAccessKey = 'moonlit_access_token';
  static const _kRefreshKey = 'moonlit_refresh_token';

  late final Dio dio;
  Future<String?>? _refreshInFlight;

  Future<String?> getAccessToken() => _storage.read(key: _kAccessKey);
  Future<String?> getRefreshToken() => _storage.read(key: _kRefreshKey);

  Future<void> saveSessionTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _storage.write(key: _kAccessKey, value: accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await _storage.write(key: _kRefreshKey, value: refreshToken);
    }
  }

  Future<void> clearTokens() async {
    await _storage.delete(key: _kAccessKey);
    await _storage.delete(key: _kRefreshKey);
  }

  Future<String?> _tryRefreshToken() {
    if (_refreshInFlight != null) return _refreshInFlight!;
    _refreshInFlight = () async {
      try {
        final refreshToken = await getRefreshToken();
        if (refreshToken == null || refreshToken.isEmpty) return null;

        final refreshDio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
        final res = await refreshDio.post(
          '/api/v1/auth/refresh',
          data: {'refreshToken': refreshToken},
        );
        final session = res.data['session'] as Map<String, dynamic>?;
        final newAccess = session?['access_token']?.toString();
        final newRefresh = session?['refresh_token']?.toString();
        if (newAccess == null || newAccess.isEmpty) {
          await clearTokens();
          return null;
        }
        await saveSessionTokens(accessToken: newAccess, refreshToken: newRefresh);
        return newAccess;
      } catch (_) {
        await clearTokens();
        return null;
      } finally {
        _refreshInFlight = null;
      }
    }();
    return _refreshInFlight!;
  }
}
