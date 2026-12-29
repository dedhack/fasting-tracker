import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../state/app_state.dart';
import '../widgets/charts.dart';
import '../widgets/edit_fast_sheet.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  bool _showMonthlyChart = false;
  DateTime _calendarMonth = DateTime(DateTime.now().year, DateTime.now().month);

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();

    // Build chart data (7 days vs 14 days / monthly overview)
    final daysCount = _showMonthlyChart ? 14 : 7;
    final dailyHours = <double>[];
    final labels = <String>[];
    for (int i = daysCount - 1; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      dailyHours.add(state.hoursFastedOnDate(d));
      labels.add(
        _showMonthlyChart
            ? (i % 2 == 0 ? DateFormat('d').format(d) : '')
            : DateFormat('E').format(d).substring(0, 2),
      );
    }

    final badges = state.badges;
    final unlockedCount = badges.where((b) => b.unlocked).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        // 4 Summary KPI Cards
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _StatCard(
              label: 'Total Fasts',
              value: '${state.totalCompletedFasts}',
              sublabel: '${state.totalGoalMetFasts} goals met',
              icon: Icons.check_circle_rounded,
              color: const Color(0xFF2EC4B6),
            ),
            _StatCard(
              label: 'Current Streak',
              value: '${state.currentStreakDays}d',
              sublabel: 'Consecutive days',
              icon: Icons.local_fire_department_rounded,
              color: const Color(0xFFFF6B35),
            ),
            _StatCard(
              label: 'Avg Duration',
              value: '${state.averageFastingHours.toStringAsFixed(1)}h',
              sublabel: '${state.totalFastingHours.toStringAsFixed(0)}h total',
              icon: Icons.av_timer_rounded,
              color: const Color(0xFF3A86FF),
            ),
            _StatCard(
              label: 'Longest Fast',
              value: '${state.longestFastHours.toStringAsFixed(1)}h',
              sublabel: 'Personal record',
              icon: Icons.emoji_events_rounded,
              color: const Color(0xFF9B5DE5),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Fasting Hours Chart Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Fasting Analytics', style: theme.textTheme.titleMedium),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(value: false, label: Text('7D')),
                        ButtonSegment(value: true, label: Text('14D')),
                      ],
                      selected: {_showMonthlyChart},
                      onSelectionChanged: (s) =>
                          setState(() => _showMonthlyChart = s.first),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FastingBarChart(
                  dailyHours: dailyHours,
                  labels: labels,
                  goalHours: state.selectedPlan.fastingHours.toDouble(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Monthly Calendar Heatmap
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => setState(() {
                        _calendarMonth = DateTime(
                          _calendarMonth.year,
                          _calendarMonth.month - 1,
                        );
                      }),
                    ),
                    Text(
                      DateFormat('MMMM yyyy').format(_calendarMonth),
                      style: theme.textTheme.titleMedium,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => setState(() {
                        _calendarMonth = DateTime(
                          _calendarMonth.year,
                          _calendarMonth.month + 1,
                        );
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _MonthCalendarGrid(month: _calendarMonth),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Badges Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Badges', style: theme.textTheme.titleLarge),
            Text(
              '$unlockedCount / ${badges.length} unlocked',
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: badges.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.35,
          ),
          itemBuilder: (context, index) {
            final badge = badges[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: badge.unlocked
                              ? badge.color
                              : badge.color.withValues(alpha: 0.14),
                          child: Icon(
                            badge.icon,
                            size: 19,
                            color: badge.unlocked ? Colors.white : badge.color,
                          ),
                        ),
                        const Spacer(),
                        if (badge.unlocked)
                          const Icon(Icons.verified_rounded,
                              size: 18, color: Color(0xFF2EC4B6))
                        else
                          Text(
                            badge.progressLabel,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontSize: 11),
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      badge.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      badge.description,
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),

        // Completed Fasts History
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Completed Fasts', style: theme.textTheme.titleLarge),
            TextButton.icon(
              onPressed: () => showLogPastFastSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Log Past'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (state.fastingHistory.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  'No completed fasts yet. Finish your first fast or tap "Log Past".',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          ...state.fastingHistory.map((record) {
            final hrs = record.duration.inHours;
            final mins = record.duration.inMinutes.remainder(60);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: (record.goalMet
                            ? const Color(0xFF2EC4B6)
                            : theme.colorScheme.primary)
                        .withValues(alpha: 0.16),
                    child: Text(
                      record.mood?.emoji ?? '🔥',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(
                        '${hrs}h ${mins}m',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          record.planName,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      if (record.goalMet) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.check_circle_rounded,
                            size: 16, color: Color(0xFF2EC4B6)),
                      ],
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 2),
                      Text(
                        '${DateFormat('MMM d, h:mm a').format(record.startTime)} → ${DateFormat('MMM d, h:mm a').format(record.endTime)}',
                        style:
                            theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                      ),
                      if (record.note.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          record.note,
                          style: const TextStyle(fontSize: 12.5),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        showLogPastFastSheet(context, existing: record);
                      } else if (action == 'delete') {
                        state.deleteFastRecord(record.id);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sublabel;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.sublabel,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 12),
                ),
                Icon(icon, size: 18, color: color),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              sublabel,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthCalendarGrid extends StatelessWidget {
  final DateTime month;

  const _MonthCalendarGrid({required this.month});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final theme = Theme.of(context);
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingBlanks = (firstDay.weekday - 1) % 7; // Mon = 0
    final totalCells = leadingBlanks + daysInMonth;
    final today = DateTime.now();

    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      children: [
        Row(
          children: weekdays
              .map(
                (w) => Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 11.5,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
          ),
          itemBuilder: (context, idx) {
            if (idx < leadingBlanks) return const SizedBox.shrink();
            final dayNum = idx - leadingBlanks + 1;
            final date = DateTime(month.year, month.month, dayNum);
            final hours = state.hoursFastedOnDate(date);
            final isToday = date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;

            Color? bg;
            Color textColor = theme.colorScheme.onSurface;
            if (hours >= state.selectedPlan.fastingHours) {
              bg = const Color(0xFF2EC4B6);
              textColor = Colors.white;
            } else if (hours > 0) {
              bg = theme.colorScheme.primary.withValues(alpha: 0.78);
              textColor = Colors.white;
            }

            return Container(
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: isToday
                    ? Border.all(color: theme.colorScheme.primary, width: 2)
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                '$dayNum',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: hours > 0 || isToday
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: textColor,
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
