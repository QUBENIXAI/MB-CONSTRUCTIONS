import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../core/utils/money_format.dart';

class WorkersScreen extends StatefulWidget {
  const WorkersScreen({super.key});

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  int _filter = 0;
  String _query = '';
  final _filters = const ['All', 'Labour', 'Office Staff'];

  final _workers = const [
    {'code': 'W-0001', 'name': 'Ramesh Behera', 'type': 'Labour', 'contractor': 'Gouranga Ojha', 'ratePaise': 54000, 'faces': 3},
    {'code': 'W-0002', 'name': 'Bikash Swain', 'type': 'Labour', 'contractor': 'Gouranga Ojha', 'ratePaise': 60000, 'faces': 3},
    {'code': 'W-0003', 'name': 'Sarbeswar Sahoo', 'type': 'Office Staff', 'contractor': 'Direct', 'ratePaise': 0, 'faces': 3},
    {'code': 'W-0004', 'name': 'Manoj Nayak', 'type': 'Labour', 'contractor': 'Direct', 'ratePaise': 54000, 'faces': 3},
  ];

  @override
  Widget build(BuildContext context) {
    final visible = _workers.where((w) {
      final typeMatch = _filter == 0 ||
          (_filter == 1 && w['type'] == 'Labour') ||
          (_filter == 2 && w['type'] == 'Office Staff');
      final qMatch = _query.isEmpty ||
          (w['name'] as String).toLowerCase().contains(_query.toLowerCase()) ||
          (w['code'] as String).toLowerCase().contains(_query.toLowerCase());
      return typeMatch && qMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Workers & Staff')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryOrange,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/workers/new'),
        icon: const Icon(Icons.person_add),
        label: const Text('Register Worker'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Search worker name or code...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(_filters.length, (i) {
              final active = i == _filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(_filters[i]),
                  selected: active,
                  showCheckmark: false,
                  selectedColor: AppTheme.primaryOrange,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppTheme.mutedInk,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  side: BorderSide.none,
                  onSelected: (_) => setState(() => _filter = i),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          ...visible.map((w) {
            final rate = w['ratePaise'] as int;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.pastelLavender,
                  child: Text(
                    (w['name'] as String)[0],
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkInk),
                  ),
                ),
                title: Text(w['name'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${w['code']} · ${w['type']} · ${w['contractor']}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      rate > 0 ? '${MoneyFormat.formatPaise(rate)}/d' : 'Salaried',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.primaryOrange),
                    ),
                    const Text('3 faces ✓', style: TextStyle(fontSize: 11, color: AppTheme.gaugeGreen)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
