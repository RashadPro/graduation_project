-- إنشاء جدول الرعاية الصحية
CREATE TABLE IF NOT EXISTS healthcare (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    address TEXT NOT NULL,
    type VARCHAR(100) NOT NULL CHECK (type IN ('صيدلية', 'مستشفى', 'عيادة', 'معمل تحاليل', 'مركز أشعة', 'مركز طبي')),
    specialties TEXT[], -- مصفوفة من التخصصات
    working_hours VARCHAR(255),
    description TEXT,
    rating DECIMAL(3,2) DEFAULT 4.5 CHECK (rating >= 0 AND rating <= 5),
    is_available BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- إنشاء فهارس للبحث
CREATE INDEX IF NOT EXISTS idx_healthcare_name ON healthcare(name);
CREATE INDEX IF NOT EXISTS idx_healthcare_type ON healthcare(type);
CREATE INDEX IF NOT EXISTS idx_healthcare_address ON healthcare(address);
CREATE INDEX IF NOT EXISTS idx_healthcare_is_available ON healthcare(is_available);
CREATE INDEX IF NOT EXISTS idx_healthcare_specialties ON healthcare USING GIN(specialties);

-- إدراج بيانات تجريبية
INSERT INTO healthcare (name, phone_number, address, type, specialties, working_hours, description, rating, is_available) VALUES
('صيدلية النور', '01012345678', 'شارع الجمهورية، وسط البلد', 'صيدلية', ARRAY['أدوية عامة', 'مستحضرات تجميل', 'أدوية أطفال'], 'من 8 صباحاً إلى 12 منتصف الليل', 'صيدلية شاملة تقدم جميع أنواع الأدوية', 4.7, true),

('مستشفى السلام', '01098765432', 'طريق النصر، مدينة نصر', 'مستشفى', ARRAY['جراحة عامة', 'باطنة', 'أطفال', 'نساء وتوليد', 'عظام'], '24 ساعة', 'مستشفى متكامل يقدم خدمات طبية شاملة', 4.9, true),

('عيادة د. أحمد للأسنان', '01156789012', 'شارع الثورة، الدقي', 'عيادة', ARRAY['طب الأسنان', 'تقويم الأسنان', 'جراحة الفم'], 'من 4 مساءً إلى 10 مساءً', 'عيادة متخصصة في طب وجراحة الأسنان', 4.8, true),

('معمل المختبر للتحاليل', '01234567890', 'شارع السودان، المهندسين', 'معمل تحاليل', ARRAY['تحاليل دم', 'تحاليل بول', 'تحاليل هرمونات', 'تحاليل فيروسات'], 'من 7 صباحاً إلى 7 مساءً', 'معمل حديث مجهز بأحدث الأجهزة', 4.6, true),

('مركز الشفاء للأشعة', '01187654321', 'كورنيش النيل، المعادي', 'مركز أشعة', ARRAY['أشعة عادية', 'أشعة مقطعية', 'رنين مغناطيسي', 'موجات صوتية'], 'من 9 صباحاً إلى 6 مساءً', 'مركز متخصص في جميع أنواع الأشعة التشخيصية', 4.5, true),

('المركز الطبي المتكامل', '01098123456', 'شارع جامعة الدول العربية، المهندسين', 'مركز طبي', ARRAY['طب عام', 'قلب', 'جلدية', 'عيون', 'أنف وأذن'], 'من 10 صباحاً إلى 10 مساءً', 'مركز طبي يضم نخبة من الأطباء المتخصصين', 4.4, false);

-- تحديث الوقت عند التعديل
CREATE TRIGGER update_healthcare_updated_at BEFORE UPDATE ON healthcare
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
