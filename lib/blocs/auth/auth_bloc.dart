// lib/blocs/auth/auth_bloc.dart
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
    on<AuthAppStarted>(_onAppStarted);
    on<AuthUserChanged>(_onUserChanged);
    on<AuthSignOutRequested>(_onSignOutRequested);

    _authStatusSubscription = _authRepository.status.listen(
      (status) => add(AuthUserChanged(status)),
    );
  }

  void _onAppStarted(AuthAppStarted event, Emitter<AuthState> emit) async {
    await _authRepository.checkAuthStatus();
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.authStatus.user != null) {
      emit(AuthState.authenticated(event.authStatus.user!));
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  void _onSignOutRequested(
      AuthSignOutRequested event, Emitter<AuthState> emit) {
    _authRepository.signOut();
  }

  @override
  Future<void> close() {
    _authStatusSubscription?.cancel();
    _authRepository.dispose();
    return super.close();
  }
}
