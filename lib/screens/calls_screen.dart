// lib/screens/chat_list_screen.dart
import 'package:flutter/material.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        elevation: 0, // Pour un look plus moderne
        backgroundColor: Colors.white,
        foregroundColor: Colors.black, // Couleur du texte et des icônes de l'AppBar
      ),
      body: const Center(
        child: Text(
          'Écran des Chats',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}