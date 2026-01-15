abstract class AuthEvent {}

class AuthStatus extends AuthEvent {}

class AuthLogout extends AuthEvent {}

class AuthLogin extends AuthEvent {
  final String email, password;
  AuthLogin({required this.email, required this.password});
}

class AuthRegister extends AuthEvent {
  final String email, password, id;
  AuthRegister({required this.email, required this.password, required this.id});
}
