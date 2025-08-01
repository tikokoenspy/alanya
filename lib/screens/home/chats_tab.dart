import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/online_indicator.dart';
import '../../utils/colors.dart';

class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});

  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  final List<ChatItem> _chats = [
    ChatItem(
      user: User(
        id: '1',
        name: 'Sophia Carter',
        email: 'sophia@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.available,
      ),
      lastMessage: 'Hey, how are you?',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)),
      unreadCount: 2,
    ),
    ChatItem(
      user: User(
        id: '2',
        name: 'Ethan Bennett',
        email: 'ethan@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.busy,
      ),
      lastMessage: 'I\'ll be there in 10 minutes',
      lastMessageTime: DateTime.now().subtract(const Duration(minutes: 10)),
      unreadCount: 0,
    ),
    ChatItem(
      user: User(
        id: '3',
        name: 'Olivia Harper',
        email: 'olivia@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: false,
        lastSeen: DateTime.now().subtract(const Duration(hours: 2)),
        status: UserStatus.away,
      ),
      lastMessage: 'See you later!',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)),
      unreadCount: 0,
    ),
    ChatItem(
      user: User(
        id: '4',
        name: 'Liam Foster',
        email: 'liam@example.com',
        profileImage: 'https://via.placeholder.com/150',
        isOnline: true,
        lastSeen: DateTime.now(),
        status: UserStatus.available,
      ),
      lastMessage: 'Let\'s catch up soon',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 3)),
      unreadCount: 1,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        Expanded(
          child: ListView.builder(
            itemCount: _chats.length,
            itemBuilder: (context, index) {
              return _buildChatItem(_chats[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(25),
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: TextStyle(color: AppColors.textSecondary),
          border: InputBorder.none,
          prefixIcon: Icon(
            Icons.search,
            color: AppColors.textSecondary,
          ),
        ),
        style: TextStyle(color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildChatItem(ChatItem chat) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // Naviguer vers l'écran de chat
            Navigator.pushNamed(context, '/chat', arguments: chat.user);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Stack(
                  children: [
                    UserAvatar(
                      imageUrl: chat.user.profileImage,
                      name: chat.user.name,
                      radius: 28,
                    ),
                    if (chat.user.isOnline)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: OnlineIndicator(
                          status: chat.user.status,
                          size: 16,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            chat.user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            _formatTime(chat.lastMessageTime),
                            style: TextStyle(
                              fontSize: 12,
                              color: chat.unreadCount > 0
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              chat.lastMessage,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (chat.unreadCount > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                chat.unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inDays > 0) {
      return '${difference.inDays}j';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}min';
    } else {
      return 'maintenant';
    }
  }
}

class ChatItem {
  final User user;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatItem({
    required this.user,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });
}