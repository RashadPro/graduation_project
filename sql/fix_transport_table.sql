-- إصلاح جدول النقل - إضافة العمود المفقود أو إعادة إنشاء الجدول

-- الخيار 1: إضافة العمود المفقود إذا كان الجدول موجود
DO $$ 
BEGIN
    -- التحقق من وجود عمود price
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transport' AND column_name = 'price'
    ) THEN
        ALTER TABLE transport ADD COLUMN price DECIMAL(10,2) NOT NULL DEFAULT 0.00;
    END IF;
    
    -- التحقق من وجود عمود schedule
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transport' AND column_name = 'schedule'
    ) THEN
        ALTER TABLE transport ADD COLUMN schedule TEXT;
    END IF;
    
    -- التحقق من وجود عمود capacity
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transport' AND column_name = 'capacity'
    ) THEN
        ALTER TABLE transport ADD COLUMN capacity INTEGER NOT NULL DEFAULT 1;
    END IF;
    
    -- التحقق من وجود عمود description
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transport' AND column_name = 'description'
    ) THEN
        ALTER TABLE transport ADD COLUMN description TEXT;
    END IF;
    
    -- التحقق من وجود عمود rating
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transport' AND column_name = 'rating'
    ) THEN
        ALTER TABLE transport ADD COLUMN rating DECIMAL(3,2) DEFAULT 4.5 CHECK (rating >= 0 AND rating <= 5);
    END IF;
    
    -- التحقق من وجود عمود is_available
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'transport' AND column_name = 'is_available'
    ) THEN
        ALTER TABLE transport ADD COLUMN is_available BOOLEAN DEFAULT true;
    END IF;
END $$;

-- إنشاء فهارس إذا لم تكن موجودة
CREATE INDEX IF NOT EXISTS idx_transport_driver_name ON transport(driver_name);
CREATE INDEX IF NOT EXISTS idx_transport_vehicle_type ON transport(vehicle_type);
CREATE INDEX IF NOT EXISTS idx_transport_route ON transport(route);
CREATE INDEX IF NOT EXISTS idx_transport_is_available ON transport(is_available);

-- حذف البيانات الموجودة (إذا كانت موجودة) لتجنب التضارب
DELETE FROM transport;

-- إدراج البيانات التجريبية
INSERT INTO transport (driver_name, phone_number, vehicle_type, route, price, schedule, capacity, description, rating, is_available) VALUES
('أحمد محمد', '01012345678', 'ميكروباص', 'القاهرة - الإسكندرية', 150.00, 'من 6 صباحاً إلى 10 مساءً', 14, 'ميكروباص مكيف ومريح للرحلات الطويلة', 4.8, true),
('محمود علي', '01098765432', 'تاكسي', 'وسط البلد - المطار', 200.00, '24 ساعة', 4, 'تاكسي حديث متاح طوال اليوم', 4.5, true),
('سامح حسن', '01156789012', 'أتوبيس', 'القاهرة - أسوان', 300.00, 'رحلة يومية 8 صباحاً', 50, 'أتوبيس سياحي مكيف مع خدمة ممتازة', 4.9, true),
('خالد أحمد', '01234567890', 'ميكروباص', 'الجيزة - الفيوم', 80.00, 'كل ساعة من 5 ص إلى 9 م', 12, 'خدمة منتظمة ومواعيد دقيقة', 4.3, true),
('عمر سعد', '01187654321', 'تاكسي', 'المعادي - التجمع الخامس', 120.00, 'حسب الطلب', 4, 'سيارة حديثة ونظيفة', 4.6, false),
('يوسف إبراهيم', '01023456789', 'ميكروباص', 'شبرا - العتبة', 25.00, 'من 5 صباحاً إلى 11 مساءً', 16, 'خط منتظم داخل القاهرة', 4.2, true),
('مصطفى حامد', '01134567890', 'تاكسي', 'مدينة نصر - وسط البلد', 80.00, 'متاح طوال اليوم', 4, 'سيارة مريحة وسائق محترف', 4.7, true);

-- إنشاء دالة تحديث الوقت إذا لم تكن موجودة
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- إنشاء trigger لتحديث الوقت
DROP TRIGGER IF EXISTS update_transport_updated_at ON transport;
CREATE TRIGGER update_transport_updated_at 
    BEFORE UPDATE ON transport
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- عرض هيكل الجدول للتأكد
SELECT column_name, data_type, is_nullable, column_default 
FROM information_schema.columns 
WHERE table_name = 'transport' 
ORDER BY ordinal_position;
