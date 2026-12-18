import 'package:flutter/material.dart';
import '../../app/theme.dart';

class MyDayScreen extends StatefulWidget {
  const MyDayScreen({super.key});

  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  String _place = 'BALIKUDA-04 (Tower Site)';
  String _activity = 'Site Survey';
  bool _photoTaken = false;
  final _noteController = TextEditingController();

  bool get _needsPhoto => _place.contains('Tower Site');

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Office Staff — My Day')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _place,
            decoration: const InputDecoration(labelText: 'Where are you today?'),
            items: const [
              DropdownMenuItem(value: 'BALIKUDA-04 (Tower Site)', child: Text('BALIKUDA-04 (Tower Site)')),
              DropdownMenuItem(value: 'TRISULIA-STORE (Store)', child: Text('TRISULIA-STORE (Store)')),
              DropdownMenuItem(value: 'HO (Office)', child: Text('HO (Office)')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _place = v);
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _activity,
            decoration: const InputDecoration(labelText: 'Activity'),
            items: const [
              DropdownMenuItem(value: 'Site Survey', child: Text('Site Survey')),
              DropdownMenuItem(value: 'Site Layout', child: Text('Site Layout')),
              DropdownMenuItem(value: 'Excavation', child: Text('Excavation')),
              DropdownMenuItem(value: 'Office', child: Text('Office')),
              DropdownMenuItem(value: 'No Work', child: Text('No Work')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _activity = v);
            },
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Note (Optional)'),
          ),
          if (_needsPhoto) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.pastelPeach,
                borderRadius: BorderRadius.circular(18),
              ),
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _photoTaken = true),
                icon: const Icon(Icons.camera_alt),
                label: Text(_photoTaken ? 'Geotagged Site Photo Attached ✓' : 'Take Geotagged Site Photo *'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: (!_needsPhoto || _photoTaken)
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('My Day log saved')),
                    );
                    Navigator.of(context).pop();
                  }
                : null,
            child: const Text('Save My Day'),
          ),
        ],
      ),
    );
  }
}
