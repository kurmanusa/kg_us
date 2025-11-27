import '../entities/classified.dart';

abstract class ClassifiedRepository {
  /// Get all classifieds, optionally filtered
  Future<List<Classified>> getClassifieds({
    String? communityId,
    String? category,
    String? locationCountry,
    int limit = 20,
    int offset = 0,
  });

  /// Get a single classified by ID
  Future<Classified?> getClassified(String classifiedId);

  /// Get classifieds by a specific user
  Future<List<Classified>> getClassifiedsByUser(String userId, {int limit = 20, int offset = 0});

  /// Create a new classified
  Future<Classified> createClassified({
    required String title,
    String? body,
    double? price,
    String currency = 'USD',
    String? category,
    String? communityId,
    String? locationCountry,
    String? locationCity,
    String? contactPhone,
    String? contactTelegram,
    String? contactWhatsapp,
  });

  /// Update a classified (only by author)
  Future<Classified> updateClassified({
    required String classifiedId,
    String? title,
    String? body,
    double? price,
    String? currency,
    String? category,
    String? locationCountry,
    String? locationCity,
    String? contactPhone,
    String? contactTelegram,
    String? contactWhatsapp,
    bool? isActive,
  });

  /// Delete a classified
  Future<void> deleteClassified(String classifiedId);
}
