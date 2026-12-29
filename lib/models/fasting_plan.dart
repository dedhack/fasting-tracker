import 'package:material_ui/material_ui.dart';

enum PlanDifficulty { beginner, popular, intermediate, advanced, custom }

class FastingPlan {
  final String id;
  final String name;
  final int fastingHours;
  final int eatingHours;
  final String subtitle;
  final String description;
  final PlanDifficulty difficulty;
  final Color accentColor;
  final List<String> benefits;

  const FastingPlan({
    required this.id,
    required this.name,
    required this.fastingHours,
    required this.eatingHours,
    required this.subtitle,
    required this.description,
    required this.difficulty,
    required this.accentColor,
    required this.benefits,
  });

  String get ratioLabel => eatingHours > 0 ? '$fastingHours:$eatingHours' : '${fastingHours}h';

  Duration get fastingDuration => Duration(hours: fastingHours);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fastingHours': fastingHours,
        'eatingHours': eatingHours,
        'subtitle': subtitle,
        'description': description,
        'difficulty': difficulty.name,
        'accentColor': accentColor.toARGB32(),
        'benefits': benefits,
      };

  factory FastingPlan.fromJson(Map<String, dynamic> json) => FastingPlan(
        id: json['id'] as String,
        name: json['name'] as String,
        fastingHours: json['fastingHours'] as int,
        eatingHours: json['eatingHours'] as int,
        subtitle: json['subtitle'] as String? ?? '',
        description: json['description'] as String? ?? '',
        difficulty: PlanDifficulty.values.firstWhere(
          (d) => d.name == json['difficulty'],
          orElse: () => PlanDifficulty.custom,
        ),
        accentColor: Color(json['accentColor'] as int? ?? 0xFFFF6B35),
        benefits: (json['benefits'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
      );

  static const List<FastingPlan> presets = [
    FastingPlan(
      id: '14_10',
      name: '14:10',
      fastingHours: 14,
      eatingHours: 10,
      subtitle: 'Gentle Start',
      description:
          'Fast for 14 hours overnight and enjoy a comfortable 10-hour eating window. Ideal for easing into intermittent fasting.',
      difficulty: PlanDifficulty.beginner,
      accentColor: Color(0xFF2EC4B6),
      benefits: ['Easy to sustain daily', 'Reduces late-night snacking', 'Improves sleep quality'],
    ),
    FastingPlan(
      id: '16_8',
      name: '16:8',
      fastingHours: 16,
      eatingHours: 8,
      subtitle: 'Most Popular',
      description:
          'The gold standard of intermittent fasting. Fast 16 hours and eat within an 8-hour window (e.g., 12 PM – 8 PM).',
      difficulty: PlanDifficulty.popular,
      accentColor: Color(0xFFFF6B35),
      benefits: ['Triggers steady fat burning', 'Supports insulin sensitivity', 'Fits social & work routines'],
    ),
    FastingPlan(
      id: '18_6',
      name: '18:6',
      fastingHours: 18,
      eatingHours: 6,
      subtitle: 'Fat Burn Boost',
      description:
          'Deepen your fasting window to 18 hours to spend more time in active fat oxidation and early ketosis.',
      difficulty: PlanDifficulty.intermediate,
      accentColor: Color(0xFFFF9F1C),
      benefits: ['Deeper ketosis window', 'Higher mental clarity', 'Accelerates body recomposition'],
    ),
    FastingPlan(
      id: '20_4',
      name: '20:4',
      fastingHours: 20,
      eatingHours: 4,
      subtitle: 'Warrior Fast',
      description:
          'A disciplined 20-hour fast paired with a focused 4-hour nourishment window for experienced fasters.',
      difficulty: PlanDifficulty.advanced,
      accentColor: Color(0xFF9B5DE5),
      benefits: ['Strong autophagy activation', 'Significant ketone production', 'Simplified meal prep'],
    ),
    FastingPlan(
      id: '23_1',
      name: 'OMAD',
      fastingHours: 23,
      eatingHours: 1,
      subtitle: 'One Meal a Day',
      description:
          'Fast for 23 hours and consume one nutrient-dense meal within a 1-hour window. Best for seasoned fasters.',
      difficulty: PlanDifficulty.advanced,
      accentColor: Color(0xFFE63946),
      benefits: ['Peak daily autophagy', 'Maximum digestive rest', 'High ketone elevation'],
    ),
    FastingPlan(
      id: '36_0',
      name: '36h Fast',
      fastingHours: 36,
      eatingHours: 0,
      subtitle: 'Deep Cellular Reset',
      description:
          'An extended 36-hour fast spanning a full day and two nights. Stay hydrated with water and electrolytes.',
      difficulty: PlanDifficulty.advanced,
      accentColor: Color(0xFF3A86FF),
      benefits: ['Deep ketosis & cellular renewal', 'Strong insulin reset', 'Elevated growth hormone'],
    ),
  ];

  static FastingPlan custom(int fastingHours) {
    final eating = fastingHours < 24 ? 24 - fastingHours : 0;
    return FastingPlan(
      id: 'custom_$fastingHours',
      name: eating > 0 ? '$fastingHours:$eating' : '${fastingHours}h Custom',
      fastingHours: fastingHours,
      eatingHours: eating,
      subtitle: 'Custom Schedule',
      description:
          'Your personalized $fastingHours-hour fasting schedule tailored to your daily rhythm and goals.',
      difficulty: PlanDifficulty.custom,
      accentColor: const Color(0xFFFF6B35),
      benefits: ['Tailored to your lifestyle', 'Flexible target duration', 'Full metabolic stage tracking'],
    );
  }
}
