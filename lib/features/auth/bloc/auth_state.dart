import 'package:to_do_app/features/auth/data/models/user_model.dart';

abstract class AuthState {}

class AuthInit extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAllowed extends AuthState {
  final UserModel user;

  AuthAllowed({required this.user});
}

class AuthDenied extends AuthState {}

class AuthError extends AuthState {
  final String error;

  AuthError({required this.error});
}
