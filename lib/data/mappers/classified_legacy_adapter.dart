import '../../features/classifieds/classified_model.dart' as legacy;
import '../../domain/entities/classified.dart' as domain;

/// Adapter to convert between legacy Classified model and domain Classified entity
class ClassifiedLegacyAdapter {
  /// Convert domain Classified to legacy Classified
  static legacy.Classified toLegacy(domain.Classified domainClassified) {
    return legacy.Classified(
      id: domainClassified.id,
      userId: domainClassified.authorId,
      communityId: domainClassified.communityId ?? '',
      category: domainClassified.category ?? '',
      title: domainClassified.title,
      description: domainClassified.body ?? '',
      imageUrls: const [], // Not in schema
      state: domainClassified.locationCountry ?? '',
      createdAt: domainClassified.createdAt,
      expiresAt: null, // Not in schema
      isPromoted: false, // Not in schema
    );
  }

  /// Convert legacy Classified to domain Classified
  static domain.Classified toDomain(legacy.Classified legacyClassified) {
    return domain.Classified(
      id: legacyClassified.id,
      authorId: legacyClassified.userId,
      communityId: legacyClassified.communityId,
      title: legacyClassified.title,
      body: legacyClassified.description,
      category: legacyClassified.category,
      locationCountry: legacyClassified.state,
      createdAt: legacyClassified.createdAt,
    );
  }

  /// Convert list of domain Classifieds to legacy Classifieds
  static List<legacy.Classified> toLegacyList(List<domain.Classified> domainClassifieds) {
    return domainClassifieds.map(toLegacy).toList();
  }

  /// Convert list of legacy Classifieds to domain Classifieds
  static List<domain.Classified> toDomainList(List<legacy.Classified> legacyClassifieds) {
    return legacyClassifieds.map(toDomain).toList();
  }
}

