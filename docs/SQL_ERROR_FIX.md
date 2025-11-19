# إصلاح خطأ جدول النقل 🔧

## 🚨 المشكلة
```
ERROR: 42703: column "price" of relation "transport" does not exist
```

## 💡 السبب
الجدول `transport` موجود بالفعل لكن بدون العمود `price` والأعمدة الأخرى المطلوبة.

## 🛠️ الحلول

### الحل الأول: إضافة الأعمدة المفقودة (آمن)
```sql
-- تشغيل الملف: fix_transport_table.sql
-- يضيف الأعمدة المفقودة دون حذف البيانات الموجودة
```

### الحل الثاني: إعادة إنشاء الجدول (سريع)
```sql
-- تشغيل الملف: recreate_transport_table.sql
-- يحذف الجدول ويعيد إنشاؤه مع البيانات التجريبية
```

## 🚀 خطوات التنفيذ

### في Supabase Dashboard:

1. **اذهب إلى SQL Editor**
2. **اختر أحد الحلين**:

#### الحل الآمن:
```sql
-- انسخ محتوى fix_transport_table.sql وشغله
```

#### الحل السريع:
```sql
-- انسخ محتوى recreate_transport_table.sql وشغله
```

3. **تحقق من النتيجة**:
```sql
SELECT * FROM transport;
```

## ✅ النتيجة المتوقعة

بعد تشغيل أي من الحلين:
- ✅ جدول `transport` يحتوي على جميع الأعمدة المطلوبة
- ✅ 8 سجلات بيانات تجريبية
- ✅ فهارس للبحث السريع
- ✅ Triggers لتحديث الوقت

## 🔍 التحقق من الإصلاح

```sql
-- فحص هيكل الجدول
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name = 'transport';

-- فحص البيانات
SELECT COUNT(*) FROM transport;
SELECT * FROM transport LIMIT 3;
```

## 📱 اختبار التطبيق

بعد إصلاح قاعدة البيانات:
1. افتح التطبيق
2. اذهب لصفحة النقل
3. يجب أن تظهر البيانات بدون أخطاء

المشكلة ستختفي والتطبيق سيعمل بشكل طبيعي! 🎉
