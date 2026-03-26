import 'card.dart';

enum UgcStatus { pending, live }

class UgcQuizCard extends QuizCard {
  final String createdBy;
  final UgcStatus status;

  const UgcQuizCard({
    required String id,
    required String category,
    required String question,
    required List<String> options,
    required int correctOptionIndex,
    required String explanation,
    this.createdBy = 'You',
    this.status = UgcStatus.pending,
  }) : super(
          id: id,
          category: category,
          question: question,
          options: options,
          correctOptionIndex: correctOptionIndex,
          explanation: explanation,
        );

  UgcQuizCard copyWithStatus(UgcStatus newStatus) {
    return UgcQuizCard(
      id: id,
      category: category,
      question: question,
      options: options,
      correctOptionIndex: correctOptionIndex,
      explanation: explanation,
      createdBy: createdBy,
      status: newStatus,
    );
  }
}

class UgcTrueFalseCard extends TrueFalseCard {
  final String createdBy;
  final UgcStatus status;

  const UgcTrueFalseCard({
    required String id,
    required String category,
    required String statement,
    required bool isTrue,
    required String explanation,
    this.createdBy = 'You',
    this.status = UgcStatus.pending,
  }) : super(
          id: id,
          category: category,
          statement: statement,
          isTrue: isTrue,
          explanation: explanation,
        );

  UgcTrueFalseCard copyWithStatus(UgcStatus newStatus) {
    return UgcTrueFalseCard(
      id: id,
      category: category,
      statement: statement,
      isTrue: isTrue,
      explanation: explanation,
      createdBy: createdBy,
      status: newStatus,
    );
  }
}
