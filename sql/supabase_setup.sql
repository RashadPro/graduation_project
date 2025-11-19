-- =====================================================
-- Supabase Database Setup for Profile Images
-- =====================================================
-- Run this SQL in Supabase SQL Editor
-- Dashboard → SQL Editor → New Query → Paste & Run
-- =====================================================

-- 1. Add profile_image column to profiles table (if not exists)
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS profile_image TEXT;

-- 2. Add updated_at column (if not exists)
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- 3. Create or replace function to auto-update updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- 4. Create trigger for auto-updating updated_at
DROP TRIGGER IF EXISTS update_profiles_updated_at ON profiles;
CREATE TRIGGER update_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- 5. Verify the changes
SELECT column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_name = 'profiles'
AND column_name IN ('profile_image', 'updated_at');

-- =====================================================
-- Expected Output:
-- profile_image | text | YES
-- updated_at    | timestamp with time zone | YES
-- =====================================================

-- 6. Check existing profiles
SELECT id, first_name, last_name, profile_image, updated_at
FROM profiles
LIMIT 5;

-- =====================================================
-- Storage Bucket Setup (if not done yet)
-- =====================================================
-- Go to: Dashboard → Storage → New Bucket
-- Name: avatars
-- Public: YES (checked)
-- =====================================================

-- 7. Optional: Add RLS policies for profiles table
-- Note: Drop existing policies first to avoid conflicts

-- Drop existing policies if they exist
DROP POLICY IF EXISTS "Profiles are viewable by everyone" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;

-- Allow users to read all profiles
CREATE POLICY "Profiles are viewable by everyone"
ON profiles FOR SELECT
USING (true);

-- Allow users to update their own profile
CREATE POLICY "Users can update own profile"
ON profiles FOR UPDATE
USING (auth.uid() = id);

-- 8. Enable RLS on profiles table (if not already enabled)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- Verification Queries
-- =====================================================

-- Check if RLS is enabled
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE tablename = 'profiles';

-- Check existing policies
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual
FROM pg_policies
WHERE tablename = 'profiles';

-- =====================================================
-- Done! Now test the app:
-- 1. Go to Profile screen
-- 2. Tap on profile image
-- 3. Select an image
-- 4. Should see "Profile image updated successfully!"
-- =====================================================
