
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/user.dart';
import '../../models/message.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/chat_bubble.dart';
import '../../utils/colors.dart';
import '../home/chats_tab.dart'; // Pour importer le modèle ChatItem

class ChatScreen extends StatefulWidget {
  // Le screen accepte maintenant soit un 'user', soit un 'group'.
  final User? user;
  final ChatItem? group;

  const ChatScreen({super.key, this.user, this.group})
      // On s'assure qu'on a soit un user, soit un groupe, mais pas les deux.
      : assert(user != null || group != null, "User or group must be provided"),
        assert(user == null || group == null, "Cannot provide both user and group");

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();

  final List<Message> _messages = [
    Message(id: '1', senderId: 'other_user', content: 'Salut ! Comment ça va ?', timestamp: DateTime.now().subtract(const Duration(minutes: 30)), type: MessageType.text, status: MessageStatus.read),
    Message(id: '2', senderId: 'current_user', content: 'Salut ! Ça va bien, merci. Et toi ?', timestamp: DateTime.now().subtract(const Duration(minutes: 28)), type: MessageType.text, status: MessageStatus.read),
    Message(id: '3', senderId: 'other_user', content: 'Super ! On se voit toujours pour la réunion de demain ?', timestamp: DateTime.now().subtract(const Duration(minutes: 25)), type: MessageType.text, status: MessageStatus.read),
  ];

  bool _isTyping = false;
  late final bool isGroupChat;

  @override
  void initState() {
    super.initState();
    isGroupChat = widget.group != null;
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  // Fonction fictive pour retrouver un utilisateur par son ID (pour les avatars de groupe)
  User? findUserById(String id) {
    if (id == 'other_user') {
      return User(id: 'other_user', name: 'Autre Membre', email: '', lastSeen: DateTime.now(), profileImage: 'https://i.pravatar.cc/150?u=a042581f4e29026704c');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(child: _buildMessagesList()),
          if (_isTyping) _buildTypingIndicator(context),
          _buildMessageInput(context),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    
    final String name = isGroupChat ? widget.group!.groupName! : widget.user!.name;
    final String? imageUrl = isGroupChat ? widget.group!.groupImageUrl : widget.user!.profileImage;
    final String subtitle = isGroupChat ? "5 participants" : widget.user!.getStatusText();

    return AppBar(
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => Navigator.pop(context)),
      title: Row(
        children: [
          UserAvatar(imageUrl: imageUrl, name: name, radius: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text(subtitle, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(icon: const Icon(Icons.videocam_outlined), onPressed: _startVideoCall),
        isGroupChat 
          ? IconButton(icon: const Icon(Icons.more_vert), onPressed: () {})
          : IconButton(icon: const Icon(Icons.call_outlined), onPressed: _startAudioCall),
        const SizedBox(width: 8),
      ],
      backgroundColor: theme.colorScheme.surface,
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final isMe = message.senderId == 'current_user';
        final showAvatar = !isMe && (index == 0 || _messages[index - 1].senderId != message.senderId);

        return ChatBubble(
          message: message,
          isMe: isMe,
          showAvatar: showAvatar,
          user: isGroupChat ? findUserById(message.senderId) : widget.user,
        );
      },
    );
  }
  
  // Le reste de votre fichier (logique de saisie, envoi, etc.) est conservé.
  Widget _buildMessageInput(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      margin: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [ BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)) ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: colorScheme.onSurface.withOpacity(0.7)),
            onPressed: _showAttachmentOptions,
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              focusNode: _messageFocusNode,
              maxLines: 5,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Votre message...',
                filled: true,
                fillColor: colorScheme.background,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
              onChanged: (text) {
                if (text.isNotEmpty && !_isTyping) {
                  setState(() => _isTyping = true);
                  Future.delayed(const Duration(seconds: 2), () {
                    if (mounted) setState(() => _isTyping = false);
                  });
                }
              },
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: _sendMessage,
            backgroundColor: colorScheme.primary,
            elevation: 0,
            mini: true,
            child: Icon(Icons.send_rounded, color: colorScheme.onPrimary, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator(BuildContext context) { return Container( /* ... */ ); }
  void _sendMessage() { /* ... */ }
  void _startVideoCall() { /* ... */ }
  void _startAudioCall() { /* ... */ }
  void _showAttachmentOptions() { /* ... */ }
  Widget _buildAttachmentSheet() { return Container( /* ... */ ); }
  Widget _buildAttachmentOption({required IconData icon, required String label, required Color color, required VoidCallback onTap}) { return Container( /* ... */ ); }
}