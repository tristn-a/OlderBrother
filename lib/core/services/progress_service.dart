import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/courses/course_model.dart';
import '../../features/progress/daily_drill_page.dart';

class DailyDrill {
  final String title;
  final String subtitle;
  final String durationLabel;
  final WidgetBuilder destinationBuilder;

  const DailyDrill({
    required this.title,
    required this.subtitle,
    required this.durationLabel,
    required this.destinationBuilder,
  });
}

class ProgressSnapshot {
  final String rankTitle;
  final String nextRankTitle;
  final double rankProgress;
  final String rankProgressLabel;
  final int completedCoursesCount;
  final int totalCoursesCount;
  final int unlockedStagesCount;
  final int currentStreak;
  final int freezeShields;
  final bool practicedToday;
  final List<bool> weekActivity; // index 0 = Monday, 6 = Sunday
  final DailyDrill todaysDrill;

  const ProgressSnapshot({
    required this.rankTitle,
    required this.nextRankTitle,
    required this.rankProgress,
    required this.rankProgressLabel,
    required this.completedCoursesCount,
    required this.totalCoursesCount,
    required this.unlockedStagesCount,
    required this.currentStreak,
    required this.freezeShields,
    required this.practicedToday,
    required this.weekActivity,
    required this.todaysDrill,
  });
}

class ProgressService extends ChangeNotifier {
  ProgressService._();
  static final ProgressService instance = ProgressService._();

  static const String _streakCountKey = 'ob_streak_count';
  static const String _lastPracticeDateKey = 'ob_last_practice_date';
  static const String _freezeShieldsKey = 'ob_freeze_shields';
  static const String _consecutiveDaysKey = 'ob_consecutive_days';
  static const String _activeDatesKey = 'ob_active_dates';
  static const String _rubiksProgressKey = 'rubiks_highest_unlocked_step';

  static final List<DailyDrill> _drills = [
    DailyDrill(
      title: 'Full Cube Speed Check',
      subtitle: 'Solve a freshly scrambled 3x3 cube from memory.',
      durationLabel: '2 MIN',
      destinationBuilder: (_) => const DailyDrillPage(
        title: 'Full Cube Speed Check',
        instructions:
            'Solve the scrambled cube from scratch using everything you learned. Tap Flip Cube anytime to turn Yellow or White to the bottom.',
        jsStageId: 8,
      ),
    ),
    DailyDrill(
      title: 'White Layer Muscle Memory',
      subtitle: 'Insert all 4 White bottom corners cleanly with R U R\' U\'.',
      durationLabel: '2 MIN',
      destinationBuilder: (_) => const DailyDrillPage(
        title: 'White Layer Muscle Memory',
        instructions:
            'Line each White corner above its bottom-right target slot and repeat R U R\' U\' until all 4 corners lock into place.',
        jsStageId: 2,
      ),
    ),
    DailyDrill(
      title: 'Last-Layer Corner Cycle',
      subtitle:
          'Position all 4 Yellow corners without checking the cheat sheet.',
      durationLabel: '2 MIN',
      destinationBuilder: (_) => const DailyDrillPage(
        title: 'Last-Layer Corner Cycle',
        instructions:
            'Find the matching Yellow corner, place it at the front-right, and run U R U\' L\' U R\' U\' L until all 4 corners sit in their home slots.',
        jsStageId: 6,
      ),
    ),
  ];

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> recordPracticeActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayStr = _dateKey(now);
    final yesterdayStr = _dateKey(now.subtract(const Duration(days: 1)));
    final twoDaysAgoStr = _dateKey(now.subtract(const Duration(days: 2)));

    final lastDate = prefs.getString(_lastPracticeDateKey);
    int streak = prefs.getInt(_streakCountKey) ?? 0;
    int shields = prefs.getInt(_freezeShieldsKey) ?? 1;
    int consecutive = prefs.getInt(_consecutiveDaysKey) ?? 0;

    final activeDates = (prefs.getStringList(_activeDatesKey) ?? []).toSet();
    activeDates.add(todayStr);

