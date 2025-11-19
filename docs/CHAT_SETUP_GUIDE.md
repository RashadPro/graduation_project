# 💬 Chat System Setup Guide

## 📋 خطوات إعداد Chat في Supabase:

### 1️⃣ إنشاء الجداول (Tables)

في **Supabase Dashboard**:
1. اذهب إلى **SQL Editor**
2. انسخ محتوى ملف `supabase_chat_schema.sql`
3. الصق الكود
4. اضغط **Run** أو **F5**

✅ سيتم إنشاء:
- `conversations` - جدول المحادثات
- `conversation_participants` - المشاركين في كل محادثة
- `messages` - الرسائل
- RLS Policies - للأمان
- Functions & Triggers - للتحديث التلقائي
- Realtime - للرسائل الفورية

---

### 2️⃣ تفعيل Realtime

في **Supabase Dashboard**:
1. اذهب إلى **Database** → **Replication**
2. ابحث عن الجداول التالية وفعّلها:
   - ✅ `messages`
   - ✅ `conversations`
   - ✅ `conversation_participants`

---

### 3️⃣ التحقق من الإعداد

في **Table Editor**:
- ✅ تحقق من وجود الجداول الثلاثة
- ✅ تحقق من RLS مفعّل (🔒 أيقونة القفل)

---

## 🗂️ هيكل الجداول:

### 📊 `conversations` (المحادثات)
```sql
- id (UUID) - Primary Key
- name (TEXT) - اسم المحادثة (للمجموعات)
- type (TEXT) - 'direct' أو 'group'
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
- last_message_at (TIMESTAMP)
```

### 👥 `conversation_participants` (المشاركين)
```sql
- id (UUID) - Primary Key
- conversation_id (UUID) - FK to conversations
- user_id (UUID) - FK to auth.users
- joined_at (TIMESTAMP)
- last_read_at (TIMESTAMP)
- is_muted (BOOLEAN)
```

### 💬 `messages` (الرسائل)
```sql
- id (UUID) - Primary Key
- conversation_id (UUID) - FK to conversations
- sender_id (UUID) - FK to auth.users
- content (TEXT) - محتوى الرسالة
- type (TEXT) - 'text', 'image', 'file', 'audio'
- media_url (TEXT) - رابط الصورة/الملف
- is_read (BOOLEAN)
- is_deleted (BOOLEAN)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

---

## 🔐 RLS Policies (الأمان):

### Conversations:
- ✅ المستخدمون يمكنهم رؤية المحادثات التي هم جزء منها
- ✅ يمكن إنشاء محادثات جديدة
- ✅ يمكن تحديث المحادثات التي هم جزء منها

### Messages:
- ✅ المستخدمون يمكنهم رؤية رسائل محادثاتهم فقط
- ✅ يمكن إرسال رسائل للمحادثات التي هم جزء منها
- ✅ يمكن تعديل/حذف رسائلهم الخاصة فقط

### Participants:
- ✅ يمكن رؤية المشاركين في محادثاتهم
- ✅ يمكن إضافة مشاركين جدد
- ✅ يمكن مغادرة المحادثات

---

## 🚀 Functions المتاحة:

### 1. `get_or_create_conversation(user1_id, user2_id)`
```sql
-- إنشاء أو الحصول على محادثة مباشرة بين مستخدمين
SELECT get_or_create_conversation(
    'user1-uuid',
    'user2-uuid'
);
```

### 2. `update_conversation_timestamp()`
```sql
-- يتم تشغيله تلقائياً عند إرسال رسالة جديدة
-- يحدث last_message_at في جدول conversations
```

---

## 📱 كيفية الاستخدام في Flutter:

### 1. إنشاء محادثة جديدة:
```dart
// Get or create conversation between two users
final response = await supabase.rpc(
  'get_or_create_conversation',
  params: {
    'user1_id': currentUserId,
    'user2_id': otherUserId,
  },
);
final conversationId = response as String;
```

### 2. إرسال رسالة:
```dart
await supabase.from('messages').insert({
  'conversation_id': conversationId,
  'sender_id': currentUserId,
  'content': messageText,
  'type': 'text',
});
```

### 3. الاستماع للرسائل الجديدة (Realtime):
```dart
final subscription = supabase
    .from('messages')
    .stream(primaryKey: ['id'])
    .eq('conversation_id', conversationId)
    .order('created_at')
    .listen((data) {
      // Update UI with new messages
      print('New message: $data');
    });
