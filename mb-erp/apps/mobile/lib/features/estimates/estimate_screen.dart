import 'package:flutter/material.dart';
import '../../core/utils/money_format.dart';

class EstimateScreen extends StatefulWidget {
  const EstimateScreen({super.key});

  @override
  State<EstimateScreen> createState() => _EstimateScreenState();
}

class _EstimateScreenState extends State<EstimateScreen> {
  int _labourQty = 5;
  int _foodQty = 5;
  bool _includeTanker = true;

  int get _totalPaise =>
      (_labourQty * 60000) + (_foodQty * 8000) + (_includeTanker ? 250000 : 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tomorrow\'s Estimate')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _StepperRow(
              label: 'Labour @ ₹600/day',
              qty: _labourQty,
              onChanged: (q) => setState(() => _labourQty = q),
            ),
            _StepperRow(
              label: 'Food @ ₹80/worker',
              qty: _foodQty,
              onChanged: (q) => setState(() => _foodQty = q),
            ),
            SwitchListTile(
              title: const Text('Water Tanker @ ₹2,500'),
              value: _includeTanker,
              onChanged: (v) => setState(() => _includeTanker = v),
            ),
            const Divider(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Auto Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(
                  MoneyFormat.formatPaise(_totalPaise),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Estimate submitted to Owner')),
                );
                Navigator.of(context).pop();
              },
              child: const Text('Submit Estimate'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({required this.label, required this.qty, required this.onChanged});
  final String label;
  final int qty;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(onPressed: qty > 0 ? () => onChanged(qty - 1) : null, icon: const Icon(Icons.remove_circle_outline)),
          Text('$qty', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          IconButton(onPressed: () => onChanged(qty + 1), icon: const Icon(Icons.add_circle_outline)),
        ],
      ),
    );
  }
}
