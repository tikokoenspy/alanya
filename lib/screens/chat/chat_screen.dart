import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/user.dart';
import '../../models/message.dart';
import '../../widgets/user_avatar.dart';
import '../../widgets/chat_bubble.dart';
import '../../utils/colors.dart';

class ChatScreen extends StatefulWidget {
  final User user;

  const ChatScreen({super.key, required this.user});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _messageFocusNode = FocusNode();

  final List<Message> _messages = [
    Message(
      id: '1',
      senderId: 'other_user',
      content: 'Salut ! Comment ça va ?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
      type: MessageType.text,
      status: MessageStatus.read,
    ),
    Message(
      id: '2',
      senderId: 'current_user',
      content: 'Salut ! Ça va bien, merci. Et toi ?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
      type: MessageType.text,
      status: MessageStatus.read,
    ),
    Message(
      id: '3',
      senderId: 'other_user',
      content: 'Super ! On se voit toujours pour la réunion de demain ?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      type: MessageType.text,
      status: MessageStatus.read,
    ),
    Message(
      id: '4',
      senderId: 'current_user',
      content: 'Oui, bien sûr ! À 14h comme prévu.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 20)),
      type: MessageType.text,
      status: MessageStatus.read,
    ),
    Message(
      id: '5',
      senderId: 'other_user',
      content: 'Parfait ! À demain alors 👋',
      timestamp: DateTime.now().subtract(const Duration(minutes: 15)),
      type: MessageType.text,
      status: MessageStatus.read,
    ),
  ];

  bool _isTyping = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _messageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: _buildMessagesList(),
          ),
          if (_isTyping) _buildTypingIndicator(),
          _buildMessageInput(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          UserAvatar(
            imageUrl: widget.user.profileImage,
            name: widget.user.name,
            radius: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.user.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  widget.user.getStatusText(),
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.user.isOnline
                        ? AppColors.online
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.videocam),
          onPressed: () => _startVideoCall(),
        ),
        IconButton(
          icon: const Icon(Icons.call),
          onPressed: () => _startAudioCall(),
        ),
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showChatMenu(),
        ),
      ],
      backgroundColor: AppColors.surface,
      elevation: 1,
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
        final showAvatar = !isMe && 
            (index == _messages.length - 1 || 
             _messages[index + 1].senderId != message.senderId);

        return ChatBubble(
          message: message,
          isMe: isMe,
          showAvatar: showAvatar,
          user: isMe ? null : widget.user,
        );
      },
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          UserAvatar(
            imageUrl: widget.user.profileImage,
            name: widget.user.name,
            radius: 12,
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.receivedMessage,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTypingDot(0),
                const SizedBox(width: 4),
                _buildTypingDot(1),
                const SizedBox(width: 4),
                _buildTypingDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.surface,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAttachmentOptions(),
            color: AppColors.primary,
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _messageFocusNode,
                decoration: const InputDecoration(
                  hintText: 'Tapez votre message...',
                  hintStyle: TextStyle(color: AppColors.textHint),
                  border: InputBorder.none,
                ),
                style: const TextStyle(color: AppColors.textPrimary),
                maxLines: null,
                textInputAction: TextInputAction.newline,
                onChanged: (text) {
                  // Simuler l'indicateur de frappe
                  if (text.isNotEmpty && !_isTyping) {
                    setState(() => _isTyping = true);
                    Future.delayed(const Duration(seconds: 2), () {
                      if (mounted) setState(() => _isTyping = false);
                    });
                  }
                },
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(25),
            child: InkWell(
              borderRadius: BorderRadius.circular(25),
              onTap: () => _sendMessage(),
              child: Container(
                padding: const EdgeInsets.all(12),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: 'current_user',
      content: text,
      timestamp: DateTime.now(),
      type: MessageType.text,
      status: MessageStatus.sent,
    );

    setState(() {
      _messages.add(message);
      _messageController.clear();
    });

    // Faire défiler vers le bas
    Future.delayed(const Duration(milliseconds: 100), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    // Simuler la réception d'un message
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        final response = Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          senderId: 'other_user',
          content: 'Message reçu ! 👍',
          timestamp: DateTime.now(),
          type: MessageType.text,
          status: MessageStatus.delivered,
        );

        setState(() {
          _messages.add(response);
        });

        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // Vibration légère
    HapticFeedback.lightImpact();
  }

  void _startVideoCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appel vidéo avec ${widget.user.name}...'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _startAudioCall() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appel audio avec ${widget.user.name}...'),
        backgroundColor: AppColors.info,
      ),
    );
  }

  void _showChatMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildChatMenuSheet(),
    );
  }

  Widget _buildChatMenuSheet() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          _buildMenuOption(
            icon: Icons.info,
            title: 'Informations du contact',
            onTap: () => Navigator.pop(context),
          ),
          _buildMenuOption(
            icon: Icons.volume_off,
            title: 'Couper les notifications',
            onTap: () => Navigator.pop(context),
          ),
          _buildMenuOption(
            icon: Icons.image,
            title: 'Photos et vidéos',
            onTap: () => Navigator.pop(context),
          ),
          _buildMenuOption(
            icon: Icons.search,
            title: 'Rechercher dans le chat',
            onTap: () => Navigator.pop(context),
          ),
          _buildMenuOption(
            icon: Icons.block,
            title: 'Bloquer le contact',
            onTap: () => Navigator.pop(context),
            isDestructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: isDestructive ? AppColors.error : AppColors.textSecondary,
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  color: isDestructive ? AppColors.error : AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildAttachmentSheet(),
    );
  }

  Widget _buildAttachmentSheet() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildAttachmentOption(
                icon: Icons.photo,
                label: 'Photo',
                color: Colors.purple,
                onTap: () => Navigator.pop(context),
              ),
              _buildAttachmentOption(
                icon: Icons.videocam,
                label: 'Vidéo',
                color: Colors.red,
                onTap: () => Navigator.pop(context),
              ),
              _buildAttachmentOption(
                icon: Icons.insert_drive_file,
                label: 'Document',
                color: Colors.blue,
                onTap: () => Navigator.pop(context),
              ),
              _buildAttachmentOption(
                icon: Icons.location_on,
                label: 'Position',
                color: Colors.green,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        Material(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Icon(icon, color: color, size: 28),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}