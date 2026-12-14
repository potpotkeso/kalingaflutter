import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'notification_repository.dart';

class OrganizationDocumentReference {
  final String name;
  final int sizeBytes;
  final String category;
  final String? mimeType;
  final String? dataBase64;

  const OrganizationDocumentReference({
    required this.name,
    required this.sizeBytes,
    required this.category,
    this.mimeType,
    this.dataBase64,
  });

  Map<String, Object?> toJson() => {
        'name': name,
        'sizeBytes': sizeBytes,
        'category': category,
        'mimeType': mimeType,
        'dataBase64': dataBase64,
      };

  factory OrganizationDocumentReference.fromJson(Map<String, dynamic> json) =>
      OrganizationDocumentReference(
        name: json['name'] as String? ?? '',
        sizeBytes: json['sizeBytes'] as int? ?? 0,
        category: json['category'] as String? ?? '',
        mimeType: json['mimeType'] as String?,
        dataBase64: json['dataBase64'] as String?,
      );
}

class RescueOrganizationAccount {
  final String name;
  final String organizationType;
  final String organizationTypeOther;
  final String permitNumber;
  final String mission;
  final String yearEstablished;
  final String address;
  final String barangay;
  final String city;
  final String province;
  final String postalCode;
  final String representativeName;
  final String representativePosition;
  final String contactNumber;
  final String email;
  final String password;
  final String activityDescription;
  final List<OrganizationDocumentReference> documents;
  final String status;
  final String rejectionReason;
  final DateTime submittedAt;
  final DateTime? reviewedAt;

  const RescueOrganizationAccount({
    required this.name,
    required this.email,
    this.password = '',
    this.organizationType = '',
    this.organizationTypeOther = '',
    this.permitNumber = '',
    this.mission = '',
    this.yearEstablished = '',
    this.address = '',
    this.barangay = '',
    this.city = '',
    this.province = '',
    this.postalCode = '',
    this.representativeName = '',
    this.representativePosition = '',
    this.contactNumber = '',
    this.activityDescription = '',
    this.documents = const [],
    this.status = 'Pending Verification',
    this.rejectionReason = '',
    required this.submittedAt,
    this.reviewedAt,
  });

  Map<String, Object?> toJson() => {
        'name': name,
        'organizationType': organizationType,
        'organizationTypeOther': organizationTypeOther,
        'permitNumber': permitNumber,
        'mission': mission,
        'yearEstablished': yearEstablished,
        'address': address,
        'barangay': barangay,
        'city': city,
        'province': province,
        'postalCode': postalCode,
        'representativeName': representativeName,
        'representativePosition': representativePosition,
        'contactNumber': contactNumber,
        'email': email,
        'activityDescription': activityDescription,
        'documents': documents.map((document) => document.toJson()).toList(),
        'status': status,
        'rejectionReason': rejectionReason,
        'submittedAt': submittedAt.toIso8601String(),
        'reviewedAt': reviewedAt?.toIso8601String(),
      };

  factory RescueOrganizationAccount.fromJson(Map<String, dynamic> json) =>
      RescueOrganizationAccount(
        name: json['name'] as String? ?? '',
        organizationType: json['organizationType'] as String? ?? '',
        organizationTypeOther: json['organizationTypeOther'] as String? ?? '',
        permitNumber: json['permitNumber'] as String? ?? '',
        mission: json['mission'] as String? ?? '',
        yearEstablished: json['yearEstablished'] as String? ?? '',
        address: json['address'] as String? ?? '',
        barangay: json['barangay'] as String? ?? '',
        city: json['city'] as String? ?? '',
        province: json['province'] as String? ?? '',
        postalCode: json['postalCode'] as String? ?? '',
        representativeName: json['representativeName'] as String? ?? '',
        representativePosition: json['representativePosition'] as String? ?? '',
        contactNumber: json['contactNumber'] as String? ?? '',
        email: json['email'] as String? ?? '',
        password: '',
        activityDescription: json['activityDescription'] as String? ?? '',
        documents: (json['documents'] as List<dynamic>? ?? [])
            .map((item) => OrganizationDocumentReference.fromJson(
                Map<String, dynamic>.from(item as Map)))
            .toList(),
        status: json['status'] as String? ?? 'Pending Verification',
        rejectionReason: json['rejectionReason'] as String? ?? '',
        submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
            DateTime.now(),
        reviewedAt: DateTime.tryParse(json['reviewedAt'] as String? ?? ''),
      );

