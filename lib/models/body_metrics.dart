class WaterEntry {
  final String id;
  final DateTime timestamp;
  final int amountMl;

  const WaterEntry({
    required this.id,
    required this.timestamp,
    required this.amountMl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'amountMl': amountMl,
      };

  factory WaterEntry.fromJson(Map<String, dynamic> json) => WaterEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        amountMl: json['amountMl'] as int,
      );
}

class WeightEntry {
  final String id;
  final DateTime date;
  final double weightKg;
  final String note;

  const WeightEntry({
    required this.id,
    required this.date,
    required this.weightKg,
    this.note = '',
  });

  double get weightLbs => weightKg * 2.2046226218;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'weightKg': weightKg,
        'note': note,
      };

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        weightKg: (json['weightKg'] as num).toDouble(),
        note: json['note'] as String? ?? '',
      );
}

class BmiInfo {
  final double bmi;
  final String category;
  final int colorValue;

  const BmiInfo({
    required this.bmi,
    required this.category,
    required this.colorValue,
  });

  static BmiInfo calculate({required double weightKg, required double heightCm}) {
    final heightM = (heightCm / 100.0).clamp(0.5, 2.6);
    final bmi = weightKg / (heightM * heightM);
    if (bmi < 18.5) {
      return BmiInfo(bmi: bmi, category: 'Underweight', colorValue: 0xFF4CC9F0);
    } else if (bmi < 25.0) {
      return BmiInfo(bmi: bmi, category: 'Healthy', colorValue: 0xFF2EC4B6);
    } else if (bmi < 30.0) {
      return BmiInfo(bmi: bmi, category: 'Overweight', colorValue: 0xFFFFB703);
    } else {
      return BmiInfo(bmi: bmi, category: 'Obese', colorValue: 0xFFE63946);
    }
  }
}
