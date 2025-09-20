part of 'auth_bloc.dart';
enum AuthStatusValue { unknown, authenticated, unauthenticated }
class AuthState extends Equatable {
  final AuthStatusValue status;
  final User? user;
  final bool isNewUser;
  const AuthState({this.status = AuthStatusValue.unknown, this.user, this.isNewUser = false});
  const AuthState.unknown() : this();
  const AuthState.authenticated(User user, {bool isNewUser = false}) : this(status: AuthStatusValue.authenticated, user: user, isNewUser: isNewUser);
  const AuthState.unauthenticated() : this(status: AuthStatusValue.unauthenticated);
  @override
  List<Object?> get props => [status, user, isNewUser];
}
