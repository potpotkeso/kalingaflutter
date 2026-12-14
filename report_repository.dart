import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'organization_repository.dart';
import 'notification_repository.dart';
import 'web_platform_stub.dart'
    if (dart.library.js_interop) 'web_platform_web.dart' as platform;
import 'audit_log_repository.dart';
import 'user_session.dart';

class ReportStorageException implements Exception {
  final String message;

  const ReportStorageException(this.message);

  @override
  String toString() => message;
}

class ReportOperationResult {
  final bool succeeded;
  final String message;

  const ReportOperationResult.success([this.message = '']) : succeeded = true;
  const ReportOperationResult.failure(this.message) : succeeded = false;

  bool get isSuccess => succeeded;
}

enum ReportAcceptanceResult {
  accepted,
  alreadyAccepted,
  notFound,
  organizationNotEligible,
  backendUnsupported,
}

class ReportReleaseRecord {
  final String releasedBy;
  final String reason;
  final DateTime releasedAt;

  const ReportReleaseRecord({
    required this.releasedBy,
    required this.reason,
    required this.releasedAt,
  });

  Map<String, Object?> toJson() => {
        'releasedBy': releasedBy,
        'reason': reason,
        'releasedAt': releasedAt.toIso8601String(),
      };

  factory ReportReleaseRecord.fromJson(Map<String, dynamic> json) =>
      ReportReleaseRecord(
        releasedBy: json['releasedBy'] as String? ??
            json['organizationId'] as String? ??
            '',
        reason: json['reason'] as String? ?? '',
        releasedAt: DateTime.tryParse(json['releasedAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class ReportDeclineRecord {
  final String declinedBy;
  final String reason;
  final DateTime declinedAt;

  const ReportDeclineRecord({
    required this.declinedBy,
    required this.reason,
    required this.declinedAt,
  });

  Map<String, Object?> toJson() => {
        'declinedBy': declinedBy,
        'reason': reason,
        'declinedAt': declinedAt.toIso8601String(),
      };

  factory ReportDeclineRecord.fromJson(Map<String, dynamic> json) =>
      ReportDeclineRecord(
        declinedBy: json['declinedBy'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        declinedAt: DateTime.tryParse(json['declinedAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
      );
}

class ReportStatusHistoryEntry {
  final String fromStatus;
  final String toStatus;
  final String changedBy;
  final DateTime changedAt;
  final bool isUndo;
  final bool undone;
  final DateTime? undoOf;

  const ReportStatusHistoryEntry({
    required this.fromStatus,
    required this.toStatus,
    required this.changedBy,
    required this.changedAt,
    this.isUndo = false,
    this.undone = false,
    this.undoOf,
  });

  ReportStatusHistoryEntry copyWith({bool? undone}) => ReportStatusHistoryEntry(
        fromStatus: fromStatus,
        toStatus: toStatus,
        changedBy: changedBy,
        changedAt: changedAt,
        isUndo: isUndo,
        undone: undone ?? this.undone,
        undoOf: undoOf,
      );

  Map<String, Object?> toJson() => {
        'fromStatus': fromStatus,
        'toStatus': toStatus,
        'changedBy': changedBy,
        'changedAt': changedAt.toIso8601String(),
        'isUndo': isUndo,
        'undone': undone,
        'undoOf': undoOf?.toIso8601String(),
      };

  factory ReportStatusHistoryEntry.fromJson(Map<String, dynamic> json) =>
      ReportStatusHistoryEntry(
        fromStatus: json['fromStatus'] as String? ?? '',
        toStatus: json['toStatus'] as String? ?? '',
        changedBy: json['changedBy'] as String? ?? '',
        changedAt: DateTime.tryParse(json['changedAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        isUndo: json['isUndo'] as bool? ?? false,
        undone: json['undone'] as bool? ?? false,
        undoOf: DateTime.tryParse(json['undoOf'] as String? ?? ''),
      );
}

class RescueReport {
  final int id;
  final String reporterId;
  final String assignedOrganizationId;
  final String assignedBy;
  final DateTime? assignedAt;
  final String assignmentRequestedOrgId;
  final DateTime? requestedAt;
  final List<ReportDeclineRecord> declineHistory;
  final String animalType;
  final String condition;
  final String location;
  final String street;
  final String barangay;
  final String city;
  final double? latitude;
  final double? longitude;
  final String contactNumber;
  final int animalCount;
  final String size;
  final String color;
  final String description;
  final String emergencyLevel;
  final String status;
  final DateTime submittedAt;
  final DateTime? acceptedAt;
  final DateTime? onTheWayAt;
  final DateTime? inProgressAt;
  final DateTime? resolvedAt;
  final String? outcome;
  final String outcomeNote;
  final DateTime? unclaimedSince;
  final List<ReportReleaseRecord> releaseHistory;
  final List<ReportStatusHistoryEntry> statusHistory;

  const RescueReport({
    required this.id,
    required this.reporterId,
    String? assignedOrganizationId,
    String? organizationId,
    this.assignedBy = '',
    this.assignedAt,
    this.assignmentRequestedOrgId = '',
    this.requestedAt,
    this.declineHistory = const [],
    required this.animalType,
    required this.condition,
    this.location = '',
    this.street = '',
    this.barangay = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.contactNumber = '',
    this.animalCount = 1,
    this.size = '',
    this.color = '',
    required this.description,
    required this.emergencyLevel,
    required this.status,
    required this.submittedAt,
    this.acceptedAt,
    this.onTheWayAt,
    this.inProgressAt,
    this.resolvedAt,
    this.outcome,
    this.outcomeNote = '',
    this.unclaimedSince,
    this.releaseHistory = const [],
    this.statusHistory = const [],
  }) : assignedOrganizationId = assignedOrganizationId ?? organizationId ?? '';

  String get organizationId => assignedOrganizationId;

  RescueReport copyWith({
    String? assignedOrganizationId,
    String? assignedBy,
    DateTime? assignedAt,
    String? assignmentRequestedOrgId,
    DateTime? requestedAt,
    bool clearAssignmentRequest = false,
    bool clearAssignmentMetadata = false,
    List<ReportDeclineRecord>? declineHistory,
    String? status,
    DateTime? acceptedAt,
    bool clearAcceptedAt = false,
    DateTime? onTheWayAt,
    bool clearOnTheWayAt = false,
    DateTime? inProgressAt,
    bool clearInProgressAt = false,
    DateTime? resolvedAt,
    bool clearResolvedAt = false,
    String? outcome,
    String? outcomeNote,
    DateTime? unclaimedSince,
    List<ReportReleaseRecord>? releaseHistory,
    List<ReportStatusHistoryEntry>? statusHistory,
  }) =>
      RescueReport(
        id: id,
        reporterId: reporterId,
        assignedOrganizationId:
            assignedOrganizationId ?? this.assignedOrganizationId,
        assignedBy:
            clearAssignmentMetadata ? '' : assignedBy ?? this.assignedBy,
        assignedAt:
            clearAssignmentMetadata ? null : assignedAt ?? this.assignedAt,
        assignmentRequestedOrgId: clearAssignmentRequest
            ? ''
            : assignmentRequestedOrgId ?? this.assignmentRequestedOrgId,
        requestedAt:
            clearAssignmentRequest ? null : requestedAt ?? this.requestedAt,
        declineHistory: declineHistory ?? this.declineHistory,
        animalType: animalType,
        condition: condition,
        location: location,
        street: street,
        barangay: barangay,
        city: city,
        latitude: latitude,
        longitude: longitude,
        contactNumber: contactNumber,
        animalCount: animalCount,
        size: size,
        color: color,
        description: description,
        emergencyLevel: emergencyLevel,
        status: status ?? this.status,
        submittedAt: submittedAt,
        acceptedAt: clearAcceptedAt ? null : acceptedAt ?? this.acceptedAt,
        onTheWayAt: clearOnTheWayAt ? null : onTheWayAt ?? this.onTheWayAt,
        inProgressAt:
            clearInProgressAt ? null : inProgressAt ?? this.inProgressAt,
        resolvedAt: clearResolvedAt ? null : resolvedAt ?? this.resolvedAt,
        outcome: outcome ?? this.outcome,
        outcomeNote: outcomeNote ?? this.outcomeNote,
        unclaimedSince: unclaimedSince ?? this.unclaimedSince,
        releaseHistory: releaseHistory ?? this.releaseHistory,
        statusHistory: statusHistory ?? this.statusHistory,
      );

  double get progress => switch (status) {
        'Accepted' => .25,
        'On the way' => .4,
        'In Progress' || 'Responding' => .5,
        'Recovering' => .75,
        'Resolved' || 'Completed' || 'Closed' => 1,
        _ => .25,
      };

  Map<String, Object?> toJson() => {
        'id': id,
        'reporterId': reporterId,
        'assignedOrganizationId': assignedOrganizationId,
        'organizationId': assignedOrganizationId,
        'assignedBy': assignedBy,
        'assignedAt': assignedAt?.toIso8601String(),
        'assignmentRequestedOrgId': assignmentRequestedOrgId,
        'requestedAt': requestedAt?.toIso8601String(),
        'declineHistory':
            declineHistory.map((record) => record.toJson()).toList(),
        'animalType': animalType,
        'condition': condition,
        'location': location,
        'street': street,
        'barangay': barangay,
        'city': city,
        'latitude': latitude,
        'longitude': longitude,
        'contactNumber': contactNumber,
        'animalCount': animalCount,
        'size': size,
        'color': color,
        'description': description,
        'emergencyLevel': emergencyLevel,
        'status': status,
        'submittedAt': submittedAt.toIso8601String(),
        'acceptedAt': acceptedAt?.toIso8601String(),
        'onTheWayAt': onTheWayAt?.toIso8601String(),
        'inProgressAt': inProgressAt?.toIso8601String(),
        'resolvedAt': resolvedAt?.toIso8601String(),
        'outcome': outcome,
        'outcomeNote': outcomeNote,
        'unclaimedSince': unclaimedSince?.toIso8601String(),
        'releaseHistory':
            releaseHistory.map((record) => record.toJson()).toList(),
        'statusHistory':
            statusHistory.map((record) => record.toJson()).toList(),
      };

  factory RescueReport.fromJson(Map<String, dynamic> json) => RescueReport(
        id: json['id'] as int,
        reporterId: json['reporterId'] as String,
        assignedOrganizationId: json['assignedOrganizationId'] as String? ??
            json['organizationId'] as String? ??
            '',
        assignedBy: json['assignedBy'] as String? ?? '',
        assignedAt: DateTime.tryParse(json['assignedAt'] as String? ?? ''),
        assignmentRequestedOrgId:
            json['assignmentRequestedOrgId'] as String? ?? '',
        requestedAt: DateTime.tryParse(json['requestedAt'] as String? ?? ''),
        declineHistory: (json['declineHistory'] as List? ?? const [])
            .whereType<Map>()
            .map((record) =>
                ReportDeclineRecord.fromJson(Map<String, dynamic>.from(record)))
            .toList(),
        animalType: json['animalType'] as String,
        condition: json['condition'] as String,
        location: json['location'] as String? ?? '',
        street: json['street'] as String? ?? '',
        barangay: json['barangay'] as String? ?? '',
        city: json['city'] as String? ?? '',
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
        contactNumber: json['contactNumber'] as String? ?? '',
        animalCount: json['animalCount'] as int? ?? 1,
        size: json['size'] as String? ?? '',
        color: json['color'] as String? ?? '',
        description: json['description'] as String,
        emergencyLevel: json['emergencyLevel'] as String,
        status: json['status'] as String,
        submittedAt: DateTime.parse(json['submittedAt'] as String),
        acceptedAt: DateTime.tryParse(json['acceptedAt'] as String? ?? ''),
        onTheWayAt: DateTime.tryParse(json['onTheWayAt'] as String? ?? ''),
        inProgressAt: DateTime.tryParse(json['inProgressAt'] as String? ?? ''),
        resolvedAt: DateTime.tryParse(json['resolvedAt'] as String? ?? ''),
        outcome: json['outcome'] as String?,
        outcomeNote: json['outcomeNote'] as String? ?? '',
        unclaimedSince:
            DateTime.tryParse(json['unclaimedSince'] as String? ?? ''),
        releaseHistory: (json['releaseHistory'] as List? ?? const [])
            .whereType<Map>()
            .map((record) =>
                ReportReleaseRecord.fromJson(Map<String, dynamic>.from(record)))
            .toList(),
        statusHistory: (json['statusHistory'] as List? ?? const [])
            .whereType<Map>()
            .map((record) => ReportStatusHistoryEntry.fromJson(
                Map<String, dynamic>.from(record)))
            .toList(),
      );

  factory RescueReport.fromApiJson(
    Map<String, dynamic> json, {
    required String reporterId,
  }) {
    final idValue = json['id'];
    final id = idValue is int ? idValue : int.tryParse('$idValue');
    if (id == null) {
      throw const FormatException(
        'The server returned a report without a valid ID.',
      );
    }

    String readText(Iterable<String> keys, [String fallback = '']) {
      for (final key in keys) {
        final value = json[key];
        if (value != null) {
          if (value is Map) {
            final nested = value['email'] ?? value['username'] ?? value['id'];
            if (nested != null) return nested.toString();
          } else {
            return value.toString();
          }
        }
      }
      return fallback;
    }

    double? readDouble(String key) {
      final value = json[key];
      return value is num ? value.toDouble() : double.tryParse('$value');
    }

    final createdAt = readText(
      const ['submittedAt', 'submitted_at', 'createdAt', 'created_at'],
    );
    final assignment = readText(
      const [
        'assignedOrganizationId',
        'assigned_organization',
        'assignedOrganization',
      ],
    );
    final reporter = readText(
      const ['reporter', 'reporter_email', 'user', 'email'],
    );
    return RescueReport(
      id: id,
      reporterId: reporter.contains('@') ? reporter : reporterId,
      assignedOrganizationId: assignment,
      animalType: readText(
        const ['animalType', 'animal_type', 'incidentType', 'incident_type'],
        'Emergency report',
      ),
      condition: readText(const ['condition']),
      location: readText(const ['location']),
      street: readText(const ['street']),
      barangay: readText(const ['barangay']),
      city: readText(const ['city']),
      latitude: readDouble('latitude'),
      longitude: readDouble('longitude'),
      contactNumber: readText(const ['contactNumber', 'contact_number']),
      animalCount: json['animalCount'] is int ? json['animalCount'] as int : 1,
      size: readText(const ['size']),
      color: readText(const ['color']),
      description: readText(const ['description']),
      emergencyLevel: readText(
        const ['emergencyLevel', 'emergency_level', 'severity'],
        'Normal',
      ),
      status: readText(const ['status'], 'Pending'),
      submittedAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
    );
  }
}

class RescueReportRepository extends ChangeNotifier {
  RescueReportRepository._();

  static final instance = RescueReportRepository._();
  static const _reportsKey = 'rescueReports';
  static const unclaimedReportTimeout = Duration(minutes: 15);
  static const assignmentRequestTimeout = Duration(minutes: 10);
  static const statusUndoWindow = Duration(minutes: 5);
  static const reportStatusSteps = [
    'Accepted',
    'On the way',
    'In Progress',
    'Resolved',
  ];
  List<RescueReport> _reports = [];

  List<RescueReport> get reports => List.unmodifiable(_reports);

  static const outcomes = [
    'Rescued',
    'Brought to vet',
    'Turned over to shelter',
    'Deceased',
    'Not found',
  ];

  static DateTime _unclaimedSince(RescueReport report) =>
      report.unclaimedSince ?? report.submittedAt;

  List<RescueReport> pendingPoolForOrganization(String organizationId) {
    if (ApiService.instance.token != null) {
      return _reports
          .where((report) =>
              report.status == 'Pending' &&
              report.assignedOrganizationId.isEmpty)
          .toList();
    }
    final organization =
        RescueOrganizationRepository.instance.cachedByEmail(organizationId);
    if (organization == null || organization.status != 'Approved') return [];
    final available = _reports
        .where((report) =>
            _reportMatchesOrganization(report, organization) &&
            ((report.status == 'Pending' &&
                    report.assignedOrganizationId.isEmpty) ||
                (report.status == 'Accepted' &&
                    report.assignedOrganizationId.isNotEmpty &&
                    report.assignmentRequestedOrgId.toLowerCase() ==
                        organizationId.toLowerCase())))
        .toList();
    available.sort((a, b) {
      final aRequested = a.assignmentRequestedOrgId.toLowerCase() ==
          organizationId.toLowerCase();
      final bRequested = b.assignmentRequestedOrgId.toLowerCase() ==
          organizationId.toLowerCase();
      if (aRequested != bRequested) return aRequested ? -1 : 1;
      return _organizationLocationRank(a, organization)
          .compareTo(_organizationLocationRank(b, organization));
    });
    return available;
  }

  String locationBadgeForOrganization(RescueReport report, String email) {
    final organization =
        RescueOrganizationRepository.instance.cachedByEmail(email);
    if (organization == null) return 'Other area';
    if (report.barangay.trim().isNotEmpty &&
        organization.barangay.trim().isNotEmpty &&
        report.barangay.trim().toLowerCase() ==
            organization.barangay.trim().toLowerCase()) {
      return 'Same barangay';
    }
    if (report.city.trim().isNotEmpty &&
        organization.city.trim().isNotEmpty &&
        report.city.trim().toLowerCase() ==
            organization.city.trim().toLowerCase()) {
      return 'Same city';
    }
    return 'Other area';
  }

  int _organizationLocationRank(
    RescueReport report,
    RescueOrganizationAccount organization,
  ) {
    final label = locationBadgeForOrganization(report, organization.email);
    return switch (label) {
      'Same barangay' => 0,
      'Same city' => 1,
      _ => 2,
    };
  }

  List<RescueReport> reportsForOrganization(String organizationId) {
    if (ApiService.instance.token != null) {
      return _reports
          .where((report) =>
              report.assignedOrganizationId.toLowerCase() ==
              organizationId.trim().toLowerCase())
          .toList();
    }
    final organization =
        RescueOrganizationRepository.instance.cachedByEmail(organizationId);
    if (organization == null || organization.status != 'Approved') return [];
    final assigned = _reports.where((report) =>
        report.assignedOrganizationId.toLowerCase() ==
        organizationId.toLowerCase());
    return [...assigned, ...pendingPoolForOrganization(organizationId)];
  }

  Future<List<RescueReport>> loadAll() async {
    if (ApiService.instance.token != null) {
      final response = await ApiService.instance.getReports();
      final reports = response.map((record) {
        if (record is! Map) {
          throw const FormatException(
            'The server returned an invalid emergency report.',
          );
        }
        return RescueReport.fromApiJson(
          Map<String, dynamic>.from(record),
          reporterId: UserSession.instance.user.value.email,
        );
      }).toList();
      _publishReports(reports);
      return reports;
    }

    final preferences = await SharedPreferences.getInstance();
    final savedReports = preferences.getString(_reportsKey);
    final decoded = savedReports == null ? null : jsonDecode(savedReports);
    final reports = decoded is List
        ? decoded
            .whereType<Map>()
            .map((record) =>
                RescueReport.fromJson(Map<String, dynamic>.from(record)))
            .toList()
        : <RescueReport>[];
    _publishReports(reports);
    return _reports.toList();
  }

  Future<List<RescueReport>> loadForOrganization(String organizationId) async {
    if (organizationId.isEmpty) return [];
    if (ApiService.instance.token != null) {
      return (await loadAll())
          .where((report) =>
              report.assignedOrganizationId.toLowerCase() ==
              organizationId.trim().toLowerCase())
          .toList();
    }
    final organization =
        await RescueOrganizationRepository.instance.findByEmail(organizationId);
    if (organization == null || organization.status != 'Approved') return [];
    final reports = await loadAll();
    return reports.where((report) {
      if (report.assignedOrganizationId.toLowerCase() ==
          organizationId.toLowerCase()) {
        return true;
      }
      return (report.status == 'Pending' &&
                  report.assignedOrganizationId.isEmpty ||
              report.status == 'Accepted' &&
                  report.assignedOrganizationId.isNotEmpty &&
                  report.assignmentRequestedOrgId.toLowerCase() ==
                      organizationId.toLowerCase()) &&
          _reportMatchesOrganization(report, organization);
    }).toList();
  }

  Future<List<RescueReport>> loadPendingPoolForOrganization(
    String organizationId,
  ) async {
    if (ApiService.instance.token != null) {
      return (await loadAll())
          .where((report) =>
              report.status == 'Pending' &&
              report.assignedOrganizationId.isEmpty)
          .toList();
    }
    await RescueOrganizationRepository.instance.loadAll();
    await loadAll();
    return pendingPoolForOrganization(organizationId);
  }

  Future<List<RescueReport>> loadAssignedToOrganization(
    String organizationId,
  ) async {
    if (ApiService.instance.token != null) {
      return (await loadAll())
          .where((report) =>
              report.assignedOrganizationId.toLowerCase() ==
              organizationId.trim().toLowerCase())
          .toList();
    }
    final organization =
        await RescueOrganizationRepository.instance.findByEmail(organizationId);
    if (organization == null || organization.status != 'Approved') return [];
    return (await loadAll())
        .where((report) =>
            report.assignedOrganizationId.toLowerCase() ==
            organizationId.toLowerCase())
        .toList();
  }

  Future<List<RescueReport>> loadForReporter(String reporterId) async {
    final normalizedReporterId = reporterId.trim().toLowerCase();
    if (normalizedReporterId.isEmpty) return [];
    return (await loadAll())
        .where((report) =>
            report.reporterId.trim().toLowerCase() == normalizedReporterId)
        .toList();
  }

  Future<RescueReport> create({
    required String reporterId,
    required String animalType,
    required String condition,
    String location = '',
    String street = '',
    String barangay = '',
    String city = '',
    double? latitude,
    double? longitude,
    String contactNumber = '',
    int animalCount = 1,
    String size = '',
    String color = '',
    required String description,
    required String emergencyLevel,
    String organizationId = '',
  }) async {
    if (reporterId.isEmpty) {
      throw const ReportStorageException(
          'A signed-in user is required to submit a report.');
    }

    if (ApiService.instance.token != null) {
      final details = [
        if (condition.trim().isNotEmpty) 'Condition: ${condition.trim()}',
        if (animalCount > 1) 'Animal count: $animalCount',
        if (size.trim().isNotEmpty) 'Size: ${size.trim()}',
        if (color.trim().isNotEmpty) 'Color: ${color.trim()}',
        description.trim(),
      ].where((part) => part.isNotEmpty).join('\n');
      final response = await ApiService.instance.createReport(
        incidentType: animalType,
        description: details,
        location: location.trim(),
        severity: emergencyLevel,
        latitude: latitude,
        longitude: longitude,
      );
      final reportData = response['report'];
      final data =
          reportData is Map ? Map<String, dynamic>.from(reportData) : response;
      final report = RescueReport.fromApiJson(data, reporterId: reporterId);
      _publishReports([
        ..._reports.where((existing) => existing.id != report.id),
        report,
      ]);
      return report;
    }

    final report = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final records = _readReports(preferences);
      final report = RescueReport(
        id: records.fold<int>(
                0, (largest, item) => item.id > largest ? item.id : largest) +
            1,
        reporterId: reporterId,
        organizationId: organizationId,
        animalType: animalType,
        condition: condition,
        location: location.trim(),
        street: street.trim(),
        barangay: barangay.trim(),
        city: city.trim(),
        latitude: latitude,
        longitude: longitude,
        contactNumber: contactNumber.trim(),
        animalCount: animalCount,
        size: size,
        color: color.trim(),
        description: description,
        emergencyLevel: emergencyLevel,
        status: 'Pending',
        submittedAt: DateTime.now(),
      );
      records.add(report);
      await _saveAll(records);
      return report;
    });
    await NotificationRepository.instance.create(
      recipientId: 'admin',
      title: 'New emergency report',
      body: 'Report #${report.id} was submitted and is awaiting assignment.',
      kind: 'Reports',
    );
    final eligibleOrganizations = await RescueOrganizationRepository.instance
        .eligibleForReport(report.city, reportBarangay: report.barangay);
    for (final organization in eligibleOrganizations) {
      await NotificationRepository.instance.create(
        recipientId: organization.email,
        title: 'New rescue report available',
        body: 'Report #${report.id} is available in the pending pool.',
        kind: 'Reports',
      );
    }
    return report;
  }

  Future<ReportAcceptanceResult> acceptReport({
    required int reportId,
    required String organizationId,
  }) async {
    if (ApiService.instance.token != null) {
      return ReportAcceptanceResult.backendUnsupported;
    }

    RescueOrganizationAccount? acceptedBy;
    RescueReport? acceptedReport;
    String previousOrganizationId = '';
    DateTime? expiredRequestAt;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) return ReportAcceptanceResult.notFound;

      final report = reports[index];
      final hasPendingAssignment = report.assignmentRequestedOrgId.isNotEmpty;
      final requestExpired = hasPendingAssignment &&
          report.requestedAt != null &&
          DateTime.now().difference(report.requestedAt!) >=
              assignmentRequestTimeout;
      final isOpen =
          report.status == 'Pending' && report.assignedOrganizationId.isEmpty;
      final isReassignment = report.status == 'Accepted' &&
          report.assignedOrganizationId.isNotEmpty &&
          hasPendingAssignment;
      if (!isOpen && !isReassignment) {
        return ReportAcceptanceResult.alreadyAccepted;
      }

      if (isReassignment &&
          (requestExpired ||
              report.assignmentRequestedOrgId.toLowerCase() !=
                  organizationId.toLowerCase())) {
        if (requestExpired) {
          expiredRequestAt = report.requestedAt;
          reports[index] = report.copyWith(clearAssignmentRequest: true);
          await _saveAll(reports);
        }
        return ReportAcceptanceResult.organizationNotEligible;
      }

      final eligibleOrganizations = await RescueOrganizationRepository.instance
          .eligibleForReport(report.city, reportBarangay: report.barangay);
      final organization = eligibleOrganizations
          .where((item) =>
              item.email.toLowerCase() == organizationId.toLowerCase())
          .firstOrNull;
      if (organization == null) {
        return ReportAcceptanceResult.organizationNotEligible;
      }
      if (requestExpired) expiredRequestAt = report.requestedAt;
      previousOrganizationId = report.assignedOrganizationId;
      final accepted = _withStatusTransition(
        report,
        'Accepted',
        changedBy: organization.email,
      ).copyWith(
        assignedOrganizationId: organization.email,
        clearAssignmentRequest: true,
      );
      reports[index] = accepted;
      await _saveAll(reports);
      acceptedBy = organization;
      acceptedReport = accepted;
      return ReportAcceptanceResult.accepted;
    });
    if (expiredRequestAt != null) {
      await _notifyAssignmentRequestExpired(reportId, expiredRequestAt!);
    }
    if (result == ReportAcceptanceResult.accepted &&
        acceptedBy != null &&
        acceptedReport != null) {
      final acceptedAt = acceptedReport!.acceptedAt!;
      final suffix = acceptedAt.microsecondsSinceEpoch;
      if (previousOrganizationId.isNotEmpty &&
          previousOrganizationId.toLowerCase() !=
              acceptedBy!.email.toLowerCase()) {
        await NotificationRepository.instance.create(
          id: 'report-reassigned-old-$reportId-$suffix',
          recipientId: previousOrganizationId,
          title: 'Rescue report reassigned',
          body: 'Report #$reportId was accepted by ${acceptedBy!.name}.',
          kind: 'Reports',
        );
      }
      await NotificationRepository.instance.create(
        id: 'report-accepted-user-$reportId-$suffix',
        recipientId: acceptedReport!.reporterId,
        title: 'Rescue report accepted',
        body: 'Report #$reportId was accepted by ${acceptedBy!.name}.',
        kind: 'Reports',
      );
      await NotificationRepository.instance.create(
        id: 'report-accepted-admin-$reportId-$suffix',
        recipientId: 'admin',
        title: 'Rescue report accepted',
        body: 'Report #$reportId was accepted by ${acceptedBy!.name}.',
        kind: 'Reports',
      );
    }
    return result;
  }

  Future<ReportOperationResult> requestAssignment({
    required int reportId,
    required String organizationId,
  }) async {
    if (ApiService.instance.token != null) {
      return const ReportOperationResult.failure(
        'Organization assignment requests are not supported by the deployed API.',
      );
    }

    RescueReport? requestedReport;
    RescueOrganizationAccount? requestedOrganization;
    String previousOrganizationId = '';
    final requestedAt = DateTime.now();
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }
      final report = reports[index];
      final eligibleOrganizations = await RescueOrganizationRepository.instance
          .eligibleForReport(report.city, reportBarangay: report.barangay);
      final nextOrganization = eligibleOrganizations
          .where((item) =>
              item.email.toLowerCase() == organizationId.toLowerCase())
          .firstOrNull;
      if (nextOrganization == null) {
        return const ReportOperationResult.failure(
            'The selected organization is not approved or eligible.');
      }

      final canRequest = (report.status == 'Pending' &&
              report.assignedOrganizationId.isEmpty) ||
          (report.status == 'Accepted' &&
              report.assignedOrganizationId.isNotEmpty);
      if (!canRequest) {
        return const ReportOperationResult.failure(
            'Only open or accepted reports can be assigned by request.');
      }
      if (report.assignedOrganizationId.toLowerCase() ==
          nextOrganization.email.toLowerCase()) {
        return const ReportOperationResult.failure(
            'The report is already assigned to this organization.');
      }
      if (report.assignmentRequestedOrgId.toLowerCase() ==
          nextOrganization.email.toLowerCase()) {
        return const ReportOperationResult.failure(
            'This organization already has a pending request.');
      }
      reports[index] = report.copyWith(
        assignmentRequestedOrgId: nextOrganization.email,
        requestedAt: requestedAt,
      );
      await _saveAll(reports);
      requestedReport = report;
      requestedOrganization = nextOrganization;
      previousOrganizationId = report.assignedOrganizationId;
      return const ReportOperationResult.success();
    });
    if (!result.isSuccess ||
        requestedReport == null ||
        requestedOrganization == null) {
      return result;
    }
    final suffix = requestedAt.microsecondsSinceEpoch;
    await NotificationRepository.instance.create(
      id: 'report-assignment-request-org-$reportId-$suffix',
      recipientId: requestedOrganization!.email,
      title: 'Admin requested report assignment',
      body: 'Report #$reportId is awaiting your response.',
      kind: 'Reports',
    );
    if (previousOrganizationId.isNotEmpty) {
      await NotificationRepository.instance.create(
        id: 'report-assignment-request-old-$reportId-$suffix',
        recipientId: previousOrganizationId,
        title: 'Rescue report reassignment requested',
        body: 'Admin requested that report #$reportId be reassigned to '
            '${requestedOrganization!.name}.',
        kind: 'Reports',
      );
    }
    return result;
  }

