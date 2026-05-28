import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  final String fullName;
  final String email;

  const AuthUser({
    required this.fullName,
    required this.email,
  });
}

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _kFullName = 'auth_full_name';
  static const _kEmail = 'auth_email';
  static const _kPassword = 'auth_password';
  static const _kRememberMe = 'auth_remember_me';
  static const _kAccessToken = 'auth_access_token';
  static const _jwtSecret = 'plantcare_pro_local_secret_v1';

  static bool _volatileLoggedIn = false;

  Future<String?> accessToken() async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString(_kAccessToken);
    if (token == null || token.isEmpty) return null;
    return _isTokenValid(token) ? token : null;
  }

  Future<AuthUser?> currentUser() async {
    final sp = await SharedPreferences.getInstance();
    final rememberMe = sp.getBool(_kRememberMe) ?? false;
    final token = sp.getString(_kAccessToken);
    final fullName = sp.getString(_kFullName);
    final email = sp.getString(_kEmail);

    if (token == null || fullName == null || email == null) return null;
    if (!_isTokenValid(token)) return null;
    if (!rememberMe && !_volatileLoggedIn) return null;

    return AuthUser(fullName: fullName, email: email);
  }

  Future<String?> register({
    required String fullName,
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (fullName.trim().isEmpty) return 'Ad soyad gerekli.';
    if (!email.contains('@')) return 'Geçerli e-posta girin.';
    if (password.length < 4) return 'Şifre en az 4 karakter olmalı.';

    final normalizedEmail = email.trim().toLowerCase();
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kFullName, fullName.trim());
    await sp.setString(_kEmail, normalizedEmail);
    await sp.setString(_kPassword, password);
    await sp.setBool(_kRememberMe, rememberMe);
    await sp.setString(
      _kAccessToken,
      _createToken(fullName: fullName.trim(), email: normalizedEmail),
    );
    _volatileLoggedIn = true;
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final sp = await SharedPreferences.getInstance();
    final savedEmail = sp.getString(_kEmail);
    final savedPassword = sp.getString(_kPassword);
    final fullName = sp.getString(_kFullName);

    if (savedEmail == null || savedPassword == null || fullName == null) {
      return 'Önce kayıt olmalısın.';
    }
    if (email.trim().toLowerCase() != savedEmail || password != savedPassword) {
      return 'E-posta veya şifre hatalı.';
    }

    await sp.setBool(_kRememberMe, rememberMe);
    await sp.setString(
      _kAccessToken,
      _createToken(fullName: fullName, email: savedEmail),
    );
    _volatileLoggedIn = true;
    return null;
  }

  Future<void> logout() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kAccessToken);
    _volatileLoggedIn = false;
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    String? newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kFullName, fullName.trim());
    await sp.setString(_kEmail, normalizedEmail);
    if (newPassword != null && newPassword.isNotEmpty) {
      await sp.setString(_kPassword, newPassword);
    }
    await sp.setString(
      _kAccessToken,
      _createToken(fullName: fullName.trim(), email: normalizedEmail),
    );
    _volatileLoggedIn = true;
  }

  String _createToken({
    required String fullName,
    required String email,
  }) {
    final exp = DateTime.now().add(const Duration(days: 30));
    final jwt = JWT(
      {
        'full_name': fullName,
        'email': email,
        'exp': exp.millisecondsSinceEpoch ~/ 1000,
      },
      issuer: 'plantcare-pro',
      subject: email,
    );
    return jwt.sign(SecretKey(_jwtSecret));
  }

  bool _isTokenValid(String token) {
    try {
      JWT.verify(token, SecretKey(_jwtSecret));
      return true;
    } catch (_) {
      return false;
    }
  }
}
