import 'package:material_ui/material_ui.dart';

class BadgeItem {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool unlocked;
  final double progress; // 0.0 to 1.0
  final String progressLabel;

  const BadgeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.unlocked,
    required this.progress,
    required this.progressLabel,
  });
}

class KnowledgeArticle {
  final String id;
  final String category;
  final String title;
  final String subtitle;
  final int readMinutes;
  final IconData icon;
  final Color color;
  final List<String> paragraphs;
  final List<String> takeaways;

  const KnowledgeArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.readMinutes,
    required this.icon,
    required this.color,
    required this.paragraphs,
    required this.takeaways,
  });

  static const List<KnowledgeArticle> articles = [
    KnowledgeArticle(
      id: 'what_is_if',
      category: 'Basics',
      title: 'How Intermittent Fasting Works',
      subtitle: 'Understanding the metabolic switch from glucose to fat.',
      readMinutes: 3,
      icon: Icons.schedule_rounded,
      color: Color(0xFFFF6B35),
      paragraphs: [
        'Intermittent fasting (IF) is an eating pattern that cycles between periods of fasting and eating. Unlike traditional diets, it focuses on when you eat rather than prescribing rigid food lists.',
        'After roughly 12 hours without calories, your liver glycogen stores drop and insulin levels fall. This triggers the "metabolic switch," signaling your body to mobilize stored body fat and convert fatty acids into ketone bodies.',
        'Starting with a 14:10 or 16:8 schedule lets your circadian rhythm and hunger hormones (like ghrelin) adapt smoothly over the first 1–2 weeks.',
      ],
      takeaways: [
        'Focus on consistency over perfection — 5 days a week still builds strong habits.',
        'Align your eating window earlier in the day when possible for better sleep.',
        'Prioritize protein, fiber, and healthy fats during your eating window.',
      ],
    ),
    KnowledgeArticle(
      id: 'what_breaks_fast',
      category: 'Nutrition',
      title: 'What Can You Drink While Fasting?',
      subtitle: 'Zero-calorie beverages that keep you hydrated without spiking insulin.',
      readMinutes: 2,
      icon: Icons.local_cafe_rounded,
      color: Color(0xFF2EC4B6),
      paragraphs: [
        'Hydration is the single biggest lever for feeling great during a fast. Mild dehydration often disguises itself as hunger or fatigue.',
        'Plain water, sparkling water, black coffee, and unsweetened green or herbal teas are all fast-friendly and contain virtually zero calories.',
        'Avoid sugar, milk, creamers, fruit juices, bone broth, and sweetened electrolyte packets during your fasting window, as they stimulate insulin and pause fat-burning mode.',
      ],
      takeaways: [
        'Plain or sparkling water: Unlimited',
        'Black coffee & unsweetened tea: Fast-friendly (caffeine can curb appetite)',
        'Electrolytes (sodium, potassium, magnesium) with zero sugar: Great for 16h+ fasts',
      ],
    ),
    KnowledgeArticle(
      id: 'autophagy_science',
      category: 'Science',
      title: 'Ketosis & Autophagy Explained',
      subtitle: 'What happens inside your cells after 18 to 24 hours.',
      readMinutes: 4,
      icon: Icons.auto_awesome_rounded,
      color: Color(0xFF9B5DE5),
      paragraphs: [
        'Around 16–18 hours into a fast, ketone production accelerates. Ketones are an efficient fuel source for the brain and muscles, often bringing a noticeable sense of calm focus.',
        'As fasting continues toward 24 hours and beyond, nutrient-sensing pathways like mTOR dial down while AMPK rises. This activates autophagy — literally "self-eating" — where cells break down and recycle worn-out proteins.',
        'While deeper autophagy ramps up on longer fasts, regular 16:8 and 18:6 routines paired with exercise and good sleep also support cellular health.',
      ],
      takeaways: [
        'Fat burning typically begins around the 12-hour mark.',
        'Ketone elevation becomes prominent around 18 hours.',
        'Cellular renewal (autophagy) accelerates around 24+ hours.',
      ],
    ),
    KnowledgeArticle(
      id: 'breaking_fast_safely',
      category: 'Tips',
      title: 'How to Break Your Fast the Right Way',
      subtitle: 'Avoid energy crashes and digestive discomfort after fasting.',
      readMinutes: 3,
      icon: Icons.restaurant_menu_rounded,
      color: Color(0xFFFF9F1C),
      paragraphs: [
        'How you break a fast matters almost as much as the fast itself. Jumping straight into refined sugars or heavy fried foods can cause a sharp blood sugar spike followed by sluggishness.',
        'Open your eating window with lean protein, healthy fats, and gentle fiber — such as eggs with avocado, Greek yogurt with berries, or grilled fish with greens.',
        'Eat slowly and give your stomach 15–20 minutes to register fullness before deciding whether you need a second helping.',
      ],
      takeaways: [
        'Start with water 15 minutes before your first meal.',
        'Lead with protein and veggies to keep post-meal glucose steady.',
        'After 24h+ fasts, start with a smaller, easily digested portion.',
      ],
    ),
    KnowledgeArticle(
      id: 'hunger_waves',
      category: 'Mindset',
      title: 'Surfing Hunger Waves Without Stress',
      subtitle: 'Why hunger comes in short waves and how to ride them out.',
      readMinutes: 2,
      icon: Icons.waves_rounded,
      color: Color(0xFF3A86FF),
      paragraphs: [
        'Many beginners assume hunger increases endlessly until they eat. In reality, the hunger hormone ghrelin pulses in temporary waves around your habitual meal times.',
        'If you drink a glass of water, take a 10-minute walk, or immerse yourself in a task, the wave typically subsides within 20 minutes as your body taps into internal fat stores.',
        'Tracking your mood and energy in the Fasting Journal helps you notice how quickly your body adapts after the first week.',
      ],
      takeaways: [
        'Ghrelin rises at habitual meal times, not because you are out of fuel.',
        'A glass of water + 15 minutes of movement resolves most cravings.',
        'Consistent sleep lowers next-day hunger hormones dramatically.',
      ],
    ),
  ];
}
