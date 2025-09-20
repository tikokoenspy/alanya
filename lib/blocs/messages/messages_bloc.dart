// lib/blocs/messages/messages_bloc.dart
import 'dart:async';
import 'package:alanaya/models/message.dart';
import 'package:alanaya/repositories/chat_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

part 'messages_event.dart';
part 'messages_state.dart';

class MessagesBloc extends Bloc<MessagesEvent, MessagesState> {
  final ChatRepository _chatRepository;
  final String _otherUserId;
  final String _currentUserId;
  StreamSubscription<Message>? _messageSubscription;

  MessagesBloc({
    required ChatRepository chatRepository,
    required String otherUserId,
    required String currentUserId,
  })  : _chatRepository = chatRepository,
        _otherUserId = otherUserId,
        _currentUserId = currentUserId,
        super(const MessagesState()) {
    on<MessagesFetched>(_onMessagesFetched);
    on<MessageSent>(_onMessageSent);
    on<_MessageReceived>(_onMessageReceived);

    _messageSubscription = _chatRepository.onNewMessage.listen((message) {
      if (message.senderId == _otherUserId) {
        add(_MessageReceived(message));
      }
    });
  }

  Future<void> _onMessagesFetched(
    MessagesFetched event,
    Emitter<MessagesState> emit,
  ) async {
    emit(state.copyWith(status: MessagesStatus.loading));
    try {
      final messages = await _chatRepository.fetchMessages(_otherUserId);
      emit(state.copyWith(status: MessagesStatus.success, messages: messages));
    } catch (e) {
      emit(state.copyWith(
          status: MessagesStatus.failure, errorMessage: e.toString()));
    }
  }

  void _onMessageSent(
    MessageSent event,
    Emitter<MessagesState> emit,
  ) {
    if (event.content.trim().isEmpty) return;

    final tempMessage = Message(
      id: const Uuid().v4(),
      senderId: _currentUserId,
      recipientId: _otherUserId,
      content: event.content.trim(),
      timestamp: DateTime.now(),
      status: MessageStatus.sending,
    );

    emit(state.copyWith(
      messages: [tempMessage, ...state.messages],
      status: MessagesStatus.success,
    ));

    _chatRepository.sendMessage(_otherUserId, tempMessage);
  }

  void _onMessageReceived(
    _MessageReceived event,
    Emitter<MessagesState> emit,
  ) {
    emit(state.copyWith(
      status: MessagesStatus.success,
      messages: [event.message, ...state.messages],
    ));
  }

  @override
  Future<void> close() {
    _messageSubscription?.cancel();
    return super.close();
  }
}
