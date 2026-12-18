import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';

class SiteDetailScreen extends StatelessWidget {
  const SiteDetailScreen({super.key, required this.siteCode});
  final String siteCode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(siteCode)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.pastelBlue,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Airtel · Jagatsinghpur', style: TextStyle(fontSize: 13, color: AppTheme.mutedInk)),
                    Chip(label: Text('IN_PROGRESS')),
                  ],
                ),
                SizedBox(height: 6),
                Text('Day 4 of 25 · Excavation', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                SizedBox(height: 12),
                OrangeSliderBar(progress: 0.16),
                SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Allowance Drawn: ₹3,600', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('Budget: ₹1,00,000', style: TextStyle(fontSize: 12, color: AppTheme.mutedInk)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Site Modules', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.2,
            children: [
              _SiteLinkTile(icon: Icons.location_on_outlined, label: 'Survey', onTap: () => context.push('/survey/new')),
              _SiteLinkTile(icon: Icons.badge_outlined, label: 'Workers', onTap: () => context.push('/workers')),
              _SiteLinkTile(icon: Icons.grid_on, label: 'Attendance Grid', onTap: () => context.push('/attendance')),
              _SiteLinkTile(icon: Icons.timeline, label: 'Timeline', onTap: () => context.push('/progress')),
              _SiteLinkTile(icon: Icons.assignment, label: 'Estimates', onTap: () => context.push('/estimate/new')),
              _SiteLinkTile(icon: Icons.receipt_long, label: 'Expenses', onTap: () => context.push('/expense/new')),
            ],
          ),
        ],
      ),
    );
  }
}

class _SiteLinkTile extends StatelessWidget {
  const _SiteLinkTile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.primaryOrange, size: 22),
              const SizedBox(width: 8),
              Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
            ],
          ),
        ),
      ),
    );
  }
}