```

### 4. الحصول على قائمة المحادثات:
```dart
final conversations = await supabase
    .from('conversation_list')
    .select()
    .order('last_message_at', ascending: false);
```

### 5. الحصول على رسائل محادثة:
```dart
final messages = await supabase
    .from('messages')
    .select('''
      *,
      sender:profiles!sender_id(id, first_name, last_name, avatar_url)
    ''')
    .eq('conversation_id', conversationId)
    .eq('is_deleted', false)
    .order('created_at', ascending: true);
```

### 6. تحديث حالة القراءة:
```dart
await supabase
    .from('messages')
    .update({'is_read': true})
    .eq('conversation_id', conversationId)
    .neq('sender_id', currentUserId);

// Update last_read_at
await supabase
    .from('conversation_participants')
    .update({'last_read_at': DateTime.now().toIso8601String()})
    .eq('conversation_id', conversationId)
    .eq('user_id', currentUserId);
```

---

## 🎯 Features المتاحة:

✅ **Direct Messages** - محادثات مباشرة بين مستخدمين
✅ **Group Chats** - محادثات جماعية
✅ **Realtime Updates** - تحديثات فورية
✅ **Read Receipts** - علامات القراءة
✅ **Unread Count** - عدد الرسائل غير المقروءة
✅ **Message Types** - نصوص، صور، ملفات
✅ **Delete Messages** - حذف الرسائل
✅ **Mute Conversations** - كتم المحادثات
✅ **Last Message Preview** - معاينة آخر رسالة
✅ **Typing Indicators** (يمكن إضافته)
✅ **Message Reactions** (يمكن إضافته)

---

## 🧪 Testing:

### 1. إنشاء محادثة تجريبية:
```sql
-- في SQL Editor
INSERT INTO conversations (type) VALUES ('direct');

-- إضافة مشاركين (استبدل بـ user IDs حقيقية)
INSERT INTO conversation_participants (conversation_id, user_id)
VALUES 
    ((SELECT id FROM conversations ORDER BY created_at DESC LIMIT 1), 'user1-uuid'),
    ((SELECT id FROM conversations ORDER BY created_at DESC LIMIT 1), 'user2-uuid');

-- إضافة رسالة تجريبية
INSERT INTO messages (conversation_id, sender_id, content)
VALUES (
    (SELECT id FROM conversations ORDER BY created_at DESC LIMIT 1),
    'user1-uuid',
    'Hello! This is a test message.'
);
```

### 2. التحقق من البيانات:
```sql
-- عرض جميع المحادثات
SELECT * FROM conversations;

-- عرض جميع الرسائل
SELECT * FROM messages ORDER BY created_at DESC;

-- عرض المشاركين
SELECT * FROM conversation_participants;
```

---

## 📚 Next Steps:

1. ✅ تشغيل `supabase_chat_schema.sql` في Supabase
2. ✅ تفعيل Realtime للجداول
3. ✅ إنشاء Chat Service في Flutter
4. ✅ إنشاء Chat Controller
5. ✅ إنشاء Chat UI Screens
6. ✅ إضافة Realtime Listeners
7. ✅ اختبار النظام

---

## 🔧 Troubleshooting:

### المشكلة: لا يمكن إرسال رسائل
**الحل:** تحقق من RLS Policies في Supabase

### المشكلة: Realtime لا يعمل
**الحل:** تأكد من تفعيل Replication للجداول

### المشكلة: لا يمكن رؤية المحادثات
**الحل:** تحقق من أن المستخدم مضاف في `conversation_participants`

---

## 📞 Support:

إذا واجهت أي مشكلة:
1. تحقق من Console logs
2. تحقق من Supabase logs في Dashboard
3. تحقق من RLS Policies
4. تحقق من User Authentication

---

**كل شيء جاهز! 🎉**
