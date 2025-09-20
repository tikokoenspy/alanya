import 'dart:async';
import 'package:alanaya/models/chat_item.dart';
import 'package:alanaya/models/message.dart';
import 'package:alanaya/services/socket_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ChatRepository {
  final SocketService _socketService;
  final _messageStreamController = StreamController<Message>.broadcast();
  final _dio = Dio(BaseOptions(baseUrl: 'https://alanya-server.onrender.com'));
  final _storage = const FlutterSecureStorage();
  
  Stream<Message> get onNewMessage => _messageStreamController.stream;
  
  ChatRepository({required SocketService socketService}) : _socketService = socketService {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      }
    ));
    _initializeListeners();
  }
  
  void _initializeListeners() {
    if (_socketService.socket.connected) {
      _subscribeToMessageEvents();
    } else {
      _socketService.socket.once('connect', (_) => _subscribeToMessageEvents());
    }
  }
  
  void _subscribeToMessageEvents() {
    _socketService.socket.off('new-private-message');
    _socketService.socket.on('new-private-message', (data) {
      if (data?['message'] != null) {
        _messageStreamController.add(Message.fromJson(data['message']));
      }
    });
  }
  
  Future<List<ChatItem>> fetchChats() async {
    try {
      final response = await _dio.get('/chats');
      return (response.data as List)
          .map((json) => ChatItem.fromJson(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  Future<List<Message>> fetchMessages(String otherUserId) async {
    final completer = Completer<List<Message>>();
    
    _socketService.socket.emitWithAck(
      'get-private-history', 
      {'otherUserId': otherUserId}, 
      ack: (data) {
        if (data is List) {
          final messages = data.map((m) => Message.fromJson(m)).toList();
          completer.complete(messages);
        } else {
          completer.completeError(data?['error'] ?? 'Erreur lors de la récupération des messages');
        }
      }
    );
    
    return completer.future;
  }
  
  void sendMessage(String toUserId, Message message) {
    _socketService.socket.emit('private-message', {
      'toUserId': toUserId,
      'message': message.toJson()
    });
  }
  
  void dispose() {
    _messageStreamController.close();
  }
}