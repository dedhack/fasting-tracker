import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../models/body_metrics.dart';

class FastingBarChart extends StatelessWidget {
  final List<double> dailyHours;
  final List<String> labels;
  final double goalHours;

  const FastingBarChart({
    super.key,
    required this.dailyHours,
    required this.labels,
    required this.goalHours,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final maxData = dailyHours.isEmpty
        ? goalHours
        : dailyHours.reduce((a, b) => a > b ? a : b);
    final maxY = math.max(maxData, goalHours) * 1.18;

    return SizedBox(
      height: 170,
      child: Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: _BarChartPainter(
                values: dailyHours,
                goalValue: goalHours,
                maxY: maxY <= 0 ? 20 : maxY,
                barColor: theme.colorScheme.primary,
                metColor: const Color(0xFF2EC4B6),
                gridColor:
                    isDark ? const Color(0xFF252A38) : const Color(0xFFEBECEF),
                labelColor: theme.textTheme.bodySmall?.color ?? Colors.grey,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: labels
                .map(
                  (l) => Expanded(
                    child: Text(
                      l,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<double> values;
  final double goalValue;
  final double maxY;
  final Color barColor;
  final Color metColor;
  final Color gridColor;
  final Color labelColor;

  _BarChartPainter({
    required this.values,
    required this.goalValue,
    required this.maxY,
    required this.barColor,
    required this.metColor,
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    // Horizontal baseline & mid grid
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      gridPaint,
    );

    // Goal dashed line
    final goalY = size.height * (1 - (goalValue / maxY).clamp(0.0, 1.0));
    final dashPaint = Paint()
      ..color = barColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.4;
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, goalY),
        Offset(math.min(startX + dashWidth, size.width), goalY),
        dashPaint,
      );
      startX += dashWidth + dashSpace;
    }

    // Bars
    final slotWidth = size.width / values.length;
    final barWidth = math.min(slotWidth * 0.46, 26.0);

    for (int i = 0; i < values.length; i++) {
      final v = values[i];
      final barHeight = (v / maxY).clamp(0.0, 1.0) * (size.height - 16);
      final left = i * slotWidth + (slotWidth - barWidth) / 2;
      final top = size.height - barHeight;

      if (v > 0) {
        final rect = RRect.fromRectAndCorners(
          Rect.fromLTWH(left, top, barWidth, barHeight),
          topLeft: const Radius.circular(8),
          topRight: const Radius.circular(8),
        );
        final color = v >= goalValue ? metColor : barColor;
        final paint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color.withValues(alpha: 0.65)],
          ).createShader(rect.outerRect);
        canvas.drawRRect(rect, paint);

        if (values.length <= 7) {
          final tp = TextPainter(
            text: TextSpan(
              text: '${v.toStringAsFixed(0)}h',
              style: TextStyle(
                color: labelColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(
            canvas,
            Offset(left + (barWidth - tp.width) / 2, math.max(0, top - 14)),
          );
        }
      } else {
        final dotRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, size.height - 4, barWidth, 4),
          const Radius.circular(4),
        );
        canvas.drawRRect(dotRect, Paint()..color = gridColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.goalValue != goalValue;
}

class WeightTrendChart extends StatelessWidget {
  final List<WeightEntry> entries;
  final double targetWeightKg;
  final bool useMetric;

  const WeightTrendChart({
    super.key,
    required this.entries,
    required this.targetWeightKg,
    required this.useMetric,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    if (entries.isEmpty) {
      return SizedBox(
        height: 150,
        child: Center(
          child: Text(
            'Log your weight to see your trend curve',
            style: theme.textTheme.bodySmall,
          ),
        ),
      );
    }

    final sorted = [...entries]..sort((a, b) => a.date.compareTo(b.date));
    final display = sorted.length > 12 ? sorted.sublist(sorted.length - 12) : sorted;

    return Column(
      children: [
        SizedBox(
          height: 155,
          width: double.infinity,
          child: CustomPaint(
            painter: _WeightChartPainter(
              entries: display,
              targetKg: targetWeightKg,
              useMetric: useMetric,
              lineColor: const Color(0xFF3A86FF),
              targetColor: const Color(0xFF2EC4B6),
              gridColor:
                  isDark ? const Color(0xFF252A38) : const Color(0xFFEBECEF),
              labelColor: theme.textTheme.bodySmall?.color ?? Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              DateFormat('MMM d').format(display.first.date),
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
            if (display.length > 2)
              Text(
                DateFormat('MMM d').format(display[display.length ~/ 2].date),
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            Text(
              DateFormat('MMM d').format(display.last.date),
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  final List<WeightEntry> entries;
  final double targetKg;
  final bool useMetric;
  final Color lineColor;
  final Color targetColor;
  final Color gridColor;
  final Color labelColor;

  _WeightChartPainter({
    required this.entries,
    required this.targetKg,
    required this.useMetric,
    required this.lineColor,
    required this.targetColor,
    required this.gridColor,
    required this.labelColor,
  });

  double _val(double kg) => useMetric ? kg : kg * 2.2046226218;

  @override
  void paint(Canvas canvas, Size size) {
    final vals = entries.map((e) => _val(e.weightKg)).toList();
    final target = _val(targetKg);
    final rawMin = math.min(vals.reduce(math.min), target);
    final rawMax = math.max(vals.reduce(math.max), target);
    final pad = math.max((rawMax - rawMin) * 0.25, 1.5);
    final minY = rawMin - pad;
    final maxY = rawMax + pad;

    const topPad = 14.0;
    const bottomPad = 10.0;
    final chartH = size.height - topPad - bottomPad;

    double yFor(double v) =>
        topPad + chartH * (1 - ((v - minY) / (maxY - minY)).clamp(0.0, 1.0));

    // Grid lines
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 2; i++) {
      final y = topPad + (chartH / 2) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Target line
    final targetY = yFor(target);
    final dashPaint = Paint()
      ..color = targetColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.4;
    double sx = 0;
    while (sx < size.width) {
      canvas.drawLine(
        Offset(sx, targetY),
        Offset(math.min(sx + 5, size.width), targetY),
        dashPaint,
      );
      sx += 9;
    }

    // Data points
    final points = <Offset>[];
    for (int i = 0; i < vals.length; i++) {
      final x = vals.length == 1
          ? size.width / 2
          : (i / (vals.length - 1)) * (size.width - 16) + 8;
      points.add(Offset(x, yFor(vals[i])));
    }

    if (points.length >= 2) {
      final linePath = Path()..moveTo(points.first.dx, points.first.dy);
      for (int i = 0; i < points.length - 1; i++) {
        final p0 = points[i];
        final p1 = points[i + 1];
        final midX = (p0.dx + p1.dx) / 2;
        linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      }

      final fillPath = Path.from(linePath)
        ..lineTo(points.last.dx, size.height - bottomPad)
        ..lineTo(points.first.dx, size.height - bottomPad)
        ..close();

      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              lineColor.withValues(alpha: 0.25),
              lineColor.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
      );

      canvas.drawPath(
        linePath,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    // Draw dots
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      canvas.drawCircle(p, 5, Paint()..color = Colors.white);
      canvas.drawCircle(p, 3.3, Paint()..color = lineColor);
    }

    // Latest value label
    final latestTp = TextPainter(
      text: TextSpan(
        text: '${vals.last.toStringAsFixed(1)} ${useMetric ? 'kg' : 'lbs'}',
        style: TextStyle(
          color: lineColor,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    latestTp.paint(
      canvas,
      Offset(
        (points.last.dx - latestTp.width).clamp(0, size.width - latestTp.width),
        math.max(0, points.last.dy - 18),
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) =>
      oldDelegate.entries != entries ||
      oldDelegate.targetKg != targetKg ||
      oldDelegate.useMetric != useMetric;
}
