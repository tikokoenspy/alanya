// lib/screens/chat/chat_screen.dart
import 'package:alanaya/blocs/auth/auth_bloc.dart';
import 'package:alanaya/blocs/messages/messages_bloc.dart';
import 'package:alanaya/models/chat_item.dart';
import 'package:alanaya/repositories/chat_repository.dart';
import 'package:alanaya/core/api/api_client.dart';
import 'package:alanaya/services/socket_service.dart';
import 'package:alanaya/widgets/chat_bubble.dart';
import 'package:alanaya/widgets/message_input_bar.dart';
import 'package:alanaya/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatScreen extends StatelessWidget {
  final ChatItem chatItem;
  const ChatScreen({super.key, required this.chatItem});

  @override
  Widget build(BuildContext context) {
    final authUser = context.read<AuthBloc>().state.user;
    if (authUser == null) {
      // Sécurité : si l'utilisateur n'est pas authentifié, on ne peut pas ouvrir de chat.
      return const Scaffold(
          body: Center(child: Text("Erreur: Utilisateur non authentifié.")));
    }

    return BlocProvider(
      create: (context) => MessagesBloc(
        chatRepository:
            RepositoryProvider.of<ChatRepository>(context, listen: false) ??
                ChatRepository(
                  apiClient: context.read<ApiClient>(),
                  socketService: context.read<SocketService>(),
                ),
        otherUserId: chatItem.user!.id, // Important pour savoir à qui on parle
        currentUserId:
            authUser.id, // Important pour savoir qui envoie les messages
      )..add(MessagesFetched()), // On charge l'historique des messages
      child: ChatView(chatItem: chatItem),
    );
  }
}

class ChatView extends StatelessWidget {
  final ChatItem chatItem;
  const ChatView({super.key, required this.chatItem});

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.read<AuthBloc>().state.user!.id;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            UserAvatar(
                name: chatItem.user!.name,
                imageUrl: chatItem.user!.profileImage,
                radius: 20),
            const SizedBox(width: 12),
            Text(chatItem.user!.name),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<MessagesBloc, MessagesState>(
              builder: (context, state) {
                if (state.status == MessagesStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.status == MessagesStatus.failure) {
                  return Center(
                      child: Text(state.errorMessage ??
                          "Erreur de chargement des messages"));
                }
                if (state.messages.isEmpty) {
                  return const Center(child: Text("Dites bonjour !"));
                }
                return ListView.builder(
                  reverse: true, // Affiche les messages du bas vers le haut
                  padding: const EdgeInsets.all(8.0),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    final message = state.messages[index];
                    return ChatBubble(
                      message: message,
                      isMe: message.senderId == currentUserId,
                    );
                  },
                );
              },
            ),
          ),
          MessageInputBar(
            onSend: (content) {
              // On envoie un événement au BLoC pour qu'il gère l'envoi.
              context.read<MessagesBloc>().add(MessageSent(content));
            },
          ),
        ],
      ),
    );
  }
}
