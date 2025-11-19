-- First, ensure profiles table has is_admin column
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS is_admin BOOLEAN DEFAULT false;

-- Set current user as admin (replace with actual user ID if needed)
-- You can find your user ID in auth.users table or from the app
-- UPDATE profiles SET is_admin = true WHERE id = 'your-user-id-here';

-- Create events table in Supabase
CREATE TABLE IF NOT EXISTS events (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    location VARCHAR(255) NOT NULL,
    image_url TEXT,
    date TIMESTAMP NOT NULL,
    time VARCHAR(20) NOT NULL,
    type VARCHAR(50) NOT NULL DEFAULT 'general',
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    created_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Create index for better performance
CREATE INDEX IF NOT EXISTS idx_events_date ON events(date);
CREATE INDEX IF NOT EXISTS idx_events_type ON events(type);
CREATE INDEX IF NOT EXISTS idx_events_created_by ON events(created_by);

-- Enable Row Level Security (RLS)
ALTER TABLE events ENABLE ROW LEVEL SECURITY;

-- Create policies for events table
-- Allow all users to read events
CREATE POLICY "Allow all users to read events" ON events
    FOR SELECT USING (true);

-- Allow authenticated users to create events (for admin)
CREATE POLICY "Allow authenticated users to create events" ON events
    FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- Allow users to update their own events or admins to update any
CREATE POLICY "Allow users to update their own events" ON events
    FOR UPDATE USING (
        auth.uid() = created_by OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND is_admin = true
        )
    );

-- Allow users to delete their own events or admins to delete any
CREATE POLICY "Allow users to delete their own events" ON events
    FOR DELETE USING (
        auth.uid() = created_by OR 
        EXISTS (
            SELECT 1 FROM profiles 
            WHERE id = auth.uid() AND is_admin = true
        )
    );

-- Create storage bucket for event images
INSERT INTO storage.buckets (id, name, public) 
VALUES ('event-images', 'event-images', true)
ON CONFLICT (id) DO NOTHING;

-- Create policy for event images storage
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

-- Insert sample events data
INSERT INTO events (title, description, location, image_url, date, time, type, latitude, longitude) VALUES
('Founder''s Meetup: Connect with Entrepreneurs', 'Join us for an exciting networking event where entrepreneurs share their journey and connect with like-minded individuals.', 'Rainbow Bay, GC, AUS', 'assets/images/event1.png', '2024-12-20 17:30:00', '5:30 PM', 'eventsAroundYou', -28.1667, 153.5333),
('Marketing Strategies Workshop', 'Learn the latest digital marketing strategies from industry experts. Perfect for startups and small businesses.', 'Conference Center, Brisbane', '', '2024-12-22 13:00:00', '1:00 PM', 'workshop', -27.4698, 153.0251),
('Tech Networking Night', 'Connect with tech professionals, developers, and innovators in a casual networking environment.', 'Tech Hub, Sydney', '', '2024-12-25 18:00:00', '6:00 PM', 'networking', -33.8688, 151.2093),
('Startup Pitch Competition', 'Watch innovative startups pitch their ideas to a panel of investors and industry experts.', 'Innovation Center, Melbourne', '', '2024-12-28 14:00:00', '2:00 PM', 'conference', -37.8136, 144.9631),
('Coffee & Code Meetup', 'Casual meetup for developers to share knowledge, discuss projects, and enjoy great coffee.', 'Cafe Central, Perth', '', '2024-12-30 10:00:00', '10:00 AM', 'meetup', -31.9505, 115.8605),
('New Year Networking Gala', 'Ring in the new year with fellow entrepreneurs and business professionals at our annual gala.', 'Grand Ballroom, Adelaide', '', '2024-12-31 19:00:00', '7:00 PM', 'social', -34.9285, 138.6007);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger to automatically update updated_at
CREATE TRIGGER update_events_updated_at 
    BEFORE UPDATE ON events 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();
