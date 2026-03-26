import '../entities/card.dart';

abstract class CardRepository {
  Future<List<KnowledgeCard>> fetchCards({int limit = 10, int offset = 0, String? topic, List<String>? topics});
}
