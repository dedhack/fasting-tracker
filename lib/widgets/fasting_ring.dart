import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../models/metabolic_stage.dart';

class FastingRing extends StatelessWidget {
  final double progress; // 0.0 to 1.0
  final bool isFasting;
  final int targetHours;
  final Duration displayDuration;
  final bool showRemaining;
  final bool goalReached;
  final MetabolicStage stage;
  final VoidCallback onToggleDisplayMode;

  const FastingRing({
    super.key,
    required this.progress,
    required this.isFasting,
    required this.targetHours,
    required this.displayDuration,
    required this.showRemaining,
    required this.goalReached,
    required this.stage,
    required this.onToggleDisplayMode,
  });

  String _formatHms(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final trackColor =
        isDark ? const Color(0xFF232836) : const Color(0xFFECEEF3);

    return GestureDetector(
      onTap: isFasting ? onToggleDisplayMode : null,
      child: SizedBox(
        width: 276,
        height: 276,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(276, 276),
              painter: _FastingRingPainter(
                progress: isFasting ? progress : 0.0,
                trackColor: trackColor,
                accentColor: isFasting ? stage.color : theme.colorScheme.primary,
                targetHours: targetHours,
                isDark: isDark,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: (isFasting ? stage.color : theme.colorScheme.primary)
                        .withValues(alpha: isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isFasting ? stage.icon : Icons.timelapse_rounded,
                        size: 14,
                        color:
                            isFasting ? stage.color : theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isFasting
                            ? (goalReached ? 'Goal Reached!' : stage.shortName)
                            : 'Ready to Fast',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isFasting
                              ? stage.color
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  isFasting
                      ? (showRemaining ? 'Remaining' : 'Elapsed Time')
                      : 'Target Goal',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isFasting
                      ? _formatHms(displayDuration)
                      : '${targetHours.toString().padLeft(2, '0')}:00:00',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.0,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                if (isFasting)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(progress * 100).round()}% of ${targetHours}h',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.swap_horiz_rounded,
                        size: 15,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                    ],
                  )
                else
                  Text(
                    'Tap Start Fasting below',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 12.5),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FastingRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color accentColor;
  final int targetHours;
  final bool isDark;

  _FastingRingPainter({
    required this.progress,
    required this.trackColor,
    required this.accentColor,
    required this.targetHours,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 20.0;
    final radius = (size.width / 2) - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Track ring
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Subtle milestone ticks around the ring for metabolic stages
    for (final stage in MetabolicStage.stages) {
      if (stage.startHour <= 0 || stage.startHour >= targetHours) continue;
      final frac = stage.startHour / targetHours;
      final angle = -math.pi / 2 + frac * 2 * math.pi;
      final dotPos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final reached = progress >= frac;
      final dotPaint = Paint()
        ..color = reached
            ? Colors.white
            : stage.color.withValues(alpha: isDark ? 0.55 : 0.45);
      canvas.drawCircle(dotPos, reached ? 3.5 : 3.0, dotPaint);
    }

    if (progress <= 0) return;

    final sweepAngle = (progress.clamp(0.0, 1.0)) * 2 * math.pi;

    // Soft glow under the progress arc
    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: isDark ? 0.28 : 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, glowPaint);

    // Gradient progress arc
    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 3 * math.pi / 2,
      colors: [
        const Color(0xFFFF9F1C),
        const Color(0xFFFF6B35),
        accentColor,
      ],
    );

    final arcPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, arcPaint);

    // Glowing progress head knob
    final tipAngle = -math.pi / 2 + sweepAngle;
    final tipOffset = Offset(
      center.dx + radius * math.cos(tipAngle),
      center.dy + radius * math.sin(tipAngle),
    );
    canvas.drawCircle(
      tipOffset,
      strokeWidth * 0.42,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      tipOffset,
      strokeWidth * 0.22,
      Paint()..color = accentColor,
    );
  }

  @override
  bool shouldRepaint(covariant _FastingRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.targetHours != targetHours;
  }
}
