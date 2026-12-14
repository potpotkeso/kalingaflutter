import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'announcement_repository.dart';
import 'local_auth_repository.dart';
import 'notification_repository.dart';
import 'organization_repository.dart';
import 'report_repository.dart';
import 'web_platform_stub.dart'
    if (dart.library.js_interop) 'web_platform_web.dart' as platform;

class CrossTabSync {
  CrossTabSync._();

  static final instance = CrossTabSync._();
  static const _sharedPreferencesPrefix = 'flutter.';

  bool _started = false;

  void start() {
    if (!kIsWeb || _started) return;
    _started = true;
    platform.listenToStorageEvents(_handleStorageEvent);
  }

  void _handleStorageEvent(String? key) {
    if (key == null || !key.startsWith(_sharedPreferencesPrefix)) return;
    final preferenceKey = key.substring(_sharedPreferencesPrefix.length);
    final refresh = switch (preferenceKey) {
      'rescueReports' => RescueReportRepository.instance.loadAll,
      'rescueOrganizations' => RescueOrganizationRepository.instance.loadAll,
      'localAuth.accounts' => LocalAuthRepository.instance.loadRegisteredUsers,
      'appNotifications' => NotificationRepository.instance.loadAll,
      'rescueAnnouncements' => RescueAnnouncementRepository.instance.loadAll,
      _ => null,
    };
    if (refresh != null) unawaited(_refresh(preferenceKey, refresh));
  }

  Future<void> _refresh(
    String key,
    Future<Object?> Function() refresh,
  ) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      await refresh();
    } on Exception catch (error, stackTrace) {
      debugPrint('Could not sync shared data "$key": $error\n$stackTrace');
    }
  }
}