  RescueOrganizationAccount copyWith({
    String? status,
    String? password,
    String? rejectionReason,
    DateTime? submittedAt,
    DateTime? reviewedAt,
    String? barangay,
    bool clearReviewedAt = false,
  }) =>
      RescueOrganizationAccount(
        name: name,
        organizationType: organizationType,
        organizationTypeOther: organizationTypeOther,
        mission: mission,
        yearEstablished: yearEstablished,
        address: address,
        barangay: barangay ?? this.barangay,
        city: city,
        province: province,
        postalCode: postalCode,
        representativeName: representativeName,
        representativePosition: representativePosition,
        contactNumber: contactNumber,
        email: email,
        password: password ?? this.password,
        permitNumber: permitNumber,
        activityDescription: activityDescription,
        documents: documents,
        status: status ?? this.status,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        submittedAt: submittedAt ?? this.submittedAt,
        reviewedAt: clearReviewedAt ? null : reviewedAt ?? this.reviewedAt,
      );
}

class DuplicateOrganizationAccountException implements Exception {
  const DuplicateOrganizationAccountException();

  @override
  String toString() => 'An account already exists with this email.';
}

class OrganizationAccountNotFoundException implements Exception {
  const OrganizationAccountNotFoundException();

  @override
  String toString() => 'The organization account was not found.';
}

class OrganizationStorageException implements Exception {
  final String message;

  const OrganizationStorageException(this.message);

  @override
  String toString() => message;
}

class RescueOrganizationRepository extends ChangeNotifier {
  RescueOrganizationRepository._();

  static final instance = RescueOrganizationRepository._();
  static const _organizationsKey = 'rescueOrganizations';
  List<RescueOrganizationAccount> _organizations = [];
  bool _hasLoaded = false;
  String? _lastLoadedData;

  List<RescueOrganizationAccount> get organizations =>
      List.unmodifiable(_organizations);
  bool get hasLoaded => _hasLoaded;

  RescueOrganizationAccount? cachedByEmail(String email) {
    final normalizedEmail = email.trim().toLowerCase();
    return _organizations
        .where((organization) =>
            organization.email.trim().toLowerCase() == normalizedEmail)
        .firstOrNull;
  }

