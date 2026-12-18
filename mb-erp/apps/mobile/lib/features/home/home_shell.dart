import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_state.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final l10n = AppLocalizations.of(context)!;
    final location = GoRouterState.of(context).uri.toString();

    final routes = session.isAdmin
        ? ['/today', '/approvals', '/sites', '/cash', '/more']
        : ['/today', '/sites', '/cash', '/more'];

    var currentIndex = 0;
    for (var i = 0; i < routes.length; i++) {
      if (location.startsWith(routes[i])) {
        currentIndex = i;
        break;
      }
    }

    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard_rounded, color: AppTheme.primaryOrange),
        label: l10n.navToday,
      ),
      if (session.isAdmin)
        NavigationDestination(
          icon: const Icon(Icons.verified_user_outlined),
          selectedIcon: const Icon(Icons.verified_user, color: AppTheme.primaryOrange),
          label: l10n.navApprovals,
        ),
      NavigationDestination(
        icon: const Icon(Icons.cell_tower_outlined),
        selectedIcon: const Icon(Icons.cell_tower, color: AppTheme.primaryOrange),
        label: l10n.navSites,
      ),
      NavigationDestination(
        icon: const Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: const Icon(Icons.account_balance_wallet, color: AppTheme.primaryOrange),
        label: l10n.navCash,
      ),
      NavigationDestination(
        icon: const Icon(Icons.sync_outlined),
        selectedIcon: const Icon(Icons.sync, color: AppTheme.primaryOrange),
        label: l10n.navSync,
      ),
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.softOrangeBg,
        selectedIndex: currentIndex,
        onDestinationSelected: (idx) => context.go(routes[idx]),
        destinations: destinations,
      ),
    );
  }
}
