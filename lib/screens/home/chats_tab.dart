import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/user.dart';
import '../../models/chat_item.dart';
import '../../widgets/user_avatar.dart';
import '../../utils/colors.dart';
import '../chat/chat_screen.dart';
import 'dart:developer' as developer;

class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});
  
  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  List<ChatItem> _chats = [];
  bool _isLoading = true;
  String? _error;
  
  final _dio = Dio(BaseOptions(baseUrl: 'https://alanya-server.onrender.com'));
  final _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    _setupDio();
    _loadChats();
  }

  void _setupDio() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) {
        developer.log('API Error: ${error.message}');
        return handler.next(error);
      },
    ));
  }

  Future<void> _loadChats() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final response = await _dio.get('/chats');
      
      if (response.statusCode == 200) {
        final List<dynamic> chatsData = response.data;
        
        setState(() {
          _chats = chatsData.map((chatData) => ChatItem.fromJson(chatData)).toList();
          _isLoading = false;
        });
      } else {
        throw Exception('Erreur lors du chargement des chats');
      }
    } catch (e) {
      developer.log('Erreur lors du chargement des chats: $e');
      setState(() {
        _error = e.toString();
        _isLoading = false;
        // Charger des données de démonstration en cas d'erreur
        _loadMockData();
      });
    }
  }

  void _loadMockData() {
    final user1 = User(
      id: '1', 
      name: 'Sophia Carter', 
      email: 'sophia@example.com', 
      lastSeen: DateTime.now(), 
      profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704d', 
      isOnline: true, 
      status: UserStatus.available
    );
    final user2 = User(
      id: '2', 
      name: 'Ethan Bennett', 
      email: 'ethan@example.com', 
      lastSeen: DateTime.now(), 
      profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704e', 
      isOnline: true, 
      status: UserStatus.busy
    );
    final user3 = User(
      id: '3', 
      name: 'Olivia Harper', 
      email: 'olivia@example.com', 
      lastSeen: DateTime.now(), 
      profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704f', 
      isOnline: false, 
      status: UserStatus.away
    );

    setState(() {
      _chats = [
        ChatItem(
          chatId: '1',
          isGroup: true,
          groupName: 'Projet Flutter 🚀',
          groupImageUrl: 'https://picsum.photos/seed/group1/200',
          lastMessage: 'J\'ai push la dernière version.',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 2)),
          unreadCount: 3,
          lastMessageSenderId: '2', // ID de Ethan
        ),
        ChatItem(
          chatId: '2',
          user: user1,
          isGroup: false,
          lastMessage: 'Hey, how are you?',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
          unreadCount: 1,
          lastMessageSenderId: '1', // ID de Sophia
        ),
        ChatItem(
          chatId: '3',
          user: user2,
          isGroup: false,
          lastMessage: 'I\'ll be there in 10 minutes',
          lastMessageTime: DateTime.now().subtract(const Duration(minutes: 10)),
          lastMessageSenderId: '2', // ID de Ethan
        ),
        ChatItem(
          chatId: '4',
          isGroup: true,
          groupName: 'Design Team',
          groupImageUrl: 'https://picsum.photos/seed/group2/200',
          lastMessage: 'Le nouveau mockup est prêt.',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
          lastMessageSenderId: '3', // ID d'Olivia
        ),
        ChatItem(
          chatId: '5',
          user: user3,
          isGroup: false,
          lastMessage: 'See you later!',
          lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
          lastMessageSenderId: '3', // ID d'Olivia
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text('Erreur de connexion'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadChats,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        _buildSearchBar(context),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadChats,
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: _chats.length,
              itemBuilder: (context, index) => _buildChatItem(context, _chats[index]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: TextStyle(
            color: theme.textTheme.bodySmall?.color?.withOpacity(0.6)
          ),
          border: InputBorder.none,
          prefixIcon: Icon(
            Icons.search, 
            color: theme.textTheme.bodySmall?.color?.withOpacity(0.6)
          ),
        ),
        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
        onChanged: _searchChats,
      ),
    );
  }

  void _searchChats(String query) {
    if (query.isEmpty) {
      _loadChats(); // Recharger les données originales si la recherche est vide
      return;
    }
    
    // Note: Pour une recherche plus performante, il serait mieux de ne pas rappeler
    // _loadChats() mais de garder une copie de la liste originale.
    setState(() {
      _chats = _chats.where((chat) {
        final name = chat.isGroup ? chat.groupName ?? '' : chat.user?.name ?? '';
        return name.toLowerCase().contains(query.toLowerCase()) ||
               chat.lastMessage.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }

  Widget _buildChatItem(BuildContext context, ChatItem chat) {
    final theme = Theme.of(context);
    final hasUnread = chat.unreadCount > 0;
    
    final String name = chat.isGroup ? (chat.groupName ?? 'Groupe') : (chat.user?.name ?? 'Utilisateur');
    final String? imageUrl = chat.isGroup ? chat.groupImageUrl : chat.user?.profileImage;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: () {
        if (chat.user != null && !chat.isGroup) {
          // Navigation pour chat individuel
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ChatScreen(user: chat.user!),
          ));
        } else {
          // Pour les groupes, vous devrez créer une version de ChatScreen qui accepte un groupe
          developer.log('Navigation vers un groupe pas encore implémentée');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chats de groupe bientôt disponibles')),
          );
        }
      },
      leading: UserAvatar(
        imageUrl: imageUrl, 
        name: name, 
        radius: 28
      ),
      title: Text(
        name, 
        style: const TextStyle(fontWeight: FontWeight.w600)
      ),
      subtitle: Text(
        // Le nom de l'expéditeur n'est plus directement disponible,
        // il faudrait une logique pour le récupérer via lastMessageSenderId si nécessaire.
        chat.lastMessage,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: theme.textTheme.bodySmall?.color, 
          fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _formatTime(chat.lastMessageTime),
            style: TextStyle(
              fontSize: 12,
              color: hasUnread ? AppColors.primary : theme.textTheme.bodySmall?.color
            )
          ),
          if (hasUnread) ...[
            const SizedBox(height: 4),
            CircleAvatar(
              radius: 10,
              backgroundColor: AppColors.primary,
              child: Text(
                chat.unreadCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold
                )
              ),
            ),
          ]
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    
    if (difference.inDays > 0) return '${difference.inDays}j';
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}min';
    return 'maintenant';
  }
}