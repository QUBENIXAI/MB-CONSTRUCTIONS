import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../app/theme.dart';
import '../../core/camera/in_app_camera_screen.dart';
import '../../core/db/app_database.dart';
import '../../core/utils/money_format.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key});

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  String _selectedLine = 'Food (5 × ₹80 = ₹400) · Left: ₹400';
  final _amountController = TextEditingController();
  final _payeeController = TextEditingController();
  final _unplannedReasonController = TextEditingController();
  bool _hasBillPhoto = true;
  String? _billMediaId;
  String? _materialMediaId;
  final _noBillReasonController = TextEditingController();

  bool get _isUnplanned => _selectedLine == 'UNPLANNED';
  bool get _isVariableMaterial => _selectedLine.contains('Cement');

  @override
  void dispose() {
    _amountController.dispose();
    _payeeController.dispose();
    _unplannedReasonController.dispose();
    _noBillReasonController.dispose();
    super.dispose();
  }

  Future<void> _captureBillPhoto() async {
    final res = await Navigator.of(context).push<CapturedProofResult>(
      MaterialPageRoute(
        builder: (_) => const InAppCameraScreen(kind: 'BILL', placeName: 'BALIKUDA-04'),
      ),
    );
    if (res != null && mounted) setState(() => _billMediaId = res.mediaId);
  }

  Future<void> _captureMaterialPhoto() async {
    final res = await Navigator.of(context).push<CapturedProofResult>(
      MaterialPageRoute(
        builder: (_) => const InAppCameraScreen(kind: 'MATERIAL', placeName: 'BALIKUDA-04'),
      ),
    );
    if (res != null && mounted) setState(() => _materialMediaId = res.mediaId);
  }

  Future<void> _saveExpense() async {
    final amountRupees = double.tryParse(_amountController.text.trim()) ?? 0;
    if (amountRupees <= 0 || _payeeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter amount and payee name')),
      );
      return;
    }

    final expenseId = const Uuid().v4();
    await ref.read(appDatabaseProvider).enqueueOutbox(
          id: expenseId,
          entity: 'expense',
          op: 'CREATE',
          idempotencyKey: '$expenseId-exp',
          payloadJson: jsonEncode({
            'id': expenseId,
            'placeCode': 'BALIKUDA-04',
            'expenseDate': DateTime.now().toIso8601String().substring(0, 10),
            'line': _selectedLine,
            'unplannedReason': _isUnplanned ? _unplannedReasonController.text.trim() : null,
            'amountPaise': MoneyFormat.rupeesToPaise(amountRupees),
            'payeeName': _payeeController.text.trim(),
            'billMediaId': _hasBillPhoto ? _billMediaId : null,
            'noBillReason': !_hasBillPhoto ? _noBillReasonController.text.trim() : null,
            'materialMediaId': _materialMediaId,
          }),
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Expense saved to encrypted offline outbox')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Expense (≤ 3 Taps)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _selectedLine,
            decoration: const InputDecoration(labelText: 'Approved Estimate Line'),
            items: const [
              DropdownMenuItem(
                value: 'Food (5 × ₹80 = ₹400) · Left: ₹400',
                child: Text('Food (5 × ₹80 = ₹400) · Left: ₹400'),
              ),
              DropdownMenuItem(
                value: 'Water Tanker (₹2,500) · Left: ₹2,500',
                child: Text('Water Tanker (₹2,500) · Left: ₹2,500'),
              ),
              DropdownMenuItem(
                value: 'Cement / Sand (Variable Material)',
                child: Text('Cement / Sand (Variable Material)'),
              ),
              DropdownMenuItem(
                value: 'UNPLANNED',
                child: Text('Unplanned Spend (Requires Reason)'),
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedLine = v);
            },
          ),
          if (_isUnplanned) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _unplannedReasonController,
              decoration: const InputDecoration(labelText: 'Unplanned Spend Reason *'),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount (₹)', prefixText: '₹ '),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _payeeController,
            decoration: const InputDecoration(labelText: 'Payee / Shop Name'),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['Maa Tarini Hotel', 'Kalinga Tanker', 'Odisha Hardware'].map((payee) {
              return ActionChip(
                label: Text(payee, style: const TextStyle(fontSize: 12)),
                onPressed: () => setState(() => _payeeController.text = payee),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Bill Photo Attached'),
            subtitle: const Text('Turning off will flag NO_BILL_PHOTO'),
            value: _hasBillPhoto,
            onChanged: (v) => setState(() => _hasBillPhoto = v),
          ),
          if (_hasBillPhoto)
            OutlinedButton.icon(
              onPressed: _captureBillPhoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_billMediaId != null ? 'Bill Photo Captured ✓' : 'Capture Bill Photo (In-App)'),
            )
          else
            TextField(
              controller: _noBillReasonController,
              decoration: const InputDecoration(labelText: 'Reason for No Bill *'),
            ),
          if (_isVariableMaterial) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.pastelBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: OutlinedButton.icon(
                onPressed: _captureMaterialPhoto,
                icon: const Icon(Icons.camera_alt),
                label: Text(_materialMediaId != null ? 'Material Photo Attached ✓' : 'Add Material Photo at Site *'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saveExpense,
            child: const Text('Save Expense'),
          ),
        ],
      ),
    );
  }
}
