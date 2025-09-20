// lib/screens/home/chats_tab.dart
import 'package:alanaya/blocs/chat_list/chat_list_bloc.dart';
import 'package:alanaya/repositories/chat_repository.dart';
import 'package:alanaya/core/api/api_client.dart';
import 'package:alanaya/services/socket_service.dart';
import 'package:alanaya/widgets/user_avatar.dart';
import 'package:alanaya/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    // On fournit le ChatListBloc uniquement à cet onglet et ses enfants.
    // C'est plus efficace que de le fournir globalement.
    return BlocProvider(
      create: (context) => ChatListBloc(
        chatRepository: ChatRepository(
          apiClient: context.read<ApiClient>(),
          socketService: context.read<SocketService>(),
        ),
      )..add(
          ChatListFetched()), // On déclenche le chargement initial des chats.
      child: const ChatsView(),
    );
  }
}

class ChatsView extends StatelessWidget {
  const ChatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Permet à l'utilisateur de rafraîchir la liste en tirant vers le bas.
          context.read<ChatListBloc>().add(ChatListFetched());
        },
        child: BlocBuilder<ChatListBloc, ChatListState>(
          builder: (context, state) {
            switch (state.status) {
              case ChatListStatus.initial:
              case ChatListStatus.loading:
                // Affiche un indicateur de chargement pendant la récupération des données.
                return const Center(child: CircularProgressIndicator());

              case ChatListStatus.failure:
                // Affiche un message d'erreur clair avec un bouton pour réessayer.
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          state.errorMessage ?? 'Une erreur est survenue',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          onPressed: () => context
                              .read<ChatListBloc>()
                              .add(ChatListFetched()),
                          child: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                );

              case ChatListStatus.success:
                if (state.chats.isEmpty) {
                  return const Center(
                      child: Text('Commencez une nouvelle conversation !'));
                }
                // Affiche la liste des conversations une fois chargées.
                return ListView.builder(
                  itemCount: state.chats.length,
                  itemBuilder: (context, index) {
                    final chat = state.chats[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: UserAvatar(
                        name: chat.user?.name ?? chat.groupName ?? '?',
                        imageUrl: chat.user?.profileImage ?? chat.groupImageUrl,
                        radius: 28,
                      ),
                      title: Text(
                        chat.user?.name ?? chat.groupName ?? 'Inconnu',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        chat.lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatTime(chat.lastMessageTime),
                            style: TextStyle(
                              fontSize: 12,
                              color: chat.unreadCount > 0
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.color,
                            ),
                          ),
                          if (chat.unreadCount > 0) ...[
                            const SizedBox(height: 4),
                            CircleAvatar(
                              radius: 10,
                              backgroundColor:
                                  Theme.of(context).colorScheme.primary,
                              child: Text(
                                chat.unreadCount.toString(),
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 10),
                              ),
                            ),
                          ]
                        ],
                      ),
                      onTap: () {
                        // Navigation vers l'écran de chat en passant l'objet `chat`.
                        Navigator.of(context)
                            .pushNamed(AppRouter.chat, arguments: chat);
                      },
                    );
                  },
                );
            }
          },
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);
    if (difference.inDays > 0) return DateFormat('dd/MM/yy').format(time);
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}min';
    return 'maintenant';
  }
}
