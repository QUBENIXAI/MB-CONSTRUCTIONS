import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppLoginRole { supervisor, admin }

class AuthSession {
  const AuthSession({
    required this.isAuthenticated,
    required this.role,
    required this.userName,
    this.subtitle = '',
  });

  const AuthSession.unauthenticated()
      : isAuthenticated = false,
        role = AppLoginRole.supervisor,
        userName = '',
        subtitle = '';

  final bool isAuthenticated;
  final AppLoginRole role;
  final String userName;
  final String subtitle;

  bool get isAdmin => role == AppLoginRole.admin;
}

class AuthSessionNotifier extends StateNotifier<AuthSession> {
  AuthSessionNotifier() : super(const AuthSession.unauthenticated());

  void loginAsSupervisor({String name = 'Soumya Sahoo'}) {
    state = AuthSession(
      isAuthenticated: true,
      role: AppLoginRole.supervisor,
      userName: name,
      subtitle: 'BALIKUDA-04 · Day 4 of 25',
    );
  }

  void loginAsAdmin({String name = 'Owner · MB Constructions'}) {
    state = AuthSession(
      isAuthenticated: true,
      role: AppLoginRole.admin,
      userName: name,
      subtitle: 'All Sites · Sole Approver',
    );
  }

  void logout() {
    state = const AuthSession.unauthenticated();
  }
}

final authSessionProvider =
    StateNotifierProvider<AuthSessionNotifier, AuthSession>((ref) {
  return AuthSessionNotifier();
});
