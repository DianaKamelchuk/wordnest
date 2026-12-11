import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  static const _usersKey = 'users_v1';
  static const _sessionKey = 'session_v1';

  String? currentEmail;
  String? currentName;
  bool loading = true;

  bool get isLoggedIn => currentEmail != null;

  String _norm(String email) => email.trim().toLowerCase();

  String _hash(String email, String password) =>
      sha256.convert(utf8.encode('$email:$password')).toString();

  Map<String, dynamic> _readUsers(SharedPreferences p) {
    final raw = p.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> _writeUsers(SharedPreferences p, Map<String, dynamic> users) =>
      p.setString(_usersKey, jsonEncode(users));

  Future<void> _startSession(
      SharedPreferences p,
      String email,
      String name,
      ) async {
    await p.setString(_sessionKey, email);
    currentEmail = email;
    currentName = name;
    notifyListeners();
  }

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    final email = p.getString(_sessionKey);
    final users = _readUsers(p);
    if (email != null && users.containsKey(email)) {
      currentEmail = email;
      currentName = (users[email] as Map)['name'] as String;
    }
    loading = false;
    notifyListeners();
  }

  /// Повертає текст помилки або null, якщо все добре.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final p = await SharedPreferences.getInstance();
    final users = _readUsers(p);
    final key = _norm(email);
    if (users.containsKey(key)) return 'Акаунт з таким email уже існує';

    users[key] = {'name': name.trim(), 'hash': _hash(key, password)};
    await _writeUsers(p, users);
    await _startSession(p, key, name.trim());
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final p = await SharedPreferences.getInstance();
    final users = _readUsers(p);
    final key = _norm(email);
    final u = users[key] as Map?;
    if (u == null || u['hash'] != _hash(key, password)) {
      return 'Невірний email або пароль';
    }
    await _startSession(p, key, u['name'] as String);
    return null;
  }

  Future<bool> userExists(String email) async {
    final p = await SharedPreferences.getInstance();
    return _readUsers(p).containsKey(_norm(email));
  }

  Future<void> resetPassword(String email, String newPassword) async {
    final p = await SharedPreferences.getInstance();
    final users = _readUsers(p);
    final key = _norm(email);
    final u = users[key] as Map?;
    if (u == null) return;
    users[key] = {'name': u['name'], 'hash': _hash(key, newPassword)};
    await _writeUsers(p, users);
  }

  Future<void> logout() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_sessionKey);
    currentEmail = null;
    currentName = null;
    notifyListeners();
  }
}