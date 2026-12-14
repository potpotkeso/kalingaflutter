import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppNotification {
  final String id;
  final String recipientId;
  final String title;
  final String body;
  final String kind;
  final DateTime createdAt;
  final bool read;

  const AppNotification({
    required this.id,
    required this.recipientId,
    required this.title,
    required this.body,
    required this.kind,
    required this.createdAt,
    this.read = false,
  });

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        recipientId: recipientId,
        title: title,
        body: body,
        kind: kind,
        createdAt: createdAt,
        read: read ?? this.read,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'recipientId': recipientId,
        'title': title,
        'body': body,
        'kind': kind,
        'createdAt': createdAt.toIso8601String(),
        'read': read,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String? ?? '',
        recipientId: json['recipientId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        kind: json['kind'] as String? ?? 'Updates',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        read: json['read'] as bool? ?? false,
      );
}

class NotificationRepository extends ChangeNotifier {
  NotificationRepository._();

  static final instance = NotificationRepository._();
  static const _key = 'appNotifications';
  List<AppNotification> _notifications = [];

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  Future<List<AppNotification>> loadFor(String recipientId) async =>
      (await loadAll())
          .where((notification) => notification.recipientId == recipientId)
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<List<AppNotification>> loadAll() async {
    final notifications = await _readAll();
    _publishNotifications(notifications);
    return _notifications.toList();
  }

  Future<AppNotification> create({
    String? id,
    required String recipientId,
    required String title,
    required String body,
    required String kind,
  }) async {
    final notifications = await loadAll();
    if (id != null) {
      final existing = notifications.where((item) => item.id == id).firstOrNull;
      if (existing != null) return existing;
    }
    final notification = AppNotification(
      id: id ?? '${DateTime.now().microsecondsSinceEpoch}',
      recipientId: recipientId,
      title: title,
      body: body,
      kind: kind,
      createdAt: DateTime.now(),
    );
    notifications.add(notification);
    await _saveAll(notifications);
    return notification;
  }

  Future<void> markAllRead(String recipientId) async {
    final notifications = await loadAll();
    await _saveAll(notifications
        .map((item) =>
            item.recipientId == recipientId ? item.copyWith(read: true) : item)
        .toList());
  }

  Future<void> removeById(String id) async {
    final notifications = await loadAll();
    final remaining =
        notifications.where((notification) => notification.id != id).toList();
    if (remaining.length != notifications.length) {
      await _saveAll(remaining);
    }
  }

  Future<List<AppNotification>> _readAll() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return [];
    final records = jsonDecode(saved);
    if (records is! List) return [];
    return records
        .whereType<Map>()
        .map((record) =>
            AppNotification.fromJson(Map<String, dynamic>.from(record)))
        .toList();
  }

  Future<void> _saveAll(List<AppNotification> notifications) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode(notifications.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw StateError('The notifications could not be saved.');
    _publishNotifications(notifications);
  }

  void _publishNotifications(List<AppNotification> notifications) {
    _notifications = notifications.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }
}
