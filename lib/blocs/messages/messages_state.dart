// lib/blocs/messages/messages_state.dart
part of 'messages_bloc.dart';

enum MessagesStatus { initial, loading, success, failure }

class MessagesState extends Equatable {
  final MessagesStatus status;
  final List<Message> messages;
  final String? errorMessage;

  const MessagesState({
    this.status = MessagesStatus.initial,
    this.messages = const <Message>[],
    this.errorMessage,
  });

  MessagesState copyWith({
    MessagesStatus? status,
    List<Message>? messages,
    String? errorMessage,
  }) {
    return MessagesState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, messages, errorMessage];
}
