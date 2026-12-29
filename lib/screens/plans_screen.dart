import 'package:material_ui/material_ui.dart';

import '../models/fasting_plan.dart';
import '../state/app_state.dart';

class PlansScreen extends StatefulWidget {
  final VoidCallback onPlanApplied;

  const PlansScreen({super.key, required this.onPlanApplied});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  double _customHours = 16;

  String _difficultyLabel(PlanDifficulty d) {
    switch (d) {
      case PlanDifficulty.beginner:
        return 'BEGINNER';
      case PlanDifficulty.popular:
        return 'POPULAR';
      case PlanDifficulty.intermediate:
        return 'INTERMEDIATE';
      case PlanDifficulty.advanced:
        return 'ADVANCED';
      case PlanDifficulty.custom:
        return 'CUSTOM';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final selectedId = state.selectedPlan.id;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text(
          'Choose a schedule that fits your daily routine. You can switch plans anytime.',
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        ...FastingPlan.presets.map((plan) {
          final isSelected = selectedId == plan.id;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(
                  color: isSelected
                      ? plan.accentColor
                      : (theme.dividerTheme.color ?? Colors.grey.shade300),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () async {
                  await state.selectPlan(plan);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Selected ${plan.name} fasting plan'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                    widget.onPlanApplied();
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: plan.accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              plan.name,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: plan.accentColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  plan.subtitle,
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  plan.eatingHours > 0
                                      ? '${plan.fastingHours}h fast • ${plan.eatingHours}h eat'
                                      : '${plan.fastingHours}h extended fast',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle_rounded,
                                color: plan.accentColor, size: 26)
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: plan.accentColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                _difficultyLabel(plan.difficulty),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: plan.accentColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        plan.description,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: plan.benefits
                            .map(
                              (b) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: theme.brightness == Brightness.dark
                                      ? const Color(0xFF222634)
                                      : const Color(0xFFF3F4F8),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '✓ $b',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),

        // Custom Plan Builder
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
                        Icon(Icons.tune_rounded,
                            color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Text('Custom Plan', style: theme.textTheme.titleMedium),
                      ],
                    ),
                    Text(
                      '${_customHours.round()}h Fast',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _customHours.round() < 24
                      ? '${_customHours.round()} hours fasting • ${24 - _customHours.round()} hours eating window'
                      : 'Extended ${_customHours.round()}-hour fast',
                  style: theme.textTheme.bodySmall,
                ),
                Slider(
                  value: _customHours,
                  min: 10,
                  max: 72,
                  divisions: 62,
                  label: '${_customHours.round()}h',
                  onChanged: (v) => setState(() => _customHours = v),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final plan = FastingPlan.custom(_customHours.round());
                      await state.selectPlan(plan);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('Applied custom ${plan.name} plan'),
                          ),
                        );
                        widget.onPlanApplied();
                      }
                    },
                    child: const Text('Apply Custom Plan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
