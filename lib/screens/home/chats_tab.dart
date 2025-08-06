
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../widgets/user_avatar.dart';
import '../../utils/colors.dart';
import '../chat/chat_screen.dart'; // On importe ChatScreen pour la navigation

// Le modèle ChatItem est conservé
class ChatItem {
  final User? user; final String? groupName; final String? groupImageUrl; final bool isGroup; final String lastMessage; final DateTime lastMessageTime; final int unreadCount; final String lastMessageSender;
  ChatItem({ this.user, this.groupName, this.groupImageUrl, this.isGroup = false, required this.lastMessage, required this.lastMessageTime, this.unreadCount = 0, this.lastMessageSender = '' });
}

class ChatsTab extends StatefulWidget {
  const ChatsTab({super.key});
  @override
  State<ChatsTab> createState() => _ChatsTabState();
}

class _ChatsTabState extends State<ChatsTab> {
  List<ChatItem> _chats = [];

  @override
  void initState() {
    super.initState();
    _loadMockData();
  }
  
  void _loadMockData() {
    final user1 = User(id: '1', name: 'Sophia Carter', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704d', isOnline: true, status: UserStatus.available);
    final user2 = User(id: '2', name: 'Ethan Bennett', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704e', isOnline: true, status: UserStatus.busy);
    final user3 = User(id: '3', name: 'Olivia Harper', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704f', isOnline: false, status: UserStatus.away);
    final user4 = User(id: '4', name: 'Liam Foster', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704a', isOnline: true, status: UserStatus.available);
    
    setState(() {
      _chats = [
        ChatItem(isGroup: true, groupName: 'Projet Flutter 🚀', groupImageUrl: 'https://picsum.photos/seed/group1/200', lastMessage: 'J\'ai push la dernière version.', lastMessageTime: DateTime.now().subtract(const Duration(minutes: 2)), unreadCount: 3, lastMessageSender: 'Ethan'),
        ChatItem(user: user1, lastMessage: 'Hey, how are you?', lastMessageTime: DateTime.now().subtract(const Duration(minutes: 5)), unreadCount: 1),
        ChatItem(user: user2, lastMessage: 'I\'ll be there in 10 minutes', lastMessageTime: DateTime.now().subtract(const Duration(minutes: 10))),
        ChatItem(isGroup: true, groupName: 'Design Team', groupImageUrl: 'https://picsum.photos/seed/group2/200', lastMessage: 'Le nouveau mockup est prêt.', lastMessageTime: DateTime.now().subtract(const Duration(hours: 1)), lastMessageSender: 'Olivia'),
        ChatItem(user: user3, lastMessage: 'See you later!', lastMessageTime: DateTime.now().subtract(const Duration(hours: 2))),
        ChatItem(user: user4, lastMessage: 'Let\'s catch up soon', lastMessageTime: DateTime.now().subtract(const Duration(hours: 3))),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(context),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: _chats.length,
            itemBuilder: (context, index) => _buildChatItem(context, _chats[index]),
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
        color: theme.colorScheme.background.withOpacity(0.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Rechercher...',
          hintStyle: TextStyle(color: theme.textTheme.bodySmall?.color?.withOpacity(0.6)),
          border: InputBorder.none,
          prefixIcon: Icon(Icons.search, color: theme.textTheme.bodySmall?.color?.withOpacity(0.6)),
        ),
        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
      ),
    );
  }

  Widget _buildChatItem(BuildContext context, ChatItem chat) {
    final theme = Theme.of(context);
    final hasUnread = chat.unreadCount > 0;
    
    final String name = chat.isGroup ? chat.groupName! : chat.user!.name;
    final String? imageUrl = chat.isGroup ? chat.groupImageUrl : chat.user!.profileImage;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: () {
        // --- MODIFICATION DE LA NAVIGATION ---
        if (chat.isGroup) {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ChatScreen(group: chat),
          ));
        } else {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ChatScreen(user: chat.user!),
          ));
        }
        // --- FIN DE LA MODIFICATION ---
      },
      leading: UserAvatar(imageUrl: imageUrl, name: name, radius: 28),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${chat.lastMessageSender.isNotEmpty ? "${chat.lastMessageSender}: " : ""}${chat.lastMessage}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: theme.textTheme.bodySmall?.color, fontWeight: hasUnread ? FontWeight.bold : FontWeight.normal),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_formatTime(chat.lastMessageTime), style: TextStyle(fontSize: 12, color: hasUnread ? AppColors.primary : theme.textTheme.bodySmall?.color)),
          if (hasUnread) ...[
            const SizedBox(height: 4),
            CircleAvatar(radius: 10, backgroundColor: AppColors.primary, child: Text(chat.unreadCount.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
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