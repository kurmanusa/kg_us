# Supabase Flutter Syntax Fixes

## Issue: `isFilter` method not found

The Supabase Flutter package uses a different syntax for NULL checks. 

### Solution Options:

1. **Use `.isFilter('column', null)`** - This should work in newer versions
2. **Use `.filter('deleted_at', 'is', null)`** - Alternative syntax
3. **Filter in application code** - Fetch all and filter in Dart (less efficient)

### Recommended Fix:

Replace all instances of `.isFilter('deleted_at', null)` with:

```dart
.filter('deleted_at', 'is', null)
```

Or if that doesn't work, use:

```dart
// Remove the filter and handle in application code
// Then filter: posts.where((p) => p.deletedAt == null)
```

### Files to Update:
- `lib/data/datasources/remote/supabase_post_data_source.dart` (4 instances)

### Next Steps:
1. Run `flutter pub get` to ensure supabase_flutter is installed
2. Check Supabase Flutter documentation for correct NULL check syntax
3. Update the data source with the correct method
4. Test the queries

