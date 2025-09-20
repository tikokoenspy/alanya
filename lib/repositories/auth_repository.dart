import 'dart:async';
import 'dart:io';
import 'package:alanaya/models/user.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
class AuthStatus {
  final User? user; final bool isNewUser;
  const AuthStatus({this.user, this.isNewUser = false});
}
class AuthRepository {
  final _controller = StreamController<AuthStatus>.broadcast();
  final _storage = const FlutterSecureStorage();
  final _dio = Dio(BaseOptions(baseUrl: 'https://alanya-server.onrender.com'));
  Stream<AuthStatus> get status => _controller.stream;
  AuthRepository() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt_token');
        if (token != null) options.headers['Authorization'] = 'Bearer $token';
        return handler.next(options);
      },
    ));
    checkAuthStatus();
  }
  Future<void> sendOtp(String phoneNumber) async {
    try {
      await _dio.post('/auth/send-otp', data: {'phone': "+237$phoneNumber"});
    } on DioException catch (e) { throw Exception(e.response?.data['message'] ?? 'Erreur réseau'); }
  }
  Future<void> verifyOtp(String phoneNumber, String otp) async {
    try {
      final response = await _dio.post('/auth/verify-otp', data: {'phone': "+237$phoneNumber", 'otp': otp});
      if (response.statusCode == 200) {
        await _storage.write(key: 'jwt_token', value: response.data['token']);
        _controller.add(AuthStatus(user: User.fromJson(response.data['user']), isNewUser: response.data['isNewUser'] ?? false));
      }
    } on DioException catch (e) { throw Exception(e.response?.data['message'] ?? 'Code OTP invalide'); }
  }
  Future<void> updateUserProfile({ required String name, required String about, File? profileImage }) async {
    try {
      final response = await _dio.patch('/users/me', data: {'name': name, 'about': about});
      if (response.statusCode == 200) {
        _controller.add(AuthStatus(user: User.fromJson(response.data), isNewUser: false));
      }
    } on DioException catch (e) { throw Exception(e.response?.data['message'] ?? 'Erreur de mise à jour'); }
  }
  Future<void> signOut() async {
    await _storage.delete(key: 'jwt_token');
    _controller.add(const AuthStatus());
  }
  Future<void> checkAuthStatus() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token != null) {
      try {
        final response = await _dio.get('/users/me');
        _controller.add(AuthStatus(user: User.fromJson(response.data)));
      } catch (e) { await signOut(); }
    } else {
      _controller.add(const AuthStatus());
    }
  }
  void dispose() => _controller.close();
}
