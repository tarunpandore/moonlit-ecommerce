import 'package:dio/dio.dart';

enum ApiErrorKind {
  offline,
  timeout,
  unauthorized,
  notFound,
  conflict,
  rateLimited,
  server,
  unknown,
}

class AppError {
  const AppError({
    required this.kind,
    required this.title,
    required this.message,
    this.isRetryable = true,
  });

  final ApiErrorKind kind;
  final String title;
  final String message;
  final bool isRetryable;

  factory AppError.from(Object error) {
    if (error is AppError) return error;

    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError) {
        return const AppError(
          kind: ApiErrorKind.offline,
          title: 'You are offline',
          message: 'Check your Wi-Fi or mobile data and try again.',
        );
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout) {
        return const AppError(
          kind: ApiErrorKind.timeout,
          title: 'Taking too long',
          message: 'Our server is waking up. Give it a moment and retry.',
        );
      }

      final status = error.response?.statusCode ?? 0;
      final serverMsg = _extractServerMessage(error.response?.data);

      if (status == 401) {
        return const AppError(
          kind: ApiErrorKind.unauthorized,
          title: 'Session expired',
          message: 'Sign in again to continue.',
          isRetryable: false,
        );
      }
      if (status == 404) {
        return AppError(
          kind: ApiErrorKind.notFound,
          title: 'Not found',
          message: serverMsg ?? 'This item is no longer available.',
          isRetryable: false,
        );
      }
      if (status == 409) {
        return AppError(
          kind: ApiErrorKind.conflict,
          title: 'Low stock',
          message: serverMsg ?? 'Not enough units left in stock.',
          isRetryable: false,
        );
      }
      if (status == 429) {
        return const AppError(
          kind: ApiErrorKind.rateLimited,
          title: 'Too many requests',
          message: 'Wait a few seconds before trying again.',
        );
      }
      if (status >= 500) {
        return const AppError(
          kind: ApiErrorKind.server,
          title: 'Service unavailable',
          message: 'We hit a temporary snag on our end. Please try again.',
        );
      }
      if (serverMsg != null) {
        return AppError(
          kind: ApiErrorKind.unknown,
          title: 'Could not complete request',
          message: serverMsg,
        );
      }
    }

    return const AppError(
      kind: ApiErrorKind.unknown,
      title: 'Something went wrong',
      message: 'Please try again in a moment.',
    );
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map && data['error'] != null) {
      final raw = data['error'].toString().trim();
      if (raw.isNotEmpty && raw.length < 140) return raw;
    }
    return null;
  }
}
