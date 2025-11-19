-- Setup Admin User Script
-- Run this after creating your account in the app

-- First, find your user ID by checking the auth.users table
-- SELECT id, email FROM auth.users;

-- Then replace 'YOUR_USER_ID_HERE' with your actual user ID and run:
-- UPDATE profiles SET is_admin = true WHERE id = 'YOUR_USER_ID_HERE';

-- Alternative: Set admin by email (replace with your email)
-- UPDATE profiles SET is_admin = true WHERE email = 'your-email@example.com';

-- Verify admin status
-- SELECT id, email, is_admin FROM profiles WHERE is_admin = true;

-- Example usage:
-- 1. Register/Login to the app first
-- 2. Find your user ID: SELECT id, email FROM auth.users WHERE email = 'your-email@example.com';
-- 3. Copy the ID and run: UPDATE profiles SET is_admin = true WHERE id = 'copied-id-here';
-- 4. Now you can access Admin Dashboard in the app
