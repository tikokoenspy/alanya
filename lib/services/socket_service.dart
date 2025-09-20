import 'package:alanaya/models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
class SocketService {
  IO.Socket? _socket;
  final _storage = const FlutterSecureStorage();
  static const String _serverUrl = 'https://alanya-server.onrender.com';
  IO.Socket get socket {
    if (_socket == null) throw Exception('Socket non initialisé.');
    return _socket!;
  }
  Future<void> connect(User currentUser) async {
    if (_socket != null && _socket!.connected) return;
    final token = await _storage.read(key: 'jwt_token');
    if (token == null) return;
    _socket = IO.io(_serverUrl, <String, dynamic>{
      'transports': ['websocket'], 'autoConnect': false, 'auth': { 'token': token }
    });
    _socket!.onConnect((_) {
      print('[SocketService] Connecté: ${_socket!.id}');
      _socket!.emit('user-connected', {'name': currentUser.name, 'profileImage': currentUser.profileImage});
    });
    _socket!.onDisconnect((_) => print('[SocketService] Déconnecté'));
    _socket!.onConnectError((data) => print('[SocketService] Erreur Connexion: $data'));
    _socket!.connect();
  }
  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }
}
