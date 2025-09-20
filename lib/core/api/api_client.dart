// lib/core/api/api_client.dart
import 'package:alanaya/core/config/app_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:developer' as developer;

class ApiClient {
  final Dio _dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  ApiClient()
      : _dio = Dio(BaseOptions(
          baseUrl: AppConfig.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        )) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: 'jwt_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          developer.log('--> ${options.method.toUpperCase()} ${options.path}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          developer.log(
              '<-- ${response.statusCode} ${response.requestOptions.path}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          developer.log(
              'xxx ${e.response?.statusCode} ${e.requestOptions.path}: ${e.message}');
          // Gestion centralisée des erreurs (ex: déconnexion si 401 Unauthorized)
          if (e.response?.statusCode == 401) {
            // Ici, on pourrait déclencher un événement de déconnexion global.
          }
          return handler.next(e);
        },
      ),
    );
  }

  Dio get dio => _dio;
}
