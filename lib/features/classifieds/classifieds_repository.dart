import 'package:supabase_flutter/supabase_flutter.dart';
import 'classified_model.dart';
import '../../config/environment.dart';
import '../../data/datasources/remote/supabase_classified_data_source.dart';
import '../../data/repositories/classified_repository_impl.dart';
import '../../data/mappers/classified_legacy_adapter.dart';

class ClassifiedsRepository {
  ClassifiedsRepository._internal() {
    try {
      final client = Supabase.instance.client;
      final dataSource = SupabaseClassifiedDataSource(client);
      _impl = ClassifiedRepositoryImpl(dataSource);
    } catch (e) {
      // Fallback to mock if Supabase not initialized
      _impl = null;
      _initializeMockClassifieds();
    }
  }
  
  static final ClassifiedsRepository instance = ClassifiedsRepository._internal();

  ClassifiedRepositoryImpl? _impl;
  final List<Classified> _items = [];

  void _initializeMockClassifieds() {
    final now = DateTime.now();

    _items.addAll([
      Classified(
        id: '1',
        userId: 'user1',
        communityId: kCommunityId,
        category: 'Housing',
        title: '2BR Apartment for Rent in Brooklyn, NY',
        description:
            'Spacious 2-bedroom apartment near subway. Recently renovated, pet-friendly. Available immediately.',
        imageUrls: const [],
        state: 'NY',
        createdAt: now.subtract(const Duration(hours: 2)),
        expiresAt: now.add(const Duration(days: 30)),
        isPromoted: true,
      ),
      Classified(
        id: '2',
        userId: 'user2',
        communityId: kCommunityId,
        category: 'Jobs',
        title: 'Restaurant Manager Position - Los Angeles',
        description:
            'Looking for experienced restaurant manager for Central Asian cuisine restaurant. Competitive salary and benefits.',
        imageUrls: const [],
        state: 'CA',
        createdAt: now.subtract(const Duration(hours: 5)),
        expiresAt: now.add(const Duration(days: 45)),
        isPromoted: false,
      ),
      Classified(
        id: '3',
        userId: 'user3',
        communityId: kCommunityId,
        category: 'Services',
        title: 'Translation Services: Kyrgyz-English',
        description:
            'Professional translation services for documents, legal papers, and personal correspondence.',
        imageUrls: const [],
        state: 'TX',
        createdAt: now.subtract(const Duration(hours: 8)),
        expiresAt: now.add(const Duration(days: 60)),
        isPromoted: false,
      ),
      Classified(
        id: '4',
        userId: 'user4',
        communityId: kCommunityId,
        category: 'For Sale',
        title: 'Traditional Kyrgyz Carpets - Handmade',
        description:
            'Beautiful handmade Kyrgyz carpets and rugs. Various sizes available. Authentic and high quality.',
        imageUrls: const [],
        state: 'CA',
        createdAt: now.subtract(const Duration(hours: 12)),
        expiresAt: now.add(const Duration(days: 20)),
        isPromoted: true,
      ),
      Classified(
        id: '5',
        userId: 'user5',
        communityId: kCommunityId,
        category: 'Currency',
        title: 'USD to KGS Exchange - Best Rates',
        description:
            'Currency exchange services. Competitive rates for USD to KGS and vice versa. Contact for details.',
        imageUrls: const [],
        state: 'NY',
        createdAt: now.subtract(const Duration(days: 1)),
        expiresAt: now.add(const Duration(days: 90)),
        isPromoted: false,
      ),
      Classified(
        id: '6',
        userId: 'user6',
        communityId: kCommunityId,
        category: 'Transport',
        title: 'Airport Pickup Service - NYC Area',
        description:
            'Reliable airport pickup and drop-off service. JFK, LGA, EWR. Available 24/7. Reasonable rates.',
        imageUrls: const [],
        state: 'NY',
        createdAt: now.subtract(const Duration(days: 2)),
        expiresAt: now.add(const Duration(days: 30)),
        isPromoted: false,
      ),
      Classified(
        id: '7',
        userId: 'user7',
        communityId: kCommunityId,
        category: 'Help',
        title: 'Looking for Roommate - Seattle, WA',
        description:
            'Seeking a roommate for 2BR apartment. Prefer Kyrgyz community member. Shared kitchen and living area.',
        imageUrls: const [],
        state: 'WA',
        createdAt: now.subtract(const Duration(days: 3)),
        expiresAt: now.add(const Duration(days: 15)),
        isPromoted: false,
      ),
      Classified(
        id: '8',
        userId: 'user8',
        communityId: kCommunityId,
        category: 'Housing',
        title: 'House for Sale - Houston, TX',
        description:
            '3-bedroom, 2-bathroom house in quiet neighborhood. Great for families. Close to schools and shopping.',
        imageUrls: const [],
        state: 'TX',
        createdAt: now.subtract(const Duration(days: 4)),
        expiresAt: now.add(const Duration(days: 60)),
        isPromoted: true,
      ),
      Classified(
        id: '9',
        userId: 'user9',
        communityId: kCommunityId,
        category: 'Jobs',
        title: 'Part-time Babysitter Needed - San Francisco',
        description:
            'Looking for a caring babysitter for 2 children, ages 5 and 8. Flexible hours, good pay.',
        imageUrls: const [],
        state: 'CA',
        createdAt: now.subtract(const Duration(days: 5)),
        expiresAt: now.add(const Duration(days: 30)),
        isPromoted: false,
      ),
    ]);
  }

