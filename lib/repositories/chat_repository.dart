// lib/repositories/chat_repository.dart
import 'dart:async';
import 'package:alanaya/core/api/api_client.dart';
import 'package:alanaya/services/socket_service.dart';
import 'package:alanaya/models/chat_item.dart';
import 'package:alanaya/models/message.dart';
import 'package:dio/dio.dart';

class ChatRepository {
  final ApiClient _apiClient;
  final SocketService _socketService;
  final _messageStreamController = StreamController<Message>.broadcast();

  /// Stream public auquel les BLoCs peuvent s'abonner pour être notifiés des nouveaux messages.
  Stream<Message> get onNewMessage => _messageStreamController.stream;

  ChatRepository(
      {required ApiClient apiClient, required SocketService socketService})
      : _apiClient = apiClient,
        _socketService = socketService {
    _initializeListeners();
  }

  void _initializeListeners() {
    // S'assure que le socket est connecté avant d'ajouter les listeners
    // pour éviter des erreurs si le repository est créé avant la connexion.
    if (_socketService.socket.connected) {
      _subscribeToMessageEvents();
    } else {
      _socketService.socket.once('connect', (_) => _subscribeToMessageEvents());
    }
  }

  void _subscribeToMessageEvents() {
    _socketService.socket
        .off('new-private-message'); // Évite les doublons de listeners
    _socketService.socket.on('new-private-message', (data) {
      if (data != null && data['message'] != null) {
        _messageStreamController.add(Message.fromJson(data['message']));
      }
    });
  }

  /// Récupère la liste complète des conversations de l'utilisateur via une requête HTTP.
  Future<List<ChatItem>> fetchChats() async {
    try {
      final response = await _apiClient.dio.get('/chats');
      return (response.data as List)
          .map((json) => ChatItem.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ??
          'Impossible de charger les conversations');
    }
  }

  /// Récupère l'historique des messages pour une conversation donnée via un événement socket avec accusé de réception.
  Future<List<Message>> fetchMessages(String otherUserId) async {
    final completer = Completer<List<Message>>();

    // On utilise `emitWithAck` qui attend une réponse du serveur pour cet événement spécifique.
    _socketService.socket.emitWithAck(
        'get-private-history', {'otherUserId': otherUserId}, ack: (data) {
      if (data is List) {
        final messages = data.map((m) => Message.fromJson(m)).toList();
        completer.complete(messages);
      } else {
        completer.completeError(
            data?['error'] ?? 'Erreur lors de la récupération des messages');
      }
    });

    return completer.future;
  }

  /// Envoie un message via le socket.
  void sendMessage(String toUserId, Message message) {
    _socketService.socket.emit(
        'private-message', {'toUserId': toUserId, 'message': message.toJson()});
  }

  /// Nettoie le StreamController pour éviter les fuites de mémoire lorsque le repository n'est plus utilisé.
  void dispose() {
    _messageStreamController.close();
  }
}
