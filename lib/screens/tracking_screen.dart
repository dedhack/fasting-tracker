import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../state/app_state.dart';
import '../widgets/charts.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  Future<void> _showLogWeightDialog(BuildContext context) async {
    final state = AppStateScope.of(context);
    final latestKg = state.latestWeightEntry?.weightKg ?? 72.0;
    final initialDisplay = state.useMetricWeight
        ? latestKg.toStringAsFixed(1)
        : (latestKg * 2.2046226218).toStringAsFixed(1);
    final weightController = TextEditingController(text: initialDisplay);
    final noteController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Log Weight', style: theme.textTheme.titleLarge),
              const SizedBox(height: 14),
              TextField(
                controller: weightController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText:
                      'Weight (${state.useMetricWeight ? 'kg' : 'lbs'})',
                  prefixIcon: const Icon(Icons.monitor_weight_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final parsed = double.tryParse(weightController.text.trim());
                    if (parsed == null || parsed <= 0) return;
                    final kg = state.useMetricWeight
                        ? parsed
                        : parsed / 2.2046226218;
                    await state.addWeightEntry(
                      weightKg: kg,
                      note: noteController.text,
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('Save Weight'),
                ),
              ),
            ],
          ),
        );
      },
    );
    weightController.dispose();
    noteController.dispose();
  }

  Future<void> _showCustomWaterDialog(BuildContext context) async {
    final state = AppStateScope.of(context);
    final controller = TextEditingController(
      text: state.useMetricWater ? '300' : '10',
    );
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Add Water (${state.useMetricWater ? 'ml' : 'fl oz'})',
        ),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final val = double.tryParse(controller.text.trim());
              if (val != null && val > 0) {
                final ml = state.useMetricWater
                    ? val.round()
                    : (val * 29.5735).round();
                await state.addWater(ml);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final bmi = state.currentBmi;
    final deltaKg = state.weightChangeFromStartKg;
    final waterPct = (state.todayWaterProgress * 100).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Water Tracker Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00B4D8)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.water_drop_rounded,
                            color: Color(0xFF00B4D8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hydration', style: theme.textTheme.titleMedium),
                            Text(
                              'Daily Goal: ${state.formatWater(state.dailyWaterGoalMl)}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      '$waterPct%',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF00B4D8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      state.formatWater(state.todayWaterMl),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'today',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: state.todayWaterProgress,
                    minHeight: 12,
                    backgroundColor: const Color(0xFF00B4D8)
                        .withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF00B4D8)),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuickWaterChip(
                      label: state.useMetricWater ? '+200 ml' : '+7 oz',
                      onTap: () => state.addWater(200),
                    ),
                    _QuickWaterChip(
                      label: state.useMetricWater ? '+250 ml' : '+8 oz',
                      onTap: () => state.addWater(250),
                    ),
                    _QuickWaterChip(
                      label: state.useMetricWater ? '+500 ml' : '+16 oz',
                      onTap: () => state.addWater(500),
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Custom'),
                      onPressed: () => _showCustomWaterDialog(context),
                    ),
                  ],
                ),
                if (state.todayWaterEntries.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 6),
                  Text(
                    'Today\'s Drinks',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...state.todayWaterEntries.take(4).map(
                        (e) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            children: [
                              const Icon(Icons.local_drink_rounded,
                                  size: 16, color: Color(0xFF00B4D8)),
                              const SizedBox(width: 8),
                              Text(
                                state.formatWater(e.amountMl),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                              ),
                              const Spacer(),
                              Text(
                                DateFormat('h:mm a').format(e.timestamp),
                                style: theme.textTheme.bodySmall,
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.close_rounded, size: 16),
                                onPressed: () => state.removeWaterEntry(e.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Weight & Trend Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A86FF).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.monitor_weight_rounded,
                        color: Color(0xFF3A86FF),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Weight Tracker',
                              style: theme.textTheme.titleMedium),
                          Text(
                            'Target: ${state.formatWeight(state.targetWeightKg)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _showLogWeightDialog(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Log'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Current', style: theme.textTheme.bodySmall),
                          Text(
                            state.latestWeightEntry != null
                                ? state.formatWeight(
                                    state.latestWeightEntry!.weightKg)
                                : '--',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Change', style: theme.textTheme.bodySmall),
                          Text(
                            deltaKg != null
                                ? '${deltaKg > 0 ? '+' : ''}${state.formatWeight(deltaKg)}'
                                : '--',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: deltaKg != null && deltaKg <= 0
                                  ? const Color(0xFF2EC4B6)
                                  : theme.colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('To Goal', style: theme.textTheme.bodySmall),
                          Text(
                            state.latestWeightEntry != null
                                ? state.formatWeight(
                                    (state.latestWeightEntry!.weightKg -
                                            state.targetWeightKg)
                                        .abs(),
                                  )
                                : '--',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                WeightTrendChart(
                  entries: state.weightEntries,
                  targetWeightKg: state.targetWeightKg,
                  useMetric: state.useMetricWeight,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // BMI Card
        if (bmi != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Body Mass Index (BMI)',
                          style: theme.textTheme.titleMedium),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Color(bmi.colorValue).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${bmi.bmi.toStringAsFixed(1)} • ${bmi.category}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            color: Color(bmi.colorValue),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _BmiScaleBar(bmi: bmi.bmi),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('15', style: theme.textTheme.bodySmall),
                      Text('18.5', style: theme.textTheme.bodySmall),
                      Text('25', style: theme.textTheme.bodySmall),
                      Text('30', style: theme.textTheme.bodySmall),
                      Text('40', style: theme.textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Based on height ${state.heightCm.round()} cm (adjust in Settings).',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),

        // Recent Weight History
        if (state.weightEntries.isNotEmpty) ...[
          Text('Weight History', style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: state.weightEntries.reversed.take(6).map((entry) {
                return ListTile(
                  leading: const Icon(Icons.scale_rounded,
                      color: Color(0xFF3A86FF)),
                  title: Text(
                    state.formatWeight(entry.weightKg),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    entry.note.isNotEmpty
                        ? '${DateFormat('MMM d, y').format(entry.date)} • ${entry.note}'
                        : DateFormat('EEE, MMM d, y').format(entry.date),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    onPressed: () => state.deleteWeightEntry(entry.id),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickWaterChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickWaterChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.water_drop_outlined,
          size: 16, color: Color(0xFF00B4D8)),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      onPressed: onTap,
    );
  }
}

class _BmiScaleBar extends StatelessWidget {
  final double bmi;

  const _BmiScaleBar({required this.bmi});

  @override
  Widget build(BuildContext context) {
    final pos = ((bmi - 15) / (40 - 15)).clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, constraints) {
        final markerLeft = (constraints.maxWidth * pos - 7)
            .clamp(0.0, constraints.maxWidth - 14);
        return SizedBox(
          height: 22,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: const [
                    Expanded(
                      flex: 14,
                      child: SizedBox(
                        height: 10,
                        child: ColoredBox(color: Color(0xFF4CC9F0)),
                      ),
                    ),
                    Expanded(
                      flex: 26,
                      child: SizedBox(
                        height: 10,
                        child: ColoredBox(color: Color(0xFF2EC4B6)),
                      ),
                    ),
                    Expanded(
                      flex: 20,
                      child: SizedBox(
                        height: 10,
                        child: ColoredBox(color: Color(0xFFFFB703)),
                      ),
                    ),
                    Expanded(
                      flex: 40,
                      child: SizedBox(
                        height: 10,
                        child: ColoredBox(color: Color(0xFFE63946)),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: markerLeft,
                child: Container(
                  width: 14,
                  height: 18,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.onSurface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 2,
                    ),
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
