import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionAnalytics {
  final int sessionCardCount;
  final int totalSessions;
  final int sessionDurationSeconds;
  final List<int> weeklyCardCounts; // 7-day history [Mon..Sun]
  final List<int> weeklyXp; // 7-day XP history

  const SessionAnalytics({
    this.sessionCardCount = 0,
    this.totalSessions = 0,
    this.sessionDurationSeconds = 0,
    this.weeklyCardCounts = const [0, 0, 0, 0, 0, 0, 0],
    this.weeklyXp = const [0, 0, 0, 0, 0, 0, 0],
  });

  double get avgCardsPerSession =>
      totalSessions == 0 ? 0 : weeklyCardCounts.reduce((a, b) => a + b) / totalSessions.clamp(1, 7);

  SessionAnalytics copyWith({
    int? sessionCardCount,
    int? totalSessions,
    int? sessionDurationSeconds,
    List<int>? weeklyCardCounts,
    List<int>? weeklyXp,
  }) {
    return SessionAnalytics(
      sessionCardCount: sessionCardCount ?? this.sessionCardCount,
      totalSessions: totalSessions ?? this.totalSessions,
      sessionDurationSeconds: sessionDurationSeconds ?? this.sessionDurationSeconds,
      weeklyCardCounts: weeklyCardCounts ?? this.weeklyCardCounts,
      weeklyXp: weeklyXp ?? this.weeklyXp,
    );
  }
}

class AnalyticsNotifier extends Notifier<SessionAnalytics> {
  DateTime? _sessionStart;
  static const _keyTotalSessions = 'analytics_total_sessions';
  static const _keyWeeklyCards = 'analytics_weekly_cards';
  static const _keyWeeklyXp = 'analytics_weekly_xp';

  @override
  SessionAnalytics build() {
    _sessionStart = DateTime.now();
    _loadAndStartSession();
    return const SessionAnalytics();
  }

  Future<void> _loadAndStartSession() async {
    final prefs = await SharedPreferences.getInstance();
    final totalSessions = (prefs.getInt(_keyTotalSessions) ?? 0) + 1;
    await prefs.setInt(_keyTotalSessions, totalSessions);

    final weeklyCardsRaw = prefs.getStringList(_keyWeeklyCards);
    final weeklyXpRaw = prefs.getStringList(_keyWeeklyXp);

    List<int> weeklyCards = _parseList(weeklyCardsRaw) ??
        [12, 28, 19, 35, 22, 14, 0]; // seed with realistic mock data
    List<int> weeklyXp = _parseList(weeklyXpRaw) ??
        [36, 84, 57, 105, 66, 42, 0];

    state = state.copyWith(
      totalSessions: totalSessions,
      weeklyCardCounts: weeklyCards,
      weeklyXp: weeklyXp,
    );
  }

  List<int>? _parseList(List<String>? raw) {
    if (raw == null || raw.length != 7) return null;
    return raw.map((s) => int.tryParse(s) ?? 0).toList();
  }

  void onCardSwiped() {
    final today = DateTime.now().weekday - 1; // 0=Mon..6=Sun
    final newCount = state.sessionCardCount + 1;
    final updatedWeekly = List<int>.from(state.weeklyCardCounts);
    updatedWeekly[today] = updatedWeekly[today] + 1;

    final elapsed = _sessionStart != null
        ? DateTime.now().difference(_sessionStart!).inSeconds
        : 0;

    state = state.copyWith(
      sessionCardCount: newCount,
      sessionDurationSeconds: elapsed,
      weeklyCardCounts: updatedWeekly,
    );

    _persist(updatedWeekly, state.weeklyXp);
  }

  void addSessionXp(int xp) {
    final today = DateTime.now().weekday - 1;
    final updatedWeekly = List<int>.from(state.weeklyXp);
    updatedWeekly[today] = updatedWeekly[today] + xp;
    state = state.copyWith(weeklyXp: updatedWeekly);
    _persist(state.weeklyCardCounts, updatedWeekly);
  }

  Future<void> _persist(List<int> cards, List<int> xp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyWeeklyCards, cards.map((e) => e.toString()).toList());
    await prefs.setStringList(_keyWeeklyXp, xp.map((e) => e.toString()).toList());
  }
}

final analyticsProvider = NotifierProvider<AnalyticsNotifier, SessionAnalytics>(
  () => AnalyticsNotifier(),
);
