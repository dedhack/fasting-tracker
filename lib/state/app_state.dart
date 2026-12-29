import 'dart:async';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/body_metrics.dart';
import '../models/fasting_plan.dart';
import '../models/fasting_record.dart';
import '../models/knowledge_and_badges.dart';
import '../models/metabolic_stage.dart';

class AppState extends ChangeNotifier {
  static const _kPrefsKey = 'fasting_tracker_state_v1';

  SharedPreferences? _prefs;
  Timer? _ticker;
  DateTime _now = DateTime.now();
  bool _initialized = false;

  // Theme & preferences
  ThemeMode _themeMode = ThemeMode.light;
  bool _useMetricWeight = true; // true = kg, false = lbs
  bool _useMetricWater = true; // true = ml, false = fl oz
  int _dailyWaterGoalMl = 2500;
  double _heightCm = 172.0;
  double _targetWeightKg = 68.0;
  bool _showRemainingTime = false;

  // Fasting state
  FastingPlan _selectedPlan = FastingPlan.presets[1]; // 16:8 default
  bool _isFasting = false;
  DateTime? _activeFastStart;
  int _activeTargetHours = 16;

  // Logs
  final List<FastingRecord> _fastingHistory = [];
  final List<WaterEntry> _waterEntries = [];
  final List<WeightEntry> _weightEntries = [];

  AppState() {
    _startTicker();
  }

  // Getters
  bool get initialized => _initialized;
  DateTime get now => _now;
  ThemeMode get themeMode => _themeMode;
  bool get useMetricWeight => _useMetricWeight;
  bool get useMetricWater => _useMetricWater;
  int get dailyWaterGoalMl => _dailyWaterGoalMl;
  double get heightCm => _heightCm;
  double get targetWeightKg => _targetWeightKg;
  bool get showRemainingTime => _showRemainingTime;

  FastingPlan get selectedPlan => _selectedPlan;
  bool get isFasting => _isFasting;
  DateTime? get activeFastStart => _activeFastStart;
  int get activeTargetHours => _activeTargetHours;

  List<FastingRecord> get fastingHistory => List.unmodifiable(_fastingHistory);
  List<WaterEntry> get waterEntries => List.unmodifiable(_waterEntries);
  List<WeightEntry> get weightEntries => List.unmodifiable(_weightEntries);

  Duration get elapsedFastDuration {
    if (!_isFasting || _activeFastStart == null) return Duration.zero;
    final diff = _now.difference(_activeFastStart!);
    return diff.isNegative ? Duration.zero : diff;
  }

  Duration get targetFastDuration => Duration(hours: _activeTargetHours);

  Duration get remainingFastDuration {
    if (!_isFasting) return targetFastDuration;
    final rem = targetFastDuration - elapsedFastDuration;
    return rem.isNegative ? Duration.zero : rem;
  }

  double get fastProgress {
    if (!_isFasting || _activeTargetHours <= 0) return 0.0;
    return (elapsedFastDuration.inSeconds / (_activeTargetHours * 3600))
        .clamp(0.0, 1.0);
  }

  bool get activeGoalReached =>
      _isFasting && elapsedFastDuration >= targetFastDuration;

  DateTime? get activeGoalEndTime =>
      _activeFastStart?.add(Duration(hours: _activeTargetHours));

  MetabolicStage get currentMetabolicStage =>
      MetabolicStage.forElapsed(elapsedFastDuration);

  MetabolicStage? get nextMetabolicStage =>
      MetabolicStage.nextStageFor(elapsedFastDuration);

  Duration? get timeToNextStage {
    final next = nextMetabolicStage;
    if (!_isFasting || next == null) return null;
    final target = Duration(hours: next.startHour);
    final diff = target - elapsedFastDuration;
    return diff.isNegative ? Duration.zero : diff;
  }

  // Water stats
  int waterForDate(DateTime day) {
    return _waterEntries
        .where((e) => _isSameDay(e.timestamp, day))
        .fold(0, (sum, e) => sum + e.amountMl);
  }

  int get todayWaterMl => waterForDate(_now);

  double get todayWaterProgress =>
      (_dailyWaterGoalMl > 0 ? todayWaterMl / _dailyWaterGoalMl : 0.0)
          .clamp(0.0, 1.0);

  List<WaterEntry> get todayWaterEntries =>
      _waterEntries.where((e) => _isSameDay(e.timestamp, _now)).toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

