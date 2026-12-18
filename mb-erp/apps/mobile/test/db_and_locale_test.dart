import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mb_erp_mobile/app/locale_provider.dart';
import 'package:mb_erp_mobile/core/db/app_database.dart';

void main() {
  test('AppDatabase enqueues and marks outbox items done in-memory', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.enqueueOutbox(
      id: 'outbox-1',
      entity: 'expense',
      op: 'CREATE',
      payloadJson: '{"amountPaise":40000}',
      idempotencyKey: 'outbox-1-exp',
    );

    final pending = await db.getPendingOutbox();
    expect(pending.length, 1);
    expect(pending.first.entity, 'expense');

    await db.markOutboxDone('outbox-1');
    final afterDone = await db.getPendingOutbox();
    expect(afterDone, isEmpty);

    await db.close();
  });

  test('LocaleNotifier switches between Odia, Hindi, and English', () {
    final notifier = LocaleNotifier();
    expect(notifier.state, const Locale('or'));

    notifier.setLanguage('hi');
    expect(notifier.state, const Locale('hi'));

    notifier.setLanguage('en');
    expect(notifier.state, const Locale('en'));
  });

  test('AppDatabase seeds workers and saves Present/Absent attendance records', () async {
    final db = AppDatabase(NativeDatabase.memory());
    await db.ensureSeededWorkers();

    final labour = await db.watchWorkers(workerType: 'LABOUR').first;
    expect(labour.length, 5);

    await db.upsertAttendanceRecord(
      placeCode: 'BALIKUDA-04',
      businessDate: '2026-11-29',
      workerId: labour[0].id,
      workerName: labour[0].name,
      status: 'PRESENT',
      activity: 'Excavation',
      manualReason: 'Helmet / Cap',
    );
    await db.upsertAttendanceRecord(
      placeCode: 'BALIKUDA-04',
      businessDate: '2026-11-29',
      workerId: labour[1].id,
      workerName: labour[1].name,
      status: 'ABSENT',
      activity: 'Excavation',
      manualReason: 'On leave / Absent',
    );

    final summary = await db.watchTodayAttendanceSummary('BALIKUDA-04', '2026-11-29').first;
    expect(summary.present, 1);
    expect(summary.total, 5);

    await db.close();
  });
}
