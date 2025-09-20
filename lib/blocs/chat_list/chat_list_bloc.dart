// lib/blocs/chat_list/chat_list_bloc.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:alanaya/models/chat_item.dart';
import 'package:alanaya/models/message.dart';
import 'package:alanaya/repositories/chat_repository.dart';

part 'chat_list_event.dart';
part 'chat_list_state.dart';

class ChatListBloc extends Bloc<ChatListEvent, ChatListState> {
  final ChatRepository _chatRepository;
  StreamSubscription<Message>? _messageSubscription;

  ChatListBloc({required ChatRepository chatRepository})
      : _chatRepository = chatRepository,
        super(const ChatListState()) {
    on<ChatListFetched>(_onChatListFetched);
    on<_NewMessageReceived>(_onNewMessageReceived);

    _messageSubscription = _chatRepository.onNewMessage.listen(
      (message) => add(_NewMessageReceived(message)),
    );
  }

  Future<void> _onChatListFetched(
    ChatListFetched event,
    Emitter<ChatListState> emit,
  ) async {
    emit(state.copyWith(status: ChatListStatus.loading));
    try {
      final chats = await _chatRepository.fetchChats();
      emit(state.copyWith(status: ChatListStatus.success, chats: chats));
    } catch (e) {
      emit(state.copyWith(
          status: ChatListStatus.failure, errorMessage: e.toString()));
    }
  }

  void _onNewMessageReceived(
    _NewMessageReceived event,
    Emitter<ChatListState> emit,
  ) {
    // Logique pour mettre à jour la liste existante sans refaire d'appel API
    // ...
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    _chatRepository.dispose();
    return super.close();
  }
}
