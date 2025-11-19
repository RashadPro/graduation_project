-- تعطيل RLS مؤقتاً للاختبار
-- IMPORTANT: هذا للاختبار فقط! أعد تفعيل RLS بعد التأكد من عمل التطبيق

-- تعطيل RLS على جدول المحادثات
ALTER TABLE conversations DISABLE ROW LEVEL SECURITY;

-- تعطيل RLS على جدول المشاركين
ALTER TABLE conversation_participants DISABLE ROW LEVEL SECURITY;

-- تعطيل RLS على جدول الرسائل
ALTER TABLE messages DISABLE ROW LEVEL SECURITY;

-- تعطيل RLS على جدول الملفات الشخصية (إذا كان مفعلاً)
ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;

-- للتحقق من حالة RLS
SELECT schemaname, tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' 
AND tablename IN ('conversations', 'conversation_participants', 'messages', 'profiles');
