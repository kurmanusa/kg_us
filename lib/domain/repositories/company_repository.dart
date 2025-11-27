import '../entities/company.dart';

abstract class CompanyRepository {
  /// Get all companies, optionally filtered
  Future<List<Company>> getCompanies({
    String? communityId,
    String? category,
    String? locationCountry,
    int limit = 20,
    int offset = 0,
  });

  /// Get a single company by ID
  Future<Company?> getCompany(String companyId);

  /// Get companies by owner
  Future<List<Company>> getCompaniesByOwner(String ownerId, {int limit = 20, int offset = 0});

  /// Create a new company
  Future<Company> createCompany({
    required String name,
    String? description,
    String? logoUrl,
    String? website,
    String? category,
    String? communityId,
    String? phone,
    String? email,
    String? address,
    String? locationCountry,
    String? locationCity,
  });

  /// Update a company (only by owner)
  Future<Company> updateCompany({
    required String companyId,
    String? name,
    String? description,
    String? logoUrl,
    String? website,
    String? category,
    String? phone,
    String? email,
    String? address,
    String? locationCountry,
    String? locationCity,
  });

  /// Delete a company
  Future<void> deleteCompany(String companyId);
}
