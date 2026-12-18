import 'package:flutter/material.dart';
import '../../app/theme.dart';

class RegisterWorkerScreen extends StatefulWidget {
  const RegisterWorkerScreen({super.key});

  @override
  State<RegisterWorkerScreen> createState() => _RegisterWorkerScreenState();
}

class _RegisterWorkerScreenState extends State<RegisterWorkerScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String _workerType = 'LABOUR';
  String _contractor = 'Gouranga Ojha';
  bool _consentGiven = false;
  int _facesCaptured = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = _nameController.text.trim().isNotEmpty && _consentGiven && _facesCaptured == 3;

    return Scaffold(
      appBar: AppBar(title: const Text('Register Worker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'Full Name *'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _workerType,
            decoration: const InputDecoration(labelText: 'Worker Type'),
            items: const [
              DropdownMenuItem(value: 'LABOUR', child: Text('Daily Wage Labour')),
              DropdownMenuItem(value: 'OFFICE_STAFF', child: Text('Office Staff')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _workerType = v);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _contractor,
            decoration: const InputDecoration(labelText: 'Contractor'),
            items: const [
              DropdownMenuItem(value: 'Gouranga Ojha', child: Text('Gouranga Ojha')),
              DropdownMenuItem(value: 'Direct', child: Text('Direct (No Contractor)')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _contractor = v);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone (Optional)', prefixText: '+91 '),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.pastelBlue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('DPDP Face Data Consent', style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text(
                  'Read aloud in Odia/Hindi/English: Face photos are used only for daily site attendance and deleted within 30 days after exit.',
                  style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _consentGiven,
                  onChanged: (v) => setState(() => _consentGiven = v ?? false),
                  title: const Text('Worker gave consent', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.pastelLavender,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Face Enrolment: $_facesCaptured / 3 Photos',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Capture Front, Slight Left, and Slight Right (single face check).',
                  style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _facesCaptured < 3
                      ? () => setState(() => _facesCaptured += 1)
                      : null,
                  icon: const Icon(Icons.face_retouching_natural),
                  label: Text(_facesCaptured < 3 ? 'Capture Face (${_facesCaptured + 1}/3)' : '3 Face Photos Ready ✓'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: canSave
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Worker saved & queued for face enrolment')),
                    );
                    Navigator.of(context).pop();
                  }
                : null,
            child: const Text('Save Worker'),
          ),
        ],
      ),
    );
  }
}
