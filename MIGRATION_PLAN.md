# Migration Plan: In-Memory Repositories → Supabase

## Files to Create

### 1. Configuration & Setup
- ✅ `docs/supabase_schema.sql` - Database schema reference
- `lib/config/supabase_config.dart` - Supabase initialization config
- Update `lib/main.dart` - Initialize Supabase
- Update `pubspec.yaml` - Add `supabase_flutter` dependency

### 2. Domain Layer (Entities)
- `lib/domain/entities/post.dart` - Post entity (migrate from `lib/features/feed/post_model.dart`)
- `lib/domain/entities/comment.dart` - Comment entity (migrate from `lib/features/comments/comment_model.dart`)
- `lib/domain/entities/profile.dart` - Profile entity (migrate from `lib/common/models/user_model.dart`)
- `lib/domain/entities/classified.dart` - Classified entity (migrate from `lib/features/classifieds/classified_model.dart`)
- `lib/domain/entities/company.dart` - Company entity (migrate from `lib/features/directory/company_model.dart`)
- `lib/domain/entities/message.dart` - Message entity (migrate from `lib/features/chat/message_model.dart`)
- `lib/domain/entities/notification.dart` - Notification entity (migrate from `lib/features/notifications/notification_model.dart`)

### 3. Domain Layer (Repository Interfaces)
- `lib/domain/repositories/post_repository.dart` - Post repository interface
- `lib/domain/repositories/comment_repository.dart` - Comment repository interface
- `lib/domain/repositories/profile_repository.dart` - Profile repository interface
- `lib/domain/repositories/classified_repository.dart` - Classified repository interface
- `lib/domain/repositories/company_repository.dart` - Company repository interface
- `lib/domain/repositories/follow_repository.dart` - Follow repository interface
- `lib/domain/repositories/chat_repository.dart` - Chat repository interface
- `lib/domain/repositories/notification_repository.dart` - Notification repository interface

### 4. Data Layer (Data Sources)
- `lib/data/datasources/remote/supabase_post_data_source.dart`
- `lib/data/datasources/remote/supabase_comment_data_source.dart`
- `lib/data/datasources/remote/supabase_profile_data_source.dart`
- `lib/data/datasources/remote/supabase_classified_data_source.dart`
- `lib/data/datasources/remote/supabase_company_data_source.dart`
- `lib/data/datasources/remote/supabase_follow_data_source.dart`
- `lib/data/datasources/remote/supabase_chat_data_source.dart`
- `lib/data/datasources/remote/supabase_notification_data_source.dart`

### 5. Data Layer (Repository Implementations)
- `lib/data/repositories/post_repository_impl.dart`
- `lib/data/repositories/comment_repository_impl.dart`
- `lib/data/repositories/profile_repository_impl.dart`
- `lib/data/repositories/classified_repository_impl.dart`
- `lib/data/repositories/company_repository_impl.dart`
- `lib/data/repositories/follow_repository_impl.dart`
- `lib/data/repositories/chat_repository_impl.dart`
- `lib/data/repositories/notification_repository_impl.dart`

### 6. Mappers
- `lib/data/mappers/post_mapper.dart` - Map DB rows to Post entities
- `lib/data/mappers/comment_mapper.dart` - Map DB rows to Comment entities
- `lib/data/mappers/profile_mapper.dart` - Map DB rows to Profile entities
- `lib/data/mappers/classified_mapper.dart` - Map DB rows to Classified entities
- `lib/data/mappers/company_mapper.dart` - Map DB rows to Company entities
- `lib/data/mappers/message_mapper.dart` - Map DB rows to Message entities
- `lib/data/mappers/notification_mapper.dart` - Map DB rows to Notification entities

## Files to Modify

### Update existing files to use new repositories:
- `lib/features/feed/post_repository.dart` - Replace with domain interface usage
- `lib/features/comments/comment_repository.dart` - Replace with domain interface usage
- `lib/common/repositories/user_repository.dart` - Replace with profile repository
- `lib/features/classifieds/classifieds_repository.dart` - Replace with domain interface usage
- `lib/features/directory/directory_repository.dart` - Replace with domain interface usage
- `lib/common/repositories/follow_repository.dart` - Replace with domain interface usage
- `lib/features/chat/chat_repository.dart` - Replace with domain interface usage
- `lib/features/notifications/notification_repository.dart` - Replace with domain interface usage
- `lib/features/auth/auth_state.dart` - Update to use Supabase auth
- `lib/app.dart` - Update dependency injection (if needed)

## Implementation Order

### Phase 1: Setup & Posts (Current)
1. ✅ Create schema file
2. Add Supabase dependency
3. Initialize Supabase in main.dart
4. Create Post domain entity
5. Create Post repository interface
6. Create SupabasePostDataSource
7. Create PostRepositoryImpl
8. Update PostRepository singleton to use implementation

### Phase 2: Comments
1. Create Comment domain entity
2. Create Comment repository interface
3. Create SupabaseCommentDataSource
4. Create CommentRepositoryImpl
5. Update CommentRepository to use implementation

### Phase 3: Profiles & Auth
1. Create Profile domain entity
2. Create Profile repository interface
3. Create SupabaseProfileDataSource
4. Create ProfileRepositoryImpl
5. Update AuthState to use Supabase auth
6. Update UserRepository to use ProfileRepository

### Phase 4: Classifieds & Companies
1. Create Classified domain entity & repository
2. Create Company domain entity & repository
3. Create data sources and implementations
4. Update existing repositories

### Phase 5: Social Features
1. Follow repository
2. Chat repository
3. Notification repository

## Notes

- Keep existing model classes temporarily for backward compatibility
- Gradually migrate features one by one
- Use dependency injection pattern (singleton instances initially)
- Handle errors gracefully with try-catch
- Map Supabase errors to domain exceptions

