import '../../domain/entities/classified.dart';
import '../../domain/repositories/classified_repository.dart';
import '../datasources/remote/supabase_classified_data_source.dart';

class ClassifiedRepositoryImpl implements ClassifiedRepository {
  final SupabaseClassifiedDataSource _dataSource;

  ClassifiedRepositoryImpl(this._dataSource);

  @override
  Future<List<Classified>> getClassifieds({
    String? communityId,
    String? category,
    String? locationCountry,
    int limit = 20,
    int offset = 0,
  }) async {
    return _dataSource.getClassifieds(
      communityId: communityId,
      category: category,
      locationCountry: locationCountry,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<Classified?> getClassified(String classifiedId) async {
    return _dataSource.getClassified(classifiedId);
  }

  @override
  Future<List<Classified>> getClassifiedsByUser(
    String userId, {
    int limit = 20,
    int offset = 0,
  }) async {
    return _dataSource.getClassifiedsByUser(userId, limit: limit, offset: offset);
  }

  @override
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
  }) async {
    return _dataSource.createClassified(
      title: title,
      body: body,
      price: price,
      currency: currency,
      category: category,
      communityId: communityId,
      locationCountry: locationCountry,
      locationCity: locationCity,
      contactPhone: contactPhone,
      contactTelegram: contactTelegram,
      contactWhatsapp: contactWhatsapp,
    );
  }

  @override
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
  }) async {
    return _dataSource.updateClassified(
      classifiedId: classifiedId,
      title: title,
      body: body,
      price: price,
      currency: currency,
      category: category,
      locationCountry: locationCountry,
      locationCity: locationCity,
      contactPhone: contactPhone,
      contactTelegram: contactTelegram,
      contactWhatsapp: contactWhatsapp,
      isActive: isActive,
    );
  }

  @override
  Future<void> deleteClassified(String classifiedId) async {
    return _dataSource.deleteClassified(classifiedId);
  }
}