  // Weight & BMI stats
  WeightEntry? get latestWeightEntry {
    if (_weightEntries.isEmpty) return null;
    final sorted = [..._weightEntries]..sort((a, b) => b.date.compareTo(a.date));
    return sorted.first;
  }

  double? get weightChangeFromStartKg {
    if (_weightEntries.length < 2) return null;
    final sorted = [..._weightEntries]..sort((a, b) => a.date.compareTo(b.date));
    return sorted.last.weightKg - sorted.first.weightKg;
  }

  BmiInfo? get currentBmi {
    final latest = latestWeightEntry;
    if (latest == null) return null;
    return BmiInfo.calculate(weightKg: latest.weightKg, heightCm: _heightCm);
  }

  // Fasting analytics
  int get totalCompletedFasts => _fastingHistory.length;

  int get totalGoalMetFasts => _fastingHistory.where((f) => f.goalMet).length;

  double get totalFastingHours =>
      _fastingHistory.fold(0.0, (sum, f) => sum + f.hours);

  double get averageFastingHours =>
      _fastingHistory.isEmpty ? 0.0 : totalFastingHours / _fastingHistory.length;

  double get longestFastHours {
    if (_fastingHistory.isEmpty) return 0.0;
    return _fastingHistory
        .map((f) => f.hours)
        .reduce((a, b) => a > b ? a : b);
  }

  int get currentStreakDays {
    if (_fastingHistory.isEmpty) return 0;
    final fastDays = <DateTime>{};
    for (final f in _fastingHistory) {
      fastDays.add(DateTime(f.endTime.year, f.endTime.month, f.endTime.day));
    }
    var cursor = DateTime(_now.year, _now.month, _now.day);
    if (!fastDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (fastDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<FastingRecord> fastsOnDate(DateTime date) {
    return _fastingHistory
        .where((f) => _isSameDay(f.endTime, date))
        .toList();
  }

  double hoursFastedOnDate(DateTime date) {
    return fastsOnDate(date).fold(0.0, (sum, f) => sum + f.hours);
  }

  List<BadgeItem> get badges {
    final total = totalCompletedFasts;
    final streak = currentStreakDays;
    final longest = longestFastHours;
    final totalHrs = totalFastingHours;
    final hydrated = todayWaterMl >= _dailyWaterGoalMl;

    return [
      BadgeItem(
        id: 'first_fast',
        title: 'First Spark',
        description: 'Complete your first intermittent fast',
        icon: Icons.bolt_rounded,
        color: const Color(0xFFFF6B35),
        unlocked: total >= 1,
        progress: (total / 1).clamp(0.0, 1.0),
        progressLabel: '${total.clamp(0, 1)}/1 fast',
      ),
      BadgeItem(
        id: 'streak_3',
        title: '3-Day Momentum',
        description: 'Fast 3 days in a row',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xFFFF9F1C),
        unlocked: streak >= 3,
        progress: (streak / 3).clamp(0.0, 1.0),
        progressLabel: '${streak.clamp(0, 3)}/3 days',
      ),
      BadgeItem(
        id: 'streak_7',
        title: 'Weekly Warrior',
        description: 'Maintain a 7-day fasting streak',
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFFE63946),
        unlocked: streak >= 7,
        progress: (streak / 7).clamp(0.0, 1.0),
        progressLabel: '${streak.clamp(0, 7)}/7 days',
      ),
      BadgeItem(
        id: 'ketosis_club',
        title: 'Ketosis Explorer',
        description: 'Complete a fast of 18+ hours',
        icon: Icons.psychology_rounded,
        color: const Color(0xFF9B5DE5),
        unlocked: longest >= 18,
        progress: (longest / 18).clamp(0.0, 1.0),
        progressLabel: '${longest.toStringAsFixed(1)}/18h',
      ),
      BadgeItem(
        id: 'autophagy_master',
        title: 'Cellular Renewal',
        description: 'Reach 24 hours in a single fast',
        icon: Icons.auto_awesome_rounded,
        color: const Color(0xFF3A86FF),
        unlocked: longest >= 24,
        progress: (longest / 24).clamp(0.0, 1.0),
        progressLabel: '${longest.toStringAsFixed(1)}/24h',
      ),
      BadgeItem(
        id: 'century_hours',
        title: '100-Hour Club',
        description: 'Accumulate 100 total fasting hours',
        icon: Icons.military_tech_rounded,
        color: const Color(0xFF2EC4B6),
        unlocked: totalHrs >= 100,
        progress: (totalHrs / 100).clamp(0.0, 1.0),
        progressLabel: '${totalHrs.toStringAsFixed(0)}/100h',
      ),
      BadgeItem(
        id: 'hydration_hero',
        title: 'Hydration Hero',
        description: 'Hit your daily water intake goal',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF00B4D8),
        unlocked: hydrated,
        progress: todayWaterProgress,
        progressLabel: '${(todayWaterProgress * 100).round()}%',
      ),
      BadgeItem(
        id: 'ten_fasts',
        title: 'Dedicated Faster',
        description: 'Complete 10 total fasts',
        icon: Icons.workspace_premium_rounded,
        color: const Color(0xFFF72585),
        unlocked: total >= 10,
        progress: (total / 10).clamp(0.0, 1.0),
        progressLabel: '${total.clamp(0, 10)}/10 fasts',
      ),
    ];
  }

