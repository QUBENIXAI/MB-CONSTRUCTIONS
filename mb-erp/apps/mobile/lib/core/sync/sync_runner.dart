import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../db/app_database.dart';
import '../network/api_client.dart';
import 'sync_engine.dart';

class SyncRunner {
  SyncRunner(this._db, this._api);

  final AppDatabase _db;
  final ApiClient _api;

  Future<({int pushed, int failed})> runSyncOnce() async {
    // 1. Upload pending media first (max 2 at a time per 06-mobile-app-spec.md §6)
    final pendingMedia = await _db.getPendingMedia();
    for (final media in pendingMedia) {
      final file = File(media.localPath);
      if (!file.existsSync()) continue;
      try {
        final uploadMeta = await _api.getMediaUploadUrl(
          id: media.id,
          kind: media.kind,
          mime: 'image/jpeg',
          bytes: await file.length(),
        );
        final uploadUrl = uploadMeta['uploadUrl'] as String?;
        if (uploadUrl != null) {
          await _api.uploadFileToPresignedUrl(uploadUrl, file, 'image/jpeg');
          await _api.completeMedia(
            id: media.id,
            sha256: media.sha256,
            capturedAt: media.capturedAt,
            isMock: media.isMock,
            lat: media.lat,
            lng: media.lng,
            accuracyM: media.accuracyM,
          );
          await _db.markMediaUploaded(media.id);
        }
      } catch (_) {
        // Keep PENDING_UPLOAD for next retry
      }
    }

    // 2. Push pending outbox items (batches of 50)
    final outboxItems = await _db.getPendingOutbox(limit: 50);
    var pushed = 0;
    var failed = 0;

    if (outboxItems.isNotEmpty) {
      try {
        final payload = outboxItems.map((item) {
          return {
            'id': item.id,
            'entity': item.entity,
            'op': item.op,
            'idempotencyKey': item.idempotencyKey,
            'payload': jsonDecode(item.payloadJson),
          };
        }).toList();

        final res = await _api.syncPush(payload);
        final results = (res['results'] as List?) ?? [];
        for (final r in results) {
          final map = r as Map<String, dynamic>;
          final id = map['id'] as String;
          final status = map['status'] as String?;
          if (status == 'OK') {
            await _db.markOutboxDone(id);
            pushed += 1;
          } else {
            final item = outboxItems.firstWhere((e) => e.id == id);
            final nextAttempts = item.attempts + 1;
            await _db.markOutboxFailed(
              id,
              (map['error'] as String?) ?? 'Rejected',
              nextAttempts,
              giveUp: SyncEngine.shouldGiveUp(nextAttempts),
            );
            failed += 1;
          }
        }
      } catch (e) {
        for (final item in outboxItems) {
          final nextAttempts = item.attempts + 1;
          await _db.markOutboxFailed(
            item.id,
            e.toString(),
            nextAttempts,
            giveUp: SyncEngine.shouldGiveUp(nextAttempts),
          );
        }
        failed = outboxItems.length;
      }
    }

    // 3. Pull latest server cursor
    try {
      final cursor = await _db.getSyncCursor();
      final pullRes = await _api.syncPull(cursor);
      final nextCursor = pullRes['nextCursor'] as String?;
      if (nextCursor != null) {
        await _db.setSyncCursor(nextCursor);
      }
    } catch (_) {
      // Offline / unreachable
    }

    return (pushed: pushed, failed: failed);
  }
}

final syncRunnerProvider = Provider<SyncRunner>((ref) {
  return SyncRunner(ref.watch(appDatabaseProvider), ref.watch(apiClientProvider));
});
