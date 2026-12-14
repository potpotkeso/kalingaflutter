import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RescueAnnouncement {
  final String id;
  final String organizationId;
  final String organizationName;
  final String title;
  final String type;
  final String message;
  final DateTime createdAt;
  final bool archived;

  const RescueAnnouncement({
    required this.id,
    required this.organizationId,
    required this.organizationName,
    required this.title,
    required this.type,
    required this.message,
    required this.createdAt,
    this.archived = false,
  });

  RescueAnnouncement copyWith({
    String? title,
    String? type,
    String? message,
    bool? archived,
  }) =>
      RescueAnnouncement(
        id: id,
        organizationId: organizationId,
        organizationName: organizationName,
        title: title ?? this.title,
        type: type ?? this.type,
        message: message ?? this.message,
        createdAt: createdAt,
        archived: archived ?? this.archived,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'organizationId': organizationId,
        'organizationName': organizationName,
        'title': title,
        'type': type,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'archived': archived,
      };

  factory RescueAnnouncement.fromJson(Map<String, dynamic> json) =>
      RescueAnnouncement(
        id: json['id'] as String? ?? '',
        organizationId: json['organizationId'] as String? ?? '',
        organizationName: json['organizationName'] as String? ?? '',
        title: json['title'] as String? ?? '',
        type: json['type'] as String? ?? 'Update',
        message: json['message'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        archived: json['archived'] as bool? ?? false,
      );
}

class RescueAnnouncementRepository extends ChangeNotifier {
  RescueAnnouncementRepository._();

  static final instance = RescueAnnouncementRepository._();
  static const _key = 'rescueAnnouncements';
  List<RescueAnnouncement> _announcements = [];

  List<RescueAnnouncement> get announcements =>
      List.unmodifiable(_announcements);

  Future<List<RescueAnnouncement>> loadAll() async {
    final announcements = await _readAll();
    _publishAnnouncements(announcements);
    return _announcements.toList();
  }

  Future<List<RescueAnnouncement>> loadActive() async => (await loadAll())
      .where((announcement) => !announcement.archived)
      .toList();

  Future<List<RescueAnnouncement>> loadForOrganization(
    String organizationId, {
    bool includeArchived = true,
  }) async =>
      (await loadAll())
          .where((announcement) =>
              announcement.organizationId == organizationId &&
              (includeArchived || !announcement.archived))
          .toList();

  Future<RescueAnnouncement> create({
    required String organizationId,
    required String organizationName,
    required String title,
    required String type,
    required String message,
  }) async {
    final announcements = await loadAll();
    final announcement = RescueAnnouncement(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      organizationId: organizationId,
      organizationName: organizationName,
      title: title.trim(),
      type: type,
      message: message.trim(),
      createdAt: DateTime.now(),
    );
    announcements.add(announcement);
    await _saveAll(announcements);
    return announcement;
  }

  Future<void> update(RescueAnnouncement updated) async {
    final announcements = await loadAll();
    final index = announcements.indexWhere((item) => item.id == updated.id);
    if (index < 0) throw StateError('The announcement was not found.');
    announcements[index] = updated;
    await _saveAll(announcements);
  }

  Future<List<RescueAnnouncement>> _readAll() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return [];
    final records = jsonDecode(saved);
    if (records is! List) return [];
    return records
        .whereType<Map>()
        .map((record) =>
            RescueAnnouncement.fromJson(Map<String, dynamic>.from(record)))
        .toList();
  }

  Future<void> _saveAll(List<RescueAnnouncement> announcements) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode(announcements.map((item) => item.toJson()).toList()),
    );
    if (!saved) throw StateError('The announcements could not be saved.');
    _publishAnnouncements(announcements);
  }

  void _publishAnnouncements(List<RescueAnnouncement> announcements) {
    _announcements = announcements.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }
}
