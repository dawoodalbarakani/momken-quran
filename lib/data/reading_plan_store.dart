import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class KhatmaPlan {
  const KhatmaPlan({
    required this.durationDays,
    required this.startedAt,
    required this.pagesRead,
  });

  final int durationDays;
  final DateTime startedAt;
  final Set<int> pagesRead;

  double get pagesPerDay => 604 / durationDays;
  int get pagesRemaining => 604 - pagesRead.length;
  double get completion => pagesRead.length / 604;
  DateTime get endsAt => DateTime(startedAt.year, startedAt.month, startedAt.day)
      .add(Duration(days: durationDays));
  int dayNumberAt(DateTime date) {
    final today = DateTime(date.year, date.month, date.day);
    final start = DateTime(startedAt.year, startedAt.month, startedAt.day);
    return today.difference(start).inDays + 1;
  }

  Map<String, Object?> toJson() => {
        'durationDays': durationDays,
        'startedAt': startedAt.toIso8601String(),
        'pagesRead': pagesRead.toList()..sort(),
      };

  factory KhatmaPlan.fromJson(Map<String, Object?> json) {
    final durationDays = json['durationDays'] as int;
    if (![30, 45, 60].contains(durationDays)) {
      throw const FormatException('Unsupported khatma duration');
    }
    final pages = json['pagesRead'] as List<Object?>;
    return KhatmaPlan(
      durationDays: durationDays,
      startedAt: DateTime.parse(json['startedAt'] as String),
      pagesRead: pages
          .whereType<int>()
          .where((page) => page >= 1 && page <= 604)
          .toSet(),
    );
  }
}

class ReadingDayProgress {
  const ReadingDayProgress({required this.date, required this.pagesRead});

  final DateTime date;
  final int pagesRead;
}

class ReadingPlanStore {
  static const _planKey = 'reader.khatma.plan.v1';
  static const _historyKey = 'reader.progress.daily.v1';
  static const _durations = {30, 45, 60};

  static Future<KhatmaPlan?> activePlan() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_planKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return KhatmaPlan.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  static Future<void> startPlan(int durationDays, {DateTime? now}) async {
    if (!_durations.contains(durationDays)) {
      throw ArgumentError.value(durationDays, 'durationDays', 'Use 30, 45 or 60 days');
    }
    final preferences = await SharedPreferences.getInstance();
    final plan = KhatmaPlan(
      durationDays: durationDays,
      startedAt: now ?? DateTime.now(),
      pagesRead: const {},
    );
    await preferences.setString(_planKey, jsonEncode(plan.toJson()));
  }

  static Future<void> recordPageRead(int page, {DateTime? now}) async {
    if (page < 1 || page > 604) return;
    final preferences = await SharedPreferences.getInstance();
    final timestamp = now ?? DateTime.now();
    final dayKey = _dayKey(timestamp);
    final history = _readHistory(preferences.getString(_historyKey));
    final pages = (history[dayKey] ?? <int>[]).toSet()..add(page);
    history[dayKey] = pages.toList()..sort();
    await preferences.setString(_historyKey, jsonEncode(history));

    final plan = await activePlan();
    final planDay = plan?.dayNumberAt(timestamp);
    if (plan == null || planDay == null || planDay < 1 || planDay > plan.durationDays) return;
    final updated = KhatmaPlan(
      durationDays: plan.durationDays,
      startedAt: plan.startedAt,
      pagesRead: {...plan.pagesRead, page},
    );
    await preferences.setString(_planKey, jsonEncode(updated.toJson()));
  }

  static Future<List<ReadingDayProgress>> dailyProgress({
    int days = 7,
    DateTime? now,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final history = _readHistory(preferences.getString(_historyKey));
    final today = now ?? DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: days - 1));
    return List.generate(days, (index) {
      final date = start.add(Duration(days: index));
      return ReadingDayProgress(
        date: date,
        pagesRead: (history[_dayKey(date)] ?? const <int>[]).length,
      );
    });
  }

  static Map<String, List<int>> _readHistory(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map;
      return decoded.map((key, value) => MapEntry(
            key.toString(),
            (value as List).whereType<int>().where((page) => page >= 1 && page <= 604).toSet().toList(),
          ));
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  static String _dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
