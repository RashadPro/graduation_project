-- Fix water_companies table structure
-- Drop existing table if it exists
DROP TABLE IF EXISTS public.water_companies CASCADE;

-- Create water_companies table with correct column names
CREATE TABLE public.water_companies (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    icon_path VARCHAR(500),
    phone_number VARCHAR(20) NOT NULL,
    price_per_gallon DECIMAL(10,2) NOT NULL,
    address TEXT NOT NULL,
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX idx_water_companies_available ON public.water_companies(is_available);
CREATE INDEX idx_water_companies_price ON public.water_companies(price_per_gallon);
CREATE INDEX idx_water_companies_rating ON public.water_companies(rating);
CREATE INDEX idx_water_companies_name ON public.water_companies(name);

-- Enable Row Level Security (RLS)
ALTER TABLE public.water_companies ENABLE ROW LEVEL SECURITY;

-- Create policies for RLS
-- Allow all users to read water companies
CREATE POLICY "Allow read access to all users" ON public.water_companies
    FOR SELECT USING (true);

-- Allow authenticated users to insert (for admin functionality)
CREATE POLICY "Allow insert for authenticated users" ON public.water_companies
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

-- Allow authenticated users to update (for admin functionality)
CREATE POLICY "Allow update for authenticated users" ON public.water_companies
    FOR UPDATE USING (auth.role() = 'authenticated');

-- Allow authenticated users to delete (for admin functionality)
CREATE POLICY "Allow delete for authenticated users" ON public.water_companies
    FOR DELETE USING (auth.role() = 'authenticated');

-- Create function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger to automatically update updated_at
CREATE TRIGGER update_water_companies_updated_at 
    BEFORE UPDATE ON public.water_companies 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- Insert sample data
INSERT INTO public.water_companies (name, icon_path, phone_number, price_per_gallon, address, rating, is_available) VALUES
('شركة المياه النقية', 'assets/images/water_company_1.png', '01234567890', 25.00, 'شارع الجامعة، المنصورة', 4.5, true),
('مياه الحياة', 'assets/images/water_company_2.png', '01098765432', 22.00, 'شارع البحر، المنصورة', 4.2, true),
('مياه الصفاء', 'assets/images/water_company_3.png', '01555444333', 28.00, 'شارع المشاة، المنصورة', 4.7, false),
('شركة النيل للمياه', 'assets/images/water_company_4.png', '01777888999', 24.00, 'شارع الجيش، المنصورة', 4.3, true),
('مياه الأمان', 'assets/images/water_company_5.png', '01666555444', 26.00, 'شارع الثورة، المنصورة', 4.1, true);

-- Verify the table structure
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'water_companies' 
AND table_schema = 'public'
ORDER BY ordinal_position;

-- Test inserting a simple record
INSERT INTO public.water_companies (name, phone_number, price_per_gallon, address) 
VALUES ('اختبار', '01000000000', 20.00, 'عنوان تجريبي');
