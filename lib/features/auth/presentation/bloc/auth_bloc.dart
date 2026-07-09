import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:recipe_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:recipe_app/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:recipe_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:recipe_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:recipe_app/features/auth/presentation/bloc/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final LogoutUseCase _logoutUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final AuthRepository _authRepository;
  StreamSubscription<bool>? _authStatusSubscription;

  AuthBloc({
    required LoginUseCase loginUseCase,
    required LogoutUseCase logoutUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required AuthRepository authRepository,
  })  : _loginUseCase = loginUseCase,
        _logoutUseCase = logoutUseCase,
        _checkAuthStatusUseCase = checkAuthStatusUseCase,
        _authRepository = authRepository,
        super(AuthInitial()) {
    on<AppStartedEvent>(_onAppStarted);
    on<LoginSubmittedEvent>(_onLoginSubmitted);
    on<LogoutRequestedEvent>(_onLogoutRequested);
    on<AuthStatusChangedEvent>(_onAuthStatusChanged);

    // Listen to repository status updates to handle forced logout (token refresh failure)
    _authStatusSubscription = _authRepository.authStatusStream.listen((isAuthenticated) {
      add(AuthStatusChangedEvent(isAuthenticated));
    });
  }

  Future<void> _onAppStarted(AppStartedEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _checkAuthStatusUseCase.execute();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(const Unauthenticated());
      }
    } catch (_) {
      emit(const Unauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(LoginSubmittedEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final user = await _loginUseCase.execute(event.username, event.password);
      emit(Authenticated(user));
    } catch (failure) {
      emit(Unauthenticated(errorMessage: failure.toString()));
    }
  }

  Future<void> _onLogoutRequested(LogoutRequestedEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    await _logoutUseCase.execute();
    emit(const Unauthenticated());
  }

  Future<void> _onAuthStatusChanged(AuthStatusChangedEvent event, Emitter<AuthState> emit) async {
    if (!event.isAuthenticated) {
      emit(const Unauthenticated(errorMessage: "Session expired. Please login again."));
    } else {
      final user = await _authRepository.getCachedUser();
      if (user != null) {
        emit(Authenticated(user));
      }
    }
  }

  @override
  Future<void> close() {
    _authStatusSubscription?.cancel();
    return super.close();
  }
}
