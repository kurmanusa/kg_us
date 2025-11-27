import '../../features/directory/company_model.dart' as legacy;
import '../../domain/entities/company.dart' as domain;

/// Adapter to convert between legacy Company model and domain Company entity
class CompanyLegacyAdapter {
  /// Convert domain Company to legacy Company
  static legacy.Company toLegacy(domain.Company domainCompany) {
    return legacy.Company(
      id: domainCompany.id,
      userId: domainCompany.ownerId,
      communityId: domainCompany.communityId ?? '',
      name: domainCompany.name,
      category: domainCompany.category ?? '',
      description: domainCompany.description ?? '',
      state: domainCompany.locationCountry ?? '',
      city: domainCompany.locationCity ?? '',
      logoUrl: domainCompany.logoUrl ?? '',
      isPremium: false, // Not in schema
      phone: domainCompany.phone ?? '',
      whatsapp: '', // Not in schema
      telegram: '', // Not in schema
      createdAt: domainCompany.createdAt,
    );
  }

  /// Convert legacy Company to domain Company
  static domain.Company toDomain(legacy.Company legacyCompany) {
    return domain.Company(
      id: legacyCompany.id,
      ownerId: legacyCompany.userId,
      communityId: legacyCompany.communityId,
      name: legacyCompany.name,
      description: legacyCompany.description,
      logoUrl: legacyCompany.logoUrl,
      category: legacyCompany.category,
      phone: legacyCompany.phone,
      locationCountry: legacyCompany.state,
      locationCity: legacyCompany.city,
      createdAt: legacyCompany.createdAt,
    );
  }

  /// Convert list of domain Companies to legacy Companies
  static List<legacy.Company> toLegacyList(List<domain.Company> domainCompanies) {
    return domainCompanies.map(toLegacy).toList();
  }

  /// Convert list of legacy Companies to domain Companies
  static List<domain.Company> toDomainList(List<legacy.Company> legacyCompanies) {
    return legacyCompanies.map(toDomain).toList();
  }
}

