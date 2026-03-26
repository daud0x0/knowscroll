import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user_progress.dart';

class LocalStorageService {
  static const _keyXp = 'xp';
  static const _keyLevel = 'level';
  static const _keyStreak = 'streak';
  static const _keyCardsViewed = 'cards_viewed';
  static const _keyQuizzesAnswered = 'quizzes_answered';
  static const _keyLastActiveDate = 'last_active_date';
  static const _keySelectedTopics = 'selected_topics';
  static const _keySavedCardIds = 'saved_card_ids';

  Future<UserProgress> loadUserProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final xp = prefs.getInt(_keyXp) ?? 0;
    final level = prefs.getInt(_keyLevel) ?? 1;
    final cardsViewed = prefs.getInt(_keyCardsViewed) ?? 0;
    final quizzesAnswered = prefs.getInt(_keyQuizzesAnswered) ?? 0;
    final selectedTopics = prefs.getStringList(_keySelectedTopics) ?? [];
    final savedCardIds = prefs.getStringList(_keySavedCardIds) ?? [];

    final lastActiveDateStr = prefs.getString(_keyLastActiveDate);
    DateTime? lastActiveDate;
    if (lastActiveDateStr != null) {
      lastActiveDate = DateTime.tryParse(lastActiveDateStr);
    }

    final streak = _computeStreak(
      savedStreak: prefs.getInt(_keyStreak) ?? 0,
      lastActiveDate: lastActiveDate,
    );

    // Save back updated streak and today's date
    await prefs.setInt(_keyStreak, streak);
    await prefs.setString(_keyLastActiveDate, _todayString());

    return UserProgress(
      xp: xp,
      level: level,
      streakCount: streak,
      cardsViewed: cardsViewed,
      quizzesAnswered: quizzesAnswered,
      lastActiveDate: DateTime.now(),
      selectedTopics: selectedTopics,
      savedCardIds: savedCardIds,
    );
  }

  Future<void> saveUserProgress(UserProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyXp, progress.xp);
    await prefs.setInt(_keyLevel, progress.level);
    await prefs.setInt(_keyStreak, progress.streakCount);
    await prefs.setInt(_keyCardsViewed, progress.cardsViewed);
    await prefs.setInt(_keyQuizzesAnswered, progress.quizzesAnswered);
    await prefs.setStringList(_keySelectedTopics, progress.selectedTopics);
    await prefs.setStringList(_keySavedCardIds, progress.savedCardIds);
    if (progress.lastActiveDate != null) {
      await prefs.setString(
          _keyLastActiveDate, progress.lastActiveDate!.toIso8601String());
    }
  }

  int _computeStreak({required int savedStreak, required DateTime? lastActiveDate}) {
    if (lastActiveDate == null) return 1;

    final today = _today();
    final lastDay = DateTime(
        lastActiveDate.year, lastActiveDate.month, lastActiveDate.day);
    final diff = today.difference(lastDay).inDays;

    if (diff == 0) return savedStreak; // Already active today
    if (diff == 1) return savedStreak + 1; // Consecutive day
    return 1; // Streak broken
  }

  DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  String _todayString() {
    return DateTime.now().toIso8601String();
  }
}
