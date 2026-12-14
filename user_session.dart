import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'web_platform_stub.dart'
    if (dart.library.js_interop) 'web_platform_web.dart' as platform;

@immutable
class UserSessionData {
  final String username;
  final String email;
  final String phoneNumber;
  final String roleKey;
  final String token;
  final bool isAuthenticated;

  const UserSessionData({
    this.username = '',
    this.email = '',
    this.phoneNumber = '',
    this.roleKey = 'users',
    this.token = '',
    this.isAuthenticated = false,
  });

  String get displayName {
    if (username.trim().isNotEmpty) return username;
    final emailName = email.split('@').first;
    return emailName.trim().isNotEmpty ? emailName : 'Guest';
  }
}

class UserSession {
  UserSession._();

  static final UserSession instance = UserSession._();

  static const _usernameKey = 'session.username';
  static const _emailKey = 'session.email';
  static const _phoneNumberKey = 'session.phoneNumber';
  static const _roleKey = 'session.role';
  static const _tokenKey = 'session.token';
  static const _authenticatedKey = 'session.authenticated';

  final ValueNotifier<UserSessionData> user =
      ValueNotifier(const UserSessionData());

  Future<void> load() async {
    ApiService.instance.clearToken();
    final preferences = await SharedPreferences.getInstance();

    late final String username;
    late final String email;
    late final String phoneNumber;
    late final String? savedRoleKey;
    late final String token;
    late final bool isAuthenticated;

    if (kIsWeb) {
      final tabUsername = platform.readTabSessionValue(_usernameKey);
      final tabEmail = platform.readTabSessionValue(_emailKey);
      final tabPhoneNumber = platform.readTabSessionValue(_phoneNumberKey);
      final tabRoleKey = platform.readTabSessionValue(_roleKey);
      final tabToken = platform.readTabSessionValue(_tokenKey);
      final tabAuthenticated = platform.readTabSessionValue(_authenticatedKey);

      final hasTabSession = [
        tabUsername,
        tabEmail,
        tabPhoneNumber,
        tabRoleKey,
        tabToken,
        tabAuthenticated,
      ].any((value) => value != null);

      if (hasTabSession) {
        username = tabUsername ?? '';
        email = tabEmail ?? '';
        phoneNumber = tabPhoneNumber ?? '';
        savedRoleKey = tabRoleKey;
        token = tabToken ?? '';
        isAuthenticated = tabAuthenticated == 'true';
      } else {
        username = preferences.getString(_usernameKey) ?? '';
        email = preferences.getString(_emailKey) ?? '';
        phoneNumber = preferences.getString(_phoneNumberKey) ?? '';
        savedRoleKey = preferences.getString(_roleKey);
        token = preferences.getString(_tokenKey) ?? '';

        isAuthenticated = preferences.getBool(_authenticatedKey) ??
            (username.trim().isNotEmpty || email.trim().isNotEmpty);

        if (isAuthenticated) {
          platform.writeTabSessionValue(_usernameKey, username);
          platform.writeTabSessionValue(_emailKey, email);
          platform.writeTabSessionValue(_phoneNumberKey, phoneNumber);
          platform.writeTabSessionValue(
            _roleKey,
            normalizeRoleKey(savedRoleKey),
          );
          platform.writeTabSessionValue(_tokenKey, token);
          platform.writeTabSessionValue(_authenticatedKey, 'true');
        }

        await preferences.remove(_usernameKey);
        await preferences.remove(_emailKey);
        await preferences.remove(_phoneNumberKey);
        await preferences.remove(_roleKey);
        await preferences.remove(_tokenKey);
        await preferences.remove(_authenticatedKey);
      }
    } else {
      username = preferences.getString(_usernameKey) ?? '';
      email = preferences.getString(_emailKey) ?? '';
      phoneNumber = preferences.getString(_phoneNumberKey) ?? '';
      savedRoleKey = preferences.getString(_roleKey);
      token = preferences.getString(_tokenKey) ?? '';

      isAuthenticated = preferences.getBool(_authenticatedKey) ??
          (username.trim().isNotEmpty || email.trim().isNotEmpty);
    }

    final roleKey = normalizeRoleKey(savedRoleKey);

    if (savedRoleKey == 'reporter') {
      if (kIsWeb) {
        platform.writeTabSessionValue(_roleKey, roleKey);
      } else {
        await preferences.setString(_roleKey, roleKey);
      }
    }

    user.value = UserSessionData(
      username: username,
      email: email,
      phoneNumber: phoneNumber,
      roleKey: roleKey,
      token: token,
      isAuthenticated: isAuthenticated,
    );
    if (isAuthenticated) ApiService.instance.setToken(token);
  }

  Future<void> save({
    required String username,
    required String email,
    String phoneNumber = '',
    String? roleKey,
    String? token,
  }) async {
    final normalizedRoleKey = normalizeRoleKey(roleKey ?? user.value.roleKey);
    final savedToken = token ?? user.value.token;

    if (kIsWeb) {
      platform.writeTabSessionValue(_usernameKey, username);
      platform.writeTabSessionValue(_emailKey, email);
      platform.writeTabSessionValue(_phoneNumberKey, phoneNumber);
      platform.writeTabSessionValue(_roleKey, normalizedRoleKey);
      platform.writeTabSessionValue(_tokenKey, savedToken);
      platform.writeTabSessionValue(_authenticatedKey, 'true');
    } else {
      final preferences = await SharedPreferences.getInstance();

      final saved = await preferences.setBool(_authenticatedKey, false) &&
          await preferences.setString(_usernameKey, username) &&
          await preferences.setString(_emailKey, email) &&
          await preferences.setString(_phoneNumberKey, phoneNumber) &&
          await preferences.setString(_roleKey, normalizedRoleKey) &&
          await preferences.setString(_tokenKey, savedToken) &&
          await preferences.setBool(_authenticatedKey, true);
      if (!saved) {
        ApiService.instance.clearToken();
        throw StateError('The user session could not be saved.');
      }
    }

    ApiService.instance.setToken(savedToken);
    user.value = UserSessionData(
      username: username,
      email: email,
      phoneNumber: phoneNumber,
      roleKey: normalizedRoleKey,
      token: savedToken,
      isAuthenticated: true,
    );
  }

  Future<void> clear() async {
    ApiService.instance.logout();
    try {
      if (kIsWeb) {
        platform.removeTabSessionValue(_usernameKey);
        platform.removeTabSessionValue(_emailKey);
        platform.removeTabSessionValue(_phoneNumberKey);
        platform.removeTabSessionValue(_roleKey);
        platform.removeTabSessionValue(_tokenKey);
        platform.removeTabSessionValue(_authenticatedKey);
      } else {
        final preferences = await SharedPreferences.getInstance();

        await preferences.setBool(_authenticatedKey, false);
        await preferences.remove(_usernameKey);
        await preferences.remove(_emailKey);
        await preferences.remove(_phoneNumberKey);
        await preferences.remove(_roleKey);
        await preferences.remove(_tokenKey);
        await preferences.remove(_authenticatedKey);
      }
    } finally {
      user.value = const UserSessionData();
    }
  }
}

String normalizeRoleKey(String? roleKey) {
  switch (roleKey?.trim().toUpperCase()) {
    case 'USER':
    case 'USERS':
    case 'REPORTER':
      return 'users';
    case 'ORGANIZATION':
      return 'organization';
    case 'ADMIN':
      return 'admin';
    default:
      return 'users';
  }
}
