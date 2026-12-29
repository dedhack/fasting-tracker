import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/metabolic_stage.dart';
import '../state/app_state.dart';
import '../widgets/edit_fast_sheet.dart';
import '../widgets/fasting_ring.dart';

class TimerScreen extends StatefulWidget {
  final VoidCallback onOpenPlans;
  final VoidCallback onOpenTrack;

  const TimerScreen({
    super.key,
    required this.onOpenPlans,
    required this.onOpenTrack,
  });

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int? _inspectedStageIndex;

  String _formatShortDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentStage = state.currentMetabolicStage;
    final inspectedStage = _inspectedStageIndex != null
        ? MetabolicStage.stages[_inspectedStageIndex!]
        : currentStage;

    final displayDuration = state.showRemainingTime
        ? state.remainingFastDuration
        : state.elapsedFastDuration;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // Top row: Plan pill + Streak badge + Log past fast
        Row(
          children: [
            InkWell(
              onTap: widget.onOpenPlans,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      state.selectedPlan.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: theme.dividerTheme.color ?? Colors.grey.shade300,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 4),
                  Text(
                    '${state.currentStreakDays}d streak',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            IconButton.filledTonal(
              tooltip: 'Log a past fast',
              onPressed: () => showLogPastFastSheet(context),
              icon: const Icon(Icons.history_edu_rounded, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Hero Fasting Ring Card
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 20),
            child: Column(
              children: [
                FastingRing(
                  progress: state.fastProgress,
                  isFasting: state.isFasting,
                  targetHours: state.activeTargetHours,
                  displayDuration: displayDuration,
                  showRemaining: state.showRemainingTime,
                  goalReached: state.activeGoalReached,
                  stage: currentStage,
                  onToggleDisplayMode: state.toggleTimerDisplayMode,
                ),
                const SizedBox(height: 20),

                // Start & Goal time row
                if (state.isFasting && state.activeFastStart != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: _TimePill(
                          label: 'STARTED',
                          value: DateFormat('EEE, h:mm a')
                              .format(state.activeFastStart!),
                          icon: Icons.edit_rounded,
                          onTap: () => showEditActiveFastSheet(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimePill(
                          label: 'GOAL (${state.activeTargetHours}h)',
                          value: DateFormat('EEE, h:mm a')
                              .format(state.activeGoalEndTime!),
                          icon: Icons.flag_rounded,
                          onTap: () => showEditActiveFastSheet(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => showEndFastSheet(context),
                          icon: const Icon(Icons.stop_circle_rounded),
                          label: const Text('End Fasting'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    'Eating window open • ${state.selectedPlan.name} (${state.selectedPlan.subtitle})',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => state.startFast(),
                      icon: const Icon(Icons.play_arrow_rounded, size: 24),
                      label: const Text('Start Fasting'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Body Status / Metabolic Stages Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Body Status', style: theme.textTheme.titleLarge),
            if (state.isFasting && state.timeToNextStage != null)
              Text(
                'Next: ${state.nextMetabolicStage!.shortName} in ${_formatShortDuration(state.timeToNextStage!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: state.nextMetabolicStage!.color,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),

        // Stage selector chips
        SizedBox(
          height: 66,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: MetabolicStage.stages.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, idx) {
              final stage = MetabolicStage.stages[idx];
              final reached = state.isFasting &&
                  state.elapsedFastDuration.inMinutes >= stage.startHour * 60;
              final isCurrent = state.isFasting && currentStage.index == idx;
              final isSelected = inspectedStage.index == idx;

              return InkWell(
                onTap: () => setState(() => _inspectedStageIndex = idx),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? stage.color.withValues(alpha: 0.16)
                        : theme.cardTheme.color,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isSelected
                          ? stage.color
                          : (isCurrent
                              ? stage.color.withValues(alpha: 0.6)
                              : (theme.dividerTheme.color ??
                                  Colors.grey.shade300)),
                      width: isSelected ? 1.8 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: reached || isSelected
                            ? stage.color
                            : stage.color.withValues(alpha: 0.18),
                        child: Icon(
                          stage.icon,
                          size: 16,
                          color: reached || isSelected
                              ? Colors.white
                              : stage.color,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stage.shortName,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? stage.color
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            stage.hourRangeLabel,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // Selected Metabolic Stage Detail Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: inspectedStage.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        inspectedStage.icon,
                        color: inspectedStage.color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  inspectedStage.name,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              if (state.isFasting &&
                                  inspectedStage.index == currentStage.index) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: inspectedStage.color,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'NOW',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          Text(
                            'Window: ${inspectedStage.hourRangeLabel}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  inspectedStage.summary,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  inspectedStage.scienceDetail,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: inspectedStage.color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.lightbulb_outline_rounded,
                          size: 18, color: inspectedStage.color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          inspectedStage.tip,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Quick Track Strip (Hydration & Weight)
        Row(
          children: [
            Expanded(
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: widget.onOpenTrack,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.water_drop_rounded,
                                color: Color(0xFF00B4D8), size: 22),
                            InkWell(
                              onTap: () => state.addWater(250),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00B4D8)
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '+250ml',
                                  style: TextStyle(
                                    color: Color(0xFF00B4D8),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          state.formatWater(state.todayWaterMl),
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'of ${state.formatWater(state.dailyWaterGoalMl)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: widget.onOpenTrack,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Icon(Icons.monitor_weight_rounded,
                                color: Color(0xFF3A86FF), size: 22),
                            if (state.currentBmi != null)
                              Text(
                                'BMI ${state.currentBmi!.bmi.toStringAsFixed(1)}',
                                style: TextStyle(
                                  color: Color(state.currentBmi!.colorValue),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          state.latestWeightEntry != null
                              ? state
                                  .formatWeight(state.latestWeightEntry!.weightKg)
                              : '--',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'Goal ${state.formatWeight(state.targetWeightKg)}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimePill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _TimePill({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF202431) : const Color(0xFFF4F5F9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
                Icon(icon, size: 13, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
