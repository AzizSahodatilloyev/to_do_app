import 'package:hive/hive.dart';
import 'package:to_do_app/features/auth/data/models/user_model.dart';

class AuthRepo {
  static const String _usersBox = 'registered_users_box';
  static const String _sessionBox = '';

  Future<void> register(String email, String password, String id) async {
    final box = await Hive.openBox<UserModel>(_usersBox);
    if (box.containsKey(email)) throw Exception('Email already exists');
    await box.put(email, UserModel(id: id, email: email, password: password));
  }

  Future<UserModel> login(String email, String password) async {
    final box = await Hive.openBox<UserModel>(_usersBox);
    final user = box.get(email);

    if (user != null && user.password == password) {
      final session = await Hive.openBox(_sessionBox);

      final sessionUser = UserModel(
        id: user.id,
        email: user.email,
        password: user.password,
      );

      await session.put('current_user', sessionUser);
      return sessionUser;
    }
    throw Exception('Invalid email or password');
  }

  Future<UserModel?> getCurrentUser() async {
    final session = await Hive.openBox(_sessionBox);
    return session.get('current_user');
  }

  Future<void> logout() async {
    final session = await Hive.openBox(_sessionBox);
    await session.clear();
  }
}
