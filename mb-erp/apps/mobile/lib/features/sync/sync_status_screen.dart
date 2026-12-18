import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/db/app_database.dart';
import '../../core/network/api_client.dart';
import '../../core/sync/sync_runner.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_state.dart';

class SyncStatusScreen extends ConsumerStatefulWidget {
  const SyncStatusScreen({super.key});

  @override
  ConsumerState<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends ConsumerState<SyncStatusScreen> {
  bool _syncing = false;

  Future<void> _syncNow() async {
    setState(() => _syncing = true);
    try {
      final res = await ref.read(syncRunnerProvider).runSyncOnce();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sync finished: ${res.pushed} pushed, ${res.failed} failed')),
        );
      }
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider);
    final l10n = AppLocalizations.of(context)!;
    final countsStream = ref.watch(appDatabaseProvider).watchOutboxCounts();

    return Scaffold(
      appBar: AppBar(title: Text('${l10n.navSync} & Account')),
      body: StreamBuilder<({int waiting, int failed})>(
        stream: countsStream,
        builder: (context, snapshot) {
          final waiting = snapshot.data?.waiting ?? 0;
          final failed = snapshot.data?.failed ?? 0;
          final canLogout = waiting == 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppTheme.softOrangeBg,
                    child: Icon(Icons.person, color: AppTheme.primaryOrange),
                  ),
                  title: Text(session.userName.isEmpty ? 'Soumya Sahoo' : session.userName),
                  subtitle: Text(session.isAdmin ? 'Role: Admin (Owner)' : 'Role: Site Supervisor'),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  leading: Icon(
                    failed > 0 ? Icons.cloud_off : Icons.cloud_done,
                    color: failed > 0 ? AppTheme.gaugeRed : AppTheme.successGreen,
                  ),
                  title: Text(waiting == 0 && failed == 0 ? 'All Records Synced' : 'Offline Outbox Queue'),
                  subtitle: Text('Waiting: $waiting · Failed: $failed'),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _syncing ? null : _syncNow,
                icon: const Icon(Icons.sync),
                label: Text(_syncing ? 'Syncing...' : l10n.syncNow),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: canLogout
                    ? () async {
                        await ref.read(apiClientProvider).clearTokens();
                        ref.read(authSessionProvider.notifier).logout();
                        if (context.mounted) context.go('/login');
                      }
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sync pending items before logging out.')),
                        );
                      },
                icon: const Icon(Icons.logout),
                label: const Text('Logout / Switch Role'),
              ),
            ],
          );
        },
      ),
    );
  }
}
