import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/message.dart';

class ChatService extends ChangeNotifier {
  final List<Chat> _chats = [];
  final Map<String, List<Message>> _messages = {};
  bool _isLoading = false;
  String? _error;

  List<Chat> get chats => List.unmodifiable(_chats);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialisation du service avec des données fictives
  Future<void> initialize() async {
    _setLoading(true);

    try {
      // Simulation de chargement des chats depuis l'API
      await Future.delayed(const Duration(seconds: 1));

      _loadSampleChats();
      _setLoading(false);
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  // Obtenir les messages d'un chat
  List<Message> getMessages(String chatId) {
    return _messages[chatId] ?? [];
  }

  // Envoyer un message
  Future<bool> sendMessage({
    required String chatId,
    required String content,
    required String senderId,
    MessageType type = MessageType.text,
    List<String>? attachments,
  }) async {
    try {
      final message = Message(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        senderId: senderId,
        content: content,
        timestamp: DateTime.now(),
        type: type,
        status: MessageStatus.sending,
        attachments: attachments,
      );

      // Ajouter le message localement
      _addMessageToChat(chatId, message);

      // Simulation d'envoi réseau
      await Future.delayed(const Duration(milliseconds: 500));

      // Mettre à jour le statut
      _updateMessageStatus(chatId, message.id, MessageStatus.sent);

      // Simulation de la livraison
      Future.delayed(const Duration(seconds: 1), () {
        _updateMessageStatus(chatId, message.id, MessageStatus.delivered);
      });

      // Simulation de la lecture (après 3 secondes)
      Future.delayed(const Duration(seconds: 3), () {
        _updateMessageStatus(chatId, message.id, MessageStatus.read);
      });

      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Créer un nouveau chat
  Future<String?> createChat({
    required User otherUser,
    String? initialMessage,
  }) async {
    _setLoading(true);

    try {
      final chatId = 'chat_${DateTime.now().millisecondsSinceEpoch}';
      
      final chat = Chat(
        id: chatId,
        participants: [otherUser],
        lastMessage: initialMessage ?? '',
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
        isGroup: false,
      );

      _chats.add(chat);
      _messages[chatId] = [];

      if (initialMessage != null && initialMessage.isNotEmpty) {
        await sendMessage(
          chatId: chatId,
          content: initialMessage,
          senderId: 'current_user', // À remplacer par l'ID de l'utilisateur actuel
        );
      }

      _setLoading(false);
      return chatId;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return null;
    }
  }

  // Créer un chat de groupe
  Future<String?> createGroupChat({
    required String name,
    required List<User> participants,
    String? description,
  }) async {
    _setLoading(true);

    try {
      final chatId = 'group_${DateTime.now().millisecondsSinceEpoch}';
      
      final chat = Chat(
        id: chatId,
        name: name,
        description: description,
        participants: participants,
        lastMessage: 'Groupe créé',
        lastMessageTime: DateTime.now(),
        unreadCount: 0,
        isGroup: true,
      );

      _chats.add(chat);
      _messages[chatId] = [];

      _setLoading(false);
      return chatId;
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
      return null;
    }
  }

  // Marquer les messages comme lus
  // Future<void> markAsRead(String chatId) async {
  // final chat = _chats.firstWhere((c) => c.id == chatId);
   // chat.unreadCount = 0;
  Future<void> markAsRead(String chatId) async {
  // 1. Trouver l'index du chat dans la liste. C'est plus efficace.
  final chatIndex = _chats.indexWhere((c) => c.id == chatId);

  // 2. Vérifier si le chat a été trouvé pour éviter les erreurs.
  if (chatIndex != -1) {
    // 3. Obtenir la référence de l'objet original.
    final originalChat = _chats[chatIndex];

    // 4. Créer une nouvelle instance avec la valeur mise à jour en utilisant copyWith.
    final updatedChat = originalChat.copyWith(unreadCount: 0);

    // 5. Remplacer l'ancien objet par le nouveau dans la liste.
    _chats[chatIndex] = updatedChat;
  }
    
    final messages = _messages[chatId] ?? [];
    for (final message in messages) {
      if (message.senderId != 'current_user' && 
          message.status != MessageStatus.read) {
        _updateMessageStatus(chatId, message.id, MessageStatus.read);
      }
    }

    notifyListeners();
  }

  // Rechercher dans les chats
  List<Chat> searchChats(String query) {
    if (query.isEmpty) return _chats;

    return _chats.where((chat) {
      final nameMatch = chat.name?.toLowerCase().contains(query.toLowerCase()) ?? false;
      final participantMatch = chat.participants.any(
        (user) => user.name.toLowerCase().contains(query.toLowerCase())
      );
      final messageMatch = chat.lastMessage.toLowerCase().contains(query.toLowerCase());

      return nameMatch || participantMatch || messageMatch;
    }).toList();
  }

  // Supprimer un chat
  Future<bool> deleteChat(String chatId) async {
    try {
      _chats.removeWhere((chat) => chat.id == chatId);
      _messages.remove(chatId);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Archiver un chat
  Future<bool> archiveChat(String chatId) async {
    try {
      final chatIndex = _chats.indexWhere((chat) => chat.id == chatId);
      if (chatIndex != -1) {
        _chats[chatIndex] = _chats[chatIndex].copyWith(isArchived: true);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Méthodes privées
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _addMessageToChat(String chatId, Message message) {
    if (!_messages.containsKey(chatId)) {
      _messages[chatId] = [];
    }

    _messages[chatId]!.add(message);

    // Mettre à jour le dernier message du chat
    final chatIndex = _chats.indexWhere((chat) => chat.id == chatId);
    if (chatIndex != -1) {
      _chats[chatIndex] = _chats[chatIndex].copyWith(
        lastMessage: message.content,
        lastMessageTime: message.timestamp,
      );
    }

    notifyListeners();
  }

  void _updateMessageStatus(String chatId, String messageId, MessageStatus status) {
    final messages = _messages[chatId];
    if (messages != null) {
      final messageIndex = messages.indexWhere((msg) => msg.id == messageId);
      if (messageIndex != -1) {
        _messages[chatId]![messageIndex] = messages[messageIndex].copyWith(status: status);
        notifyListeners();
      }
    }
  }

  void _loadSampleChats() {
    final sampleUsers = [
      User(
        id: 'user_1',
        name: 'Sophie Martin',
        email: 'sophie@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.available,
      ),
      User(
        id: 'user_2',
        name: 'Lucas Dubois',
        email: 'lucas@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
        status: UserStatus.away,
      ),
      User(
        id: 'user_3',
        name: 'Emma Moreau',
        email: 'emma@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.busy,
      ),
    ];

    // Créer des chats d'exemple
    for (int i = 0; i < sampleUsers.length; i++) {
      final chatId = 'sample_chat_$i';
      final chat = Chat(
        id: chatId,
        participants: [sampleUsers[i]],
        lastMessage: 'Message d\'exemple $i',
        lastMessageTime: DateTime.now().subtract(Duration(minutes: i * 10)),
        unreadCount: i == 0 ? 2 : 0,
        isGroup: false,
      );

      _chats.add(chat);
      
      // Ajouter quelques messages d'exemple
      _messages[chatId] = [
        Message(
          id: 'msg_${i}_1',
          senderId: sampleUsers[i].id,
          content: 'Salut ! Comment ça va ?',
          timestamp: DateTime.now().subtract(Duration(minutes: i * 10 + 5)),
          type: MessageType.text,
          status: MessageStatus.read,
        ),
        Message(
          id: 'msg_${i}_2',
          senderId: 'current_user',
          content: 'Très bien, merci ! Et toi ?',
          timestamp: DateTime.now().subtract(Duration(minutes: i * 10)),
          type: MessageType.text,
          status: MessageStatus.delivered,
        ),
      ];
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

class Chat {
  final String id;
  final String? name;
  final String? description;
  final List<User> participants;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final bool isGroup;
  final bool isArchived;
  final String? groupImage;

  Chat({
    required this.id,
    this.name,
    this.description,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
    this.isGroup = false,
    this.isArchived = false,
    this.groupImage,
  });

  Chat copyWith({
    String? id,
    String? name,
    String? description,
    List<User>? participants,
    String? lastMessage,
    DateTime? lastMessageTime,
    int? unreadCount,
    bool? isGroup,
    bool? isArchived,
    String? groupImage,
  }) {
    return Chat(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      isGroup: isGroup ?? this.isGroup,
      isArchived: isArchived ?? this.isArchived,
      groupImage: groupImage ?? this.groupImage,
    );
  }

  String getDisplayName() {
    if (isGroup) {
      return name ?? 'Groupe sans nom';
    } else {
      return participants.isNotEmpty ? participants.first.name : 'Chat';
    }
  }

  String? getDisplayImage() {
    if (isGroup) {
      return groupImage;
    } else {
      return participants.isNotEmpty ? participants.first.profileImage : null;
    }
  }
}