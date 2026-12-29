import 'package:fasting_tracker/main.dart';
import 'package:fasting_tracker/models/body_metrics.dart';
import 'package:fasting_tracker/models/fasting_plan.dart';
import 'package:fasting_tracker/models/metabolic_stage.dart';
import 'package:fasting_tracker/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MetabolicStage resolves expected stage for elapsed duration', () {
    expect(MetabolicStage.forElapsed(const Duration(hours: 2)).shortName,
        'Digestion');
    expect(MetabolicStage.forElapsed(const Duration(hours: 13)).shortName,
        'Fat Burn');
    expect(MetabolicStage.forElapsed(const Duration(hours: 19)).shortName,
        'Ketosis');
    expect(MetabolicStage.forElapsed(const Duration(hours: 26)).shortName,
        'Autophagy');
  });

  test('BmiInfo calculates category accurately', () {
    final healthy = BmiInfo.calculate(weightKg: 68, heightCm: 175);
    expect(healthy.category, 'Healthy');
    expect(healthy.bmi, closeTo(22.2, 0.1));
  });

  test('AppState starts/ends fast, logs water & weight, and toggles theme',
      () async {
    final state = AppState();
    await state.init();
    await state.clearAllData();

    expect(state.isFasting, isFalse);
    expect(state.totalCompletedFasts, 0);

    await state.selectPlan(FastingPlan.presets[2]); // 18:6
    expect(state.selectedPlan.name, '18:6');

    final start = DateTime.now().subtract(const Duration(hours: 18, minutes: 5));
    await state.startFast(startTime: start);
    expect(state.isFasting, isTrue);
    expect(state.currentMetabolicStage.shortName, 'Ketosis');

    await state.endFast(note: 'Great fast!');
    expect(state.isFasting, isFalse);
    expect(state.totalCompletedFasts, 1);
    expect(state.fastingHistory.first.goalMet, isTrue);

    await state.addWater(500);
    expect(state.todayWaterMl, 500);

    await state.addWeightEntry(weightKg: 70.5);
    expect(state.latestWeightEntry?.weightKg, 70.5);

    expect(state.themeMode, ThemeMode.light);
    await state.toggleTheme();
    expect(state.themeMode, ThemeMode.dark);

    state.dispose();
  });

  testWidgets('FastingTrackerApp navigates across all 5 tabs and toggles theme',
      (tester) async {
    final state = AppState();
    await state.init();

    await tester.pumpWidget(FastingTrackerApp(initialState: state));
    await tester.pump();

    expect(find.text('Fasting Tracker'), findsOneWidget);
    expect(find.text('End Fasting'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Body Status'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Body Status'), findsOneWidget);

    // Navigate to Plans
    await tester.tap(find.text('Plans'));
    await tester.pump();
    expect(find.text('Fasting Plans'), findsOneWidget);
    expect(find.text('16:8'), findsWidgets);

    // Navigate to Track
    await tester.tap(find.text('Track'));
    await tester.pump();
    expect(find.text('Body & Hydration'), findsOneWidget);
    expect(find.text('Hydration'), findsOneWidget);

    // Navigate to Progress
    await tester.tap(find.text('Progress'));
    await tester.pump();
    expect(find.text('Fasting Analytics'), findsOneWidget);

    // Navigate to Learn
    await tester.tap(find.text('Learn'));
    await tester.pump();
    expect(find.text('Learn & Journal'), findsOneWidget);
    expect(find.text('Science & Guides'), findsOneWidget);

    // Toggle theme via AppBar icon
    await tester.tap(find.byTooltip('Switch to Dark Mode'));
    await tester.pump();
    expect(state.themeMode, ThemeMode.dark);

    state.dispose();
  });
}
