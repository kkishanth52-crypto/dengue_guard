class SignDef {
  const SignDef(this.key, this.label);
  final String key;
  final String label;
}

/// Normal symptoms the user can tick every day.
const symptomDefs = [
  SignDef('headache', 'Headache'),
  SignDef('body_pain', 'Body / joint pain'),
  SignDef('rash', 'Skin rash'),
  SignDef('vomiting', 'Vomiting'),
];

/// Dengue danger (warning) signs. Any one of these triggers the big warning.
const dangerDefs = [
  SignDef('severe_stomach_pain', 'Severe stomach pain'),
  SignDef('repeated_vomiting', 'Vomiting again and again'),
  SignDef('bleeding', 'Bleeding (gums, nose, vomit or black stool)'),
  SignDef('extreme_weakness', 'Extreme tiredness, restless or very sleepy'),
];

const allDefs = [...symptomDefs, ...dangerDefs];

class DailyLog {
  DailyLog({
    required this.date,
    required this.temperature,
    Map<String, bool>? flags,
    this.note = '',
  }) : flags = {for (final d in allDefs) d.key: flags?[d.key] ?? false};

  /// Date as yyyy-MM-dd (one log per day).
  final String date;
  final double temperature;
  final Map<String, bool> flags;
  final String note;

  List<String> get symptoms =>
      [for (final d in symptomDefs) if (flags[d.key]!) d.label];

  List<String> get dangerSigns =>
      [for (final d in dangerDefs) if (flags[d.key]!) d.label];

  Map<String, Object?> toMap() => {
        'date': date,
        'temperature': temperature,
        'note': note,
        for (final d in allDefs) d.key: flags[d.key]! ? 1 : 0,
      };

  factory DailyLog.fromMap(Map<String, Object?> m) => DailyLog(
        date: m['date'] as String,
        temperature: (m['temperature'] as num).toDouble(),
        note: (m['note'] as String?) ?? '',
        flags: {for (final d in allDefs) d.key: (m[d.key] as int? ?? 0) == 1},
      );
}
