-- ملف شامل لإصلاح جميع مشاكل الشات

-- ========================================
-- 1. إضافة عمود full_name (إذا لم يكن موجوداً)
-- ========================================
DO $$ 
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_name = 'profiles' AND column_name = 'full_name'
    ) THEN
        ALTER TABLE profiles 
        ADD COLUMN full_name text GENERATED ALWAYS AS (
            COALESCE(first_name || ' ' || last_name, first_name, last_name, email)
        ) STORED;
    END IF;
END $$;

-- ========================================
-- 2. تعطيل RLS مؤقتاً للاختبار
-- ========================================
ALTER TABLE conversations DISABLE ROW LEVEL SECURITY;
ALTER TABLE conversation_participants DISABLE ROW LEVEL SECURITY;
ALTER TABLE messages DISABLE ROW LEVEL SECURITY;
ALTER TABLE profiles DISABLE ROW LEVEL SECURITY;

-- ========================================
-- 3. إنشاء indexes لتحسين الأداء
-- ========================================
CREATE INDEX IF NOT EXISTS idx_conversation_participants_user_id 
ON conversation_participants(user_id);

CREATE INDEX IF NOT EXISTS idx_conversation_participants_conversation_id 
ON conversation_participants(conversation_id);

CREATE INDEX IF NOT EXISTS idx_messages_conversation_id 
ON messages(conversation_id);

CREATE INDEX IF NOT EXISTS idx_messages_sender_id 
ON messages(sender_id);

CREATE INDEX IF NOT EXISTS idx_messages_is_read 
ON messages(is_read) WHERE is_read = false;

CREATE INDEX IF NOT EXISTS idx_conversations_last_message_at 
ON conversations(last_message_at DESC NULLS LAST);

-- ========================================
-- 4. التحقق من البيانات
-- ========================================
-- عرض عدد السجلات في كل جدول
SELECT 
    'conversations' as table_name, 
    COUNT(*) as count 
FROM conversations
UNION ALL
SELECT 
    'conversation_participants', 
    COUNT(*) 
FROM conversation_participants
UNION ALL
SELECT 
    'messages', 
    COUNT(*) 
FROM messages
UNION ALL
SELECT 
    'profiles', 
    COUNT(*) 
FROM profiles;

-- ========================================
-- 5. عرض المحادثات الموجودة
-- ========================================
SELECT 
    c.id,
    c.type,
    c.created_at,
    c.last_message_at,
    COUNT(DISTINCT cp.user_id) as participant_count,
    COUNT(m.id) as message_count
FROM conversations c
LEFT JOIN conversation_participants cp ON c.id = cp.conversation_id
LEFT JOIN messages m ON c.id = m.conversation_id
GROUP BY c.id, c.type, c.created_at, c.last_message_at
ORDER BY c.last_message_at DESC NULLS LAST;
