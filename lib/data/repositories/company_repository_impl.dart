import '../../domain/entities/company.dart';
import '../../domain/repositories/company_repository.dart';
import '../datasources/remote/supabase_company_data_source.dart';

class CompanyRepositoryImpl implements CompanyRepository {
  final SupabaseCompanyDataSource _dataSource;

  CompanyRepositoryImpl(this._dataSource);

  @override
  Future<List<Company>> getCompanies({
    String? communityId,
    String? category,
    String? locationCountry,
    int limit = 20,
    int offset = 0,
  }) async {
    return _dataSource.getCompanies(
      communityId: communityId,
      category: category,
      locationCountry: locationCountry,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<Company?> getCompany(String companyId) async {
    return _dataSource.getCompany(companyId);
  }

  @override
  Future<List<Company>> getCompaniesByOwner(
    String ownerId, {
    int limit = 20,
    int offset = 0,
  }) async {
    return _dataSource.getCompaniesByOwner(ownerId, limit: limit, offset: offset);
  }

  @override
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
  }) async {
    return _dataSource.createCompany(
      name: name,
      description: description,
      logoUrl: logoUrl,
      website: website,
      category: category,
      communityId: communityId,
      phone: phone,
      email: email,
      address: address,
      locationCountry: locationCountry,
      locationCity: locationCity,
    );
  }

  @override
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
  }) async {
    return _dataSource.updateCompany(
      companyId: companyId,
      name: name,
      description: description,
      logoUrl: logoUrl,
      website: website,
      category: category,
      phone: phone,
      email: email,
      address: address,
      locationCountry: locationCountry,
      locationCity: locationCity,
    );
  }

  @override
  Future<void> deleteCompany(String companyId) async {
    return _dataSource.deleteCompany(companyId);
  }
}
