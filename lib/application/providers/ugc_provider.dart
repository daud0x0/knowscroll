import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/card.dart';
import '../../domain/entities/ugc_card.dart';

class UgcState {
  final List<KnowledgeCard> cards; // UgcQuizCard | UgcTrueFalseCard

  const UgcState({this.cards = const []});

  List<KnowledgeCard> get liveCards => cards.where((c) {
        if (c is UgcQuizCard) return c.status == UgcStatus.live;
        if (c is UgcTrueFalseCard) return c.status == UgcStatus.live;
        return false;
      }).toList();

  UgcState copyWith({List<KnowledgeCard>? cards}) =>
      UgcState(cards: cards ?? this.cards);
}

class UgcNotifier extends Notifier<UgcState> {
  static const _prefsKey = 'ugc_cards';

  @override
  UgcState build() {
    _loadCards();
    return const UgcState();
  }

  Future<void> _loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_prefsKey) ?? [];
    final loaded = raw.map((json) => _fromJson(jsonDecode(json))).whereType<KnowledgeCard>().toList();
    state = UgcState(cards: loaded);
  }

  void submitCard(KnowledgeCard card) {
    final updated = [...state.cards, card];
    state = state.copyWith(cards: updated);
    _persist(updated);

    // Simulate auto-approval after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      _approveCard(card.id);
    });
  }

  void _approveCard(String id) {
    final updated = state.cards.map((c) {
      if (c.id == id) {
        if (c is UgcQuizCard) return c.copyWithStatus(UgcStatus.live);
        if (c is UgcTrueFalseCard) return c.copyWithStatus(UgcStatus.live);
      }
      return c;
    }).toList();
    state = state.copyWith(cards: updated);
    _persist(updated);
  }

  Future<void> _persist(List<KnowledgeCard> cards) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = cards.map((c) => jsonEncode(_toJson(c))).toList();
    await prefs.setStringList(_prefsKey, encoded);
  }

  Map<String, dynamic> _toJson(KnowledgeCard card) {
    if (card is UgcQuizCard) {
      return {
        'type': 'ugc_quiz',
        'id': card.id,
        'category': card.category,
        'question': card.question,
        'options': card.options,
        'correctOptionIndex': card.correctOptionIndex,
        'explanation': card.explanation,
        'createdBy': card.createdBy,
        'status': card.status.name,
      };
    } else if (card is UgcTrueFalseCard) {
      return {
        'type': 'ugc_trueFalse',
        'id': card.id,
        'category': card.category,
        'statement': card.statement,
        'isTrue': card.isTrue,
        'explanation': card.explanation,
        'createdBy': card.createdBy,
        'status': card.status.name,
      };
    }
    return {};
  }

  KnowledgeCard? _fromJson(Map<String, dynamic> json) {
    final status = json['status'] == 'live' ? UgcStatus.live : UgcStatus.pending;
    if (json['type'] == 'ugc_quiz') {
      return UgcQuizCard(
        id: json['id'],
        category: json['category'],
        question: json['question'],
        options: List<String>.from(json['options']),
        correctOptionIndex: json['correctOptionIndex'],
        explanation: json['explanation'],
        createdBy: json['createdBy'] ?? 'You',
        status: status,
      );
    } else if (json['type'] == 'ugc_trueFalse') {
      return UgcTrueFalseCard(
        id: json['id'],
        category: json['category'],
        statement: json['statement'],
        isTrue: json['isTrue'],
        explanation: json['explanation'],
        createdBy: json['createdBy'] ?? 'You',
        status: status,
      );
    }
    return null;
  }
}

final ugcProvider = NotifierProvider<UgcNotifier, UgcState>(
  () => UgcNotifier(),
);
