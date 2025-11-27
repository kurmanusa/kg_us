import 'auth_state.dart';

class AuthService {
  static final AuthService instance = AuthService._();

  AuthService._();

  AuthState get state => AuthState.instance;

  Future<void> login({
    required String email,
    required String password,
    String name = '',
    String userState = 'CA',
  }) async {
    await state.loginMock(email: email, password: password, name: name, state: userState);
  }

  Future<void> register({
    required String email,
    required String name,
    required String password,
    String userState = 'CA',
  }) async {
    await state.registerMock(email: email, name: name, password: password, state: userState);
  }

  Future<void> logout() async {
    await state.logout();
  }
}
