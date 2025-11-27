# Supabase Storage Setup Guide

## Required Storage Buckets

The application requires the following storage buckets to be created in your Supabase project:

1. **`post-images`** - For post images
2. **`avatars`** - For user profile pictures

## Setup Instructions

### Option 1: Using Supabase Dashboard (Recommended)

1. **Go to your Supabase Dashboard**
   - Navigate to: https://supabase.com/dashboard
   - Select your project

2. **Open Storage Section**
   - Click on "Storage" in the left sidebar
   - Click "New bucket" or "Create bucket"

3. **Create `post-images` bucket**
   - **Name**: `post-images`
   - **Public bucket**: ✅ **Enable** (so images are publicly accessible)
   - **File size limit**: 5 MB (or your preferred limit)
   - **Allowed MIME types**: `image/jpeg`, `image/png`, `image/webp`, `image/gif`
   - Click "Create bucket"

4. **Create `avatars` bucket**
   - **Name**: `avatars`
   - **Public bucket**: ✅ **Enable** (so avatars are publicly accessible)
   - **File size limit**: 2 MB (recommended for avatars)
   - **Allowed MIME types**: `image/jpeg`, `image/png`, `image/webp`
   - Click "Create bucket"

5. **Set up Storage Policies (RLS)**

   After creating the buckets, you need to set up Row Level Security (RLS) policies:

   **For `post-images` bucket:**
   
   - Go to Storage → `post-images` → Policies
   - Create the following policies:

   ```sql
   -- Allow authenticated users to upload images
   CREATE POLICY "Allow authenticated uploads"
   ON storage.objects FOR INSERT
   TO authenticated
   WITH CHECK (bucket_id = 'post-images');

   -- Allow authenticated users to update their own images
   CREATE POLICY "Allow authenticated updates"
   ON storage.objects FOR UPDATE
   TO authenticated
   USING (bucket_id = 'post-images');

   -- Allow authenticated users to delete their own images
   CREATE POLICY "Allow authenticated deletes"
   ON storage.objects FOR DELETE
   TO authenticated
   USING (bucket_id = 'post-images');

   -- Allow public read access
   CREATE POLICY "Allow public read"
   ON storage.objects FOR SELECT
   TO public
   USING (bucket_id = 'post-images');
   ```

   **For `avatars` bucket:**
   
   - Go to Storage → `avatars` → Policies
   - Create similar policies:

   ```sql
   -- Allow authenticated users to upload avatars
   CREATE POLICY "Allow authenticated avatar uploads"
   ON storage.objects FOR INSERT
   TO authenticated
   WITH CHECK (bucket_id = 'avatars');

   -- Allow authenticated users to update their own avatars
   CREATE POLICY "Allow authenticated avatar updates"
   ON storage.objects FOR UPDATE
   TO authenticated
   USING (bucket_id = 'avatars' AND (storage.foldername(name))[1] = auth.uid()::text);

   -- Allow authenticated users to delete their own avatars
   CREATE POLICY "Allow authenticated avatar deletes"
   ON storage.objects FOR DELETE
   TO authenticated
   USING (bucket_id = 'avatars' AND (storage.foldername(name))[1] = auth.uid()::text);

   -- Allow public read access
   CREATE POLICY "Allow public avatar read"
   ON storage.objects FOR SELECT
   TO public
   USING (bucket_id = 'avatars');
   ```

### Option 2: Using Supabase SQL Editor

You can also create buckets using SQL:

1. Go to SQL Editor in Supabase Dashboard
2. Run the following SQL:

```sql
-- Create post-images bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'post-images',
  'post-images',
  true,
  5242880, -- 5 MB in bytes
  ARRAY['image/jpeg', 'image/png', 'image/webp', 'image/gif']
);

-- Create avatars bucket
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'avatars',
  'avatars',
  true,
  2097152, -- 2 MB in bytes
  ARRAY['image/jpeg', 'image/png', 'image/webp']
);
```

Then add the RLS policies as shown in Option 1.

### Option 3: Using Supabase CLI

If you have Supabase CLI installed:

```bash
# Initialize Supabase locally (if not already done)
supabase init

# Link to your remote project
supabase link --project-ref your-project-ref

# Create buckets (you'll need to create a migration file)
# Create: supabase/migrations/YYYYMMDDHHMMSS_create_storage_buckets.sql
```

## Verification

After creating the buckets, verify they exist:

1. Go to Storage in Supabase Dashboard
2. You should see both `post-images` and `avatars` buckets listed
3. Try uploading a test image to verify the setup

## Troubleshooting

### Error: "Bucket not found"
- ✅ Ensure the bucket names match exactly: `post-images` and `avatars` (lowercase, with hyphen)
- ✅ Verify the buckets are created in the correct Supabase project
- ✅ Check that RLS policies are properly configured

### Error: "Permission denied" or "Access denied"
- ✅ Ensure RLS policies are created as shown above
- ✅ Verify the bucket is set to "Public"
- ✅ Check that the authenticated user has the correct permissions

### Images not loading
- ✅ Ensure buckets are set to "Public"
- ✅ Check CORS settings if accessing from web
- ✅ Verify the image URLs are being generated correctly

## Additional Notes

- **File Size Limits**: Adjust based on your needs. 5MB is reasonable for post images, 2MB for avatars.
- **MIME Types**: The allowed MIME types can be adjusted based on your requirements.
- **Security**: Consider implementing more granular RLS policies based on your security requirements (e.g., users can only delete their own images).