    if (lastDate != todayStr) {
      if (lastDate == yesterdayStr) {
        streak += 1;
        consecutive += 1;
      } else if (lastDate == twoDaysAgoStr && shields > 0) {
        shields -= 1;
        streak += 1;
        consecutive = 1;
      } else {
        streak = 1;
        consecutive = 1;
      }

      if (consecutive >= 3 && shields < 2) {
        shields += 1;
        consecutive = 0;
      }

      await prefs.setString(_lastPracticeDateKey, todayStr);
      await prefs.setInt(_streakCountKey, streak);
      await prefs.setInt(_freezeShieldsKey, shields);
      await prefs.setInt(_consecutiveDaysKey, consecutive);
    }

    await prefs.setStringList(_activeDatesKey, activeDates.toList());
    notifyListeners();
  }

  ({String title, String nextTitle, double progress, String label})
  _calculateRank({required int completedCount, required int unlockedStages}) {
    final int masteryPoints = (completedCount * 10) + unlockedStages;

    if (completedCount >= mockCourses.length) {
      return (
        title: 'Cool Older Brother',
        nextTitle: 'Max Rank Reached',
        progress: 1.0,
        label: 'All ${mockCourses.length} skills mastered',
      );
    }
    if (masteryPoints >= 25) {
      return (
        title: 'Problem Solver',
        nextTitle: 'Cool Older Brother',
        progress: ((masteryPoints - 25) / 35).clamp(0.0, 1.0),
        label: '${mockCourses.length - completedCount} skills to max rank',
      );
    }
    if (masteryPoints >= 10) {
      return (
        title: 'Handy',
        nextTitle: 'Problem Solver',
        progress: ((masteryPoints - 10) / 15).clamp(0.0, 1.0),
        label: '${25 - masteryPoints} pts to Problem Solver',
      );
    }
    if (masteryPoints >= 3) {
      return (
        title: 'Rookie',
        nextTitle: 'Handy',
        progress: ((masteryPoints - 3) / 7).clamp(0.0, 1.0),
        label: '${10 - masteryPoints} pts to Handy',
      );
    }
    return (
      title: 'Little Brother',
      nextTitle: 'Rookie',
      progress: (masteryPoints / 3).clamp(0.0, 1.0),
      label: 'Complete ${3 - masteryPoints} more stages to rank up',
    );
  }

  int _evaluateActiveStreak({
    required String? lastDate,
    required int savedStreak,
    required int shields,
    required DateTime now,
  }) {
    final todayStr = _dateKey(now);
    final yesterdayStr = _dateKey(now.subtract(const Duration(days: 1)));
    final twoDaysAgoStr = _dateKey(now.subtract(const Duration(days: 2)));

    if (lastDate != null &&
        lastDate != todayStr &&
        lastDate != yesterdayStr &&
        !(lastDate == twoDaysAgoStr && shields > 0)) {
      return 0;
    }
    return savedStreak;
  }

  List<bool> _buildWeekActivity(Set<String> activeDates, DateTime now) {
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      return activeDates.contains(_dateKey(day));
    });
  }

  Future<ProgressSnapshot> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    final completedCount = mockCourses
        .where(
          (course) =>
              course.completedPrefKey != null &&
              (prefs.getBool(course.completedPrefKey!) ?? false),
        )
        .length;
    final unlockedStages = prefs.getInt(_rubiksProgressKey) ?? 0;

    final rank = _calculateRank(
      completedCount: completedCount,
      unlockedStages: unlockedStages,
    );

    final lastDate = prefs.getString(_lastPracticeDateKey);
    final savedStreak = prefs.getInt(_streakCountKey) ?? 0;
    final shields = prefs.getInt(_freezeShieldsKey) ?? 1;
    final activeDates = (prefs.getStringList(_activeDatesKey) ?? []).toSet();

    return ProgressSnapshot(
      rankTitle: rank.title,
      nextRankTitle: rank.nextTitle,
      rankProgress: rank.progress,
      rankProgressLabel: rank.label,
      completedCoursesCount: completedCount,
      totalCoursesCount: mockCourses.length,
      unlockedStagesCount: unlockedStages,
      currentStreak: _evaluateActiveStreak(
        lastDate: lastDate,
        savedStreak: savedStreak,
        shields: shields,
        now: now,
      ),
      freezeShields: shields,
      practicedToday: lastDate == _dateKey(now),
      weekActivity: _buildWeekActivity(activeDates, now),
      todaysDrill: _drills[now.day % _drills.length],
    );
  }
}
