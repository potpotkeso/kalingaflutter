import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class AuditLogEntry {
  final String id;
  final String actor;
  final String action;
  final String target;
  final String details;
  final DateTime createdAt;

  const AuditLogEntry({
    required this.id,
    required this.actor,
    required this.action,
    required this.target,
    required this.details,
    required this.createdAt,
  });

  Map<String, Object?> toJson() => {
        'id': id,
        'actor': actor,
        'action': action,
        'target': target,
        'details': details,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => AuditLogEntry(
        id: json['id'] as String? ?? '',
        actor: json['actor'] as String? ?? '',
        action: json['action'] as String? ?? '',
        target: json['target'] as String? ?? '',
        details: json['details'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class AuditLogRepository {
  AuditLogRepository._();

  static final instance = AuditLogRepository._();
  static const _key = 'adminAuditLogs';

  Future<List<AuditLogEntry>> loadAll() async =>
      (await _readAll())..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Future<void> record({
    required String actor,
    required String action,
    required String target,
    required String details,
  }) async {
    final entries = await _readAll();
    entries.add(AuditLogEntry(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      actor: actor,
      action: action,
      target: target,
      details: details,
      createdAt: DateTime.now(),
    ));
    await _saveAll(entries);
  }

  Future<List<AuditLogEntry>> _readAll() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return [];
    final records = jsonDecode(saved);
    if (records is! List) return [];
    return records
        .whereType<Map>()
        .map((record) =>
            AuditLogEntry.fromJson(Map<String, dynamic>.from(record)))
        .toList();
  }

  Future<void> _saveAll(List<AuditLogEntry> entries) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode(entries.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) throw StateError('The audit log could not be saved.');
  }
}
