import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';
import '../../core/utils/money_format.dart';

class _ApprovalItem {
  _ApprovalItem({
    required this.id,
    required this.type,
    required this.siteCode,
    required this.requester,
    required this.title,
    required this.amountPaise,
    this.flagCode,
  });

  final String id;
  final String type;
  final String siteCode;
  final String requester;
  final String title;
  final int amountPaise;
  final String? flagCode;
  String status = 'PENDING';

  bool get hasFlag => flagCode != null;
}

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  int _filterIndex = 0;
  final _filters = const ['All', 'Flagged', 'Estimates', 'Expenses'];

  final List<_ApprovalItem> _items = [
    _ApprovalItem(
      id: '1',
      type: 'Estimate',
      siteCode: 'BALIKUDA-04',
      requester: 'Soumya Sahoo',
      title: 'Tomorrow Estimate (Labour + Food + Tanker)',
      amountPaise: 1015000,
    ),
    _ApprovalItem(
      id: '2',
      type: 'Expense',
      siteCode: 'BALIKUDA-04',
      requester: 'Soumya Sahoo',
      title: 'Water Tanker Extra Trip',
      amountPaise: 300000,
      flagCode: 'OVER_ESTIMATE (+20%)',
    ),
    _ApprovalItem(
      id: '3',
      type: 'Expense',
      siteCode: 'TRISULIA-STORE',
      requester: 'Prakash Mohapatra',
      title: 'Binding Wire & Nails',
      amountPaise: 145000,
    ),
  ];

  List<_ApprovalItem> get _visibleItems {
    final pending = _items.where((e) => e.status == 'PENDING');
    switch (_filterIndex) {
      case 1:
        return pending.where((e) => e.hasFlag).toList();
      case 2:
        return pending.where((e) => e.type == 'Estimate').toList();
      case 3:
        return pending.where((e) => e.type == 'Expense').toList();
      default:
        return pending.toList();
    }
  }

  void _bulkApproveClean() {
    setState(() {
      for (final item in _items) {
        if (item.status == 'PENDING' && !item.hasFlag) {
          item.status = 'APPROVED';
        }
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bulk approved all unflagged items (flagged items held for review)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = _visibleItems;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            WelcomeHeader(
              name: 'Owner · Admin',
              subtitle: 'Approval Inbox (${list.length} waiting)',
              onBellTap: () => context.push('/sync'),
              onProfileTap: () => context.push('/sync'),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_filters.length, (i) {
                  final active = i == _filterIndex;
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
                      onSelected: (_) => setState(() => _filterIndex = i),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            if (list.any((e) => !e.hasFlag))
              OutlinedButton.icon(
                onPressed: _bulkApproveClean,
                icon: const Icon(Icons.done_all, color: AppTheme.primaryOrange),
                label: const Text('Bulk Approve Unflagged Items'),
              ),
            const SizedBox(height: 12),
            if (list.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('All pending approvals cleared!', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ...list.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: item.hasFlag ? AppTheme.pastelPeach : AppTheme.pastelLavender,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${item.type} · ${item.siteCode}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          MoneyFormat.formatPaise(item.amountPaise),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryOrange,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(item.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Requested by ${item.requester}', style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk)),
                    if (item.hasFlag) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCDAD7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'FLAG: ${item.flagCode}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.gaugeRed),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => item.status = 'REJECTED'),
                            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                            child: const Text('Reject'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => setState(() => item.status = 'APPROVED'),
                            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                            child: const Text('Approve'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
