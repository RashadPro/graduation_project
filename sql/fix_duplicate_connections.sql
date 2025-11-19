-- إصلاح مشكلة تكرار الـ Connections

-- 1. حذف الـ Connections المكررة (نحتفظ بالأقدم فقط)
DELETE FROM connections a
USING connections b
WHERE a.id > b.id
  AND a.status = b.status
  AND (
    (a.requester_id = b.requester_id AND a.receiver_id = b.receiver_id)
    OR
    (a.requester_id = b.receiver_id AND a.receiver_id = b.requester_id)
  );

-- 2. منع إرسال طلب connection أكثر من مرة لنفس الشخص
-- إنشاء unique constraint على الـ connections
CREATE UNIQUE INDEX IF NOT EXISTS unique_connection_pair
ON connections (
  LEAST(requester_id, receiver_id),
  GREATEST(requester_id, receiver_id)
)
WHERE status IN ('pending', 'accepted');

-- 3. التحقق من عدم وجود duplicates
SELECT 
  LEAST(requester_id, receiver_id) as user1,
  GREATEST(requester_id, receiver_id) as user2,
  status,
  COUNT(*) as count
FROM connections
GROUP BY user1, user2, status
HAVING COUNT(*) > 1;

-- 4. عرض جميع الـ connections للمستخدم الحالي
-- (استبدل 'YOUR_USER_ID' بـ ID المستخدم الحالي)
-- SELECT 
--   c.*,
--   p1.first_name || ' ' || p1.last_name as requester_name,
--   p2.first_name || ' ' || p2.last_name as receiver_name
-- FROM connections c
-- LEFT JOIN profiles p1 ON c.requester_id = p1.id
-- LEFT JOIN profiles p2 ON c.receiver_id = p2.id
-- WHERE c.requester_id = 'YOUR_USER_ID' OR c.receiver_id = 'YOUR_USER_ID'
-- ORDER BY c.created_at DESC;
