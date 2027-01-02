import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/domain/usecase/login_use_case.dart';
import 'package:news_app/feature/auth/domain/usecase/logout_use_case.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_event.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.loginUseCase, required this.logoutUseCase})
    : super(const AuthInitial()) {
    on<LoginEvent>(_loginEvent);
    on<LogoutEvent>(_logoutEvent);
  }

  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;

  FutureOr<void> _loginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      final result = await loginUseCase.call(event.login, event.password);
      if (result) {
        emit(const AuthSuccess(true));
      } else {
        emit(const AuthFailure('Авторизация не пройдена'));
      }
    } catch (e) {
      emit(const AuthFailure('Авторизация не пройдена'));
    }
  }

  FutureOr<void> _logoutEvent(
    LogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());
    try {
      await logoutUseCase.call();
      emit(const LogoutSuccess());
    } catch (e) {
      emit(const AuthFailure('Не удалось выйти. Попробуйте ещё раз.'));
    }
  }
}
