// lib/repositories/auth_repository.dart
import 'dart:async';
import 'dart:io'; // Nécessaire pour la manipulation de fichiers (image de profil)
import 'package:alanaya/core/api/api_client.dart';
import 'package:alanaya/models/user.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:developer' as developer;

/// Un objet simple pour encapsuler l'état de l'authentification.
class AuthStatus {
  final User? user;
  final bool isNewUser;
  const AuthStatus({this.user, this.isNewUser = false});
}

class AuthRepository {
  final ApiClient _apiClient;
  final _controller = StreamController<AuthStatus>.broadcast();
  final _storage = const FlutterSecureStorage();

  AuthRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Le Stream que le AuthBloc écoutera pour réagir aux changements de statut.
  Stream<AuthStatus> get status => _controller.stream;

  /// Envoie une demande de code OTP au backend.
  Future<void> sendOtp(String phoneNumber) async {
    try {
      await _apiClient.dio
          .post('/auth/send-otp', data: {'phone': "+237$phoneNumber"});
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ??
          'Erreur réseau lors de l\'envoi du code');
    }
  }

  /// Vérifie le code OTP, et si c'est correct, stocke le token et met à jour le statut.
  Future<void> verifyOtp(String phoneNumber, String otp) async {
    try {
      final response = await _apiClient.dio.post('/auth/verify-otp',
          data: {'phone': "+237$phoneNumber", 'otp': otp});
      if (response.statusCode == 200) {
        await _storage.write(key: 'jwt_token', value: response.data['token']);
        final user = User.fromJson(response.data['user']);
        // On notifie les auditeurs (le AuthBloc) du nouveau statut.
        _controller.add(AuthStatus(
            user: user, isNewUser: response.data['isNewUser'] ?? false));
      }
    } on DioException catch (e) {
      throw Exception(
          e.response?.data['message'] ?? 'Code OTP invalide ou expiré');
    }
  }

  /// Met à jour les informations du profil de l'utilisateur.
  Future<void> updateUserProfile({
    required String name,
    required String about,
    File? profileImage,
  }) async {
    try {
      // FormData est utilisé pour envoyer des fichiers en plus des données textuelles.
      final formData = FormData.fromMap({
        'name': name,
        'about': about,
        if (profileImage != null)
          'profileImage': await MultipartFile.fromFile(profileImage.path),
      });

      final response = await _apiClient.dio.patch('/users/me', data: formData);

      if (response.statusCode == 200) {
        final updatedUser = User.fromJson(response.data);
        // On notifie les auditeurs que les données de l'utilisateur ont changé.
        _controller.add(AuthStatus(user: updatedUser, isNewUser: false));
      }
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ??
          'Erreur lors de la mise à jour du profil');
    }
  }

  /// Déconnecte l'utilisateur en supprimant le token.
  Future<void> signOut() async {
    await _storage.delete(key: 'jwt_token');
    _controller.add(const AuthStatus()); // Notifie un statut "déconnecté".
  }

  /// Vérifie si un token valide existe au démarrage de l'application.
  Future<void> checkAuthStatus() async {
    final token = await _storage.read(key: 'jwt_token');
    if (token != null) {
      try {
        final response = await _apiClient.dio.get('/users/me');
        _controller.add(AuthStatus(user: User.fromJson(response.data)));
      } catch (e) {
        developer.log('Token invalide ou expiré: $e');
        await signOut(); // Si le token est invalide, on nettoie.
      }
    } else {
      _controller.add(const AuthStatus()); // Pas de token, donc déconnecté.
    }
  }

  void dispose() => _controller.close();
}
