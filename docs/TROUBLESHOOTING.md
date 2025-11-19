# حل مشكلة "Failed to upload image"

## المشكلة
عند محاولة رفع صورة البروفايل، تظهر رسالة خطأ: **"Failed to upload image"**

## السبب الأساسي
لم يتم إعداد **Supabase Storage** بشكل صحيح. التطبيق يحتاج إلى bucket باسم `avatars` لحفظ الصور.

## الحل - خطوة بخطوة:

### 1️⃣ إنشاء Storage Bucket في Supabase

1. افتح Supabase Dashboard: https://supabase.com/dashboard
2. اختر مشروعك: `xdpnndzwdwwzhfwihldc`
3. من القائمة الجانبية، اضغط على **Storage**
4. اضغط على زر **"New bucket"**
5. في خانة Name، اكتب: `avatars`
6. **مهم جداً**: فعّل خيار **"Public bucket"** ✅
7. اضغط **"Create bucket"**

### 2️⃣ التأكد من جدول profiles

تأكد أن جدول `profiles` يحتوي على عمود `profile_image`:

```sql
-- في Supabase SQL Editor
ALTER TABLE profiles 
ADD COLUMN IF NOT EXISTS profile_image TEXT;
```

### 3️⃣ اختبار الرفع

1. أعد تشغيل التطبيق
2. اذهب إلى Profile
3. اضغط على الصورة أو أيقونة الكاميرا
4. اختر صورة من المعرض
5. انتظر رسالة "Profile image updated successfully!"

## رسائل الخطأ المحتملة:

### ❌ "Failed to update profile image"
**السبب**: الصورة تم رفعها بنجاح لكن فشل حفظ رابط الصورة في قاعدة البيانات

**الحل**:
1. افتح Supabase Dashboard → SQL Editor
2. انسخ والصق الكود من ملف `supabase_setup.sql`
3. اضغط Run
4. تأكد من ظهور رسالة نجاح
5. أعد تشغيل التطبيق وجرب مرة أخرى

**أو قم بتشغيل هذا الأمر فقط**:
```sql
ALTER TABLE profiles ADD COLUMN IF NOT EXISTS profile_image TEXT;
```

### "Storage bucket not configured"
- **الحل**: تأكد من إنشاء bucket باسم `avatars` بالضبط

### "Permission denied"
- **الحل**: تأكد أن الـ bucket مضبوط على Public أو أضف Storage Policies

### "User not authenticated"
- **الحل**: تأكد أنك مسجل دخول في التطبيق

### "Selected file not found"
- **الحل**: جرب اختيار صورة أخرى من المعرض

### "Database not configured"
- **الحل**: شغل ملف `supabase_setup.sql` في Supabase SQL Editor

## التحقق من نجاح الإعداد:

1. في Supabase Dashboard → Storage
2. يجب أن ترى bucket باسم `avatars`
3. بعد رفع صورة، ستجد مجلد `profiles` داخل الـ bucket
4. الصور ستكون بأسماء مثل: `profile_[user_id].jpg`

## Debug Mode:

لرؤية تفاصيل الخطأ:
1. افتح Debug Console في VS Code
2. جرب رفع صورة
3. ستظهر رسائل مفصلة عن الخطأ:
   - `Starting image upload...`
   - `File path: ...`
   - `User ID: ...`
   - `Uploading to path: ...`
   - أي رسالة خطأ تفصيلية

## ملاحظات مهمة:

- ✅ الصور يتم ضغطها تلقائياً إلى 1024x1024 بكسل
- ✅ جودة الصورة 85% للحفاظ على حجم معقول
- ✅ يتم استبدال الصورة القديمة تلقائياً (upsert: true)
- ✅ الصور يتم حفظها في: `avatars/profiles/profile_[user_id].jpg`

## إذا استمرت المشكلة:

1. تحقق من اتصال الإنترنت
2. تأكد من صحة Supabase URL و API Key في `supabase_config.dart`
3. تحقق من أن المستخدم مسجل دخول
4. جرب حذف الـ bucket وإعادة إنشائه
5. تحقق من Console logs للحصول على تفاصيل الخطأ
