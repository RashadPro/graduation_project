-- إنشاء جدول النقل
CREATE TABLE IF NOT EXISTS transport (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    driver_name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    vehicle_type VARCHAR(100) NOT NULL,
    route VARCHAR(500) NOT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    schedule TEXT,
    capacity INTEGER NOT NULL DEFAULT 1,
    description TEXT,
    rating DECIMAL(3,2) DEFAULT 4.5 CHECK (rating >= 0 AND rating <= 5),
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- إنشاء فهرس للبحث
CREATE INDEX IF NOT EXISTS idx_transport_driver_name ON transport(driver_name);
CREATE INDEX IF NOT EXISTS idx_transport_vehicle_type ON transport(vehicle_type);
CREATE INDEX IF NOT EXISTS idx_transport_route ON transport(route);
CREATE INDEX IF NOT EXISTS idx_transport_is_available ON transport(is_available);

-- إدراج بيانات تجريبية
INSERT INTO transport (driver_name, phone_number, vehicle_type, route, price, schedule, capacity, description, rating, is_available) VALUES
('أحمد محمد', '01012345678', 'ميكروباص', 'القاهرة - الإسكندرية', 150.00, 'من 6 صباحاً إلى 10 مساءً', 14, 'ميكروباص مكيف ومريح للرحلات الطويلة', 4.8, true),
('محمود علي', '01098765432', 'تاكسي', 'وسط البلد - المطار', 200.00, '24 ساعة', 4, 'تاكسي حديث متاح طوال اليوم', 4.5, true),
('سامح حسن', '01156789012', 'أتوبيس', 'القاهرة - أسوان', 300.00, 'رحلة يومية 8 صباحاً', 50, 'أتوبيس سياحي مكيف مع خدمة ممتازة', 4.9, true),
('خالد أحمد', '01234567890', 'ميكروباص', 'الجيزة - الفيوم', 80.00, 'كل ساعة من 5 ص إلى 9 م', 12, 'خدمة منتظمة ومواعيد دقيقة', 4.3, true),
('عمر سعد', '01187654321', 'تاكسي', 'المعادي - التجمع الخامس', 120.00, 'حسب الطلب', 4, 'سيارة حديثة ونظيفة', 4.6, false);

-- تحديث الوقت عند التعديل
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_transport_updated_at BEFORE UPDATE ON transport
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
