# Supabase Storage Setup for Profile Images

## ⚠️ IMPORTANT: This setup is REQUIRED for image upload to work!

## Required Setup in Supabase Dashboard

### 1. Create Storage Bucket
1. Go to your Supabase Dashboard: https://supabase.com/dashboard
2. Select your project
3. Click on **Storage** in the left sidebar
4. Click **"New bucket"** button
5. Enter bucket name: `avatars`
6. **IMPORTANT**: Check "Public bucket" option ✅
7. Click **"Create bucket"**

### 2. Storage Policies (if bucket is not public)
Add these policies to the `avatars` bucket:

#### Allow authenticated users to upload their own profile images:
```sql
CREATE POLICY "Users can upload their own profile images"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

#### Allow public read access:
```sql
CREATE POLICY "Public can view profile images"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'avatars');
```

#### Allow users to update their own images:
```sql
CREATE POLICY "Users can update their own profile images"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'avatars' AND auth.uid()::text = (storage.foldername(name))[1]);
```

### 3. Profiles Table Schema
Ensure your `profiles` table has the following column:

```sql
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS profile_image TEXT;
```

### 4. Test the Setup
1. Run the app
2. Navigate to Edit Profile screen
3. Tap on the profile image
4. Select an image from gallery
5. Image should upload and display

## Troubleshooting

### Error: "Bucket not found"
- Make sure the bucket name is exactly `avatars`
- Check that the bucket exists in Supabase Dashboard

### Error: "Permission denied"
- Check storage policies
- Ensure user is authenticated
- Verify bucket is public or has correct RLS policies

### Image not displaying
- Check that `profile_image` column exists in profiles table
- Verify the image URL is being saved correctly
- Check browser console for CORS errors
