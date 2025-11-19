-- =====================================================
-- Admin Dashboard Setup - Housing Management
-- =====================================================
-- Run this in Supabase SQL Editor
-- =====================================================

-- 1. Create housing table
CREATE TABLE IF NOT EXISTS housing (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    location TEXT NOT NULL,
    address TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    bedrooms INTEGER,
    bathrooms INTEGER,
    area DECIMAL(10, 2),
    property_type TEXT, -- apartment, house, studio, etc.
    amenities TEXT[], -- array of amenities
    images TEXT[], -- array of image URLs
    main_image TEXT,
    available BOOLEAN DEFAULT true,
    owner_id UUID REFERENCES profiles(id),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Add admin role to profiles table
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS role TEXT DEFAULT 'user';

-- 3. Create index for better performance
CREATE INDEX IF NOT EXISTS idx_housing_available ON housing(available);
CREATE INDEX IF NOT EXISTS idx_housing_location ON housing(location);
CREATE INDEX IF NOT EXISTS idx_housing_price ON housing(price);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON profiles(role);

-- 4. Enable RLS on housing table
ALTER TABLE housing ENABLE ROW LEVEL SECURITY;

-- 5. Drop existing policies
DROP POLICY IF EXISTS "Anyone can view available housing" ON housing;
DROP POLICY IF EXISTS "Admins can insert housing" ON housing;
DROP POLICY IF EXISTS "Admins can update housing" ON housing;
DROP POLICY IF EXISTS "Admins can delete housing" ON housing;

-- 6. Create RLS policies
-- Allow everyone to view available housing
CREATE POLICY "Anyone can view available housing"
ON housing FOR SELECT
USING (available = true);

-- Allow admins to insert housing
CREATE POLICY "Admins can insert housing"
ON housing FOR INSERT
TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM profiles 
        WHERE profiles.id = auth.uid() 
        AND profiles.role = 'admin'
    )
);

-- Allow admins to update housing
CREATE POLICY "Admins can update housing"
ON housing FOR UPDATE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM profiles 
        WHERE profiles.id = auth.uid() 
        AND profiles.role = 'admin'
    )
);

-- Allow admins to delete housing
CREATE POLICY "Admins can delete housing"
ON housing FOR DELETE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM profiles 
        WHERE profiles.id = auth.uid() 
        AND profiles.role = 'admin'
    )
);

-- 7. Create trigger for auto-updating updated_at
CREATE OR REPLACE FUNCTION update_housing_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

DROP TRIGGER IF EXISTS update_housing_updated_at ON housing;
CREATE TRIGGER update_housing_updated_at
    BEFORE UPDATE ON housing
    FOR EACH ROW
    EXECUTE FUNCTION update_housing_updated_at();

-- 8. Make your account admin (replace with your user ID)
-- First, find your user ID:
SELECT id, email FROM auth.users LIMIT 5;

-- Then update your profile to admin (replace 'YOUR_USER_ID' with actual ID):
-- UPDATE profiles SET role = 'admin' WHERE id = 'YOUR_USER_ID';

-- 9. Verify setup
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'housing';

-- 10. Check if admin role was added
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'profiles' AND column_name = 'role';

-- =====================================================
-- Done! Now create the admin dashboard in Flutter
-- =====================================================
