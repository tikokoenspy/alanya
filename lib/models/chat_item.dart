import 'package:alanaya/models/user.dart';
import 'package:equatable/equatable.dart';

class ChatItem extends Equatable {
  final String chatId;
  final User? user;
  final String? groupName;
  final String? groupImageUrl;
  final bool isGroup;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;
  final String lastMessageSenderId;

  const ChatItem({
    required this.chatId, this.user, this.groupName, this.groupImageUrl, this.isGroup = false,
    required this.lastMessage, required this.lastMessageTime, this.unreadCount = 0, required this.lastMessageSenderId,
  });

  @override
  List<Object?> get props => [chatId, user, groupName, isGroup];

  factory ChatItem.fromJson(Map<String, dynamic> json) {
    return ChatItem(
      chatId: json['chat_id'],
      user: User.fromJson(json['user']),
      isGroup: json['isGroup'] ?? false,
      lastMessage: json['lastMessage'] ?? '',
      lastMessageTime: DateTime.parse(json['lastMessageTime']),
      lastMessageSenderId: json['lastMessageSenderId'] ?? '',
      unreadCount: json['unreadCount'] ?? 0,
    );
  }
}
