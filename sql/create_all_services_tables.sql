-- Create all services tables for the application

-- 1. Industrials Table (الصناعيين)
CREATE TABLE IF NOT EXISTS public.industrials (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    profession VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    icon_path VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT true,
    description TEXT,
    services TEXT[], -- Array of services
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Restaurants Table (المطاعم)
CREATE TABLE IF NOT EXISTS public.restaurants (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    icon_path VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT true,
    description TEXT,
    cuisine VARCHAR(255), -- نوع المطبخ
    opening_hours VARCHAR(255),
    has_delivery BOOLEAN DEFAULT false,
    delivery_fee DECIMAL(10,2) DEFAULT 0.0,
    specialties TEXT[], -- التخصصات
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Supermarkets Table (السوبر ماركت)
CREATE TABLE IF NOT EXISTS public.supermarkets (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    icon_path VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT true,
    description TEXT,
    opening_hours VARCHAR(255),
    has_delivery BOOLEAN DEFAULT false,
    delivery_fee DECIMAL(10,2) DEFAULT 0.0,
    categories TEXT[], -- فئات المنتجات
    has_online_ordering BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Transport Table (النقل)
CREATE TABLE IF NOT EXISTS public.transport (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    driver_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    vehicle_type VARCHAR(255) NOT NULL,
    route TEXT NOT NULL,
    icon_path VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT true,
    description TEXT,
    schedule TEXT[], -- المواعيد
    price_per_km DECIMAL(10,2) DEFAULT 0.0,
    license_plate VARCHAR(50),
    capacity INTEGER DEFAULT 1,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Healthcare Table (الرعاية الصحية)
CREATE TABLE IF NOT EXISTS public.healthcare (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(100) NOT NULL, -- صيدلية، مستشفى، معمل
    phone_number VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    icon_path VARCHAR(500),
    rating DECIMAL(3,2) DEFAULT 0.0,
    is_available BOOLEAN DEFAULT true,
    description TEXT,
    opening_hours VARCHAR(255),
    has_emergency_service BOOLEAN DEFAULT false,
    specialties TEXT[], -- التخصصات
    accepts_insurance BOOLEAN DEFAULT false,
    doctor_name VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
-- Industrials indexes
CREATE INDEX IF NOT EXISTS idx_industrials_profession ON public.industrials(profession);
CREATE INDEX IF NOT EXISTS idx_industrials_available ON public.industrials(is_available);
CREATE INDEX IF NOT EXISTS idx_industrials_rating ON public.industrials(rating);

-- Restaurants indexes
CREATE INDEX IF NOT EXISTS idx_restaurants_cuisine ON public.restaurants(cuisine);
CREATE INDEX IF NOT EXISTS idx_restaurants_available ON public.restaurants(is_available);
CREATE INDEX IF NOT EXISTS idx_restaurants_delivery ON public.restaurants(has_delivery);

-- Supermarkets indexes
CREATE INDEX IF NOT EXISTS idx_supermarkets_available ON public.supermarkets(is_available);
CREATE INDEX IF NOT EXISTS idx_supermarkets_delivery ON public.supermarkets(has_delivery);

-- Transport indexes
CREATE INDEX IF NOT EXISTS idx_transport_vehicle_type ON public.transport(vehicle_type);
CREATE INDEX IF NOT EXISTS idx_transport_available ON public.transport(is_available);

-- Healthcare indexes
CREATE INDEX IF NOT EXISTS idx_healthcare_type ON public.healthcare(type);
CREATE INDEX IF NOT EXISTS idx_healthcare_available ON public.healthcare(is_available);
CREATE INDEX IF NOT EXISTS idx_healthcare_emergency ON public.healthcare(has_emergency_service);

-- Enable Row Level Security (RLS) for all tables
ALTER TABLE public.industrials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.restaurants ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.supermarkets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transport ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.healthcare ENABLE ROW LEVEL SECURITY;

-- Create RLS policies for all tables (same pattern for each)
-- Industrials policies
CREATE POLICY "Allow read access to all users" ON public.industrials FOR SELECT USING (true);
CREATE POLICY "Allow insert for authenticated users" ON public.industrials FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow update for authenticated users" ON public.industrials FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Allow delete for authenticated users" ON public.industrials FOR DELETE USING (auth.role() = 'authenticated');

-- Restaurants policies
CREATE POLICY "Allow read access to all users" ON public.restaurants FOR SELECT USING (true);
CREATE POLICY "Allow insert for authenticated users" ON public.restaurants FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow update for authenticated users" ON public.restaurants FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Allow delete for authenticated users" ON public.restaurants FOR DELETE USING (auth.role() = 'authenticated');

-- Supermarkets policies
CREATE POLICY "Allow read access to all users" ON public.supermarkets FOR SELECT USING (true);
CREATE POLICY "Allow insert for authenticated users" ON public.supermarkets FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow update for authenticated users" ON public.supermarkets FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Allow delete for authenticated users" ON public.supermarkets FOR DELETE USING (auth.role() = 'authenticated');

-- Transport policies
CREATE POLICY "Allow read access to all users" ON public.transport FOR SELECT USING (true);
CREATE POLICY "Allow insert for authenticated users" ON public.transport FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow update for authenticated users" ON public.transport FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Allow delete for authenticated users" ON public.transport FOR DELETE USING (auth.role() = 'authenticated');

-- Healthcare policies
CREATE POLICY "Allow read access to all users" ON public.healthcare FOR SELECT USING (true);
CREATE POLICY "Allow insert for authenticated users" ON public.healthcare FOR INSERT WITH CHECK (auth.role() = 'authenticated');
CREATE POLICY "Allow update for authenticated users" ON public.healthcare FOR UPDATE USING (auth.role() = 'authenticated');
CREATE POLICY "Allow delete for authenticated users" ON public.healthcare FOR DELETE USING (auth.role() = 'authenticated');

-- Create triggers for automatic updated_at
CREATE TRIGGER update_industrials_updated_at BEFORE UPDATE ON public.industrials FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_restaurants_updated_at BEFORE UPDATE ON public.restaurants FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_supermarkets_updated_at BEFORE UPDATE ON public.supermarkets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_transport_updated_at BEFORE UPDATE ON public.transport FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_healthcare_updated_at BEFORE UPDATE ON public.healthcare FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert sample data
-- Industrials sample data
INSERT INTO public.industrials (name, profession, phone_number, address, services) VALUES
('أحمد محمود', 'سباك', '01234567890', 'شارع الجامعة، المنصورة', ARRAY['إصلاح الأنابيب', 'تركيب الحنفيات', 'صيانة الحمامات']),
('محمد علي', 'كهربائي', '01098765432', 'شارع البحر، المنصورة', ARRAY['تركيب الكهرباء', 'إصلاح الأعطال', 'صيانة المولدات']),
('سامي حسن', 'نجار', '01555444333', 'شارع المشاة، المنصورة', ARRAY['صناعة الأثاث', 'إصلاح الأبواب', 'تركيب الخزائن']);

-- Restaurants sample data
INSERT INTO public.restaurants (name, phone_number, address, cuisine, has_delivery, specialties) VALUES
('مطعم الأصالة', '01777888999', 'شارع الجيش، المنصورة', 'مصري', true, ARRAY['كشري', 'ملوخية', 'فراخ']),
('بيتزا هت', '01666555444', 'شارع الثورة، المنصورة', 'إيطالي', true, ARRAY['بيتزا', 'باستا', 'سلطات']),
('مطعم الشام', '01333222111', 'شارع النيل، المنصورة', 'شامي', false, ARRAY['شاورما', 'فلافل', 'حمص']);

-- Supermarkets sample data
INSERT INTO public.supermarkets (name, phone_number, address, has_delivery, categories) VALUES
('كارفور', '01444333222', 'شارع الجلاء، المنصورة', true, ARRAY['مواد غذائية', 'منظفات', 'إلكترونيات']),
('سبينيس', '01555666777', 'شارع البستان، المنصورة', true, ARRAY['مواد غذائية', 'خضروات', 'لحوم']),
('خير زمان', '01888999000', 'شارع السلام، المنصورة', false, ARRAY['مواد غذائية', 'حلويات', 'مخبوزات']);

-- Transport sample data
INSERT INTO public.transport (driver_name, phone_number, vehicle_type, route, schedule, price_per_km) VALUES
('كابتن أحمد', '01111222333', 'ميكروباص', 'المنصورة - القاهرة', ARRAY['6:00 ص', '12:00 م', '6:00 م'], 2.5),
('كابتن محمد', '01444555666', 'تاكسي', 'داخل المنصورة', ARRAY['متاح 24 ساعة'], 3.0),
('كابتن سامي', '01777888999', 'أتوبيس', 'المنصورة - الإسكندرية', ARRAY['8:00 ص', '2:00 م'], 1.5);

-- Healthcare sample data
INSERT INTO public.healthcare (name, type, phone_number, address, has_emergency_service, specialties) VALUES
('صيدلية العزبي', 'صيدلية', '01222333444', 'شارع الجمهورية، المنصورة', false, ARRAY['أدوية عامة', 'مستحضرات تجميل']),
('مستشفى المنصورة العام', 'مستشفى', '01555666777', 'شارع الجيش، المنصورة', true, ARRAY['طوارئ', 'جراحة', 'باطنة']),
('معمل المختبر', 'معمل', '01888999000', 'شارع البحر، المنصورة', false, ARRAY['تحاليل دم', 'أشعة', 'تحاليل بول']);
