import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../models/fasting_plan.dart';
import '../models/fasting_record.dart';
import '../state/app_state.dart';

Future<void> showEditActiveFastSheet(BuildContext context) async {
  final state = AppStateScope.of(context);
  if (!state.isFasting || state.activeFastStart == null) return;

  DateTime selectedStart = state.activeFastStart!;
  int selectedTarget = state.activeTargetHours;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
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
                Text('Edit Current Fast', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.play_circle_outline_rounded),
                  title: const Text('Start Time'),
                  subtitle: Text(
                    DateFormat('EEE, MMM d • h:mm a').format(selectedStart),
                  ),
                  trailing: TextButton(
                    onPressed: () async {
                      final pickedDate = await showDatePicker(
                        context: ctx,
                        initialDate: selectedStart,
                        firstDate:
                            DateTime.now().subtract(const Duration(days: 7)),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate == null || !ctx.mounted) return;
                      final pickedTime = await showTimePicker(
                        context: ctx,
                        initialTime: TimeOfDay.fromDateTime(selectedStart),
                      );
                      if (pickedTime == null) return;
                      final combined = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                      if (!combined.isAfter(DateTime.now())) {
                        setState(() => selectedStart = combined);
                      }
                    },
                    child: const Text('Change'),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Target Goal', style: theme.textTheme.titleMedium),
                    Text(
                      '$selectedTarget hours',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: selectedTarget.toDouble().clamp(8, 72),
                  min: 8,
                  max: 72,
                  divisions: 64,
                  label: '${selectedTarget}h',
                  onChanged: (v) => setState(() => selectedTarget = v.round()),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      await state.updateActiveFastStart(selectedStart);
                      await state.updateActiveTargetHours(selectedTarget);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

Future<void> showEndFastSheet(BuildContext context) async {
  final state = AppStateScope.of(context);
  if (!state.isFasting || state.activeFastStart == null) return;

  final startTime = state.activeFastStart!;
  DateTime endTime = DateTime.now();
  FastMood selectedMood = FastMood.great;
  int energyLevel = 4;
  final noteController = TextEditingController();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final theme = Theme.of(ctx);
          final dur = endTime.difference(startTime);
          final hours = dur.inHours;
          final mins = dur.inMinutes.remainder(60);
          final met = dur.inMinutes >= state.activeTargetHours * 60;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        met
                            ? Icons.emoji_events_rounded
                            : Icons.flag_rounded,
                        color: met
                            ? const Color(0xFF2EC4B6)
                            : theme.colorScheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              met ? 'Fast Completed!' : 'End Fast Early?',
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(
                              'Total fasted: ${hours}h ${mins}m (Goal: ${state.activeTargetHours}h)',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.stop_circle_outlined),
                    title: const Text('End Time'),
                    subtitle: Text(
                      DateFormat('EEE, MMM d • h:mm a').format(endTime),
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final t = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.fromDateTime(endTime),
                        );
                        if (t == null) return;
                        final candidate = DateTime(
                          endTime.year,
                          endTime.month,
                          endTime.day,
                          t.hour,
                          t.minute,
                        );
                        if (candidate.isAfter(startTime)) {
                          setState(() => endTime = candidate);
                        }
                      },
                      child: const Text('Adjust'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('How did you feel?', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: FastMood.values.map((m) {
                      final active = selectedMood == m;
                      return ChoiceChip(
                        label: Text('${m.emoji} ${m.label}'),
                        selected: active,
                        onSelected: (_) => setState(() => selectedMood = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Energy Level', style: theme.textTheme.titleMedium),
                      Text(
                        '$energyLevel / 5',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: energyLevel.toDouble(),
                    min: 1,
                    max: 5,
                    divisions: 4,
                    onChanged: (v) => setState(() => energyLevel = v.round()),
                  ),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Add a quick fasting journal note (optional)...',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await state.endFast(saveToHistory: false);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Discard'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton(
                          onPressed: () async {
                            await state.endFast(
                              endTime: endTime,
                              mood: selectedMood,
                              energyLevel: energyLevel,
                              note: noteController.text,
                              saveToHistory: true,
                            );
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: const Text('Save Fast'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  noteController.dispose();
}

Future<void> showLogPastFastSheet(BuildContext context,
    {FastingRecord? existing}) async {
  final state = AppStateScope.of(context);
  final now = DateTime.now();

  DateTime endTime = existing?.endTime ?? now;
  DateTime startTime =
      existing?.startTime ?? now.subtract(Duration(hours: state.selectedPlan.fastingHours));
  int targetHours = existing?.targetHours ?? state.selectedPlan.fastingHours;
  String planName = existing?.planName ?? state.selectedPlan.name;
  String planId = existing?.planId ?? state.selectedPlan.id;
  FastMood selectedMood = existing?.mood ?? FastMood.great;
  int energyLevel = existing?.energyLevel ?? 4;
  final noteController = TextEditingController(text: existing?.note ?? '');

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          final theme = Theme.of(ctx);
          final dur = endTime.difference(startTime);
          final valid = dur.inMinutes > 0;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              4,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'Log Past Fast' : 'Edit Fast Record',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: FastingPlan.presets.take(5).map((p) {
                      return ChoiceChip(
                        label: Text(p.name),
                        selected: planId == p.id,
                        onSelected: (_) {
                          setState(() {
                            planId = p.id;
                            planName = p.name;
                            targetHours = p.fastingHours;
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Start'),
                    subtitle: Text(
                      DateFormat('EEE, MMM d • h:mm a').format(startTime),
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: startTime,
                          firstDate: now.subtract(const Duration(days: 365)),
                          lastDate: now,
                        );
                        if (d == null || !ctx.mounted) return;
                        final t = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.fromDateTime(startTime),
                        );
                        if (t == null) return;
                        setState(() {
                          startTime =
                              DateTime(d.year, d.month, d.day, t.hour, t.minute);
                        });
                      },
                      child: const Text('Edit'),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('End'),
                    subtitle: Text(
                      DateFormat('EEE, MMM d • h:mm a').format(endTime),
                    ),
                    trailing: TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: endTime,
                          firstDate: now.subtract(const Duration(days: 365)),
                          lastDate: now,
                        );
                        if (d == null || !ctx.mounted) return;
                        final t = await showTimePicker(
                          context: ctx,
                          initialTime: TimeOfDay.fromDateTime(endTime),
                        );
                        if (t == null) return;
                        setState(() {
                          endTime =
                              DateTime(d.year, d.month, d.day, t.hour, t.minute);
                        });
                      },
                      child: const Text('Edit'),
                    ),
                  ),
                  if (!valid)
                    const Text(
                      'End time must be after start time.',
                      style: TextStyle(color: Colors.redAccent, fontSize: 12),
                    )
                  else
                    Text(
                      'Duration: ${dur.inHours}h ${dur.inMinutes.remainder(60)}m',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: FastMood.values.map((m) {
                      return ChoiceChip(
                        label: Text('${m.emoji} ${m.label}'),
                        selected: selectedMood == m,
                        onSelected: (_) => setState(() => selectedMood = m),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Journal note...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: !valid
                          ? null
                          : () async {
                              final record = FastingRecord(
                                id: existing?.id ??
                                    'fast_${DateTime.now().millisecondsSinceEpoch}',
                                planId: planId,
                                planName: planName,
                                targetHours: targetHours,
                                startTime: startTime,
                                endTime: endTime,
                                mood: selectedMood,
                                energyLevel: energyLevel,
                                note: noteController.text.trim(),
                              );
                              if (existing == null) {
                                await state.logPastFast(record);
                              } else {
                                await state.updateFastRecord(record);
                              }
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                      child: Text(existing == null ? 'Add Fast' : 'Update Fast'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
  noteController.dispose();
}
