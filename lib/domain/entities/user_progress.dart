class UserProgress {
  final int xp;
  final int level;
  final int streakCount;
  final int cardsViewed;
  final int quizzesAnswered;
  final DateTime? lastActiveDate;
  final List<String> selectedTopics;
  final List<String> savedCardIds;

  const UserProgress({
    this.xp = 0,
    this.level = 1,
    this.streakCount = 0,
    this.cardsViewed = 0,
    this.quizzesAnswered = 0,
    this.lastActiveDate,
    this.selectedTopics = const [],
    this.savedCardIds = const [],
  });

  UserProgress copyWith({
    int? xp,
    int? level,
    int? streakCount,
    int? cardsViewed,
    int? quizzesAnswered,
    DateTime? lastActiveDate,
    List<String>? selectedTopics,
    List<String>? savedCardIds,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streakCount: streakCount ?? this.streakCount,
      cardsViewed: cardsViewed ?? this.cardsViewed,
      quizzesAnswered: quizzesAnswered ?? this.quizzesAnswered,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      selectedTopics: selectedTopics ?? this.selectedTopics,
      savedCardIds: savedCardIds ?? this.savedCardIds,
    );
  }
}
