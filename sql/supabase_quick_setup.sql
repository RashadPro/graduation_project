-- =====================================================
-- Quick Setup - Only Essential Commands
-- =====================================================
-- Copy and paste this in Supabase SQL Editor and Run
-- =====================================================

-- 1. Add profile_image column (REQUIRED)
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS profile_image TEXT;

-- 2. Add updated_at column (OPTIONAL but recommended)
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- 3. Verify the columns were added
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'profiles' 
AND column_name IN ('profile_image', 'updated_at');

-- =====================================================
-- Expected Output:
-- profile_image | text
-- updated_at    | timestamp with time zone
-- =====================================================

-- Done! Now:
-- 1. Make sure you created "avatars" bucket in Storage
-- 2. Restart the app
-- 3. Try uploading a profile image
-- =====================================================
