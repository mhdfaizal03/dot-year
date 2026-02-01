import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String keyGoals = 'monthly_goals';
  static const String keyMoodPrefix = 'mood_';

  // --- GOALS ---

  Future<List<Map<String, dynamic>>> getGoals() async {
    final prefs = await SharedPreferences.getInstance();
    final String? goalsString = prefs.getString(keyGoals);
    if (goalsString == null) return [];

    // Decode JSON string to List<dynamic> then map to List<Map<String, dynamic>>
    List<dynamic> decoded = jsonDecode(goalsString);
    return decoded.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> saveGoals(List<Map<String, dynamic>> goals) async {
    final prefs = await SharedPreferences.getInstance();
    String encoded = jsonEncode(goals);
    await prefs.setString(keyGoals, encoded);
  }

  // --- MOODS ---
  // Key format: mood_YYYY-MM-DD
  // Value format: JSON { "mood": "Happy", "note": "Great day" }

  String _getMoodKey(DateTime date) {
    // Standardize key to YYYY-MM-DD
    return '$keyMoodPrefix${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<Map<String, dynamic>?> getMood(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_getMoodKey(date));
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> saveMood(DateTime date, String mood, String note) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> data = {
      'mood': mood,
      'note': note,
      'timestamp': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_getMoodKey(date), jsonEncode(data));
  }

  // --- SETTINGS ---
  static const String keyIs24Hour = 'is_24_hour_format';

  Future<bool> getIs24HourFormat() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(keyIs24Hour) ?? false; // Default to 12h (false)
  }

  Future<void> saveIs24HourFormat(bool is24Hour) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(keyIs24Hour, is24Hour);
  }

  // --- GOAL OF THE YEAR ---
  static const String keyGoalOfYear = 'goal_of_year';

  Future<Map<String, dynamic>?> getGoalOfYear() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(keyGoalOfYear);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }

  Future<void> saveGoalOfYear(Map<String, dynamic> goalData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyGoalOfYear, jsonEncode(goalData));
  }

  // --- GENERAL ---

  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    // Keep onboarding status? Assuming yes.
    bool onboarding = prefs.getBool('onboarding_complete') ?? false;
    await prefs.clear();
    await prefs.setBool('onboarding_complete', onboarding);
  }

  Future<Map<DateTime, Map<String, dynamic>>> getAllMoods() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(keyMoodPrefix));

    Map<DateTime, Map<String, dynamic>> moods = {};

    for (var key in keys) {
      final dateStr = key.substring(keyMoodPrefix.length); // YYYY-MM-DD
      try {
        final date = DateTime.parse(dateStr);
        final String? data = prefs.getString(key);
        if (data != null) {
          moods[date] = jsonDecode(data) as Map<String, dynamic>;
        }
      } catch (e) {
        // Ignore invalid keys
      }
    }
    return moods;
  }
  // --- ANALYTICS HELPERS ---

  Future<Map<String, int>> getStreakAnalytics() async {
    final moods = await getAllMoods();
    if (moods.isEmpty) {
      return {'current': 0, 'best': 0};
    }

    // Sort and normalize dates to midnight
    final sortedDates = moods.keys.toList()..sort();
    final uniqueDates =
        sortedDates
            .map((d) => DateTime(d.year, d.month, d.day))
            .toSet()
            .toList()
          ..sort();

    if (uniqueDates.isEmpty) return {'current': 0, 'best': 0};

    // Calculate Best Streak
    int best = 1;
    int temp = 1;
    for (int i = 0; i < uniqueDates.length - 1; i++) {
      if (uniqueDates[i + 1].difference(uniqueDates[i]).inDays == 1) {
        temp++;
      } else {
        temp = 1;
      }
      if (temp > best) best = temp;
    }

    // Calculate Current Streak
    int current = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastLogDate = uniqueDates.last; // already normalized to midnight

    // Streak is active if last log was today or yesterday (calendar days)
    if (lastLogDate.isAtSameMomentAs(today) ||
        lastLogDate.isAtSameMomentAs(yesterday)) {
      current = 1;
      for (int i = uniqueDates.length - 1; i > 0; i--) {
        if (uniqueDates[i].difference(uniqueDates[i - 1]).inDays == 1) {
          current++;
        } else {
          break;
        }
      }
    }

    return {'current': current, 'best': best};
  }
}
