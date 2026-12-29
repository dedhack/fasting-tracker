import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';

Future<void> showSettingsSheet(BuildContext context) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => const _SettingsSheetBody(),
  );
}

class _SettingsSheetBody extends StatelessWidget {
  const _SettingsSheetBody();

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (_, scrollController) {
        return ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text('Settings', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 16),

            // Appearance
            Text('Appearance', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_rounded, size: 18),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_rounded, size: 18),
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_rounded, size: 18),
                  label: Text('System'),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (s) => state.setThemeMode(s.first),
            ),
            const SizedBox(height: 20),

            // Units
            Text('Units', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Weight in Kilograms (kg)'),
              subtitle: Text(
                state.useMetricWeight ? 'Using kg' : 'Using lbs',
              ),
              value: state.useMetricWeight,
              onChanged: (v) => state.setUnits(metricWeight: v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Water in Milliliters (ml / L)'),
              subtitle: Text(
                state.useMetricWater ? 'Using ml / L' : 'Using fl oz',
              ),
              value: state.useMetricWater,
              onChanged: (v) => state.setUnits(metricWater: v),
            ),
            const Divider(height: 28),

            // Personal Goals
            Text('Personal Goals', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daily Water Goal'),
                Text(
                  state.formatWater(state.dailyWaterGoalMl),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: state.dailyWaterGoalMl.toDouble(),
              min: 1000,
              max: 4500,
              divisions: 14,
              onChanged: (v) => state.updateWaterGoal(v.round()),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Height (for BMI)'),
                Text(
                  '${state.heightCm.round()} cm',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: state.heightCm,
              min: 130,
              max: 220,
              divisions: 90,
              onChanged: (v) => state.updateProfile(heightCm: v),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Target Weight'),
                Text(
                  state.formatWeight(state.targetWeightKg),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: state.targetWeightKg,
              min: 40,
              max: 150,
              divisions: 110,
              onChanged: (v) => state.updateProfile(targetWeightKg: v),
            ),
            const Divider(height: 28),

            // Data management
            Text('Data', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await state.restoreDemoData();
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.restore_rounded, size: 18),
                    label: const Text('Load Sample Data'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                    ),
                    onPressed: () async {
                      await state.clearAllData();
                      if (context.mounted) Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                    label: const Text('Clear All'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
