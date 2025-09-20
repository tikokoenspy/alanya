// lib/blocs/chat_list/chat_list_event.dart
part of 'chat_list_bloc.dart';

abstract class ChatListEvent extends Equatable {
  const ChatListEvent();
  @override
  List<Object> get props => [];
}

class ChatListFetched extends ChatListEvent {}

class _NewMessageReceived extends ChatListEvent {
  final Message message;
  const _NewMessageReceived(this.message);
  @override
  List<Object> get props => [message];
}