  Future<List<RescueOrganizationAccount>> loadAll() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_organizationsKey);
    final decoded = saved == null ? null : jsonDecode(saved);
    final organizations = decoded is List
        ? decoded
            .map((record) => RescueOrganizationAccount.fromJson(
                Map<String, dynamic>.from(record as Map)))
            .toList()
        : <RescueOrganizationAccount>[];
    final hadSavedPasswords = decoded is List &&
        decoded
            .whereType<Map>()
            .any((record) => record.containsKey('password'));
    var normalizedSaved = saved;
    if (hadSavedPasswords) {
      normalizedSaved = jsonEncode(
        organizations.map((organization) => organization.toJson()).toList(),
      );
      final migrated =
          await preferences.setString(_organizationsKey, normalizedSaved);
      if (!migrated) {
        throw const OrganizationStorageException(
          'Could not remove old local credentials from storage.',
        );
      }
    }
    if (!_hasLoaded || normalizedSaved != _lastLoadedData) {
      _lastLoadedData = normalizedSaved;
      _publishOrganizations(organizations);
    }
    return _organizations.toList();
  }

  Future<List<RescueOrganizationAccount>> loadAvailable() async {
    if (!_hasLoaded) await loadAll();
    return _organizations
        .where((organization) => organization.status == 'Approved')
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<List<RescueOrganizationAccount>> eligibleForReport(
    String reportCity, {
    String reportBarangay = '',
  }) async {
    final approvedOrganizations = await loadAvailable();
    final normalizedReportCity = reportCity.trim().toLowerCase();
    final eligible = approvedOrganizations.where((organization) {
      final organizationCity = organization.city.trim().toLowerCase();
      return normalizedReportCity.isEmpty ||
          organizationCity.isEmpty ||
          normalizedReportCity == organizationCity;
    }).toList();
    final normalizedBarangay = reportBarangay.trim().toLowerCase();
    eligible.sort((a, b) {
      int rank(RescueOrganizationAccount organization) {
        if (normalizedBarangay.isNotEmpty &&
            organization.barangay.trim().toLowerCase() == normalizedBarangay) {
          return 0;
        }
        if (normalizedReportCity.isNotEmpty &&
            organization.city.trim().toLowerCase() == normalizedReportCity) {
          return 1;
        }
        return 2;
      }

      return rank(a).compareTo(rank(b));
    });
    return eligible;
  }

  Future<RescueOrganizationAccount?> findAccount({
    required String email,
  }) async {
    return findByEmail(email);
  }

  Future<RescueOrganizationAccount?> findByNameAndEmail({
    required String name,
    required String email,
  }) async {
    final normalizedName = name.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    for (final organization in await loadAll()) {
      if (organization.name.trim().toLowerCase() == normalizedName &&
          organization.email.trim().toLowerCase() == normalizedEmail) {
        return organization;
      }
    }
    return null;
  }

  Future<RescueOrganizationAccount?> findByEmail(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    for (final organization in await loadAll()) {
      if (organization.email.trim().toLowerCase() == normalizedEmail) {
        return organization;
      }
    }
    return null;
  }

  Future<void> submitApplication(RescueOrganizationAccount application) async {
    final organizations = await loadAll();
    final normalizedEmail = application.email.trim().toLowerCase();
    final existing = organizations.where((organization) =>
        organization.email.trim().toLowerCase() == normalizedEmail);
    final existingAccounts = existing.toList();
    if (existingAccounts.any((organization) =>
        organization.email.trim().toLowerCase() != normalizedEmail ||
        organization.status != 'Rejected')) {
      throw const DuplicateOrganizationAccountException();
    }

    final existingApplication = existingAccounts
        .where((organization) =>
            organization.email.trim().toLowerCase() == normalizedEmail)
        .firstOrNull;
    final savedApplication =
        application.password.isEmpty && existingApplication != null
            ? application.copyWith(password: existingApplication.password)
            : application;
    organizations.removeWhere((organization) =>
        organization.email.trim().toLowerCase() == normalizedEmail);
    organizations.add(savedApplication.copyWith(
      status: 'Pending Verification',
      rejectionReason: '',
      submittedAt: DateTime.now(),
      clearReviewedAt: true,
    ));
    await _saveAll(organizations);
    await NotificationRepository.instance.create(
      recipientId: 'admin',
      title: 'Organization application submitted',
      body: '${savedApplication.name} is awaiting verification.',
      kind: 'Organizations',
    );
  }

  Future<void> approve(String email) async {
    await _review(email, status: 'Approved');
  }

  Future<void> reject(String email, String reason) async {
    await _review(
      email,
      status: 'Rejected',
      rejectionReason: reason.trim(),
    );
  }

  Future<void> delete(String email) async {
    final organizations = await loadAll();
    final normalizedEmail = email.trim().toLowerCase();
    final exists = organizations.any((organization) =>
        organization.email.trim().toLowerCase() == normalizedEmail);
    if (!exists) {
      throw const OrganizationAccountNotFoundException();
    }
    organizations.removeWhere((organization) =>
        organization.email.trim().toLowerCase() == normalizedEmail);
    await _saveAll(organizations);
  }

  Future<void> _review(
    String email, {
    required String status,
    String rejectionReason = '',
  }) async {
    final organizations = await loadAll();
    final index = organizations.indexWhere((organization) =>
        organization.email.toLowerCase() == email.toLowerCase());
    if (index == -1) {
      throw StateError('The organization application was not found.');
    }
    organizations[index] = organizations[index].copyWith(
      status: status,
      rejectionReason: rejectionReason,
      reviewedAt: DateTime.now(),
    );
    await _saveAll(organizations);
    await NotificationRepository.instance.create(
      recipientId: organizations[index].email,
      title: 'Organization application reviewed',
      body: status == 'Rejected'
          ? 'Your organization application was rejected. ${rejectionReason.trim()}'
          : 'Your organization application was approved.',
      kind: 'Organizations',
    );
  }

  Future<void> _saveAll(List<RescueOrganizationAccount> organizations) async {
    final preferences = await SharedPreferences.getInstance();
    final serialized = jsonEncode(
      organizations.map((organization) => organization.toJson()).toList(),
    );
    late final bool saved;
    try {
      saved = await preferences.setString(_organizationsKey, serialized);
    } on Exception {
      throw const OrganizationStorageException(
          'Could not save the application. Browser storage may be full. Free up storage and try again.');
    }
    if (!saved) {
      throw const OrganizationStorageException(
          'Could not save the application. Browser storage may be full. Free up storage and try again.');
    }
    _lastLoadedData = serialized;
    _publishOrganizations(organizations);
  }

  void _publishOrganizations(List<RescueOrganizationAccount> organizations) {
    _organizations = organizations.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    _hasLoaded = true;
    notifyListeners();
  }
}
