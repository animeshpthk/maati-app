import 'dart:convert';
import 'package:app_villagertracker/models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorage {
  AuthStorage._privateConstructor();
  static final AuthStorage instance = AuthStorage._privateConstructor();

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Keys
  static const _accessTokenKey = 'accessToken';
  static const _userKey = 'user';

  // ----------------------------
  // Access Token
  // ----------------------------
  Future<void> setAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
  }

  Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  // ----------------------------
  // User Object
  // ----------------------------
  Future<void> setUser(User user) async {
    final jsonString = jsonEncode(user.toJson());
    await _storage.write(key: _userKey, value: jsonString);
  }

  Future<User?> getUser() async {
    final jsonString = await _storage.read(key: _userKey);
    if (jsonString == null) return null;
    final Map<String, dynamic> userMap = jsonDecode(jsonString);
    return User.fromJson(userMap);
  }

  // ----------------------------
  // Clear All
  // ----------------------------
  Future<void> clearAll() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userKey);
  }
}
