import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  String _stage = 'Excavation';
  int _photos = 0;
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Progress · BALIKUDA-04')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _stage,
            decoration: const InputDecoration(labelText: 'Today\'s Stage / Activity'),
            items: const [
              DropdownMenuItem(value: 'Site Survey', child: Text('Site Survey')),
              DropdownMenuItem(value: 'Site Layout', child: Text('Site Layout')),
              DropdownMenuItem(value: 'Excavation', child: Text('Excavation')),
              DropdownMenuItem(value: 'Breaking', child: Text('Breaking')),
              DropdownMenuItem(value: 'Foundation / PCC', child: Text('Foundation / PCC')),
              DropdownMenuItem(value: 'Steel / Erection', child: Text('Steel / Erection')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _stage = v);
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.pastelBlue,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Site Photos: $_photos / 3 (2–3 required)', style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _photos < 3 ? () => setState(() => _photos += 1) : null,
                  icon: const Icon(Icons.add_a_photo),
                  label: Text(_photos < 3 ? 'Capture Geotagged Photo' : '3 Photos Attached ✓'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              labelText: 'One-Line Note',
              suffixIcon: IconButton(
                tooltip: 'Voice Note',
                icon: const Icon(Icons.mic, color: AppTheme.primaryOrange),
                onPressed: () {
                  _noteController.text = 'Excavation pit 6ft completed on north side';
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Stage Timeline (Planned vs Actual)', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Site Survey · Done (1/1 day)', style: TextStyle(fontSize: 12)),
                  SizedBox(height: 6),
                  OrangeSliderBar(progress: 1.0),
                  SizedBox(height: 12),
                  Text('Excavation · Day 2 of 3 (On Plan)', style: TextStyle(fontSize: 12)),
                  SizedBox(height: 6),
                  OrangeSliderBar(progress: 0.66),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _photos >= 2
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Progress update queued for sync')),
                    );
                    Navigator.of(context).pop();
                  }
                : null,
            child: const Text('Save Progress'),
          ),
        ],
      ),
    );
  }
}
