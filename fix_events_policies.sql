-- Fix Events Table and Policies Script
-- This script handles existing policies and recreates them properly

-- First, drop existing policies if they exist
DROP POLICY IF EXISTS "Allow all users to read events" ON events;
DROP POLICY IF EXISTS "Allow authenticated users to create events" ON events;
DROP POLICY IF EXISTS "Allow users to update their own events" ON events;
DROP POLICY IF EXISTS "Allow users to delete their own events" ON events;

-- Drop storage policies if they exist
DROP POLICY IF EXISTS "Allow public access to event images" ON storage.objects;
DROP POLICY IF EXISTS "Allow authenticated users to upload event images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to update their own event images" ON storage.objects;
DROP POLICY IF EXISTS "Allow users to delete their own event images" ON storage.objects;

-- Ensure profiles table has is_admin column
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS is_admin BOOLEAN DEFAULT false;

-- Create events table if it doesn't exist
CREATE TABLE IF NOT EXISTS events (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    location VARCHAR(255) NOT NULL,
    image_url TEXT DEFAULT '',
    date TIMESTAMP NOT NULL,
    time VARCHAR(20) NOT NULL,
    type VARCHAR(50) NOT NULL DEFAULT 'general',
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create indexes if they don't exist
CREATE INDEX IF NOT EXISTS idx_events_date ON events(date);
CREATE INDEX IF NOT EXISTS idx_events_type ON events(type);
CREATE INDEX IF NOT EXISTS idx_events_created_by ON events(created_by);

-- Enable Row Level Security
ALTER TABLE events ENABLE ROW LEVEL SECURITY;

-- Create new policies for events table
CREATE POLICY "Allow all users to read events" ON events
    FOR SELECT USING (true);

CREATE POLICY "Allow authenticated users to create events" ON events
    FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY "Allow users to update their own events" ON events
    FOR UPDATE USING (
        auth.uid() = created_by OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND is_admin = true
        )
    );

CREATE POLICY "Allow users to delete their own events" ON events
    FOR DELETE USING (
        auth.uid() = created_by OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND is_admin = true
        )
    );

-- Create storage bucket for event images if it doesn't exist
INSERT INTO storage.buckets (id, name, public) 
VALUES ('event-images', 'event-images', true)
ON CONFLICT (id) DO NOTHING;

-- Create new storage policies
CREATE POLICY "Allow public access to event images" ON storage.objects
    FOR SELECT USING (bucket_id = 'event-images');

CREATE POLICY "Allow authenticated users to upload event images" ON storage.objects
    FOR INSERT WITH CHECK (
        bucket_id = 'event-images' AND 
        auth.uid() IS NOT NULL
    );

CREATE POLICY "Allow users to update their own event images" ON storage.objects
    FOR UPDATE USING (
        bucket_id = 'event-images' AND 
        auth.uid() IS NOT NULL
    );

CREATE POLICY "Allow users to delete their own event images" ON storage.objects
    FOR DELETE USING (
        bucket_id = 'event-images' AND 
        auth.uid() IS NOT NULL
    );

-- Create function to update updated_at timestamp if it doesn't exist
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Drop existing trigger if it exists and create new one
DROP TRIGGER IF EXISTS update_events_updated_at ON events;
CREATE TRIGGER update_events_updated_at 
    BEFORE UPDATE ON events 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Insert sample events data only if table is empty
INSERT INTO events (title, description, location, image_url, date, time, type, latitude, longitude)
SELECT * FROM (VALUES
    ('Founder''s Meetup: Connect with Entrepreneurs', 'Join us for an exciting networking event where entrepreneurs share their journey and connect with like-minded individuals.', 'Rainbow Bay, GC, AUS', 'assets/images/event1.png', '2024-12-20 17:30:00'::timestamp, '5:30 PM', 'eventsAroundYou', -28.1667, 153.5333),
    ('Marketing Strategies Workshop', 'Learn the latest digital marketing strategies from industry experts. Perfect for startups and small businesses.', 'Conference Center, Brisbane', 'assets/images/event2.png', '2024-12-22 13:00:00'::timestamp, '1:00 PM', 'workshop', -27.4698, 153.0251),
    ('Tech Networking Night', 'Connect with tech professionals, developers, and innovators in a casual networking environment.', 'Tech Hub, Sydney', 'assets/images/event1.png', '2024-12-25 18:00:00'::timestamp, '6:00 PM', 'networking', -33.8688, 151.2093),
    ('Startup Pitch Competition', 'Watch innovative startups pitch their ideas to a panel of investors and industry experts.', 'Innovation Center, Melbourne', 'assets/images/event2.png', '2024-12-28 14:00:00'::timestamp, '2:00 PM', 'conference', -37.8136, 144.9631),
    ('Coffee & Code Meetup', 'Casual meetup for developers to share knowledge, discuss projects, and enjoy great coffee.', 'Cafe Central, Perth', 'assets/images/event1.png', '2024-12-30 10:00:00'::timestamp, '10:00 AM', 'meetup', -31.9505, 115.8605),
    ('New Year Networking Gala', 'Ring in the new year with fellow entrepreneurs and business professionals at our annual gala.', 'Grand Ballroom, Adelaide', 'assets/images/event2.png', '2024-12-31 19:00:00'::timestamp, '7:00 PM', 'social', -34.9285, 138.6007)
) AS new_events(title, description, location, image_url, date, time, type, latitude, longitude)
WHERE NOT EXISTS (SELECT 1 FROM events LIMIT 1);

-- Success message
DO $$
BEGIN
    RAISE NOTICE 'Events table and policies have been set up successfully!';
    RAISE NOTICE 'Total events in table: %', (SELECT COUNT(*) FROM events);
END
$$;
