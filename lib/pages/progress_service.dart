import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'course_model.dart';
import 'daily_drill_page.dart';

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
  final List<bool> weekActivity; //index 0 = monday, 6= sunday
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
      subtitle: 'Position all 4 Yellow corners without checking the cheat sheet.',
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

  Future<ProgressSnapshot> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayStr = _dateKey(now);
    final yesterdayStr = _dateKey(now.subtract(const Duration(days: 1)));
    final twoDaysAgoStr = _dateKey(now.subtract(const Duration(days: 2)));

    // 1. Count completed courses & unlocked stages
    int completedCount = 0;
    for (final course in mockCourses) {
      if (course.completedPrefKey != null &&
          (prefs.getBool(course.completedPrefKey!) ?? false)) {
        completedCount++;
      }
    }
    final unlockedStages = prefs.getInt('rubiks_highest_unlocked_step') ?? 0;

    // 2. Compute Older Brother Rank
    final int masteryPoints = (completedCount * 10) + unlockedStages;
    String rankTitle;
    String nextRankTitle;
    double progress;
    String progressLabel;

    if (completedCount >= mockCourses.length) {
      rankTitle = 'Cool Older Brother';
      nextRankTitle = 'Max Rank Reached';
      progress = 1.0;
      progressLabel = 'All ${mockCourses.length} skills mastered';
    } else if (masteryPoints >= 25) {
      rankTitle = 'Problem Solver';
      nextRankTitle = 'Cool Older Brother';
      progress = ((masteryPoints - 25) / 35).clamp(0.0, 1.0);
      progressLabel = '${mockCourses.length - completedCount} skills to max rank';
    } else if (masteryPoints >= 10) {
      rankTitle = 'Handy';
      nextRankTitle = 'Problem Solver';
      progress = ((masteryPoints - 10) / 15).clamp(0.0, 1.0);
      progressLabel = '${25 - masteryPoints} pts to Problem Solver';
    } else if (masteryPoints >= 3) {
      rankTitle = 'Rookie';
      nextRankTitle = 'Handy';
      progress = ((masteryPoints - 3) / 7).clamp(0.0, 1.0);
      progressLabel = '${10 - masteryPoints} pts to Handy';
    } else {
      rankTitle = 'Little Brother';
      nextRankTitle = 'Rookie';
      progress = (masteryPoints / 3).clamp(0.0, 1.0);
      progressLabel = 'Complete ${3 - masteryPoints} more stages to rank up';
    }

    // 3. Evaluate forgiving streak status
    final lastDate = prefs.getString(_lastPracticeDateKey);
    int streak = prefs.getInt(_streakCountKey) ?? 0;
    final int shields = prefs.getInt(_freezeShieldsKey) ?? 1;

    if (lastDate != null &&
        lastDate != todayStr &&
        lastDate != yesterdayStr &&
        !(lastDate == twoDaysAgoStr && shields > 0)) {
      streak = 0; // Streak expired if more than 1 missed day (or 0 shields)
    }

    // 4. Build Monday -> Sunday week activity array
    final activeDates = (prefs.getStringList(_activeDatesKey) ?? []).toSet();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final weekActivity = List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      return activeDates.contains(_dateKey(day));
    });

    // 5. Pick today's rotating 2-minute drill
    final drillIndex = now.day % _drills.length;

    return ProgressSnapshot(
      rankTitle: rankTitle,
      nextRankTitle: nextRankTitle,
      rankProgress: progress,
      rankProgressLabel: progressLabel,
      completedCoursesCount: completedCount,
      totalCoursesCount: mockCourses.length,
      unlockedStagesCount: unlockedStages,
      currentStreak: streak,
      freezeShields: shields,
      practicedToday: lastDate == todayStr,
      weekActivity: weekActivity,
      todaysDrill: _drills[drillIndex],
    );
  }
}