import 'package:flutter_test/flutter_test.dart';
import 'package:mb_erp_mobile/features/auth/auth_state.dart';

void main() {
  test('AuthSessionNotifier switches cleanly between Supervisor, Admin, and Logout', () {
    final notifier = AuthSessionNotifier();
    expect(notifier.state.isAuthenticated, false);

    notifier.loginAsSupervisor();
    expect(notifier.state.isAuthenticated, true);
    expect(notifier.state.role, AppLoginRole.supervisor);
    expect(notifier.state.isAdmin, false);

    notifier.loginAsAdmin();
    expect(notifier.state.isAuthenticated, true);
    expect(notifier.state.role, AppLoginRole.admin);
    expect(notifier.state.isAdmin, true);

    notifier.logout();
    expect(notifier.state.isAuthenticated, false);
  });
}
