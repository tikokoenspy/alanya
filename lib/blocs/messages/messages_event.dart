// lib/blocs/messages/messages_event.dart
part of 'messages_bloc.dart';

abstract class MessagesEvent extends Equatable {
  const MessagesEvent();
  @override
  List<Object> get props => [];
}

class MessagesFetched extends MessagesEvent {}

class MessageSent extends MessagesEvent {
  final String content;
  const MessageSent(this.content);
  @override
  List<Object> get props => [content];
}

class _MessageReceived extends MessagesEvent {
  final Message message;
  const _MessageReceived(this.message);
  @override
  List<Object> get props => [message];
}