  /// Get all classifieds (synchronous - returns mock data if Supabase not available)
  List<Classified> get items {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return List.unmodifiable(_items);
  }

  /// Get all classifieds asynchronously (use this when Supabase is available)
  Future<List<Classified>> getItemsAsync({
    String? category,
    String? locationCountry,
  }) async {
    if (_impl != null) {
      final domainClassifieds = await _impl!.getClassifieds(
        category: category,
        locationCountry: locationCountry,
      );
      return ClassifiedLegacyAdapter.toLegacyList(domainClassifieds);
    }
    return items;
  }

  /// Add a classified
  Future<void> addClassified(Classified item) async {
    if (_impl != null) {
      await _impl!.createClassified(
        title: item.title,
        body: item.description,
        category: item.category,
        locationCountry: item.state,
      );
      return;
    }
    // Mock implementation
    _items.insert(0, item);
  }

  /// Get classifieds by user
  Future<List<Classified>> getByUserAsync(String userId) async {
    if (_impl != null) {
      final domainClassifieds = await _impl!.getClassifiedsByUser(userId);
      return ClassifiedLegacyAdapter.toLegacyList(domainClassifieds);
    }
    return _items.where((c) => c.userId == userId).toList();
  }

  /// Get classifieds by user (synchronous - returns mock data)
  List<Classified> getByUser(String userId) {
    if (_impl != null) {
      // Force async usage - return empty list
      return [];
    }
    return _items.where((c) => c.userId == userId).toList();
  }

  /// Update a classified
  Future<void> updateClassified(Classified updated) async {
    if (_impl != null) {
      final domainClassified = ClassifiedLegacyAdapter.toDomain(updated);
      await _impl!.updateClassified(
        classifiedId: domainClassified.id,
        title: domainClassified.title,
        body: domainClassified.body,
        category: domainClassified.category,
        locationCountry: domainClassified.locationCountry,
        locationCity: domainClassified.locationCity,
      );
      return;
    }
    // Mock implementation
    final index = _items.indexWhere((c) => c.id == updated.id);
    if (index == -1) return;
    _items[index] = updated;
  }

  /// Delete a classified
  Future<void> deleteClassified(String id) async {
    if (_impl != null) {
      await _impl!.deleteClassified(id);
      return;
    }
    // Mock implementation
    _items.removeWhere((c) => c.id == id);
  }
}
