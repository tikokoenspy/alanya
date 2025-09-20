// lib/blocs/auth/auth_event.dart
part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthAppStarted extends AuthEvent {}

class AuthUserChanged extends AuthEvent {
  final AuthStatus authStatus;
  const AuthUserChanged(this.authStatus);
  @override
  List<Object?> get props => [authStatus];
}

class AuthSignOutRequested extends AuthEvent {}
