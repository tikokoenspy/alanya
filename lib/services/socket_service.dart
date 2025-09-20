// lib/services/socket_service.dart
import 'package:alanaya/core/config/app_config.dart';
import 'package:alanaya/models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'dart:developer' as developer;

class SocketService {
  IO.Socket? _socket;
  final _storage = const FlutterSecureStorage();

  IO.Socket get socket {
    if (_socket == null)
      throw Exception('Socket non initialisé. Appelez connect() d\'abord.');
    return _socket!;
  }

  Future<void> connect(User currentUser) async {
    if (_socket != null && _socket!.connected) {
      developer.log('[SocketService] Déjà connecté.');
      return;
    }

    final token = await _storage.read(key: 'jwt_token');
    if (token == null) {
      developer.log('[SocketService] Pas de token, connexion impossible.');
      return;
    }

    try {
      _socket = IO.io(AppConfig.baseUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'auth': {'token': token}
      });

      _socket!.onConnect((_) {
        developer.log('[SocketService] Connecté: ${_socket!.id}');
        _socket!.emit('user-online', {'userId': currentUser.id});
      });
      _socket!.onDisconnect((_) => developer.log('[SocketService] Déconnecté'));
      _socket!.onConnectError((data) =>
          developer.log('[SocketService] Erreur de Connexion: $data'));
      _socket!
          .onError((data) => developer.log('[SocketService] Erreur: $data'));

      _socket!.connect();
    } catch (e) {
      developer.log('[SocketService] Exception lors de la connexion: $e');
    }
  }

  void disconnect() {
    if (_socket != null) {
      developer.log('[SocketService] Déconnexion manuelle.');
      _socket?.dispose();
      _socket = null;
    }
  }
}
