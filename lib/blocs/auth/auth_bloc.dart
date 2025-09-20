import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../models/user.dart';
import '../../repositories/auth_repository.dart';
part 'auth_event.dart';
part 'auth_state.dart';
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<AuthStatus>? _authStatusSubscription;
  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState.unknown()) {
    _authStatusSubscription = _authRepository.status.listen((status) => add(AuthUserChanged(status)));
    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }
  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.authStatus.user != null) {
      emit(AuthState.authenticated(event.authStatus.user!, isNewUser: event.authStatus.isNewUser));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }
  void _onSignOutRequested(AuthSignOutRequested event, Emitter<AuthState> emit) {
    _authRepository.signOut();
  }
  @override
  Future<void> close() {
    _authStatusSubscription?.cancel();
    return super.close();
  }
}
