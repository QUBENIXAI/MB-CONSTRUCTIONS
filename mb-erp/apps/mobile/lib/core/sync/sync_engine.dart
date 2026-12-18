import '../config/app_config.dart';

enum SyncHealth { synced, pending, failed }

class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.waitingCount,
    required this.uploadingCount,
    required this.failedCount,
    this.lastSyncedAt,
    this.clockDriftMinutes = 0,
  });

  final int waitingCount;
  final int uploadingCount;
  final int failedCount;
  final DateTime? lastSyncedAt;
  final int clockDriftMinutes;

  SyncHealth get health {
    if (failedCount > 0) return SyncHealth.failed;
    if (waitingCount > 0 || uploadingCount > 0) return SyncHealth.pending;
    return SyncHealth.synced;
  }

  bool get hasClockWarning => clockDriftMinutes.abs() > 10;
  bool get canLogoutSafely => waitingCount == 0 && uploadingCount == 0;
}

class SyncEngine {
  /// Exponential backoff schedule per 06-mobile-app-spec.md §6:
  /// 30s, 2m, 10m, 1h (capped at 1h, max 20 attempts).
  static Duration backoffForAttempt(int attempt) {
    if (attempt <= 1) return const Duration(seconds: 30);
    if (attempt == 2) return const Duration(minutes: 2);
    if (attempt == 3) return const Duration(minutes: 10);
    return const Duration(hours: 1);
  }

  static bool shouldGiveUp(int attempts) => attempts >= AppConfig.maxSyncAttempts;
}