  Future<void> reassignReport({
    required int reportId,
    required String organizationId,
  }) async {
    final result = await requestAssignment(
      reportId: reportId,
      organizationId: organizationId,
    );
    if (!result.isSuccess) throw StateError(result.message);
  }

  Future<ReportOperationResult> declineRequest({
    required int reportId,
    required String organizationId,
    required String reason,
  }) async {
    if (ApiService.instance.token != null) {
      return const ReportOperationResult.failure(
        'Declining assignment requests is not supported by the deployed API.',
      );
    }

    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty || trimmedReason.length > 160) {
      return const ReportOperationResult.failure(
          'Enter a short reason of 1 to 160 characters.');
    }
    RescueReport? declinedReport;
    ReportDeclineRecord? decline;
    DateTime? expiredRequestAt;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }
      final report = reports[index];
      final organization =
          await RescueOrganizationRepository.instance.findByEmail(
        organizationId,
      );
      if (organization == null || organization.status != 'Approved') {
        return const ReportOperationResult.failure(
            'Your organization must be approved to decline a request.');
      }
      final hasMatchingRequest =
          report.assignmentRequestedOrgId.toLowerCase() ==
                  organizationId.toLowerCase() &&
              report.requestedAt != null;
      final reportStillRequestable = (report.status == 'Pending' &&
              report.assignedOrganizationId.isEmpty) ||
          (report.status == 'Accepted' &&
              report.assignedOrganizationId.isNotEmpty);
      if (!hasMatchingRequest || !reportStillRequestable) {
        return const ReportOperationResult.failure(
            'There is no active assignment request for your organization.');
      }
      if (DateTime.now().difference(report.requestedAt!) >=
          assignmentRequestTimeout) {
        expiredRequestAt = report.requestedAt;
        reports[index] = report.copyWith(clearAssignmentRequest: true);
        await _saveAll(reports);
        return const ReportOperationResult.failure(
            'This assignment request has expired.');
      }
      final record = ReportDeclineRecord(
        declinedBy: organization.email,
        reason: trimmedReason,
        declinedAt: DateTime.now(),
      );
      final updated = report.copyWith(
        clearAssignmentRequest: true,
        declineHistory: [...report.declineHistory, record],
      );
      reports[index] = updated;
      await _saveAll(reports);
      declinedReport = updated;
      decline = record;
      return const ReportOperationResult.success();
    });
    if (expiredRequestAt != null) {
      await _notifyAssignmentRequestExpired(reportId, expiredRequestAt!);
    }
    if (!result.isSuccess || declinedReport == null || decline == null) {
      return result;
    }
    await NotificationRepository.instance.create(
      id: 'report-assignment-declined-$reportId-${decline!.declinedAt.microsecondsSinceEpoch}',
      recipientId: 'admin',
      title: 'Report assignment declined',
      body: 'Report #$reportId was declined by ${decline!.declinedBy}. '
          'Reason: ${decline!.reason}',
      kind: 'Reports',
    );
    return result;
  }

  Future<int> expireAssignmentRequests() async {
    if (ApiService.instance.token != null) return 0;

    final expired = <(int, DateTime)>[];
    await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      var changed = false;
      for (var index = 0; index < reports.length; index++) {
        final report = reports[index];
        final requestedAt = report.requestedAt;
        if (report.assignmentRequestedOrgId.isEmpty ||
            requestedAt == null ||
            DateTime.now().difference(requestedAt) < assignmentRequestTimeout) {
          continue;
        }
        reports[index] = report.copyWith(clearAssignmentRequest: true);
        expired.add((report.id, requestedAt));
        changed = true;
      }
      if (changed) await _saveAll(reports);
    });
    for (final (reportId, requestedAt) in expired) {
      await _notifyAssignmentRequestExpired(reportId, requestedAt);
    }
    return expired.length;
  }

  Future<void> _notifyAssignmentRequestExpired(
    int reportId,
    DateTime requestedAt,
  ) async {
    await NotificationRepository.instance.create(
      id: 'report-assignment-expired-$reportId-${requestedAt.microsecondsSinceEpoch}',
      recipientId: 'admin',
      title: 'Report assignment request expired',
      body:
          'The assignment request for report #$reportId expired without a response.',
      kind: 'Reports',
    );
  }

  Future<ReportOperationResult> forceAssignToOrganization({
    required int reportId,
    required String organizationId,
  }) async {
    if (ApiService.instance.token != null) {
      return const ReportOperationResult.failure(
        'Organization assignment is not supported by the deployed API.',
      );
    }

    final admin = UserSession.instance.user.value;
    if (!admin.isAuthenticated || admin.roleKey != 'admin') {
      return const ReportOperationResult.failure(
          'Only an administrator can assign rescue reports.');
    }
    RescueReport? changedReport;
    RescueReport? previousReport;
    RescueOrganizationAccount? organization;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }
      final report = reports[index];
      previousReport = report;
      final eligible = await RescueOrganizationRepository.instance
          .eligibleForReport(report.city, reportBarangay: report.barangay);
      final selectedOrganization = eligible
          .where((item) =>
              item.email.toLowerCase() == organizationId.toLowerCase())
          .firstOrNull;
      if (selectedOrganization == null) {
        return const ReportOperationResult.failure(
            'The selected organization is not approved or eligible.');
      }
      if (!['Pending', 'Accepted'].contains(report.status)) {
        return const ReportOperationResult.failure(
            'Only pending or not-yet-started assigned reports can be assigned.');
      }
      if (report.status == 'Pending' &&
          report.assignedOrganizationId.isNotEmpty) {
        return const ReportOperationResult.failure(
            'A pending report cannot already be assigned.');
      }
      if (report.status == 'Accepted' &&
          (report.assignedOrganizationId.isEmpty ||
              report.onTheWayAt != null ||
              report.inProgressAt != null)) {
        return const ReportOperationResult.failure(
            'Only an assignment that has not started can be reassigned.');
      }
      if (report.assignedOrganizationId.toLowerCase() ==
          selectedOrganization.email.toLowerCase()) {
        return const ReportOperationResult.failure(
            'The report is already assigned to this organization.');
      }
      final updated = _withStatusTransition(
        report,
        'Accepted',
        changedBy: admin.email,
      ).copyWith(
        assignedOrganizationId: selectedOrganization.email,
        assignedBy: admin.email,
        assignedAt: DateTime.now(),
        clearAssignmentRequest: true,
      );
      reports[index] = updated;
      await _saveAll(reports);
      changedReport = updated;
      organization = selectedOrganization;
      return const ReportOperationResult.success();
    });
    if (!result.isSuccess || changedReport == null || organization == null) {
      return result;
    }

    final assigned = changedReport!;
    final selectedOrganization = organization!;
    final previousOrganizationId = previousReport!.assignedOrganizationId;
    final assignedAt = assigned.assignedAt!;
    final suffix = assignedAt.microsecondsSinceEpoch;
    final notificationIds = <String>[
      'report-admin-assignment-org-$reportId-$suffix',
      'report-admin-assignment-user-$reportId-$suffix',
    ];
    if (previousOrganizationId.isNotEmpty &&
        previousOrganizationId.toLowerCase() !=
            selectedOrganization.email.toLowerCase()) {
      notificationIds.add('report-admin-reassignment-old-$reportId-$suffix');
    }

    try {
      await NotificationRepository.instance.create(
        id: notificationIds[0],
        recipientId: selectedOrganization.email,
        title: 'New report assigned',
        body:
            'New report assigned: Report #$reportId · ${assigned.animalType.toLowerCase()}',
        kind: 'Reports',
      );
      await NotificationRepository.instance.create(
        id: notificationIds[1],
        recipientId: assigned.reporterId,
        title: 'Rescue report assigned',
        body: 'Your report was assigned to ${selectedOrganization.name}.',
        kind: 'Reports',
      );
      if (notificationIds.length == 3) {
        await NotificationRepository.instance.create(
          id: notificationIds[2],
          recipientId: previousOrganizationId,
          title: 'Rescue report reassigned',
          body: 'Report #$reportId was reassigned to '
              '${selectedOrganization.name}.',
          kind: 'Reports',
        );
      }
      await AuditLogRepository.instance.record(
        actor: admin.email,
        action: previousOrganizationId.isEmpty
            ? 'Assigned rescue report'
            : 'Reassigned rescue report',
        target: 'Report #$reportId',
        details:
            '${previousOrganizationId.isEmpty ? 'Assigned' : 'Reassigned'} '
            'to ${selectedOrganization.name} (${selectedOrganization.email}) '
            'at ${assignedAt.toIso8601String()}.',
      );
    } on Exception catch (error) {
      try {
        await platform.withReportMutationLock(() async {
          final preferences = await SharedPreferences.getInstance();
          await preferences.reload();
          final reports = _readReports(preferences);
          final index = reports.indexWhere((report) => report.id == reportId);
          if (index >= 0 &&
              reports[index].assignedAt == assigned.assignedAt &&
              reports[index].assignedBy == admin.email) {
            reports[index] = previousReport!;
            await _saveAll(reports);
          }
        });
        for (final notificationId in notificationIds) {
          await NotificationRepository.instance.removeById(notificationId);
        }
      } on Exception catch (rollbackError) {
        return ReportOperationResult.failure(
          'Assignment failed: $error. The previous report assignment could '
          'not be restored: $rollbackError',
        );
      }
      return ReportOperationResult.failure(
          'Assignment failed and was rolled back: $error');
    }
    return result;
  }

  Future<void> unassignReport({required int reportId}) {
    if (ApiService.instance.token != null) {
      throw StateError(
        'Unassigning reports is not supported by the deployed API.',
      );
    }
    return platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) throw StateError('The rescue report was not found.');

      final report = reports[index];
      final previousOrganizationId = report.assignedOrganizationId;
      if (previousOrganizationId.isEmpty && report.status == 'Pending') {
        return;
      }
      reports[index] = report.copyWith(
        assignedOrganizationId: '',
        status: 'Pending',
        clearAcceptedAt: true,
        clearOnTheWayAt: true,
        clearAssignmentRequest: true,
        unclaimedSince: DateTime.now(),
      );
      await _saveAll(reports);
      await _notifyReassignment(
        report,
        oldOrganizationId: previousOrganizationId,
        newOrganizationId: '',
        newOrganizationName: '',
      );
    });
  }

  Future<ReportOperationResult> releaseReport({
    required int reportId,
    required String organizationId,
    required String reason,
  }) async {
    if (ApiService.instance.token != null) {
      return const ReportOperationResult.failure(
        'Releasing reports is not supported by the deployed API.',
      );
    }

    final trimmedReason = reason.trim();
    if (trimmedReason.isEmpty) {
      return const ReportOperationResult.failure(
          'A reason is required to release this report.');
    }
    if (trimmedReason.length > 160) {
      return const ReportOperationResult.failure(
          'The release reason must be 160 characters or fewer.');
    }

    RescueReport? releasedReport;
    DateTime? releasedAt;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }

      final report = reports[index];
      final organization =
          await RescueOrganizationRepository.instance.findByEmail(
        organizationId,
      );
      if (organization == null || organization.status != 'Approved') {
        return const ReportOperationResult.failure(
            'Your organization must be approved to release a report.');
      }
      if (report.assignedOrganizationId.toLowerCase() !=
          organizationId.toLowerCase()) {
        return const ReportOperationResult.failure(
            'This report is not assigned to your organization.');
      }
      if (!['Accepted', 'On the way'].contains(report.status)) {
        return const ReportOperationResult.failure(
            'A report can only be released while Accepted or On the way.');
      }

      final releaseTime = DateTime.now();
      releasedAt = releaseTime;
      reports[index] = report.copyWith(
        assignedOrganizationId: '',
        status: 'Pending',
        clearAcceptedAt: true,
        clearOnTheWayAt: true,
        unclaimedSince: releaseTime,
        releaseHistory: [
          ...report.releaseHistory,
          ReportReleaseRecord(
            releasedBy: organization.email,
            reason: trimmedReason,
            releasedAt: releaseTime,
          ),
        ],
      );
      await _saveAll(reports);
      releasedReport = report;
      return const ReportOperationResult.success();
    });

    final reportToNotify = releasedReport;
    final releaseTime = releasedAt;
    if (!result.isSuccess || reportToNotify == null || releaseTime == null) {
      return result;
    }
    final suffix = releaseTime.microsecondsSinceEpoch;
    try {
      await NotificationRepository.instance.create(
        id: 'report-release-admin-$reportId-$suffix',
        recipientId: 'admin',
        title: 'Rescue report released',
        body: 'Report #$reportId was released by $organizationId. '
            'Reason: $trimmedReason',
        kind: 'Reports',
      );
      await NotificationRepository.instance.create(
        id: 'report-release-user-$reportId-$suffix',
        recipientId: reportToNotify.reporterId,
        title: 'Rescue report reassignment',
        body: 'Your report is being reassigned to another organization.',
        kind: 'Reports',
      );
      final eligibleOrganizations = await RescueOrganizationRepository.instance
          .eligibleForReport(reportToNotify.city);
      for (final organization in eligibleOrganizations) {
        await NotificationRepository.instance.create(
          id: 'report-release-org-$reportId-${organization.email}-$suffix',
          recipientId: organization.email,
          title: 'Rescue report available',
          body: 'Report #$reportId is available in the pending pool.',
          kind: 'Reports',
        );
      }
    } on Exception catch (error) {
      return ReportOperationResult.success(
          'Report released, but some notifications could not be sent: $error');
    }
    return result;
  }

  Future<void> ensureUnclaimedAlert(RescueReport report) =>
      ApiService.instance.token != null
          ? Future<void>.value()
          : platform.withReportMutationLock(() async {
              final preferences = await SharedPreferences.getInstance();
              await preferences.reload();
              final reports = _readReports(preferences);
              final current =
                  reports.where((item) => item.id == report.id).firstOrNull;
              if (current == null ||
                  current.status != 'Pending' ||
                  current.assignedOrganizationId.isNotEmpty ||
                  DateTime.now().difference(_unclaimedSince(current)) <
                      unclaimedReportTimeout) {
                return;
              }

              final unclaimedSince = _unclaimedSince(current);
              final notificationId = unclaimedSince == current.submittedAt
                  ? 'unclaimed-report-${current.id}'
                  : 'unclaimed-report-${current.id}-${unclaimedSince.microsecondsSinceEpoch}';
              final notifications =
                  await NotificationRepository.instance.loadAll();
              if (notifications.any((item) => item.id == notificationId)) {
                return;
              }
              await NotificationRepository.instance.create(
                id: notificationId,
                recipientId: 'admin',
                title: 'Unclaimed rescue report',
                body: 'Report #${current.id} has been pending for more than '
                    '${unclaimedReportTimeout.inMinutes} minutes.',
                kind: 'Unclaimed Reports',
              );
            });

  bool _reportMatchesOrganization(
    RescueReport report,
    RescueOrganizationAccount organization,
  ) {
    final reportCity = report.city.trim();
    final organizationCity = organization.city.trim();
    return reportCity.isEmpty ||
        organizationCity.isEmpty ||
        reportCity.toLowerCase() == organizationCity.toLowerCase();
  }

  Future<void> _notifyReassignment(
    RescueReport report, {
    required String oldOrganizationId,
    required String newOrganizationId,
    required String newOrganizationName,
  }) async {
    final newName =
        newOrganizationName.isEmpty ? 'the pending pool' : newOrganizationName;
    await NotificationRepository.instance.create(
      recipientId: report.reporterId,
      title: 'Rescue report reassigned',
      body: 'Report #${report.id} was assigned to $newName.',
      kind: 'Reports',
    );
    if (oldOrganizationId.isNotEmpty) {
      await NotificationRepository.instance.create(
        recipientId: oldOrganizationId,
        title: 'Rescue report reassigned',
        body: 'Report #${report.id} was reassigned to $newName.',
        kind: 'Reports',
      );
    }
    if (newOrganizationId.isNotEmpty &&
        newOrganizationId.toLowerCase() != oldOrganizationId.toLowerCase()) {
      await NotificationRepository.instance.create(
        recipientId: newOrganizationId,
        title: 'Rescue report assigned',
        body: 'Report #${report.id} has been assigned to your organization.',
        kind: 'Reports',
      );
    }
  }

  List<RescueReport> _readReports(
    SharedPreferences preferences,
  ) {
    final savedReports = preferences.getString(_reportsKey);
    final decoded = savedReports == null ? null : jsonDecode(savedReports);
    return decoded is List
        ? decoded
            .whereType<Map>()
            .map((record) =>
                RescueReport.fromJson(Map<String, dynamic>.from(record)))
            .toList()
        : <RescueReport>[];
  }

  Future<void> assignToOrganization({
    required int reportId,
    required String organizationId,
  }) =>
      reassignReport(reportId: reportId, organizationId: organizationId);

  Future<ReportOperationResult> updateStatus({
    required int reportId,
    required String organizationId,
    required String status,
    String? outcome,
    String outcomeNote = '',
  }) async {
    if (ApiService.instance.token != null) {
      return _updateRemoteStatus(
        reportId: reportId,
        status: status,
        outcome: outcome,
        outcomeNote: outcomeNote,
      );
    }

    RescueReport? changedReport;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }
      final report = reports[index];
      final organization =
          await RescueOrganizationRepository.instance.findByEmail(
        organizationId,
      );
      if (organization == null || organization.status != 'Approved') {
        return const ReportOperationResult.failure(
            'Your organization must be approved to update reports.');
      }
      if (report.assignedOrganizationId.toLowerCase() !=
          organizationId.toLowerCase()) {
        return const ReportOperationResult.failure(
            'This report is not assigned to your organization.');
      }
      final nextStatus = switch (report.status) {
        'Accepted' => 'On the way',
        'On the way' => 'In Progress',
        'In Progress' => 'Resolved',
        _ => null,
      };
      if (status != nextStatus) {
        return const ReportOperationResult.failure(
            'Organizations can only move a report to its next status.');
      }
      final result = _validateOutcome(status, outcome);
      if (result != null) return result;
      final updated = _withStatusTransition(
        report,
        status,
        changedBy: organization.email,
        outcome: outcome,
        outcomeNote: outcomeNote,
      );
      reports[index] = updated;
      await _saveAll(reports);
      changedReport = updated;
      return const ReportOperationResult.success();
    });
    final reportToNotify = changedReport;
    if (!result.isSuccess || reportToNotify == null) return result;
    final warning = await _notifyStatusChange(reportToNotify, status, outcome);
    return warning == null ? result : ReportOperationResult.success(warning);
  }

  Future<ReportOperationResult> adminUpdateStatus({
    required int reportId,
    required String status,
    String? outcome,
    String outcomeNote = '',
  }) async {
    if (ApiService.instance.token != null) {
      return _updateRemoteStatus(
        reportId: reportId,
        status: status,
        outcome: outcome,
        outcomeNote: outcomeNote,
      );
    }

    RescueReport? changedReport;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }
      final validation = _validateOutcome(status, outcome);
      if (validation != null) return validation;
      final report = reports[index];
      if (report.status == status) {
        return const ReportOperationResult.failure(
            'The report already has this status.');
      }
      final updated = _withStatusTransition(
        report,
        status,
        changedBy: 'admin',
        outcome: outcome,
        outcomeNote: outcomeNote,
      );
      reports[index] = updated;
      await _saveAll(reports);
      changedReport = updated;
      return const ReportOperationResult.success();
    });
    final reportToNotify = changedReport;
    if (!result.isSuccess || reportToNotify == null) return result;
    final warning = await _notifyStatusChange(reportToNotify, status, outcome);
    return warning == null ? result : ReportOperationResult.success(warning);
  }

  Future<ReportOperationResult> _updateRemoteStatus({
    required int reportId,
    required String status,
    String? outcome,
    String outcomeNote = '',
  }) async {
    try {
      var report = _reports.where((item) => item.id == reportId).firstOrNull;
      if (report == null) {
        final data = await ApiService.instance.getReport(reportId);
        final nestedReport = data['report'];
        report = RescueReport.fromApiJson(
          nestedReport is Map ? Map<String, dynamic>.from(nestedReport) : data,
          reporterId: UserSession.instance.user.value.email,
        );
        _publishReports([..._reports, report]);
      }

      final validation = _validateOutcome(status, outcome);
      if (validation != null) return validation;
      if (report.status == status) {
        return const ReportOperationResult.failure(
          'The report already has this status.',
        );
      }

      await ApiService.instance.updateReport(
        reportId: reportId,
        status: status,
      );
      final updated = _withStatusTransition(
        report,
        status,
        changedBy: UserSession.instance.user.value.email,
        outcome: outcome,
        outcomeNote: outcomeNote,
      );
      _publishReports([
        for (final item in _reports)
          if (item.id != reportId) item,
        updated,
      ]);
      return const ReportOperationResult.success();
    } on ApiException catch (error) {
      return ReportOperationResult.failure(error.message);
    } on FormatException catch (error) {
      return ReportOperationResult.failure(error.message);
    }
  }

  ReportOperationResult? _validateOutcome(String status, String? outcome) {
    if (status != 'Resolved') return null;
    if (outcome == null || !outcomes.contains(outcome)) {
      return const ReportOperationResult.failure(
          'Choose an outcome before resolving the report.');
    }
    return null;
  }

  RescueReport _withStatusTransition(
    RescueReport report,
    String status, {
    required String changedBy,
    String? outcome,
    String outcomeNote = '',
  }) {
    final now = DateTime.now();
    return report.copyWith(
      status: status,
      acceptedAt: status == 'Accepted' ? now : null,
      onTheWayAt: status == 'On the way' ? now : null,
      inProgressAt: status == 'In Progress' ? now : null,
      resolvedAt: status == 'Resolved' ? now : null,
      outcome: status == 'Resolved' ? outcome : null,
      outcomeNote: status == 'Resolved' ? outcomeNote.trim() : null,
      statusHistory: [
        ...report.statusHistory,
        ReportStatusHistoryEntry(
          fromStatus: report.status,
          toStatus: status,
          changedBy: changedBy,
          changedAt: now,
        ),
      ],
    );
  }

  bool canUndoLastStatus(RescueReport report, String organizationId) {
    if (report.status == 'Resolved' ||
        report.assignedOrganizationId.toLowerCase() !=
            organizationId.toLowerCase()) {
      return false;
    }
    final entry = report.statusHistory
        .where(
          (item) =>
              !item.isUndo && !item.undone && item.toStatus == report.status,
        )
        .lastOrNull;
    if (entry == null ||
        DateTime.now().difference(entry.changedAt) > statusUndoWindow) {
      return false;
    }
    final currentIndex = reportStatusSteps.indexOf(report.status);
    final previousIndex = reportStatusSteps.indexOf(entry.fromStatus);
    return currentIndex > 0 &&
        previousIndex >= 0 &&
        currentIndex == previousIndex + 1;
  }

  Future<ReportOperationResult> undoLastStatus({
    required int reportId,
    required String organizationId,
  }) async {
    if (ApiService.instance.token != null) {
      return const ReportOperationResult.failure(
        'Undo is not supported by the deployed API.',
      );
    }

    RescueReport? changedReport;
    ReportStatusHistoryEntry? undoneEntry;
    final result = await platform.withReportMutationLock(() async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      final reports = _readReports(preferences);
      final index = reports.indexWhere((report) => report.id == reportId);
      if (index < 0) {
        return const ReportOperationResult.failure(
            'The rescue report was not found.');
      }
      final report = reports[index];
      final organization =
          await RescueOrganizationRepository.instance.findByEmail(
        organizationId,
      );
      if (organization == null || organization.status != 'Approved') {
        return const ReportOperationResult.failure(
            'Your organization must be approved to undo a status change.');
      }
      if (report.assignedOrganizationId.toLowerCase() !=
          organizationId.toLowerCase()) {
        return const ReportOperationResult.failure(
            'This report is not assigned to your organization.');
      }
      if (report.status == 'Resolved') {
        return const ReportOperationResult.failure(
            'A resolved report cannot be undone.');
      }
      final historyIndex = report.statusHistory.lastIndexWhere(
        (item) =>
            !item.isUndo && !item.undone && item.toStatus == report.status,
      );
      if (historyIndex < 0) {
        return const ReportOperationResult.failure(
            'There is no status step available to undo.');
      }
      final entry = report.statusHistory[historyIndex];
      if (DateTime.now().difference(entry.changedAt) > statusUndoWindow) {
        return const ReportOperationResult.failure(
            'The five-minute undo window has expired.');
      }
      final currentIndex = reportStatusSteps.indexOf(report.status);
      final previousIndex = reportStatusSteps.indexOf(entry.fromStatus);
      if (currentIndex <= 0 ||
          previousIndex < 0 ||
          currentIndex != previousIndex + 1) {
        return const ReportOperationResult.failure(
            'The previous step cannot be restored.');
      }
      final now = DateTime.now();
      final history = report.statusHistory.toList();
      history[historyIndex] = entry.copyWith(undone: true);
      history.add(ReportStatusHistoryEntry(
        fromStatus: report.status,
        toStatus: entry.fromStatus,
        changedBy: organization.email,
        changedAt: now,
        isUndo: true,
        undoOf: entry.changedAt,
      ));
      final updated = report.copyWith(
        status: entry.fromStatus,
        clearOnTheWayAt: report.status == 'On the way',
        clearInProgressAt: report.status == 'In Progress',
        statusHistory: history,
      );
      reports[index] = updated;
      await _saveAll(reports);
      changedReport = updated;
      undoneEntry = entry;
      return const ReportOperationResult.success();
    });
    final reportToUpdate = changedReport;
    final changedStep = undoneEntry;
    if (!result.isSuccess || reportToUpdate == null || changedStep == null) {
      return result;
    }
    try {
      await NotificationRepository.instance.removeById(
        _statusNotificationId(
          reportId,
          changedStep.toStatus,
          changedStep.changedAt,
        ),
      );
    } on Exception catch (error) {
      return ReportOperationResult.success(
          'Status was undone, but its earlier notification could not be removed: $error');
    }
    return result;
  }

  String _statusNotificationId(
    int reportId,
    String status,
    DateTime changedAt,
  ) {
    final statusKey = status.toLowerCase().replaceAll(' ', '-');
    return 'report-status-user-$reportId-$statusKey-${changedAt.microsecondsSinceEpoch}';
  }

  Future<String?> _notifyStatusChange(
    RescueReport report,
    String status,
    String? outcome,
  ) async {
    if (!['On the way', 'In Progress', 'Resolved'].contains(status)) {
      return null;
    }
    final changedAt = switch (status) {
      'On the way' => report.onTheWayAt,
      'In Progress' => report.inProgressAt,
      'Resolved' => report.resolvedAt,
      _ => DateTime.now(),
    }!;
    final statusKey = status.toLowerCase().replaceAll(' ', '-');
    try {
      await NotificationRepository.instance.create(
        id: _statusNotificationId(report.id, status, changedAt),
        recipientId: report.reporterId,
        title: 'Rescue report updated',
        body: 'The status of report #${report.id} is now $status.',
        kind: 'Reports',
      );
      if (status == 'Resolved') {
        await NotificationRepository.instance.create(
          id: 'report-status-admin-${report.id}-$statusKey-${changedAt.microsecondsSinceEpoch}',
          recipientId: 'admin',
          title: 'Rescue report resolved',
          body: 'Report #${report.id} was resolved. Outcome: $outcome.',
          kind: 'Reports',
        );
      }
    } on Exception catch (error) {
      return 'Status saved, but notifications could not be sent: $error';
    }
    return null;
  }

  Future<void> _saveAll(List<RescueReport> reports) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _reportsKey,
      jsonEncode(reports.map((report) => report.toJson()).toList()),
    );
    if (!saved) {
      throw const ReportStorageException(
          'The rescue reports could not be saved.');
    }
    _publishReports(reports);
  }

  void _publishReports(List<RescueReport> reports) {
    _reports = reports.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    notifyListeners();
  }
}
