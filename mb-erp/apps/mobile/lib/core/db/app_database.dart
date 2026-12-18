import 'dart:io';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';
import 'package:sqlite3/open.dart';

part 'app_database.g.dart';

class LocalPlaces extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  IntColumn get geofenceM => integer().withDefault(const Constant(200))();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalWorkers extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get workerType => text()();
  IntColumn get dayRatePaise => integer()();
  TextColumn get contractorName => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalEstimateLines extends Table {
  TextColumn get id => text()();
  TextColumn get placeId => text()();
  TextColumn get forDate => text()();
  TextColumn get description => text()();
  TextColumn get category => text()();
  IntColumn get approvedAmountPaise => integer()();
  IntColumn get spentPaise => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalMedia extends Table {
  TextColumn get id => text()();
  TextColumn get localPath => text()();
  TextColumn get thumbPath => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get sha256 => text()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  RealColumn get accuracyM => real().nullable()();
  BoolColumn get isMock => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('PENDING_UPLOAD'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get capturedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncOutbox extends Table {
  TextColumn get id => text()();
  TextColumn get entity => text()();
  TextColumn get op => text()();
  TextColumn get payloadJson => text()();
  TextColumn get idempotencyKey => text()();
  TextColumn get status => text().withDefault(const Constant('PENDING'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

class LocalAttendanceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get placeCode => text()();
  TextColumn get businessDate => text()();
  TextColumn get workerId => text()();
  TextColumn get workerName => text()();
  TextColumn get status => text()(); // PRESENT, ABSENT, NW, OFF
  TextColumn get activity => text()();
  TextColumn get manualReason => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('MANUAL'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  LocalPlaces,
  LocalWorkers,
  LocalEstimateLines,
  LocalMedia,
  SyncOutbox,
  SyncState,
  LocalAttendanceRecords,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openEncryptedDb());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(localAttendanceRecords);
          }
        },
      );

  Future<void> enqueueOutbox({
    required String id,
    required String entity,
    required String op,
    required String payloadJson,
    required String idempotencyKey,
  }) async {
    await into(syncOutbox).insertOnConflictUpdate(
      SyncOutboxCompanion.insert(
        id: id,
        entity: entity,
        op: op,
        payloadJson: payloadJson,
        idempotencyKey: idempotencyKey,
        createdAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<List<SyncOutboxData>> getPendingOutbox({int limit = 50}) {
    return (select(syncOutbox)
          ..where((t) => t.status.equals('PENDING'))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<void> markOutboxDone(String id) async {
    await (update(syncOutbox)..where((t) => t.id.equals(id))).write(
      const SyncOutboxCompanion(status: Value('DONE')),
    );
  }

  Future<void> markOutboxFailed(String id, String error, int attempts, {bool giveUp = false}) async {
    await (update(syncOutbox)..where((t) => t.id.equals(id))).write(
      SyncOutboxCompanion(
        attempts: Value(attempts),
        lastError: Value(error),
        status: Value(giveUp ? 'FAILED' : 'PENDING'),
      ),
    );
  }

  Future<void> insertLocalMedia(LocalMediaCompanion media) {
    return into(localMedia).insertOnConflictUpdate(media);
  }

  Future<List<LocalMediaData>> getPendingMedia() {
    return (select(localMedia)..where((t) => t.status.equals('PENDING_UPLOAD'))).get();
  }

  Future<void> markMediaUploaded(String id) async {
    await (update(localMedia)..where((t) => t.id.equals(id))).write(
      const LocalMediaCompanion(status: Value('UPLOADED')),
    );
  }

  Stream<({int waiting, int failed})> watchOutboxCounts() {
    return select(syncOutbox).watch().map((rows) {
      final waiting = rows.where((r) => r.status == 'PENDING').length;
      final failed = rows.where((r) => r.status == 'FAILED').length;
      return (waiting: waiting, failed: failed);
    });
  }

  Future<String?> getSyncCursor() async {
    final row = await (select(syncState)..where((t) => t.key.equals('cursor'))).getSingleOrNull();
    return row?.value;
  }

  Future<void> setSyncCursor(String cursor) {
    return into(syncState).insertOnConflictUpdate(
      SyncStateCompanion.insert(key: 'cursor', value: cursor),
    );
  }

  Future<void> ensureSeededWorkers() async {
    final existing = await select(localWorkers).get();
    if (existing.isNotEmpty) return;

    const defaults = [
      ('w-0001', 'W-0001', 'Ramesh Behera', 'LABOUR', 54000, 'Gouranga Ojha'),
      ('w-0002', 'W-0002', 'Bikash Swain', 'LABOUR', 60000, 'Gouranga Ojha'),
      ('w-0003', 'W-0003', 'Sarbeswar Sahoo', 'OFFICE_STAFF', 0, 'Direct'),
      ('w-0004', 'W-0004', 'Manoj Nayak', 'LABOUR', 54000, 'Direct'),
      ('w-0005', 'W-0005', 'Prakash Jena', 'LABOUR', 54000, 'Gouranga Ojha'),
      ('w-0006', 'W-0006', 'Suresh Rout', 'LABOUR', 60000, 'Direct'),
    ];
    await batch((b) {
      b.insertAllOnConflictUpdate(
        localWorkers,
        defaults
            .map((w) => LocalWorkersCompanion.insert(
                  id: w.$1,
                  code: w.$2,
                  name: w.$3,
                  workerType: w.$4,
                  dayRatePaise: w.$5,
                  contractorName: Value(w.$6),
                ))
            .toList(),
      );
    });
  }

  Stream<List<LocalWorker>> watchWorkers({String? workerType}) {
    final q = select(localWorkers);
    if (workerType != null) {
      q.where((t) => t.workerType.equals(workerType));
    }
    q.orderBy([(t) => OrderingTerm.asc(t.code)]);
    return q.watch();
  }

  Stream<List<LocalAttendanceRecord>> watchAttendanceForDate(
    String placeCode,
    String businessDate,
  ) {
    return (select(localAttendanceRecords)
          ..where((t) =>
              t.placeCode.equals(placeCode) &
              t.businessDate.equals(businessDate)))
        .watch();
  }

  Stream<List<LocalAttendanceRecord>> watchAttendanceForPlace(String placeCode) {
    return (select(localAttendanceRecords)
          ..where((t) => t.placeCode.equals(placeCode))
          ..orderBy([(t) => OrderingTerm.asc(t.businessDate)]))
        .watch();
  }

  Future<void> upsertAttendanceRecord({
    required String placeCode,
    required String businessDate,
    required String workerId,
    required String workerName,
    required String status,
    required String activity,
    String? manualReason,
    String source = 'MANUAL',
  }) {
    final recordId = '${placeCode}_${businessDate}_$workerId';
    return into(localAttendanceRecords).insertOnConflictUpdate(
      LocalAttendanceRecordsCompanion.insert(
        id: recordId,
        placeCode: placeCode,
        businessDate: businessDate,
        workerId: workerId,
        workerName: workerName,
        status: status,
        activity: activity,
        manualReason: Value(manualReason),
        source: Value(source),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }

  Future<void> saveAttendanceBatch(
    List<LocalAttendanceRecordsCompanion> records,
  ) async {
    await batch((b) {
      b.insertAllOnConflictUpdate(localAttendanceRecords, records);
    });
  }

  Stream<({int present, int total})> watchTodayAttendanceSummary(
    String placeCode,
    String businessDate,
  ) {
    return select(localWorkers)
        .watch()
        .asyncMap((workers) async {
      final labour = workers.where((w) => w.workerType == 'LABOUR').toList();
      final records = await (select(localAttendanceRecords)
            ..where((t) =>
                t.placeCode.equals(placeCode) &
                t.businessDate.equals(businessDate)))
          .get();
      final present = records.where((r) => r.status == 'PRESENT').length;
      return (present: present, total: labour.length);
    });
  }
}

LazyDatabase _openEncryptedDb() {
  return LazyDatabase(() async {
    if (Platform.isAndroid) {
      open.overrideFor(OperatingSystem.android, openCipherOnAndroid);
    }

    const storage = FlutterSecureStorage();
    var dbKey = await storage.read(key: 'mb_erp_sqlcipher_key');
    if (dbKey == null || dbKey.isEmpty) {
      final rand = Random.secure();
      final bytes = List<int>.generate(32, (_) => rand.nextInt(256));
      dbKey = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await storage.write(key: 'mb_erp_sqlcipher_key', value: dbKey);
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'mb_erp_encrypted.sqlite'));
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        rawDb.execute("PRAGMA key = '$dbKey';");
      },
    );
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
