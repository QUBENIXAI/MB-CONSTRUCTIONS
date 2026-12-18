import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/camera/proof_camera_service.dart';

class SurveyScreen extends StatefulWidget {
  const SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  int _step = 0;
  String _operator = 'Airtel';
  String _district = 'Jagatsinghpur';
  String _towerType = 'GBT 30m';
  final _blockVillageController = TextEditingController();
  final _operatorIdController = TextEditingController();

  bool _gpsCaptured = false;
  final Map<String, bool> _photoSlots = {
    'North': false,
    'East': false,
    'South': false,
    'West': false,
    'Access Road': false,
    'Other': false,
  };

  bool _roadAccess = true;
  String _soilType = 'Alluvial / Clay';
  bool _powerLineNearby = false;
  String _waterSource = 'Borewell / Tanker';
  final _dosDontsController = TextEditingController();
  final _risksController = TextEditingController();

  int get _photoCount => _photoSlots.values.where((v) => v).length;

  @override
  void dispose() {
    _blockVillageController.dispose();
    _operatorIdController.dispose();
    _dosDontsController.dispose();
    _risksController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Site Survey (Offline)'),
        actions: [
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Survey draft saved locally')),
              );
            },
            child: const Text('Save Draft'),
          ),
        ],
      ),
      body: Stepper(
        currentStep: _step,
        onStepContinue: () {
          if (_step < 3) {
            setState(() => _step += 1);
          } else {
            if (_photoCount < 4 || !_gpsCaptured) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Capture GPS (≤ 50 m) and at least 4 photos before submitting')),
              );
              return;
            }
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Survey queued — will send to Owner when online')),
            );
            Navigator.of(context).pop();
          }
        },
        onStepCancel: () {
          if (_step > 0) setState(() => _step -= 1);
        },
        steps: [
          Step(
            title: const Text('Site Details'),
            isActive: _step >= 0,
            content: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _operator,
                  decoration: const InputDecoration(labelText: 'Operator'),
                  items: const [
                    DropdownMenuItem(value: 'Airtel', child: Text('Airtel')),
                    DropdownMenuItem(value: 'Jio', child: Text('Jio')),
                    DropdownMenuItem(value: 'Vi', child: Text('Vi')),
                    DropdownMenuItem(value: 'BSNL', child: Text('BSNL')),
                  ],
                  onChanged: (v) => setState(() => _operator = v ?? _operator),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _district,
                  decoration: const InputDecoration(labelText: 'District'),
                  items: const [
                    DropdownMenuItem(value: 'Jagatsinghpur', child: Text('Jagatsinghpur')),
                    DropdownMenuItem(value: 'Cuttack', child: Text('Cuttack')),
                    DropdownMenuItem(value: 'Khordha', child: Text('Khordha')),
                    DropdownMenuItem(value: 'Koraput', child: Text('Koraput')),
                  ],
                  onChanged: (v) => setState(() => _district = v ?? _district),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _towerType,
                  decoration: const InputDecoration(labelText: 'Tower Type'),
                  items: const [
                    DropdownMenuItem(value: 'GBT 30m', child: Text('GBT 30m')),
                    DropdownMenuItem(value: 'RTT', child: Text('RTT')),
                    DropdownMenuItem(value: 'Pole', child: Text('Pole')),
                  ],
                  onChanged: (v) => setState(() => _towerType = v ?? _towerType),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _blockVillageController,
                  decoration: const InputDecoration(labelText: 'Block / Village'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _operatorIdController,
                  decoration: const InputDecoration(labelText: 'Operator Site ID'),
                ),
              ],
            ),
          ),
          Step(
            title: const Text('Tower Point GPS (≤ 50 m)'),
            isActive: _step >= 1,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _gpsCaptured ? 'Captured: 20.1725° N, 86.2981° E (±8 m)' : 'Stand at proposed tower point',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: _gpsCaptured ? AppTheme.gaugeGreen : AppTheme.mutedInk,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    final check = ProofCameraService.validateCaptureLocation(
                      locationEnabled: true,
                      accuracyMeters: 8,
                      isMocked: false,
                      distanceToPlaceMeters: 0,
                    );
                    if (check.allowed) setState(() => _gpsCaptured = true);
                  },
                  icon: const Icon(Icons.my_location),
                  label: const Text('Capture Point'),
                ),
              ],
            ),
          ),
          Step(
            title: Text('Photos ($_photoCount/6 · min 4)'),
            isActive: _step >= 2,
            content: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _photoSlots.keys.map((slot) {
                final done = _photoSlots[slot] ?? false;
                return FilterChip(
                  label: Text(done ? '$slot ✓' : slot),
                  selected: done,
                  selectedColor: AppTheme.pastelMint,
                  onSelected: (v) => setState(() => _photoSlots[slot] = v),
                );
              }).toList(),
            ),
          ),
          Step(
            title: const Text('Checklist & Submit'),
            isActive: _step >= 3,
            content: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Road Access Available'),
                  value: _roadAccess,
                  onChanged: (v) => setState(() => _roadAccess = v),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _soilType,
                  decoration: const InputDecoration(labelText: 'Soil Type'),
                  items: const [
                    DropdownMenuItem(value: 'Alluvial / Clay', child: Text('Alluvial / Clay')),
                    DropdownMenuItem(value: 'Rocky / Laterite', child: Text('Rocky / Laterite')),
                    DropdownMenuItem(value: 'Sandy', child: Text('Sandy')),
                  ],
                  onChanged: (v) => setState(() => _soilType = v ?? _soilType),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Power Line Nearby'),
                  value: _powerLineNearby,
                  onChanged: (v) => setState(() => _powerLineNearby = v),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _waterSource,
                  decoration: const InputDecoration(labelText: 'Water Source'),
                  items: const [
                    DropdownMenuItem(value: 'Borewell / Tanker', child: Text('Borewell / Tanker')),
                    DropdownMenuItem(value: 'Canal / Pond', child: Text('Canal / Pond')),
                  ],
                  onChanged: (v) => setState(() => _waterSource = v ?? _waterSource),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _dosDontsController,
                  decoration: const InputDecoration(labelText: 'Dos and Don\'ts'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _risksController,
                  decoration: const InputDecoration(labelText: 'Site Risks'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
