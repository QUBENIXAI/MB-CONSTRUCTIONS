import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';

class SitesScreen extends StatefulWidget {
  const SitesScreen({super.key});

  @override
  State<SitesScreen> createState() => _SitesScreenState();
}

class _SitesScreenState extends State<SitesScreen> {
  int _filterIndex = 0;
  final _filters = const ['All', 'In Progress', 'Tasks', 'Pending'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryOrange,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/survey/new'),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('New Survey'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => context.go('/today'),
                  icon: const Icon(Icons.chevron_left, size: 28),
                  style: IconButton.styleFrom(backgroundColor: Colors.white),
                ),
                const Expanded(
                  child: Text(
                    'BALIKUDA-04',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: () => context.push('/sync'),
                  icon: const Icon(Icons.more_vert),
                  style: IconButton.styleFrom(backgroundColor: Colors.white),
                ),
              ],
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
            const SizedBox(height: 16),
            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => context.push('/sites/BALIKUDA-04'),
              child: const _StageTaskCard(
              bgColor: AppTheme.pastelLavender,
              location: 'Jagatsinghpur, Odisha',
              statusLabel: 'Pending',
              isPending: true,
              dateText: '28 Nov 2026',
              title: 'Foundation / PCC',
              workerCount: '14',
              progress: 0.45,
              amountText: '₹10,150',
            ),
            ),
            const SizedBox(height: 12),
            const _StageTaskCard(
              bgColor: AppTheme.pastelBlue,
              location: 'Balikuda Site · Airtel',
              statusLabel: 'In Progress',
              isPending: false,
              dateText: '26 Nov 2026',
              title: 'Excavation & Breaking',
              workerCount: '18',
              progress: 0.72,
              amountText: '₹18,400',
            ),
            const SizedBox(height: 12),
            const _StageTaskCard(
              bgColor: AppTheme.pastelPeach,
              location: 'TRISULIA-STORE',
              statusLabel: 'In Progress',
              isPending: false,
              dateText: '24 Nov 2026',
              title: 'Steel Material Shifting',
              workerCount: '8',
              progress: 0.85,
              amountText: '₹6,200',
            ),
          ],
        ),
      ),
    );
  }
}

class _StageTaskCard extends StatelessWidget {
  const _StageTaskCard({
    required this.bgColor,
    required this.location,
    required this.statusLabel,
    required this.isPending,
    required this.dateText,
    required this.title,
    required this.workerCount,
    required this.progress,
    required this.amountText,
  });

  final Color bgColor;
  final String location;
  final String statusLabel;
  final bool isPending;
  final String dateText;
  final String title;
  final String workerCount;
  final double progress;
  final String amountText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 15, color: AppTheme.mutedInk),
              const SizedBox(width: 4),
              Expanded(
                child: Text(location, style: const TextStyle(fontSize: 12, color: AppTheme.mutedInk)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isPending ? const Color(0xFFFCDAD7) : const Color(0xFFFEF08A),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isPending ? AppTheme.gaugeRed : const Color(0xFF854D0E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dateText, style: const TextStyle(fontSize: 11, color: AppTheme.mutedInk)),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.darkInk),
                    ),
                  ],
                ),
              ),
              _AvatarStack(countText: workerCount),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: OrangeSliderBar(progress: progress)),
              const SizedBox(width: 12),
              Text(
                amountText,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.primaryOrange),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack({required this.countText});
  final String countText;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 82,
      height: 28,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            child: CircleAvatar(radius: 13, backgroundColor: Color(0xFFCBD5E1), child: Icon(Icons.person, size: 14)),
          ),
          const Positioned(
            left: 16,
            child: CircleAvatar(radius: 13, backgroundColor: Color(0xFFFDE68A), child: Icon(Icons.person, size: 14)),
          ),
          const Positioned(
            left: 32,
            child: CircleAvatar(radius: 13, backgroundColor: Color(0xFFBFDBFE), child: Icon(Icons.person, size: 14)),
          ),
          Positioned(
            left: 48,
            child: CircleAvatar(
              radius: 13,
              backgroundColor: AppTheme.darkInk,
              child: Text(countText, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
