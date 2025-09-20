// lib/screens/chat/chat_screen.dart
import 'package:alanaya/models/message.dart';
import 'package:alanaya/models/user.dart';
import 'package:alanaya/widgets/chat_bubble.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final User user;
  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Message> _messages = [
    Message(id: '1', senderId: 'other_user_id', content: 'Salut !', timestamp: DateTime.now()),
    Message(id: '2', senderId: 'current_user_id', content: 'Hey ! Ça va ?', timestamp: DateTime.now()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.user.name)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ChatBubble(
                  message: message,
                  isMe: message.senderId == 'current_user_id',
                  user: widget.user,
                  showAvatar: true, // Pour la démo, on affiche toujours
                );
              },
            ),
          ),
          // Input bar placeholder
        ],
      ),
    );
  }
}