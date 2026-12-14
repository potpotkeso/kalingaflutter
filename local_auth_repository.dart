import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_repository.dart';
import 'organization_repository.dart';

class LocalAuthAccount {
  final String username;
  final String email;
  final String roleKey;
  final String status;
  final DateTime? createdAt;

  const LocalAuthAccount({
    required this.username,
    required this.email,
    required this.roleKey,
    this.status = 'Approved',
    this.createdAt,
  });
}

class LocalAuthException implements Exception {
  final String message;

  const LocalAuthException(this.message);

  @override
  String toString() => message;
}

class LocalAuthRepository extends ChangeNotifier {
  LocalAuthRepository._();

  static final instance = LocalAuthRepository._();
  static const _accountsKey = 'localAuth.accounts';
  List<Map<String, dynamic>> _accounts = [];
  bool _hasLoaded = false;

  List<LocalAuthAccount> get registeredUsers => _toRegisteredUsers(_accounts);
  bool get hasLoaded => _hasLoaded;

  Future<void> recordRegisteredUser({
    required String username,
    required String email,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = await _loadAccounts();
    if (accounts.any((account) =>
        (account['email'] as String).toLowerCase() == normalizedEmail)) {
      throw const LocalAuthException(
          'An account already exists with this email.');
    }
    if (await RescueOrganizationRepository.instance
            .findByEmail(normalizedEmail) !=
        null) {
      throw const LocalAuthException(
          'An account already exists with this email.');
    }

    accounts.add({
      'username': username.trim(),
      'email': normalizedEmail,
      'role': 'users',
      'createdAt': DateTime.now().toIso8601String(),
    });
    await _saveAccounts(accounts);
    await NotificationRepository.instance.create(
      recipientId: 'admin',
      title: 'New user account',
      body: '${username.trim()} created an account.',
      kind: 'Users',
    );
  }

  Future<List<LocalAuthAccount>> loadRegisteredUsers() async =>
      _toRegisteredUsers(await _loadAccounts());

  List<LocalAuthAccount> _toRegisteredUsers(
          List<Map<String, dynamic>> accounts) =>
      accounts
          .where((account) => account['role'] == 'users')
          .map((account) => LocalAuthAccount(
                username: account['username'] as String? ?? '',
                email: account['email'] as String? ?? '',
                roleKey: account['role'] as String? ?? 'users',
                createdAt:
                    DateTime.tryParse(account['createdAt'] as String? ?? ''),
              ))
          .toList()
        ..sort((a, b) => (b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0)));

  Future<List<Map<String, dynamic>>> _loadAccounts() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_accountsKey);
    final decoded = saved == null ? null : jsonDecode(saved);
    final accounts = decoded is List
        ? decoded
            .whereType<Map>()
            .map((record) => {
                  'username': record['username'] as String? ?? '',
                  'email': record['email'] as String? ?? '',
                  'role': record['role'] as String? ?? 'users',
                  'createdAt': record['createdAt'] as String? ?? '',
                })
            .where((account) =>
                account['email'] is String &&
                (account['email'] as String).isNotEmpty &&
                account['username'] is String)
            .toList()
        : <Map<String, dynamic>>[];
    final containsPlaintextPasswords = decoded is List &&
        decoded
            .whereType<Map>()
            .any((record) => record.containsKey('password'));
    if (containsPlaintextPasswords) {
      final migrated = await preferences.setString(
        _accountsKey,
        jsonEncode(accounts),
      );
      if (!migrated) {
        throw const LocalAuthException(
          'Could not remove old local credentials from storage.',
        );
      }
    }
    _publishAccounts(accounts);
    return accounts;
  }

  Future<void> _saveAccounts(List<Map<String, dynamic>> accounts) async {
    final preferences = await SharedPreferences.getInstance();
    final safeAccounts = accounts
        .map((account) => <String, dynamic>{
              'username': account['username'] as String? ?? '',
              'email': account['email'] as String? ?? '',
              'role': account['role'] as String? ?? 'users',
              'createdAt': account['createdAt'] as String? ?? '',
            })
        .toList();
    final saved =
        await preferences.setString(_accountsKey, jsonEncode(safeAccounts));
    if (!saved) {
      throw const LocalAuthException('The account could not be saved.');
    }
    _publishAccounts(safeAccounts);
  }

  void _publishAccounts(List<Map<String, dynamic>> accounts) {
    _accounts =
        accounts.map((account) => Map<String, dynamic>.from(account)).toList();
    _hasLoaded = true;
    notifyListeners();
  }
}
