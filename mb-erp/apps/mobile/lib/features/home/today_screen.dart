import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme.dart';
import '../../app/widgets/design_widgets.dart';
import '../../core/db/app_database.dart';
import '../../l10n/app_localizations.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final outboxCounts = ref.watch(appDatabaseProvider).watchOutboxCounts();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            StreamBuilder<({int waiting, int failed})>(
              stream: outboxCounts,
              builder: (context, snap) {
                final healthy = (snap.data?.failed ?? 0) == 0 && (snap.data?.waiting ?? 0) == 0;
                return WelcomeHeader(
                  name: 'Soumya Sahoo',
                  subtitle: 'BALIKUDA-04 · Day 4 of 25',
                  syncHealthy: healthy,
                  onBellTap: () => context.push('/sync'),
                  onProfileTap: () => context.push('/sync'),
                );
              },
            ),
            const SizedBox(height: 16),
            SegmentedPillTabs(
              labels: const ['Details', 'Snippet', 'Analysis'],
              selectedIndex: _tabIndex,
              onChanged: (idx) {
                if (idx == 1) {
                  context.go('/sites');
                } else if (idx == 2) {
                  context.go('/cash');
                } else {
                  setState(() => _tabIndex = idx);
                }
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StreamBuilder<({int present, int total})>(
                    stream: ref.watch(appDatabaseProvider).watchTodayAttendanceSummary(
                          'BALIKUDA-04',
                          DateTime.now().toIso8601String().substring(0, 10),
                        ),
                    builder: (context, attSnap) {
                      final present = attSnap.data?.present ?? 0;
                      final total = attSnap.data?.total ?? 0;
                      final ratio = total > 0 ? present / total : 0.0;
                      final pct = (ratio * 100).round();
                      return ArcMetricCard(
                        title: l10n.attendance,
                        valueText: '$pct%',
                        deltaText: '$present/$total',
                        progress: ratio,
                        arcColor: AppTheme.gaugeGreen,
                        positiveDelta: true,
                        onTap: () => context.push('/attendance'),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ArcMetricCard(
                    title: 'Budget Used',
                    valueText: '35%',
                    deltaText: '-8% saved',
                    progress: 0.35,
                    arcColor: AppTheme.gaugeRed,
                    positiveDelta: false,
                    onTap: () => context.push('/expense/new'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ArcMetricCard(
              title: 'Stage Progress · Excavation',
              valueText: '95%',
              deltaText: 'On Track',
              progress: 0.95,
              arcColor: AppTheme.gaugePurple,
              positiveDelta: true,
              onTap: () => context.go('/sites'),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.verified_outlined, size: 18, color: AppTheme.mutedInk),
                const SizedBox(width: 6),
                const Text(
                  'Ready for Daily Check',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.mutedInk),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => context.push('/attendance'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(124, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: const Text('Take Photo', style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.pastelBlue,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.cell_tower, color: AppTheme.primaryOrange, size: 28),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.quickActions,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.darkInk),
                            ),
                            const Text(
                              '≤ 3 taps · Offline ready',
                              style: TextStyle(fontSize: 12, color: AppTheme.mutedInk),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.3,
                    children: [
                      _QuickActionPill(
                        icon: Icons.groups,
                        label: l10n.attendance,
                        onTap: () => context.push('/attendance'),
                      ),
                      _QuickActionPill(
                        icon: Icons.receipt_long,
                        label: l10n.expense,
                        onTap: () => context.push('/expense/new'),
                      ),
                      _QuickActionPill(
                        icon: Icons.assignment,
                        label: l10n.estimate,
                        onTap: () => context.push('/estimate/new'),
                      ),
                      _QuickActionPill(
                        icon: Icons.add_location_alt,
                        label: l10n.survey,
                        onTap: () => context.push('/survey/new'),
                      ),
                      _QuickActionPill(
                        icon: Icons.construction,
                        label: l10n.progress,
                        onTap: () => context.push('/progress'),
                      ),
                      _QuickActionPill(
                        icon: Icons.badge_outlined,
                        label: l10n.workers,
                        onTap: () => context.push('/workers'),
                      ),
                      _QuickActionPill(
                        icon: Icons.today_outlined,
                        label: l10n.myDay,
                        onTap: () => context.push('/my-day'),
                      ),
                      _QuickActionPill(
                        icon: Icons.sync,
                        label: l10n.navSync,
                        onTap: () => context.push('/sync'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({required this.icon, required this.label, required this.onTap});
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
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
