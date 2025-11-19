-- التحقق من البيانات الموجودة في جداول المحادثات

-- 1. عرض جميع المحادثات
SELECT * FROM conversations ORDER BY created_at DESC LIMIT 10;

-- 2. عرض جميع المشاركين في المحادثات
SELECT 
    cp.*,
    p.full_name,
    p.email
FROM conversation_participants cp
LEFT JOIN profiles p ON cp.user_id = p.id
ORDER BY cp.created_at DESC
LIMIT 20;

-- 3. عرض جميع الرسائل
SELECT 
    m.*,
    p.full_name as sender_name
FROM messages m
LEFT JOIN profiles p ON m.sender_id = p.id
ORDER BY m.created_at DESC
LIMIT 20;

-- 4. عرض عدد المحادثات لكل مستخدم
SELECT 
    p.full_name,
    p.email,
    COUNT(cp.conversation_id) as conversation_count
FROM profiles p
LEFT JOIN conversation_participants cp ON p.id = cp.user_id
GROUP BY p.id, p.full_name, p.email
ORDER BY conversation_count DESC;

-- 5. عرض المحادثات مع تفاصيل المشاركين
SELECT 
    c.id as conversation_id,
    c.type,
    c.created_at,
    c.last_message_at,
    STRING_AGG(p.full_name, ', ') as participants
FROM conversations c
LEFT JOIN conversation_participants cp ON c.id = cp.conversation_id
LEFT JOIN profiles p ON cp.user_id = p.id
GROUP BY c.id, c.type, c.created_at, c.last_message_at
ORDER BY c.last_message_at DESC NULLS LAST;
