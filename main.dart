import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'theme.dart';
import 'screens/admin_dashboard.dart';
import 'screens/auth_screens.dart';
import 'screens/org_dashboard.dart';
import 'local_auth_repository.dart';
import 'organization_repository.dart';
import 'screens/users_dashboard.dart';
import 'cross_tab_sync.dart';
import 'user_session.dart';
import 'api_service.dart';

final _appNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KalingaApp());
}

class KalingaApp extends StatefulWidget {
  final String? initialPath;

  const KalingaApp({super.key, this.initialPath});

  @override
  State<KalingaApp> createState() => _KalingaAppState();
}

class _KalingaAppState extends State<KalingaApp> {
  late Future<void> _sessionLoad;

  @override
  void initState() {
    super.initState();
    CrossTabSync.instance.start();
    _sessionLoad = _loadSession();
  }

  Future<void> _loadSession() async {
    await Future.wait<Object>([
      LocalAuthRepository.instance.loadRegisteredUsers(),
      RescueOrganizationRepository.instance.loadAll(),
    ]);
    await UserSession.instance.load();
    final savedUser = UserSession.instance.user.value;
    if (!savedUser.isAuthenticated) {
      if (savedUser.token.isNotEmpty) await UserSession.instance.clear();
      ApiService.instance.onUnauthorized = _handleUnauthorized;
      return;
    }

    if (savedUser.token.isEmpty) {
      await UserSession.instance.clear();
      ApiService.instance.onUnauthorized = _handleUnauthorized;
      return;
    }

    try {
      final profile =
          ApiUserProfile.fromJson(await ApiService.instance.getProfile());
      await UserSession.instance.save(
        username: profile.username,
        email: profile.email,
        phoneNumber: profile.phoneNumber,
        roleKey: profile.roleKey,
        token: savedUser.token,
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await UserSession.instance.clear();
      } else {
        rethrow;
      }
    } on FormatException {
      await UserSession.instance.clear();
    }
    ApiService.instance.onUnauthorized = _handleUnauthorized;
  }

  Future<void> _handleUnauthorized() async {
    await UserSession.instance.clear();
    if (!mounted) return;
    _appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  String get _initialPath {
    if (widget.initialPath != null) return widget.initialPath!;
    if (!kIsWeb) return '/';
    final uri = Uri.base;
    if (uri.path == '/' && uri.fragment.startsWith('/')) {
      return uri.fragment;
    }
    return uri.path;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
      navigatorKey: _appNavigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Kalinga',
      theme: buildTheme(),
      home: FutureBuilder<void>(
          future: _sessionLoad,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Scaffold(
                  body: Center(child: CircularProgressIndicator()));
            }
            if (snapshot.hasError) {
              return Scaffold(
                  body: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Could not restore your saved session.'),
                const SizedBox(height: 12),
                FilledButton(
                    onPressed: () => setState(() {
                          _sessionLoad = _loadSession();
                        }),
                    child: const Text('Retry'))
              ])));
            }
            return _SessionEntry(initialPath: _initialPath);
          }));
}

class _SessionEntry extends StatelessWidget {
  final String initialPath;

  const _SessionEntry({required this.initialPath});

  @override
  Widget build(BuildContext context) {
    final user = UserSession.instance.user.value;
    final path = Uri.tryParse(initialPath)?.path ?? '/';
    if (user.isAuthenticated) {
      final role = UserRole.values
              .where((value) => value.name == normalizeRoleKey(user.roleKey))
              .firstOrNull ??
          UserRole.users;
      if (role == UserRole.users) {
        return UsersDashboard(initialSelectedIndex: userPageIndexForPath(path));
      }
      if (role == UserRole.organization) return const OrganizationDashboard();
      return const AdminDashboard();
    }

    return LoginScreen(
      redirectPath: path == '/login' ? null : path,
    );
  }
}
