import 'package:material_ui/material_ui.dart';

class MetabolicStage {
  final int index;
  final String name;
  final String shortName;
  final int startHour;
  final int? endHour;
  final IconData icon;
  final Color color;
  final String summary;
  final String scienceDetail;
  final String tip;

  const MetabolicStage({
    required this.index,
    required this.name,
    required this.shortName,
    required this.startHour,
    required this.endHour,
    required this.icon,
    required this.color,
    required this.summary,
    required this.scienceDetail,
    required this.tip,
  });

  String get hourRangeLabel =>
      endHour != null ? '${startHour}h – ${endHour}h' : '${startHour}h+';

  static const List<MetabolicStage> stages = [
    MetabolicStage(
      index: 0,
      name: 'Blood Sugar Rises',
      shortName: 'Digestion',
      startHour: 0,
      endHour: 4,
      icon: Icons.restaurant_rounded,
      color: Color(0xFF4CC9F0),
      summary: 'Your body is digesting your last meal and absorbing glucose.',
      scienceDetail:
          'Insulin rises to transport glucose into cells for immediate energy and stores surplus energy as glycogen in the liver and muscles.',
      tip: 'Stay relaxed and sip plain water or herbal tea after your meal.',
    ),
    MetabolicStage(
      index: 1,
      name: 'Blood Sugar Drops',
      shortName: 'Stabilizing',
      startHour: 4,
      endHour: 8,
      icon: Icons.trending_down_rounded,
      color: Color(0xFF2EC4B6),
      summary: 'Blood glucose and insulin levels steadily decline toward baseline.',
      scienceDetail:
          'As digestion completes, insulin secretion slows down and your body starts tapping into stored liver glycogen to keep blood sugar stable.',
      tip: 'Mild hunger waves may pass in 15–20 minutes — a glass of water helps.',
    ),
    MetabolicStage(
      index: 2,
      name: 'Glycogen Depletion',
      shortName: 'Normal Sugar',
      startHour: 8,
      endHour: 12,
      icon: Icons.battery_charging_full_rounded,
      color: Color(0xFFFFB703),
      summary: 'Blood sugar normalizes and your digestive system gets a full rest.',
      scienceDetail:
          'Liver glycogen reserves are running low, prompting your pancreas to release glucagon and prepare your metabolism to switch fuel sources.',
      tip: 'Black coffee, green tea, or sparkling water can help sharpen focus.',
    ),
    MetabolicStage(
      index: 3,
      name: 'Fat Burning',
      shortName: 'Fat Burn',
      startHour: 12,
      endHour: 18,
      icon: Icons.local_fire_department_rounded,
      color: Color(0xFFFF6B35),
      summary: 'Metabolic switch activated! Your body is actively burning stored fat.',
      scienceDetail:
          'With insulin low and glycogen depleted, adipose tissue releases fatty acids that the liver begins converting into ketone bodies for clean fuel.',
      tip: 'Great window for light cardio or a brisk walk to amplify fat oxidation.',
    ),
    MetabolicStage(
      index: 4,
      name: 'Ketosis',
      shortName: 'Ketosis',
      startHour: 18,
      endHour: 24,
      icon: Icons.bolt_rounded,
      color: Color(0xFF9B5DE5),
      summary: 'Ketone levels climb, powering your brain with steady, clear energy.',
      scienceDetail:
          'Your liver ramps up ketogenesis, producing beta-hydroxybutyrate (BHB). Many fasters report reduced hunger and heightened mental clarity here.',
      tip: 'Add a pinch of electrolytes (sodium, potassium, magnesium) to water.',
    ),
    MetabolicStage(
      index: 5,
      name: 'Autophagy',
      shortName: 'Autophagy',
      startHour: 24,
      endHour: null,
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFFE63946),
      summary: 'Cellular cleanup accelerates, recycling damaged proteins and organelles.',
      scienceDetail:
          'Extended fasting suppresses mTOR and activates AMPK, triggering autophagy — your cells’ natural housekeeping and renewal pathway.',
      tip: 'Break extended fasts gently with broth, protein, and easily digested foods.',
    ),
  ];

  static MetabolicStage forElapsed(Duration elapsed) {
    final hours = elapsed.inSeconds / 3600.0;
    for (int i = stages.length - 1; i >= 0; i--) {
      if (hours >= stages[i].startHour) {
        return stages[i];
      }
    }
    return stages.first;
  }

  static MetabolicStage? nextStageFor(Duration elapsed) {
    final current = forElapsed(elapsed);
    if (current.index + 1 < stages.length) {
      return stages[current.index + 1];
    }
    return null;
  }
}
