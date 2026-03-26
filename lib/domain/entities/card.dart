enum CardType { word, fact, quiz, trueFalse, unknown }

abstract class KnowledgeCard {
  final String id;
  final CardType type;
  final String category;

  const KnowledgeCard({
    required this.id,
    required this.type,
    required this.category,
  });
}

class WordCard extends KnowledgeCard {
  final String word;
  final String definition;
  final String example;

  const WordCard({
    required String id,
    required String category,
    required this.word,
    required this.definition,
    required this.example,
  }) : super(id: id, type: CardType.word, category: category);
}

class FactCard extends KnowledgeCard {
  final String fact;
  final String explanation;
  final String source;

  const FactCard({
    required String id,
    required String category,
    required this.fact,
    required this.explanation,
    required this.source,
  }) : super(id: id, type: CardType.fact, category: category);
}

class QuizCard extends KnowledgeCard {
  final String question;
  final List<String> options;
  final int correctOptionIndex;
  final String explanation;

  const QuizCard({
    required String id,
    required String category,
    required this.question,
    required this.options,
    required this.correctOptionIndex,
    required this.explanation,
  }) : super(id: id, type: CardType.quiz, category: category);
}

class TrueFalseCard extends KnowledgeCard {
  final String statement;
  final bool isTrue;
  final String explanation;

  const TrueFalseCard({
    required String id,
    required String category,
    required this.statement,
    required this.isTrue,
    required this.explanation,
  }) : super(id: id, type: CardType.trueFalse, category: category);
}
