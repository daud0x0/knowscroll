import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user_progress.dart';
import '../../data/services/local_storage_service.dart';

class UserNotifier extends AsyncNotifier<UserProgress> {
  final _storage = LocalStorageService();

  @override
  Future<UserProgress> build() async {
    return await _storage.loadUserProgress();
  }

  void addXp(int amount) {
    final current = state.value;
    if (current == null) return;
    final newXp = current.xp + amount;
    final newLevel = (newXp / 100).floor() + 1;
    final updated = current.copyWith(xp: newXp, level: newLevel);
    state = AsyncData(updated);
    _storage.saveUserProgress(updated);
  }

  void incrementCardsViewed() {
    final current = state.value;
    if (current == null) return;
    final updated = current.copyWith(cardsViewed: current.cardsViewed + 1);
    state = AsyncData(updated);
    _storage.saveUserProgress(updated);
  }

  void incrementQuizzesAnswered() {
    final current = state.value;
    if (current == null) return;
    final updated =
        current.copyWith(quizzesAnswered: current.quizzesAnswered + 1);
    state = AsyncData(updated);
    _storage.saveUserProgress(updated);
  }

  void toggleTopic(String topic) {
    final current = state.value;
    if (current == null) return;
    final topics = List<String>.from(current.selectedTopics);
    if (topics.contains(topic)) {
      topics.remove(topic);
    } else {
      topics.add(topic);
    }
    final updated = current.copyWith(selectedTopics: topics);
    state = AsyncData(updated);
    _storage.saveUserProgress(updated);
  }

  void updateTopics(List<String> topics) {
    final current = state.value;
    if (current == null) return;
    final updated = current.copyWith(selectedTopics: topics);
    state = AsyncData(updated);
    _storage.saveUserProgress(updated);
  }

  void toggleSave(String cardId) {
    final current = state.value;
    if (current == null) return;
    final saved = List<String>.from(current.savedCardIds);
    if (saved.contains(cardId)) {
      saved.remove(cardId);
    } else {
      saved.add(cardId);
    }
    final updated = current.copyWith(savedCardIds: saved);
    state = AsyncData(updated);
    _storage.saveUserProgress(updated);
  }

  List<String> get selectedTopics => state.value?.selectedTopics ?? [];
}

final userProvider =
    AsyncNotifierProvider<UserNotifier, UserProgress>(() => UserNotifier());
