import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';
import '../../core/utils/money_format.dart';

class CashScreen extends StatefulWidget {
  const CashScreen({super.key});

  @override
  State<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends State<CashScreen> {
  int _ledgerFilter = 0; // 0 = All, 1 = Advances, 2 = Expenses

  final _entries = const [
    {'type': 'ADVANCE', 'title': 'Advance Received (UPI)', 'sub': '22 Oct 2026 · Estimate #11082', 'amount': '+₹10,500', 'proof': 'UTR: 629510442188'},
    {'type': 'EXPENSE', 'title': 'Approved Site Expenses', 'sub': '22 Oct 2026 · Voucher #11082', 'amount': '-₹10,240', 'proof': 'Bill Photo Verified · BALIKUDA-04'},
  ];

  void _showEntryDetail(Map<String, String> entry) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(entry['title']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(entry['sub']!, style: const TextStyle(color: AppTheme.mutedInk)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppTheme.pastelBlue, borderRadius: BorderRadius.circular(16)),
              child: Text('Proof: ${entry['proof']!}', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const int officialBalancePaise = 26000;
    const int pendingApprovalPaise = 40000;
    final filtered = _entries.where((e) {
      if (_ledgerFilter == 1) return e['type'] == 'ADVANCE';
      if (_ledgerFilter == 2) return e['type'] == 'EXPENSE';
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            WelcomeHeader(
              name: 'Soumya Sahoo',
              subtitle: 'Cash & Analysis',
              onBellTap: () => context.push('/sync'),
              onProfileTap: () => context.push('/sync'),
            ),
            const SizedBox(height: 16),
            SegmentedPillTabs(
              labels: const ['Details', 'Snippet', 'Analysis'],
              selectedIndex: 2,
              onChanged: (idx) {
                if (idx == 0) context.go('/today');
                if (idx == 1) context.go('/sites');
              },
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                children: [
                  CircularScoreGauge(
                    percentText: '95%',
                    subtitle: 'Estimate Match',
                    progress: 0.95,
                  ),
                  SizedBox(height: 18),
                  _ProgressRow(label: 'Attendance Proof', percentText: '90%', progress: 0.90),
                  SizedBox(height: 10),
                  _ProgressRow(label: 'Allowance Drawn', percentText: '60%', progress: 0.60),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Operating Data',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.darkInk),
                ),
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ledger PDF statement queued')),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('Statement PDF'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _OperatingDataCard(
                    bgColor: AppTheme.pastelLavender,
                    icon: Icons.account_balance,
                    label: 'Official Balance',
                    amount: MoneyFormat.formatPaise(officialBalancePaise),
                    onTap: () => context.push('/estimate/new'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OperatingDataCard(
                    bgColor: AppTheme.pastelBlue,
                    icon: Icons.hourglass_top_rounded,
                    label: 'Pending Approval',
                    amount: MoneyFormat.formatPaise(pendingApprovalPaise),
                    onTap: () => context.push('/expense/new'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(3, (i) {
                const labels = ['All', 'Advances', 'Expenses'];
                final active = i == _ledgerFilter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(labels[i]),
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
                    onSelected: (_) => setState(() => _ledgerFilter = i),
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            ...filtered.map((e) {
              final isAdv = e['type'] == 'ADVANCE';
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => _showEntryDetail(e),
                  leading: CircleAvatar(
                    backgroundColor: isAdv ? AppTheme.pastelMint : AppTheme.pastelPeach,
                    child: Icon(
                      isAdv ? Icons.arrow_downward : Icons.arrow_upward,
                      color: isAdv ? const Color(0xFF15803D) : AppTheme.gaugeRed,
                    ),
                  ),
                  title: Text(e['title']!, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(e['sub']!),
                  trailing: Text(
                    e['amount']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isAdv ? const Color(0xFF15803D) : AppTheme.gaugeRed,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({required this.label, required this.percentText, required this.progress});
  final String label;
  final String percentText;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.circle, size: 7, color: AppTheme.primaryOrange),
        const SizedBox(width: 8),
        SizedBox(
          width: 112,
          child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk)),
        ),
        Expanded(child: OrangeSliderBar(progress: progress)),
        const SizedBox(width: 10),
        Text(percentText, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _OperatingDataCard extends StatelessWidget {
  const _OperatingDataCard({
    required this.bgColor,
    required this.icon,
    required this.label,
    required this.amount,
    required this.onTap,
  });

  final Color bgColor;
  final IconData icon;
  final String label;
  final String amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.white,
                  child: Icon(icon, size: 17, color: AppTheme.darkInk),
                ),
                const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.north_east, size: 14, color: AppTheme.darkInk),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk)),
            const SizedBox(height: 4),
            Text(
              amount,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.darkInk),
            ),
          ],
        ),
      ),
    );
  }
}
