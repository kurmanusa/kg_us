import 'package:supabase_flutter/supabase_flutter.dart';
import 'company_model.dart';
import '../../config/environment.dart';
import '../../data/datasources/remote/supabase_company_data_source.dart';
import '../../data/repositories/company_repository_impl.dart';
import '../../data/mappers/company_legacy_adapter.dart';

class DirectoryRepository {
  DirectoryRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseCompanyDataSource(client);
      _impl = CompanyRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
    }
  }

  static final DirectoryRepository instance = DirectoryRepository._internal();

  CompanyRepositoryImpl? _impl;

  /// Get companies (synchronous - returns mock data if Supabase not available)
  List<Company> getMockCompanies() {
    final now = DateTime.now();

    return [
      Company(
        id: '1',
        userId: 'user2',
        communityId: kCommunityId,
        name: 'Bishkek Restaurant',
        category: 'Restaurant',
        description: 'Authentic Kyrgyz and Central Asian cuisine',
        state: 'CA',
        city: 'Los Angeles',
        logoUrl: '',
        isPremium: true,
        phone: '+1-213-555-0101',
        whatsapp: '+1-213-555-0101',
        telegram: '@bishkek_la',
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      Company(
        id: '2',
        userId: 'user5',
        communityId: kCommunityId,
        name: 'Kyrgyz Market',
        category: 'Grocery',
        description: 'Specialty grocery store with Central Asian products',
        state: 'NY',
        city: 'Brooklyn',
        logoUrl: '',
        isPremium: false,
        phone: '+1-718-555-0202',
        whatsapp: '+1-718-555-0202',
        telegram: '@kyrgyzmarket',
        createdAt: now.subtract(const Duration(days: 25)),
      ),
      Company(
        id: '3',
        userId: 'user4',
        communityId: kCommunityId,
        name: 'Ala-Too Legal Services',
        category: 'Lawyer',
        description: 'Immigration and business law services',
        state: 'CA',
        city: 'San Francisco',
        logoUrl: '',
        isPremium: true,
        phone: '+1-415-555-0303',
        whatsapp: '+1-415-555-0303',
        telegram: '@ala_too_legal',
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      Company(
        id: '4',
        userId: 'user3',
        communityId: kCommunityId,
        name: 'Manas Beauty Salon',
        category: 'Salon',
        description: 'Hair styling, nails, and beauty services',
        state: 'TX',
        city: 'Houston',
        logoUrl: '',
        isPremium: false,
        phone: '+1-713-555-0404',
        whatsapp: '+1-713-555-0404',
        telegram: '@manas_salon',
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      Company(
        id: '5',
        userId: 'user7',
        communityId: kCommunityId,
        name: 'Issyk-Kul Travel Agency',
        category: 'Services',
        description: 'Travel booking and visa services',
        state: 'WA',
        city: 'Seattle',
        logoUrl: '',
        isPremium: false,
        phone: '+1-206-555-0505',
        whatsapp: '+1-206-555-0505',
        telegram: '@issyk_kul_travel',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      Company(
        id: '6',
        userId: 'user9',
        communityId: kCommunityId,
        name: 'Osh Bazaar',
        category: 'Grocery',
        description: 'Fresh produce and Central Asian specialties',
        state: 'IL',
        city: 'Chicago',
        logoUrl: '',
        isPremium: true,
        phone: '+1-312-555-0606',
        whatsapp: '+1-312-555-0606',
        telegram: '@osh_bazaar',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      Company(
        id: '7',
        userId: 'user6',
        communityId: kCommunityId,
        name: 'Talas Restaurant',
        category: 'Restaurant',
        description: 'Traditional Kyrgyz dishes and catering',
        state: 'NY',
        city: 'Queens',
        logoUrl: '',
        isPremium: false,
        phone: '+1-718-555-0707',
        whatsapp: '+1-718-555-0707',
        telegram: '@talas_restaurant',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Company(
        id: '8',
        userId: 'user2',
        communityId: kCommunityId,
        name: 'Chui Translation Services',
        category: 'Services',
        description: 'Professional translation and interpretation',
        state: 'CA',
        city: 'San Diego',
        logoUrl: '',
        isPremium: false,
        phone: '+1-619-555-0808',
        whatsapp: '+1-619-555-0808',
        telegram: '@chui_translation',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Company(
        id: '9',
        userId: 'user8',
        communityId: kCommunityId,
        name: 'Naryn Law Firm',
        category: 'Lawyer',
        description: 'Family law and immigration attorney',
        state: 'TX',
        city: 'Dallas',
        logoUrl: '',
        isPremium: true,
        phone: '+1-214-555-0909',
        whatsapp: '+1-214-555-0909',
        telegram: '@naryn_law',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Company(
        id: '10',
        userId: 'user7',
        communityId: kCommunityId,
        name: 'Karakol Auto Repair',
        category: 'Services',
        description: 'Auto repair and maintenance services',
        state: 'WA',
        city: 'Tacoma',
        logoUrl: '',
        isPremium: false,
        phone: '+1-253-555-1010',
        whatsapp: '+1-253-555-1010',
        telegram: '@karakol_auto',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Company(
        id: '11',
        userId: 'user9',
        communityId: kCommunityId,
        name: 'Jalal-Abad Restaurant',
        category: 'Restaurant',
        description: 'Central Asian cuisine and live music',
        state: 'IL',
        city: 'Aurora',
        logoUrl: '',
        isPremium: false,
        phone: '+1-630-555-1111',
        whatsapp: '+1-630-555-1111',
        telegram: '@jalal_abad',
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
      Company(
        id: '12',
        userId: 'user1',
        communityId: kCommunityId,
        name: 'Batyrov & Associates',
        category: 'Lawyer',
        description: 'Business and corporate law services',
        state: 'NY',
        city: 'Manhattan',
        logoUrl: '',
        isPremium: true,
        phone: '+1-212-555-1212',
        whatsapp: '+1-212-555-1212',
        telegram: '@batyrov_law',
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
    ];
  }

  /// Get all companies asynchronously (use this when Supabase is available)
  Future<List<Company>> getCompaniesAsync({
    String? category,
    String? locationCountry,
  }) async {
    if (_impl != null) {
      final domainCompanies = await _impl!.getCompanies(
        category: category,
        locationCountry: locationCountry,
      );
      return CompanyLegacyAdapter.toLegacyList(domainCompanies);
    }
    return getMockCompanies();
  }

  /// Get companies by owner
  Future<List<Company>> getCompaniesByOwnerAsync(String ownerId) async {
    if (_impl != null) {
      final domainCompanies = await _impl!.getCompaniesByOwner(ownerId);
      return CompanyLegacyAdapter.toLegacyList(domainCompanies);
    }
    return getMockCompanies().where((c) => c.userId == ownerId).toList();
  }
}
