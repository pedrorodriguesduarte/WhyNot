import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:why_not/core/constants/api_constants.dart';
import 'package:why_not/core/l10n/device_locale.dart';
import 'package:why_not/core/network/api_exception.dart';
import 'package:why_not/core/storage/token_storage.dart';
import 'package:why_not/core/utils/labels.dart';

class ApiClient {
  ApiClient(this._storage, this.authEvents) {
    raw = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept-Language': deviceAcceptLanguage()},
    ));
    dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 20),
      headers: {'Accept-Language': deviceAcceptLanguage()},
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.readAccess();
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        options.headers['Accept-Language'] = deviceAcceptLanguage();
        handler.next(options);
      },
      onError: (error, handler) async {
        final status = error.response?.statusCode;
        final alreadyRetried = error.requestOptions.extra['retried'] == true;
        if (status == 401 && !alreadyRetried && error.requestOptions.path != '/auth/refresh') {
          final refreshed = await _refresh();
          if (refreshed) {
            final request = error.requestOptions;
            request.extra['retried'] = true;
            request.headers['Authorization'] = 'Bearer ${await _storage.readAccess()}';
            try {
              final response = await dio.fetch(request);
              return handler.resolve(response);
            } catch (retryError) {
              if (retryError is DioException) return handler.next(retryError);
            }
          }
        }
        handler.next(error);
      },
    ));
  }

  final TokenStorage _storage;
  final ValueNotifier<int> authEvents;
  late final Dio dio;
  late final Dio raw;
  Future<bool>? _refreshing;

  Future<bool> _refresh() {
    return _refreshing ??= _refreshOnce().whenComplete(() => _refreshing = null);
  }

  Future<bool> _refreshOnce() async {
    final refresh = await _storage.readRefresh();
    if (refresh == null) {
      authEvents.value++;
      return false;
    }
    try {
      final response = await raw.post('/auth/refresh', data: {'refreshToken': refresh});
      final tokens = response.data['tokens'] as Map<String, dynamic>;
      await _storage.save(tokens['accessToken'] as String, tokens['refreshToken'] as String);
      return true;
    } catch (_) {
      await _storage.clear();
      authEvents.value++;
      return false;
    }
  }

  ApiException asException(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
        return ApiException(message: networkMessage('NETWORK'), code: 'NETWORK');
      }
      final data = error.response?.data;
      if (data is Map && data['error'] is Map) {
        final body = data['error'] as Map;
        return ApiException(
          message: body['message'] as String? ?? networkMessage('UNKNOWN'),
          code: body['code'] as String? ?? 'UNKNOWN',
          status: error.response?.statusCode,
        );
      }
      if (error.type == DioExceptionType.receiveTimeout) {
        return ApiException(message: networkMessage('TIMEOUT'), code: 'TIMEOUT');
      }
      return ApiException(message: networkMessage('API_UNAVAILABLE'), code: 'API_UNAVAILABLE', status: error.response?.statusCode);
    }
    return ApiException(message: networkMessage('UNKNOWN'), code: 'UNKNOWN');
  }
}
