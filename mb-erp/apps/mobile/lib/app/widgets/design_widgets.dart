import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({
    super.key,
    required this.name,
    this.subtitle = 'Welcome Back',
    this.onBellTap,
    this.onProfileTap,
    this.syncHealthy = true,
  });

  final String name;
  final String subtitle;
  final VoidCallback? onBellTap;
  final VoidCallback? onProfileTap;
  final bool syncHealthy;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: const TextStyle(fontSize: 13, color: AppTheme.mutedInk)),
              const SizedBox(height: 2),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkInk,
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onBellTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications_none_rounded, color: AppTheme.darkInk, size: 22),
                Positioned(
                  top: 10,
                  right: 11,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: syncHealthy ? AppTheme.gaugeGreen : AppTheme.primaryOrange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        InkWell(
          onTap: onProfileTap,
          borderRadius: BorderRadius.circular(22),
          child: CircleAvatar(
            radius: 22,
            backgroundColor: AppTheme.pastelAmber,
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'S',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkInk),
            ),
          ),
        ),
      ],
    );
  }
}

class SegmentedPillTabs extends StatelessWidget {
  const SegmentedPillTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == selectedIndex;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: active ? AppTheme.primaryOrange : Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppTheme.mutedInk,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class ArcMetricCard extends StatelessWidget {
  const ArcMetricCard({
    super.key,
    required this.title,
    required this.valueText,
    required this.deltaText,
    required this.progress,
    required this.arcColor,
    required this.positiveDelta,
    this.onTap,
  });

  final String title;
  final String valueText;
  final String deltaText;
  final double progress;
  final Color arcColor;
  final bool positiveDelta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.track_changes, size: 16, color: arcColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.mutedInk),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.north_east, size: 15, color: AppTheme.mutedInk),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        valueText,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.darkInk),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: positiveDelta ? AppTheme.pastelMint : AppTheme.pastelPeach,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          deltaText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: positiveDelta ? const Color(0xFF15803D) : AppTheme.gaugeRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 52,
                  height: 44,
                  child: CustomPaint(
                    painter: _QuarterArcPainter(progress: progress, color: arcColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuarterArcPainter extends CustomPainter {
  _QuarterArcPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final trackPaint = Paint()
      ..color = const Color(0xFFEEEAE4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(4, 4, size.width * 1.4, size.height * 1.6);
    canvas.drawArc(rect, math.pi, math.pi * 0.55, false, trackPaint);
    canvas.drawArc(rect, math.pi, math.pi * 0.55 * progress.clamp(0.0, 1.0), false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _QuarterArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class CircularScoreGauge extends StatelessWidget {
  const CircularScoreGauge({
    super.key,
    required this.percentText,
    required this.subtitle,
    required this.progress,
  });

  final String percentText;
  final String subtitle;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 170,
      height: 170,
      child: CustomPaint(
        painter: _FullRingPainter(progress: progress),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                percentText,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppTheme.darkInk),
              ),
              Text(subtitle, style: const TextStyle(fontSize: 13, color: AppTheme.mutedInk)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullRingPainter extends CustomPainter {
  _FullRingPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 16;

    final trackPaint = Paint()
      ..color = const Color(0xFFEADFD2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 22
      ..strokeCap = StrokeCap.round;

    final arcPaint = Paint()
      ..color = AppTheme.primaryOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 11),
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FullRingPainter oldDelegate) => oldDelegate.progress != progress;
}

class OrangeSliderBar extends StatelessWidget {
  const OrangeSliderBar({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.05, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final fillWidth = constraints.maxWidth * clamped;
        return Container(
          height: 12,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              Container(
                width: fillWidth,
                height: 12,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEA580C), Color(0xFFF59E0B)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Positioned(
                left: (fillWidth - 10).clamp(0, constraints.maxWidth - 14),
                child: Container(
                  width: 6,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.primaryOrange, width: 1.5),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
