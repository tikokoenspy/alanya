// lib/blocs/auth/auth_state.dart
part of 'auth_bloc.dart';

enum AuthStatusValue { unknown, authenticated, unauthenticated }

class AuthState extends Equatable {
  final AuthStatusValue status;
  final User? user;

  const AuthState({this.status = AuthStatusValue.unknown, this.user});

  const AuthState.unknown() : this();

  const AuthState.authenticated(User user)
      : this(status: AuthStatusValue.authenticated, user: user);

  const AuthState.unauthenticated()
      : this(status: AuthStatusValue.unauthenticated, user: null);

  @override
  List<Object?> get props => [status, user];
}
