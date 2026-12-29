enum FastMood {
  energized('Energized', '⚡'),
  great('Great', '😊'),
  calm('Calm', '😌'),
  hungry('Hungry', '😋'),
  tired('Tired', '😴');

  final String label;
  final String emoji;
  const FastMood(this.label, this.emoji);
}

class FastingRecord {
  final String id;
  final String planId;
  final String planName;
  final int targetHours;
  final DateTime startTime;
  final DateTime endTime;
  final FastMood? mood;
  final int? energyLevel; // 1 to 5
  final String note;

  const FastingRecord({
    required this.id,
    required this.planId,
    required this.planName,
    required this.targetHours,
    required this.startTime,
    required this.endTime,
    this.mood,
    this.energyLevel,
    this.note = '',
  });

  Duration get duration => endTime.difference(startTime);

  double get hours => duration.inMinutes / 60.0;

  bool get goalMet => duration.inMinutes >= targetHours * 60;

  double get completionRatio =>
      targetHours > 0 ? (duration.inSeconds / (targetHours * 3600)).clamp(0.0, 2.0) : 1.0;

  FastingRecord copyWith({
    String? id,
    String? planId,
    String? planName,
    int? targetHours,
    DateTime? startTime,
    DateTime? endTime,
    FastMood? mood,
    int? energyLevel,
    String? note,
  }) {
    return FastingRecord(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      planName: planName ?? this.planName,
      targetHours: targetHours ?? this.targetHours,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      mood: mood ?? this.mood,
      energyLevel: energyLevel ?? this.energyLevel,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'planId': planId,
        'planName': planName,
        'targetHours': targetHours,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'mood': mood?.name,
        'energyLevel': energyLevel,
        'note': note,
      };

  factory FastingRecord.fromJson(Map<String, dynamic> json) => FastingRecord(
        id: json['id'] as String,
        planId: json['planId'] as String? ?? '16_8',
        planName: json['planName'] as String? ?? '16:8',
        targetHours: json['targetHours'] as int? ?? 16,
        startTime: DateTime.parse(json['startTime'] as String),
        endTime: DateTime.parse(json['endTime'] as String),
        mood: json['mood'] != null
            ? FastMood.values.firstWhere(
                (m) => m.name == json['mood'],
                orElse: () => FastMood.great,
              )
            : null,
        energyLevel: json['energyLevel'] as int?,
        note: json['note'] as String? ?? '',
      );
}
