-- Check if events table exists and its structure
SELECT table_name, column_name, data_type, is_nullable, column_default
FROM information_schema.columns 
WHERE table_name = 'events'
ORDER BY ordinal_position;

-- Check if the table exists at all
SELECT EXISTS (
   SELECT FROM information_schema.tables 
   WHERE table_name = 'events'
);

-- If table doesn't exist, create it properly
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM information_schema.tables WHERE table_name = 'events') THEN
        -- Drop table if exists (to recreate properly)
        DROP TABLE IF EXISTS events CASCADE;
        
        -- Create events table with proper UUID generation
        CREATE TABLE events (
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
        
        -- Create indexes
        CREATE INDEX idx_events_date ON events(date);
        CREATE INDEX idx_events_type ON events(type);
        CREATE INDEX idx_events_created_by ON events(created_by);
        
        -- Enable RLS
        ALTER TABLE events ENABLE ROW LEVEL SECURITY;
        
        -- Create policies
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
            
        RAISE NOTICE 'Events table created successfully!';
    ELSE
        RAISE NOTICE 'Events table already exists!';
    END IF;
END
$$;
