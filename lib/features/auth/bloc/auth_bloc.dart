import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:to_do_app/features/auth/bloc/auth_event.dart';
import 'package:to_do_app/features/auth/bloc/auth_state.dart';
import 'package:to_do_app/features/auth/data/repositories/auth_repo.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepo authRepo;
  AuthBloc(this.authRepo) : super(AuthInit()) {
    on<AuthStatus>((event, emit) async {
      final user = await authRepo.getCurrentUser();
      user != null ? emit(AuthAllowed(user: user)) : emit(AuthDenied());
    });
    on<AuthRegister>((event, emit) async {
      emit(AuthLoading());
      try {
        await authRepo.register(event.email, event.password, event.id);
        final user = await authRepo.login(event.email, event.password);
        emit(AuthAllowed(user: user));
      } catch (e) {
        emit(AuthError(error: e.toString()));
      }
    });
    on<AuthLogin>((event, emit) async {
      emit(AuthLoading());
      try {
        final user = await authRepo.login(event.email, event.password);
        debugPrint("user id ${user.id}");
        emit(AuthAllowed(user: user));
      } catch (e) {
        emit(AuthError(error: e.toString()));
      }
    });
    on<AuthLogout>((event, emit) async {
      await authRepo.logout();
      emit(AuthDenied());
    });
  }
}