  // Initialization & persistence
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs?.getString(_kPrefsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        _loadFromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seedInitialDemoData();
      }
    } else {
      _seedInitialDemoData();
      await _save();
    }
    _initialized = true;
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      _now = DateTime.now();
      if (_isFasting) {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _seedInitialDemoData() {
    final now = DateTime.now();
    _selectedPlan = FastingPlan.presets[1]; // 16:8
    _isFasting = true;
    _activeTargetHours = 16;
    // Start active fast 13h 24m ago so the user immediately sees Fat Burning stage live!
    _activeFastStart = now.subtract(const Duration(hours: 13, minutes: 24));

    _fastingHistory
      ..clear()
      ..addAll([
        FastingRecord(
          id: 'seed_1',
          planId: '16_8',
          planName: '16:8',
          targetHours: 16,
          startTime: now.subtract(const Duration(days: 1, hours: 18)),
          endTime: now.subtract(const Duration(days: 1, hours: 1, minutes: 30)),
          mood: FastMood.energized,
          energyLevel: 5,
          note: 'Felt super focused in the morning after black coffee.',
        ),
        FastingRecord(
          id: 'seed_2',
          planId: '16_8',
          planName: '16:8',
          targetHours: 16,
          startTime: now.subtract(const Duration(days: 2, hours: 19)),
          endTime: now.subtract(const Duration(days: 2, hours: 2, minutes: 45)),
          mood: FastMood.great,
          energyLevel: 4,
          note: 'Smooth fast, broke it with eggs, avocado, and greens.',
        ),
        FastingRecord(
          id: 'seed_3',
          planId: '18_6',
          planName: '18:6',
          targetHours: 18,
          startTime: now.subtract(const Duration(days: 3, hours: 20)),
          endTime: now.subtract(const Duration(days: 3, hours: 1, minutes: 40)),
          mood: FastMood.calm,
          energyLevel: 4,
          note: 'Pushed to 18 hours and entered early ketosis!',
        ),
        FastingRecord(
          id: 'seed_4',
          planId: '16_8',
          planName: '16:8',
          targetHours: 16,
          startTime: now.subtract(const Duration(days: 4, hours: 18)),
          endTime: now.subtract(const Duration(days: 4, hours: 2, minutes: 50)),
          mood: FastMood.hungry,
          energyLevel: 3,
          note: 'Slight hunger wave at hour 14, sparkling water helped.',
        ),
        FastingRecord(
          id: 'seed_5',
          planId: '14_10',
          planName: '14:10',
          targetHours: 14,
          startTime: now.subtract(const Duration(days: 6, hours: 16)),
          endTime: now.subtract(const Duration(days: 6, hours: 1, minutes: 45)),
          mood: FastMood.great,
          energyLevel: 4,
          note: 'Easy weekend recovery schedule.',
        ),
      ]);

    _waterEntries
      ..clear()
      ..addAll([
        WaterEntry(
          id: 'w_1',
          timestamp: now.subtract(const Duration(hours: 3)),
          amountMl: 500,
        ),
        WaterEntry(
          id: 'w_2',
          timestamp: now.subtract(const Duration(hours: 1, minutes: 20)),
          amountMl: 350,
        ),
        WaterEntry(
          id: 'w_3',
          timestamp: now.subtract(const Duration(minutes: 25)),
          amountMl: 250,
        ),
      ]);

    _weightEntries
      ..clear()
      ..addAll([
        WeightEntry(
          id: 'wt_1',
          date: now.subtract(const Duration(days: 21)),
          weightKg: 74.2,
          note: 'Starting baseline',
        ),
        WeightEntry(
          id: 'wt_2',
          date: now.subtract(const Duration(days: 15)),
          weightKg: 73.5,
        ),
        WeightEntry(
          id: 'wt_3',
          date: now.subtract(const Duration(days: 9)),
          weightKg: 72.8,
        ),
        WeightEntry(
          id: 'wt_4',
          date: now.subtract(const Duration(days: 4)),
          weightKg: 72.1,
        ),
        WeightEntry(
          id: 'wt_5',
          date: now.subtract(const Duration(days: 1)),
          weightKg: 71.6,
          note: 'Feeling lighter and sleeping better',
        ),
      ]);
  }

  void _loadFromJson(Map<String, dynamic> data) {
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == data['themeMode'],
      orElse: () => ThemeMode.light,
    );
    _useMetricWeight = data['useMetricWeight'] as bool? ?? true;
    _useMetricWater = data['useMetricWater'] as bool? ?? true;
    _dailyWaterGoalMl = data['dailyWaterGoalMl'] as int? ?? 2500;
    _heightCm = (data['heightCm'] as num?)?.toDouble() ?? 172.0;
    _targetWeightKg = (data['targetWeightKg'] as num?)?.toDouble() ?? 68.0;
    _showRemainingTime = data['showRemainingTime'] as bool? ?? false;

    if (data['selectedPlan'] != null) {
      _selectedPlan =
          FastingPlan.fromJson(data['selectedPlan'] as Map<String, dynamic>);
    }
    _isFasting = data['isFasting'] as bool? ?? false;
    _activeFastStart = data['activeFastStart'] != null
        ? DateTime.parse(data['activeFastStart'] as String)
        : null;
    _activeTargetHours =
        data['activeTargetHours'] as int? ?? _selectedPlan.fastingHours;

    _fastingHistory
      ..clear()
      ..addAll(
        (data['fastingHistory'] as List<dynamic>? ?? [])
            .map((e) => FastingRecord.fromJson(e as Map<String, dynamic>)),
      );
    _waterEntries
      ..clear()
      ..addAll(
        (data['waterEntries'] as List<dynamic>? ?? [])
            .map((e) => WaterEntry.fromJson(e as Map<String, dynamic>)),
      );
    _weightEntries
      ..clear()
      ..addAll(
        (data['weightEntries'] as List<dynamic>? ?? [])
            .map((e) => WeightEntry.fromJson(e as Map<String, dynamic>)),
      );
  }

  Future<void> _save() async {
    final payload = {
      'themeMode': _themeMode.name,
      'useMetricWeight': _useMetricWeight,
      'useMetricWater': _useMetricWater,
      'dailyWaterGoalMl': _dailyWaterGoalMl,
      'heightCm': _heightCm,
      'targetWeightKg': _targetWeightKg,
      'showRemainingTime': _showRemainingTime,
      'selectedPlan': _selectedPlan.toJson(),
      'isFasting': _isFasting,
      'activeFastStart': _activeFastStart?.toIso8601String(),
      'activeTargetHours': _activeTargetHours,
      'fastingHistory': _fastingHistory.map((e) => e.toJson()).toList(),
      'waterEntries': _waterEntries.map((e) => e.toJson()).toList(),
      'weightEntries': _weightEntries.map((e) => e.toJson()).toList(),
    };
    await _prefs?.setString(_kPrefsKey, jsonEncode(payload));
  }

  // Actions — Fasting
  Future<void> selectPlan(FastingPlan plan) async {
    _selectedPlan = plan;
    if (!_isFasting) {
      _activeTargetHours = plan.fastingHours;
    } else {
      _activeTargetHours = plan.fastingHours;
    }
    notifyListeners();
    await _save();
  }

  Future<void> startFast({DateTime? startTime}) async {
    _isFasting = true;
    _activeFastStart = startTime ?? DateTime.now();
    _activeTargetHours = _selectedPlan.fastingHours;
    _now = DateTime.now();
    notifyListeners();
    await _save();
  }

  Future<void> updateActiveFastStart(DateTime newStart) async {
    if (!_isFasting) return;
    _activeFastStart = newStart;
    notifyListeners();
    await _save();
  }

  Future<void> updateActiveTargetHours(int hours) async {
    _activeTargetHours = hours.clamp(1, 168);
    notifyListeners();
    await _save();
  }

  Future<void> endFast({
    DateTime? endTime,
    FastMood? mood,
    int? energyLevel,
    String note = '',
    bool saveToHistory = true,
  }) async {
    if (!_isFasting || _activeFastStart == null) return;
    final actualEnd = endTime ?? DateTime.now();
    if (saveToHistory && actualEnd.isAfter(_activeFastStart!)) {
      final record = FastingRecord(
        id: 'fast_${DateTime.now().millisecondsSinceEpoch}',
        planId: _selectedPlan.id,
        planName: _selectedPlan.name,
        targetHours: _activeTargetHours,
        startTime: _activeFastStart!,
        endTime: actualEnd,
        mood: mood,
        energyLevel: energyLevel,
        note: note.trim(),
      );
      _fastingHistory.insert(0, record);
      _fastingHistory.sort((a, b) => b.endTime.compareTo(a.endTime));
    }
    _isFasting = false;
    _activeFastStart = null;
    notifyListeners();
    await _save();
  }

  Future<void> logPastFast(FastingRecord record) async {
    _fastingHistory.insert(0, record);
    _fastingHistory.sort((a, b) => b.endTime.compareTo(a.endTime));
    notifyListeners();
    await _save();
  }

  Future<void> updateFastRecord(FastingRecord updated) async {
    final idx = _fastingHistory.indexWhere((f) => f.id == updated.id);
    if (idx != -1) {
      _fastingHistory[idx] = updated;
      _fastingHistory.sort((a, b) => b.endTime.compareTo(a.endTime));
      notifyListeners();
      await _save();
    }
  }

  Future<void> deleteFastRecord(String id) async {
    _fastingHistory.removeWhere((f) => f.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> toggleTimerDisplayMode() async {
    _showRemainingTime = !_showRemainingTime;
    notifyListeners();
    await _save();
  }

  // Actions — Water
  Future<void> addWater(int amountMl) async {
    if (amountMl <= 0) return;
    _waterEntries.insert(
      0,
      WaterEntry(
        id: 'water_${DateTime.now().millisecondsSinceEpoch}',
        timestamp: DateTime.now(),
        amountMl: amountMl,
      ),
    );
    notifyListeners();
    await _save();
  }

  Future<void> removeWaterEntry(String id) async {
    _waterEntries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> updateWaterGoal(int goalMl) async {
    _dailyWaterGoalMl = goalMl.clamp(500, 6000);
    notifyListeners();
    await _save();
  }

  // Actions — Weight & Profile
  Future<void> addWeightEntry({
    required double weightKg,
    DateTime? date,
    String note = '',
  }) async {
    _weightEntries.add(
      WeightEntry(
        id: 'wt_${DateTime.now().millisecondsSinceEpoch}',
        date: date ?? DateTime.now(),
        weightKg: weightKg,
        note: note.trim(),
      ),
    );
    _weightEntries.sort((a, b) => a.date.compareTo(b.date));
    notifyListeners();
    await _save();
  }

  Future<void> deleteWeightEntry(String id) async {
    _weightEntries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _save();
  }

  Future<void> updateProfile({
    double? heightCm,
    double? targetWeightKg,
  }) async {
    if (heightCm != null) _heightCm = heightCm.clamp(100, 240);
    if (targetWeightKg != null) _targetWeightKg = targetWeightKg.clamp(30, 250);
    notifyListeners();
    await _save();
  }

  // Actions — Theme & Preferences
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _save();
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _save();
  }

  Future<void> setUnits({bool? metricWeight, bool? metricWater}) async {
    if (metricWeight != null) _useMetricWeight = metricWeight;
    if (metricWater != null) _useMetricWater = metricWater;
    notifyListeners();
    await _save();
  }

  Future<void> clearAllData() async {
    _isFasting = false;
    _activeFastStart = null;
    _fastingHistory.clear();
    _waterEntries.clear();
    _weightEntries.clear();
    notifyListeners();
    await _save();
  }

  Future<void> restoreDemoData() async {
    _seedInitialDemoData();
    notifyListeners();
    await _save();
  }

  // Formatting helpers
  String formatWeight(double kg, {int decimals = 1}) {
    if (_useMetricWeight) {
      return '${kg.toStringAsFixed(decimals)} kg';
    }
    return '${(kg * 2.2046226218).toStringAsFixed(decimals)} lbs';
  }

  String formatWater(int ml) {
    if (_useMetricWater) {
      return ml >= 1000
          ? '${(ml / 1000).toStringAsFixed(2)} L'
          : '$ml ml';
    }
    final oz = ml / 29.5735;
    return '${oz.toStringAsFixed(1)} oz';
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }
}
