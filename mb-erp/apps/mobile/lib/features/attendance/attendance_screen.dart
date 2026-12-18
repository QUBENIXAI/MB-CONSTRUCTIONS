import 'dart:convert';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';
import '../../core/camera/in_app_camera_screen.dart';
import '../../core/db/app_database.dart';

class _DraftMark {
  _DraftMark({
    required this.status,
    required this.activity,
    this.reason,
    this.source = 'MANUAL',
  });

  String status; // PRESENT, ABSENT
  String activity;
  String? reason;
  String source;
}

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key, this.placeCode = 'BALIKUDA-04'});

  final String placeCode;

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  static const _activities = [
    'Site Survey',
    'Site Layout',
    'Excavation',
    'Breaking',
    'Foundation / PCC',
    'Steel / Erection',
  ];

  static const _presentReasons = [
    'Helmet / Cap',
    'Face not visible',
    'New worker',
    'Other',
  ];

  static const _absentReasons = [
    'On leave / Absent',
    'Left early',
    'Not reported',
    'Other',
  ];

  int _tab = 0; // 0 = Capture & Crew, 1 = Unmatched, 2 = Month Grid
  final List<String> _mediaIds = [];
  int _facesDetected = 0;
  bool _saving = false;
  String _bulkActivity = 'Excavation';

  final Map<String, _DraftMark> _draftMarks = {};

  final List<Map<String, String?>> _unmatched = [
    {'crop': 'Face #15', 'workerId': null, 'workerName': null, 'reason': null, 'saved': null},
    {'crop': 'Face #16', 'workerId': null, 'workerName': null, 'reason': null, 'saved': null},
  ];

  String get _todayDate => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(appDatabaseProvider).ensureSeededWorkers());
  }

  Future<void> _captureGroupPhoto() async {
    final res = await Navigator.of(context).push<CapturedProofResult>(
      MaterialPageRoute(
        builder: (_) => InAppCameraScreen(
          kind: 'ATTENDANCE',
          placeName: widget.placeCode,
          detectFaces: true,
        ),
      ),
    );
    if (res != null && mounted) {
      setState(() {
        _mediaIds.add(res.mediaId);
        _facesDetected += res.facesDetected;
      });
    }
  }

  void _setWorkerStatus(LocalWorker worker, String status) {
    setState(() {
      final existing = _draftMarks[worker.id];
      final defaultReason = status == 'PRESENT'
          ? (_mediaIds.isNotEmpty ? 'Matched in group photo' : _presentReasons.first)
          : _absentReasons.first;
      _draftMarks[worker.id] = _DraftMark(
        status: status,
        activity: existing?.activity ?? _bulkActivity,
        reason: existing?.status == status ? existing?.reason : defaultReason,
        source: _mediaIds.isNotEmpty && status == 'PRESENT' ? 'PHOTO' : 'MANUAL',
      );
    });
  }

  void _applyBulkActivity(String activity, List<LocalWorker> workers) {
    setState(() {
      _bulkActivity = activity;
      for (final w in workers) {
        final mark = _draftMarks[w.id];
        if (mark != null) {
          mark.activity = activity;
        }
      }
    });
  }

  Future<void> _saveAndQueueAttendance(
    List<LocalWorker> workers,
    Map<String, LocalAttendanceRecord> savedMap,
  ) async {
    setState(() => _saving = true);
    try {
      final db = ref.read(appDatabaseProvider);
      final now = DateTime.now().toUtc();
      final companions = <LocalAttendanceRecordsCompanion>[];
      final payloadRecords = <Map<String, dynamic>>[];

      for (final w in workers) {
        final draft = _draftMarks[w.id];
        final saved = savedMap[w.id];
        final status = draft?.status ?? saved?.status;
        if (status == null) continue;

        final activity = draft?.activity ?? saved?.activity ?? _bulkActivity;
        final reason = draft?.reason ?? saved?.manualReason;
        final source = draft?.source ?? saved?.source ?? 'MANUAL';
        final recordId = '${widget.placeCode}_${_todayDate}_${w.id}';

        companions.add(
          LocalAttendanceRecordsCompanion.insert(
            id: recordId,
            placeCode: widget.placeCode,
            businessDate: _todayDate,
            workerId: w.id,
            workerName: w.name,
            status: status,
            activity: activity,
            manualReason: Value(reason),
            source: Value(source),
            updatedAt: now,
          ),
        );
        payloadRecords.add({
          'workerId': w.id,
          'workerCode': w.code,
          'workerName': w.name,
          'status': status,
          'activity': activity,
          'manualReason': reason,
          'source': source,
        });
      }

      if (companions.isEmpty && _mediaIds.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Mark at least one worker or take a group photo first.')),
          );
        }
        return;
      }

      if (companions.isNotEmpty) {
        await db.saveAttendanceBatch(companions);
      }

      final sessionId = const Uuid().v4();
      await db.enqueueOutbox(
        id: sessionId,
        entity: 'attendance_session',
        op: 'CREATE',
        idempotencyKey: '$sessionId-att',
        payloadJson: jsonEncode({
          'id': sessionId,
          'placeCode': widget.placeCode,
          'businessDate': _todayDate,
          'mediaIds': _mediaIds,
          'facesDetected': _facesDetected,
          'records': payloadRecords,
        }),
      );

      if (mounted) {
        final presentCount = payloadRecords.where((r) => r['status'] == 'PRESENT').length;
        final absentCount = payloadRecords.where((r) => r['status'] == 'ABSENT').length;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved & queued: $presentCount Present, $absentCount Absent',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveUnmatchedItem(int idx) async {
    final item = _unmatched[idx];
    final workerId = item['workerId'];
    final workerName = item['workerName'];
    final reason = item['reason'];
    if (workerId == null || reason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a worker and reason first.')),
      );
      return;
    }

    final db = ref.read(appDatabaseProvider);
    if (workerId != 'NOT_OUR_WORKER' && workerName != null) {
      await db.upsertAttendanceRecord(
        placeCode: widget.placeCode,
        businessDate: _todayDate,
        workerId: workerId,
        workerName: workerName,
        status: 'PRESENT',
        activity: _bulkActivity,
        manualReason: reason,
        source: 'UNMATCHED_ASSIGN',
      );
    }

    final opId = const Uuid().v4();
    await db.enqueueOutbox(
      id: opId,
      entity: 'attendance_unmatched_assign',
      op: 'CREATE',
      idempotencyKey: '$opId-unm',
      payloadJson: jsonEncode({
        'id': opId,
        'placeCode': widget.placeCode,
        'businessDate': _todayDate,
        'cropLabel': item['crop'],
        'workerId': workerId,
        'reason': reason,
      }),
    );

    if (mounted) {
      setState(() => item['saved'] = 'true');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item['crop']} saved & queued')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(appDatabaseProvider);

    return Scaffold(
      appBar: AppBar(title: Text('Labour Attendance · ${widget.placeCode}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SegmentedPillTabs(
              labels: const ['Crew & Photo', 'Unmatched', 'Month Grid'],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 14),
            if (_tab == 0)
              Expanded(
                child: StreamBuilder<List<LocalWorker>>(
                  stream: db.watchWorkers(workerType: 'LABOUR'),
                  builder: (context, workerSnap) {
                    final workers = workerSnap.data ?? const <LocalWorker>[];
                    return StreamBuilder<List<LocalAttendanceRecord>>(
                      stream: db.watchAttendanceForDate(widget.placeCode, _todayDate),
                      builder: (context, attSnap) {
                        final savedMap = {
                          for (final r in (attSnap.data ?? const <LocalAttendanceRecord>[]))
                            r.workerId: r,
                        };

                        var presentCount = 0;
                        var absentCount = 0;
                        for (final w in workers) {
                          final status = _draftMarks[w.id]?.status ?? savedMap[w.id]?.status;
                          if (status == 'PRESENT') presentCount++;
                          if (status == 'ABSENT') absentCount++;
                        }

                        return Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.pastelBlue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.camera_alt, size: 32, color: AppTheme.primaryOrange),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Photos: ${_mediaIds.length} · Faces: $_facesDetected',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        Text(
                                          'Present: $presentCount · Absent: $absentCount · Total: ${workers.length}',
                                          style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                                        ),
                                      ],
                                    ),
                                  ),
                                  FilledButton.icon(
                                    onPressed: _captureGroupPhoto,
                                    icon: const Icon(Icons.add_a_photo, size: 18),
                                    label: const Text('Photo'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Text('Activity:', style: TextStyle(fontWeight: FontWeight.w600)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _bulkActivity,
                                    isDense: true,
                                    decoration: const InputDecoration(
                                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    ),
                                    items: _activities
                                        .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) _applyBulkActivity(v, workers);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Expanded(
                              child: workers.isEmpty
                                  ? const Center(child: CircularProgressIndicator())
                                  : ListView.builder(
                                      itemCount: workers.length,
                                      itemBuilder: (context, idx) {
                                        final w = workers[idx];
                                        final draft = _draftMarks[w.id];
                                        final saved = savedMap[w.id];
                                        final status = draft?.status ?? saved?.status;
                                        final reason = draft?.reason ?? saved?.manualReason;
                                        final isPresent = status == 'PRESENT';
                                        final isAbsent = status == 'ABSENT';
                                        final reasonOptions = isAbsent ? _absentReasons : _presentReasons;

                                        return Card(
                                          margin: const EdgeInsets.only(bottom: 10),
                                          child: Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Text(
                                                            w.name,
                                                            style: const TextStyle(
                                                              fontWeight: FontWeight.w700,
                                                              fontSize: 15,
                                                            ),
                                                          ),
                                                          Text(
                                                            '${w.code} · ${w.contractorName ?? 'Direct'}',
                                                            style: const TextStyle(
                                                              fontSize: 12,
                                                              color: AppTheme.mutedInk,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    ChoiceChip(
                                                      label: const Text('Present'),
                                                      selected: isPresent,
                                                      selectedColor: AppTheme.pastelMint,
                                                      onSelected: (_) => _setWorkerStatus(w, 'PRESENT'),
                                                    ),
                                                    const SizedBox(width: 6),
                                                    ChoiceChip(
                                                      label: const Text('Absent'),
                                                      selected: isAbsent,
                                                      selectedColor: AppTheme.pastelPeach,
                                                      onSelected: (_) => _setWorkerStatus(w, 'ABSENT'),
                                                    ),
                                                  ],
                                                ),
                                                if (status != null) ...[
                                                  const SizedBox(height: 8),
                                                  DropdownButtonFormField<String>(
                                                    initialValue: reasonOptions.contains(reason)
                                                        ? reason
                                                        : reasonOptions.first,
                                                    isDense: true,
                                                    decoration: InputDecoration(
                                                      labelText: isPresent ? 'Present Reason / Note' : 'Absent Reason',
                                                      contentPadding: const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 8,
                                                      ),
                                                    ),
                                                    items: reasonOptions
                                                        .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                                        .toList(),
                                                    onChanged: (v) {
                                                      if (v == null) return;
                                                      setState(() {
                                                        _draftMarks[w.id] = _DraftMark(
                                                          status: status,
                                                          activity: draft?.activity ?? saved?.activity ?? _bulkActivity,
                                                          reason: v,
                                                          source: draft?.source ?? saved?.source ?? 'MANUAL',
                                                        );
                                                      });
                                                    },
                                                  ),
                                                ],
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _saving
                                    ? null
                                    : () => _saveAndQueueAttendance(workers, savedMap),
                                child: Text(_saving ? 'Saving...' : 'Save & Queue Attendance'),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              )
            else if (_tab == 1)
              Expanded(
                child: StreamBuilder<List<LocalWorker>>(
                  stream: db.watchWorkers(workerType: 'LABOUR'),
                  builder: (context, workerSnap) {
                    final workers = workerSnap.data ?? const <LocalWorker>[];
                    return ListView.builder(
                      itemCount: _unmatched.length,
                      itemBuilder: (context, idx) {
                        final item = _unmatched[idx];
                        final isSaved = item['saved'] == 'true';
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '${item['crop']} — Low Match Score (0.76)',
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    const Spacer(),
                                    if (isSaved)
                                      const Chip(
                                        label: Text('Saved', style: TextStyle(fontSize: 11)),
                                        backgroundColor: AppTheme.pastelMint,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                DropdownButtonFormField<String>(
                                  initialValue: item['workerId'],
                                  decoration: const InputDecoration(labelText: 'Assign Worker'),
                                  items: [
                                    ...workers.map(
                                      (w) => DropdownMenuItem(value: w.id, child: Text('${w.name} (${w.code})')),
                                    ),
                                    const DropdownMenuItem(
                                      value: 'NOT_OUR_WORKER',
                                      child: Text('Not our worker'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    setState(() {
                                      item['workerId'] = v;
                                      item['workerName'] = workers
                                          .where((w) => w.id == v)
                                          .map((w) => w.name)
                                          .firstOrNull;
                                    });
                                  },
                                ),
                                const SizedBox(height: 10),
                                DropdownButtonFormField<String>(
                                  initialValue: item['reason'],
                                  decoration: const InputDecoration(labelText: 'Manual Reason *'),
                                  items: _presentReasons
                                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                                      .toList(),
                                  onChanged: (v) => setState(() => item['reason'] = v),
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton(
                                    onPressed: isSaved ? null : () => _saveUnmatchedItem(idx),
                                    child: const Text('Save Assignment'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              )
            else
              Expanded(
                child: StreamBuilder<List<LocalWorker>>(
                  stream: db.watchWorkers(workerType: 'LABOUR'),
                  builder: (context, workerSnap) {
                    final workers = workerSnap.data ?? const <LocalWorker>[];
                    return StreamBuilder<List<LocalAttendanceRecord>>(
                      stream: db.watchAttendanceForPlace(widget.placeCode),
                      builder: (context, attSnap) {
                        final records = attSnap.data ?? const <LocalAttendanceRecord>[];
                        final dates = <String>{
                          _todayDate,
                          ...records.map((r) => r.businessDate),
                        }.toList()
                          ..sort();

                        final byWorkerDate = <String, String>{
                          for (final r in records) '${r.workerId}_${r.businessDate}': r.status,
                        };

                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SingleChildScrollView(
                            child: DataTable(
                              columns: [
                                const DataColumn(label: Text('Worker')),
                                ...dates.map((d) => DataColumn(label: Text(d.substring(5)))),
                                const DataColumn(label: Text('Days')),
                              ],
                              rows: workers.map((w) {
                                var presentDays = 0;
                                final cells = <DataCell>[DataCell(Text(w.name))];
                                for (final d in dates) {
                                  final st = byWorkerDate['${w.id}_$d'];
                                  if (st == 'PRESENT') presentDays++;
                                  final code = switch (st) {
                                    'PRESENT' => 'BK-04',
                                    'ABSENT' => 'A',
                                    'NW' => 'NW',
                                    'OFF' => 'OFF',
                                    _ => '-',
                                  };
                                  cells.add(DataCell(Text(code)));
                                }
                                cells.add(DataCell(Text('$presentDays')));
                                return DataRow(cells: cells);
                              }).toList(),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
