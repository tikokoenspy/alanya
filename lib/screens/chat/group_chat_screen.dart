
import 'package:flutter/material.dart';
import '../../models/user.dart';
import '../../widgets/user_avatar.dart';
import 'chat_screen.dart'; // On réutilise des widgets de l'écran de chat individuel

// On importe le modèle ChatItem depuis chats_tab pour obtenir les infos du groupe
import '../home/chats_tab.dart'; 

/// L'écran de conversation pour un groupe.
class GroupChatScreen extends StatefulWidget {
  final ChatItem group;

  const GroupChatScreen({super.key, required this.group});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  // La logique (contrôleurs, messages, etc.) serait similaire à ChatScreen,
  // mais connectée à une source de données de groupe.
  // Pour la démo, nous nous concentrons sur l'UI.
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      // Le corps de l'écran serait très similaire à celui de ChatScreen
      // (liste de bulles, barre de saisie).
      // Nous mettons un placeholder pour l'instant.
      body: Center(
        child: Text("Conversation du groupe '${widget.group.groupName}'"),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final participantCount = 5; // Donnée fictive

    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          UserAvatar(
            imageUrl: widget.group.groupImageUrl,
            name: widget.group.groupName!,
            radius: 20,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.group.groupName!, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              Text(
                '$participantCount participants',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(icon: const Icon(Icons.videocam_outlined), onPressed: () {}),
        IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        const SizedBox(width: 8),
      ],
      backgroundColor: theme.colorScheme.surface,
    );
  }
}